// lib/services/ai_service.dart

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../core/media/meal_image_processor.dart';
import 'ai_meal_validation.dart';
import 'ai_meal_context.dart';
import 'ai_matching_language_service.dart';
import '../features/depth_scan/domain/models/depth_scale_facts.dart';
import '../features/diary/domain/models/food_item.dart';
import '../features/diary/domain/macro_entry_calculator.dart';
import 'ai/apple_foundation_service.dart';
import 'ai/ai_cancellation.dart';

part 'ai/ai_models.dart';
part 'ai/ai_prompts.dart';
part 'ai/ai_network.dart';
part 'ai/ai_parsing.dart';

typedef DynamicModelIdsLoader = Future<Set<String>?> Function(
  AiProvider provider,
);
typedef AiHttpGet = Future<http.Response> Function(
  Uri url, {
  Map<String, String>? headers,
});
typedef AiHttpPost = Future<http.Response> Function(
  Uri url, {
  Map<String, String>? headers,
  Object? body,
});
typedef AiRetryDelay = Future<void> Function(Duration delay);

/// Provider-agnostic AI service for meal analysis.
///
/// Uses a BYOK architecture with per-provider API keys stored in native
/// encrypted storage (Keychain / Keystore) via [FlutterSecureStorage].
class AiService {
  AiService._({
    FlutterSecureStorage? secureStorage,
    this._dynamicModelIdsLoader,
    AiHttpGet? httpGet,
    AiHttpPost? httpPost,
    AiRetryDelay? retryDelay,
  })  : _secureStorage = secureStorage ?? deviceOnlySecureStorage,
        _httpGet = httpGet ?? http.get,
        _httpPost = httpPost ?? http.post,
        _retryDelay = retryDelay ?? Future<void>.delayed;
  static final AiService instance = AiService._();

  @visibleForTesting
  factory AiService.forTesting({
    FlutterSecureStorage? secureStorage,
    DynamicModelIdsLoader? dynamicModelIdsLoader,
    AiHttpGet? httpGet,
    AiHttpPost? httpPost,
    AiRetryDelay? retryDelay,
  }) {
    return AiService._(
      secureStorage: secureStorage,
      dynamicModelIdsLoader: dynamicModelIdsLoader,
      httpGet: httpGet,
      httpPost: httpPost,
      retryDelay: retryDelay,
    );
  }

  final FlutterSecureStorage _secureStorage;
  final DynamicModelIdsLoader? _dynamicModelIdsLoader;
  final AiHttpGet _httpGet;
  final AiHttpPost _httpPost;
  final AiRetryDelay _retryDelay;
  final Map<String, (String, String)> _geminiResolvedRoutes = {};

  /// Increments whenever the selected AI provider or model configuration changes.
  final ValueNotifier<int> configurationRevision = ValueNotifier<int>(0);

  /// Keychain items default to `kSecAttrAccessibleWhenUnlocked`, which Apple
  /// copies into device and iCloud backups and restores onto whatever device
  /// the backup is applied to. BYOK credentials must not travel that way, so
  /// everything this service stores is written `…ThisDeviceOnly`.
  ///
  /// Anything reading or deleting these items must use the same options —
  /// `kSecAttrAccessible` is part of the keychain lookup query, so a mismatch
  /// silently finds nothing.
  static const IOSOptions deviceOnlyIosOptions = IOSOptions(
    accessibility: KeychainAccessibility.unlocked_this_device,
  );
  static const MacOsOptions deviceOnlyMacOsOptions = MacOsOptions(
    accessibility: KeychainAccessibility.unlocked_this_device,
  );

  static const FlutterSecureStorage deviceOnlySecureStorage =
      FlutterSecureStorage(
    iOptions: deviceOnlyIosOptions,
    mOptions: deviceOnlyMacOsOptions,
  );

  /// The options items were stored with before [deviceOnlySecureStorage]; kept
  /// so [migrateSecureStorageToDeviceOnly] can find and move them.
  static const FlutterSecureStorage _legacySecureStorage = FlutterSecureStorage(
    iOptions: IOSOptions(),
    mOptions: MacOsOptions(),
  );

  // Secure storage keys per provider
  static const _keyPrefix = 'ai_api_key_';
  static const _providerKey = 'ai_selected_provider';
  static const _modelPrefix = 'ai_selected_model_';
  static const _customBaseUrlKey = 'ai_custom_base_url';
  static const _customModelKey = 'ai_custom_model';
  static const _timeoutKey = 'ai_timeout_seconds';
  static const _fastModeKey = 'ai_fast_mode_enabled';
  static const _mealNutritionModeKey = 'ai_meal_nutrition_mode';

  Future<AiMealNutritionMode> getMealNutritionMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_mealNutritionModeKey) == 'localCatalog'
        ? AiMealNutritionMode.localCatalog
        : AiMealNutritionMode.directEstimate;
  }

  /// Effective nutrition mode for [provider] (or the active provider).
  /// Apple Intelligence always uses direct AI estimation without local catalog
  /// matching.
  Future<AiMealNutritionMode> getEffectiveMealNutritionMode([
    AiProvider? provider,
  ]) async {
    final resolved = provider ?? await getSelectedProvider();
    if (resolved == AiProvider.appleFoundation) {
      return AiMealNutritionMode.directEstimate;
    }
    return getMealNutritionMode();
  }

  Future<void> setMealNutritionMode(AiMealNutritionMode mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_mealNutritionModeKey, mode.name);
  }

  Future<bool> isFastModeEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_fastModeKey) ?? false;
  }

  Future<void> setFastModeEnabled(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_fastModeKey, enabled);
  }

  static const selectedProviderStorageKey = _providerKey;

  static String selectedModelStorageKeyFor(AiProvider provider) =>
      '$_modelPrefix${provider.name}';

  static String apiKeyStorageKeyFor(AiProvider provider) =>
      '$_keyPrefix${provider.name}';

  static const Map<AiProvider, AiProviderMetadata> _providerRegistry = {
    AiProvider.openai: AiProviderMetadata(
      provider: AiProvider.openai,
      displayName: 'OpenAI',
      keyHint: 'sk-...',
      defaultModel: 'gpt-5.4',
      rankingHints: [
        'gpt-5.4',
        'gpt-5.4-pro',
        'gpt-5.4-mini',
        'gpt-5.4-nano',
        'gpt-5-mini',
        'gpt-5',
        'gpt-4.1',
        'gpt-4o',
      ],
      emergencyFallbackModels: ['gpt-5.4', 'gpt-5.4-mini', 'gpt-4.1'],
      supportsVision: true,
      supportsDynamicModelLoading: true,
    ),
    AiProvider.gemini: AiProviderMetadata(
      provider: AiProvider.gemini,
      displayName: 'Google Gemini',
      keyHint: 'AIza...',
      defaultModel: 'gemini-flash-latest',
      rankingHints: [
        'gemini-flash-latest',
        'gemini-2.5-flash',
        'gemini-flash-lite-latest',
        'gemini-2.5-flash-lite',
        'gemini-pro-latest',
        'gemini-2.5-pro',
      ],
      emergencyFallbackModels: [
        'gemini-flash-latest',
        'gemini-2.5-flash',
        'gemini-2.5-pro',
      ],
      supportsVision: true,
      supportsDynamicModelLoading: true,
    ),
    AiProvider.anthropic: AiProviderMetadata(
      provider: AiProvider.anthropic,
      displayName: 'Anthropic Claude',
      keyHint: 'sk-ant-...',
      defaultModel: 'claude-opus-4-6',
      rankingHints: [
        'claude-opus-4-6',
        'claude-sonnet-4-6',
        'claude-haiku-4-5',
      ],
      emergencyFallbackModels: [
        'claude-opus-4-6',
        'claude-sonnet-4-6',
        'claude-3-7-sonnet-latest',
      ],
      supportsVision: true,
      supportsDynamicModelLoading: true,
    ),
    AiProvider.mistral: AiProviderMetadata(
      provider: AiProvider.mistral,
      displayName: 'Mistral',
      keyHint: 'mistral-...',
      defaultModel: 'mistral-large-3',
      rankingHints: [
        'mistral-large-3',
        'mistral-medium-3.1',
        'mistral-small-4',
        'pixtral-large-latest',
      ],
      emergencyFallbackModels: [
        'mistral-large-3',
        'mistral-medium-3.1',
        'pixtral-large-latest',
      ],
      supportsVision: true,
      supportsDynamicModelLoading: true,
    ),
    AiProvider.xai: AiProviderMetadata(
      provider: AiProvider.xai,
      displayName: 'xAI Grok',
      keyHint: 'xai-...',
      defaultModel: 'grok-4.20-0309-reasoning',
      rankingHints: [
        'grok-4.20-0309-reasoning',
        'grok-4.20-0309-non-reasoning',
        'grok-4-1-fast-reasoning',
        'grok-4-1-fast-non-reasoning',
      ],
      emergencyFallbackModels: [
        'grok-4.20-0309-reasoning',
        'grok-4-1-fast-reasoning',
        'grok-2-vision-latest',
      ],
      supportsVision: true,
      supportsDynamicModelLoading: true,
    ),
    AiProvider.deepseek: AiProviderMetadata(
      provider: AiProvider.deepseek,
      displayName: 'DeepSeek',
      keyHint: 'sk-...',
      defaultModel: 'deepseek-chat',
      rankingHints: ['deepseek-chat', 'deepseek-reasoner'],
      emergencyFallbackModels: ['deepseek-chat', 'deepseek-reasoner'],
      supportsVision: false,
      supportsDynamicModelLoading: true,
    ),
    AiProvider.ollama: AiProviderMetadata(
      provider: AiProvider.ollama,
      displayName: 'Ollama',
      keyHint: 'Not required',
      defaultModel: 'llama3',
      rankingHints: ['llama3', 'llava', 'mistral', 'phi3'],
      emergencyFallbackModels: ['llama3', 'llava'],
      supportsVision: true,
      supportsDynamicModelLoading: false,
    ),
    AiProvider.custom: AiProviderMetadata(
      provider: AiProvider.custom,
      displayName: 'Custom OpenAI Compatible',
      keyHint: 'API Key (if required)',
      defaultModel: 'custom-model',
      rankingHints: [],
      emergencyFallbackModels: ['custom-model'],
      supportsVision: true,
      supportsDynamicModelLoading: false,
    ),
    AiProvider.appleFoundation: AiProviderMetadata(
      provider: AiProvider.appleFoundation,
      displayName: 'Apple Intelligence',
      keyHint: 'System Model (On-Device)',
      defaultModel: 'apple-foundation-system',
      rankingHints: ['apple-foundation-system'],
      emergencyFallbackModels: ['apple-foundation-system'],
      supportsVision: true,
      supportsDynamicModelLoading: false,
    ),
  };

  // ---------------------------------------------------------------------------
  // Custom Provider Fields (Ollama & Custom BaseURL / Custom Model)
  // ---------------------------------------------------------------------------

  /// Reads the custom base URL.
  Future<String?> getCustomBaseUrl() async {
    return _secureStorage.read(key: _customBaseUrlKey);
  }

  /// Stores the custom base URL.
  Future<void> setCustomBaseUrl(String? url) async {
    if (url == null) {
      await _secureStorage.delete(key: _customBaseUrlKey);
    } else {
      await _secureStorage.write(key: _customBaseUrlKey, value: url);
    }
  }

  /// Reads the custom model name.
  Future<String?> getCustomModel() async {
    return _secureStorage.read(key: _customModelKey);
  }

  /// Stores the custom model name.
  Future<void> setCustomModel(String? model) async {
    if (model == null) {
      await _secureStorage.delete(key: _customModelKey);
    } else {
      await _secureStorage.write(key: _customModelKey, value: model);
    }
    configurationRevision.value++;
  }

  /// Reads the AI request timeout in seconds.
  Future<int> getAiTimeoutSeconds() async {
    final value = await _secureStorage.read(key: _timeoutKey);
    if (value == null || value.isEmpty) return 60;
    return int.tryParse(value) ?? 60;
  }

  /// Stores the AI request timeout in seconds.
  Future<void> setAiTimeoutSeconds(int seconds) async {
    await _secureStorage.write(key: _timeoutKey, value: seconds.toString());
  }

  // ---------------------------------------------------------------------------
  // Key Management
  // ---------------------------------------------------------------------------

  /// Every key this service owns, used by the device-only migration.
  static List<String> get allStorageKeys => [
        for (final provider in AiProvider.values) apiKeyStorageKeyFor(provider),
        for (final provider in AiProvider.values)
          selectedModelStorageKeyFor(provider),
        _providerKey,
        _customBaseUrlKey,
        _customModelKey,
        _timeoutKey,
      ];

  /// Moves keychain items written before [deviceOnlyAppleOptions] existed onto
  /// the device-only accessibility class, so they stop being included in iOS
  /// device and iCloud backups.
  ///
  /// Runs once per install and is a no-op on non-Apple platforms and on fresh
  /// installs. Each item is deleted before being rewritten: `SecItemAdd`
  /// rejects a duplicate service/account pair, and the plugin's delete ignores
  /// the accessibility attribute, so it removes the backup-eligible item that
  /// the new-options read cannot see.
  static Future<void> migrateSecureStorageToDeviceOnly() async {
    if (kIsWeb || (!Platform.isIOS && !Platform.isMacOS)) return;
    final prefs = await SharedPreferences.getInstance();
    const migrationFlag = 'ai_secure_storage_device_only_v1';
    if (prefs.getBool(migrationFlag) ?? false) return;

    for (final key in allStorageKeys) {
      try {
        final legacyValue = await _legacySecureStorage.read(key: key);
        if (legacyValue == null) continue;
        await _legacySecureStorage.delete(key: key);
        await deviceOnlySecureStorage.write(key: key, value: legacyValue);
      } catch (e) {
        debugPrint('Device-only keychain migration failed for $key: $e');
        return; // Retry on the next launch rather than half-migrating.
      }
    }

    await prefs.setBool(migrationFlag, true);
  }

  /// Reads the stored API key for the given [provider].
  Future<String?> getApiKey(AiProvider provider) async {
    return _secureStorage.read(key: apiKeyStorageKeyFor(provider));
  }

  /// Stores the API key for the given [provider] securely.
  Future<void> setApiKey(AiProvider provider, String key) async {
    await _secureStorage.write(key: apiKeyStorageKeyFor(provider), value: key);
  }

  /// Deletes the stored API key for the given [provider].
  Future<void> deleteApiKey(AiProvider provider) async {
    await _secureStorage.delete(key: apiKeyStorageKeyFor(provider));
  }

  List<AiProviderMetadata> getSupportedProviders() =>
      _providerRegistry.values.where((p) {
        if (p.provider == AiProvider.appleFoundation &&
            (kIsWeb || !Platform.isIOS)) {
          return false;
        }
        return true;
      }).toList(growable: false);

  AiProviderMetadata getProviderMetadata(AiProvider provider) =>
      _providerRegistry[provider]!;

  /// Returns the currently selected provider (default: Apple Foundation if available, otherwise OpenAI).
  Future<AiProvider> getSelectedProvider() async {
    try {
      final value = await _secureStorage.read(key: _providerKey);
      if (value != null && value.isNotEmpty) {
        for (final provider in AiProvider.values) {
          if (provider.name == value) return provider;
        }
        return await _resolveDefaultProvider();
      }
    } catch (_) {}

    try {
      final prefs = await SharedPreferences.getInstance();
      final prefValue = prefs.getString(_providerKey);
      if (prefValue != null && prefValue.isNotEmpty) {
        for (final provider in AiProvider.values) {
          if (provider.name == prefValue) return provider;
        }
      }
    } catch (_) {}

    return await _resolveDefaultProvider();
  }

  Future<AiProvider> _resolveDefaultProvider() async {
    if (!kIsWeb && Platform.isIOS) {
      final appleAvailable =
          await AppleFoundationService.instance.isAvailable();
      if (appleAvailable) {
        return AiProvider.appleFoundation;
      }
    }
    return AiProvider.openai;
  }

  /// Persists the selected provider.
  Future<void> setSelectedProvider(AiProvider provider) async {
    await _secureStorage.write(key: _providerKey, value: provider.name);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_providerKey, provider.name);
    } catch (_) {}
    configurationRevision.value++;
  }

  Future<String> getSelectedModel(AiProvider provider) async {
    if (provider == AiProvider.appleFoundation) {
      return getProviderMetadata(provider).defaultModel;
    }
    if (provider == AiProvider.ollama || provider == AiProvider.custom) {
      final customModel = await getCustomModel();
      if (customModel != null && customModel.isNotEmpty) return customModel;
      return getProviderMetadata(provider).defaultModel;
    }
    final selected = await _secureStorage.read(
      key: selectedModelStorageKeyFor(provider),
    );
    final meta = getProviderMetadata(provider);
    if (selected == null || selected.isEmpty) return meta.defaultModel;
    return selected;
  }

  /// Returns a clean, user-facing display name for the currently active model.
  Future<String> getActiveModelDisplayName() async {
    final provider = await getSelectedProvider();
    if (provider == AiProvider.appleFoundation) {
      return 'Apple Intelligence';
    }
    final modelId = await getSelectedModel(provider);
    if (provider == AiProvider.custom) {
      return 'Custom · $modelId';
    }
    final meta = getProviderMetadata(provider);
    return '${meta.displayName} · $modelId';
  }

  @visibleForTesting
  bool openAiSupportsCustomTemperature(String modelId) =>
      _openAiSupportsCustomTemperature(modelId);

  Future<void> setSelectedModel(AiProvider provider, String model) async {
    if (provider == AiProvider.ollama || provider == AiProvider.custom) {
      await setCustomModel(model);
      return;
    }
    final resolvedModel = switch (provider) {
      AiProvider.openai => _normalizeOpenAiModelId(model),
      AiProvider.gemini => _normalizeGeminiModelId(model),
      _ => model,
    };
    await _secureStorage.write(
      key: selectedModelStorageKeyFor(provider),
      value: resolvedModel,
    );
    configurationRevision.value++;
  }

  /// How many live models the picker shows at most.
  ///
  /// A cap is still worth having — a provider that ever returns hundreds of
  /// ids would turn the dropdown into a wall — but the old value of 10 was
  /// small enough that the ranking had to be right or a model became
  /// *unreachable*. After the modality filter OpenAI returns roughly 20-40
  /// chat-capable ids, so 50 shows all of them today while keeping a bound on
  /// a pathological response. Ranking now only decides the order you scroll
  /// in, not what exists.
  static const int maxModelOptions = 50;

  /// The model list plus the reason it may be a fallback.
  ///
  /// Prefer this over [getModelOptions] wherever the user can see the result:
  /// it carries [AiModelListResult.error], which is the difference between
  /// "your key is wrong" and "this provider only has three models".
  Future<AiModelListResult> loadModelOptions(AiProvider provider) async {
    // Live provider model APIs are the primary source of truth.
    // Hardcoded metadata is used only for family/ranking hints + tiny fallback.
    final fetch = await _loadDynamicModelIds(provider);
    final dynamicIds = fetch.ids;
    if (dynamicIds != null && dynamicIds.isNotEmpty) {
      final ranked = _rankProviderModels(
        provider: provider,
        dynamicModels: dynamicIds.toList(growable: false),
      );
      final capped = ranked.take(maxModelOptions).toList(growable: false);
      if (capped.isNotEmpty) {
        return AiModelListResult(
          options: capped
              .map((m) => AiModelOption(id: m, label: m))
              .toList(growable: false),
          isFallback: false,
        );
      }
    }

    // A 200 whose list came back empty is its own failure: everything was
    // filtered away, or the provider answered with nothing.
    final error =
        fetch.error ?? const AiModelListError(AiModelListErrorKind.response);
    if (kDebugMode && !error.isBenign) {
      debugPrint(
        'AiService: falling back to the built-in model list for '
        '${provider.name} — $error',
      );
    }

    // Emergency fallback only: keep this small and intentionally conservative.
    final fallback = _safeEmergencyFallback(provider);
    return AiModelListResult(
      options: fallback
          .map((m) => AiModelOption(id: m, label: m, isFallback: true))
          .toList(growable: false),
      isFallback: true,
      error: error,
    );
  }

  Future<List<AiModelOption>> getModelOptions(AiProvider provider) async {
    return (await loadModelOptions(provider)).options;
  }

  /// Resolves persisted model selection against the final allowed model list
  /// (dynamic if available, otherwise emergency fallback) and auto-heals storage.
  Future<String> resolveAndPersistSelectedModel(AiProvider provider) async {
    if (provider == AiProvider.ollama || provider == AiProvider.custom) {
      return getSelectedModel(provider);
    }
    final options = await getModelOptions(provider);
    final selected = await getSelectedModel(provider);
    if (options.isNotEmpty && options.any((m) => m.id == selected)) {
      return selected;
    }
    final meta = getProviderMetadata(provider);
    final resolved = options.isNotEmpty ? options.first.id : meta.defaultModel;
    await setSelectedModel(provider, resolved);
    return resolved;
  }

  List<String> _safeEmergencyFallback(AiProvider provider) {
    final meta = getProviderMetadata(provider);
    final fallback = meta.emergencyFallbackModels;
    if (fallback.isEmpty) return [meta.defaultModel];
    return fallback;
  }

  List<String> _rankProviderModels({
    required AiProvider provider,
    required List<String> dynamicModels,
  }) {
    final uniqueModels = dynamicModels.toSet().toList(growable: false);
    uniqueModels.sort((a, b) {
      final scoreA = _providerModelScore(provider, a);
      final scoreB = _providerModelScore(provider, b);
      if (scoreA != scoreB) return scoreB.compareTo(scoreA);
      // tie-break: lexical descending tends to keep newer semantic/date variants first
      return b.compareTo(a);
    });

    return uniqueModels;
  }

  /// Orders one model id against its siblings without knowing a single model
  /// name.
  ///
  /// The previous version handed fixed bonuses to literal ids (`gpt-5.4`,
  /// `gpt-5.4-pro`, …). Those are stale on the morning of the next release:
  /// the new flagship scores below the model it replaces and, with a short
  /// list, drops off the end of the picker entirely. So the score is built
  /// from three signals that age on their own:
  ///
  ///  1. **Version** (weight 10000) — the family version parsed out of the id.
  ///     Dominant, so a newer generation always outranks an older one no
  ///     matter what it is called.
  ///  2. **Capability tier** (weight 100) — `pro`/`large`/`opus` above the
  ///     plain name above `mini`/`nano`. Vocabulary that has survived every
  ///     naming change so far across all five providers.
  ///  3. **Staleness penalties** — dated snapshots, `preview`, `legacy`,
  ///     `deprecated`.
  ///
  /// [AiProviderMetadata.rankingHints] survives only as a last tiebreak
  /// (weight < 100), so it can order equals but can never hold a newer model
  /// down.
  int _providerModelScore(AiProvider provider, String modelId) {
    final id = modelId.toLowerCase();

    var score = (_modelVersionValue(id) * 10000).round();
    score += _modelTierScore(id) * 100;

    // Tiebreak only: a curated preference among models of the same generation
    // and tier. Deliberately smaller than one tier step.
    final hints = getProviderMetadata(provider).rankingHints;
    final hintIndex = hints.indexWhere((h) => h.toLowerCase() == id);
    if (hintIndex != -1) {
      score += 60 - (hintIndex * 2).clamp(0, 50);
    }

    // Pinned snapshots duplicate a rolling id that is already in the list.
    if (_looksLikeDatedSnapshot(id)) score -= 150;
    if (id.contains('deprecated') || id.contains('legacy')) score -= 1000000;
    if (id.contains('preview') || id.contains('experimental')) score -= 120;
    if (id.contains('latest')) score += 50;

    return score;
  }

  /// The family version encoded in a model id, as a comparable number.
  ///
  /// `gpt-5.4` → 5.4, `gpt-4o-mini` → 4, `o3` → 3, `claude-opus-4-6` → 4.6,
  /// `gemini-2.5-pro` → 2.5, `mistral-large-3` → 3.
  ///
  /// Takes the *first* version-shaped token and ignores 4-digit-or-longer runs,
  /// so date stamps (`grok-4.20-0309`, `-2026-03-01`) and serial suffixes
  /// (`-001`) do not masquerade as versions.
  double _modelVersionValue(String id) {
    final withoutDates = id.replaceAll(RegExp(r'\d{4,}'), '');
    final match = RegExp(r'(?<![0-9.])(\d{1,3})(?:[.\-](\d{1,2}))?(?![0-9])')
        .firstMatch(withoutDates);
    if (match == null) {
      return 0.0;
    }
    final major = int.tryParse(match.group(1)!) ?? 0;
    final minor = int.tryParse(match.group(2) ?? '') ?? 0;
    return major + (minor / 100.0);
  }

  /// Capability tier from vocabulary every provider reuses across generations.
  ///
  /// A model that names no tier is the family's plain flagship and sits in the
  /// middle, above the cheap variants and below an explicit `pro`.
  int _modelTierScore(String id) {
    const topTier = ['-pro', 'large', 'opus', 'ultra', 'max', 'heavy'];
    const midTier = ['medium', 'sonnet', 'fast', 'turbo'];
    const lowTier = ['mini', 'small', 'haiku', 'flash'];
    // `lite` sits here rather than with the low tier so `flash-lite` lands
    // below plain `flash`, which is what it costs and what it is.
    const bottomTier = ['nano', 'tiny', 'micro', 'lite'];

    if (bottomTier.any(id.contains)) return 0;
    if (lowTier.any(id.contains)) return 1;
    if (topTier.any(id.contains)) return 4;
    if (midTier.any(id.contains)) return 2;
    return 3;
  }

  bool _looksLikeDatedSnapshot(String id) {
    return RegExp(r'-\d{4}-\d{2}-\d{2}$').hasMatch(id) ||
        RegExp(r'-\d{8}$').hasMatch(id);
  }

  // ---------------------------------------------------------------------------
  // Pre-warming & Analysis
  // ---------------------------------------------------------------------------

  /// Pre-warms the currently selected AI provider (e.g. Apple Foundation Models)
  /// in the background so that model weights/caches are loaded before the user initiates a scan.
  Future<void> prewarm({String? languageCode}) async {
    try {
      final provider = await getSelectedProvider();
      if (provider == AiProvider.appleFoundation) {
        final prompt = _buildAppleDirectNutritionPrompt(
          languageCode: languageCode,
        );
        await AppleFoundationService.instance.prewarm(systemPrompt: prompt);
      }
    } catch (_) {}
  }

  Future<bool> _supportsMealSchema() async {
    final provider = await getSelectedProvider();
    final model = await getSelectedModel(provider);
    if (provider == AiProvider.openai) {
      return model.startsWith('gpt-4o') ||
          model.startsWith('gpt-5') ||
          model.startsWith('gpt-6');
    }
    if (provider == AiProvider.anthropic || provider == AiProvider.mistral) {
      return true;
    }
    return provider == AiProvider.gemini &&
        (model.startsWith('gemini-2.5') ||
            model.startsWith('gemini-3') ||
            model == 'gemini-flash-latest' ||
            model == 'gemini-flash-lite-latest' ||
            model == 'gemini-pro-latest');
  }

  /// Analyzes one or more meal images and returns suggested food items.
  /// [depthMap] is appended after the photos and described by [depthMapLegend];
  /// both must be given together or not at all, since a false-colour image with
  /// no scale tells the model nothing.
  Future<AiMealCandidate> analyzeImages(
    List<File> images, {
    String? textHint,
    String? languageCode,
    AiMatchingContext? matchingContext,
    DepthScaleFacts? depthFacts,
    int? depthPhotoIndex,
    File? depthMap,
    String? depthMapLegend,
    AiUsageCollector? usageCollector,
  }) async {
    final structuredOutput = await _supportsMealSchema();
    final userContent = textHint != null && textHint.trim().isNotEmpty
        ? '$textHint. Return the identified ingredients as a JSON object.'
        : 'Analyze this meal and identify all food components. Return ONLY a valid JSON object matching the requested format.';
    final attachDepthMap = depthMap != null &&
        depthMapLegend != null &&
        depthMapLegend.trim().isNotEmpty;

    final prompt = _AiPrompts.buildSystemPrompt(
      languageCode: languageCode,
      appLanguage: matchingContext?.appLanguage,
      catalogLanguage: matchingContext?.catalogLanguage,
      depthFacts: depthFacts,
      depthMapLegend: attachDepthMap ? depthMapLegend : null,
      structuredOutput: structuredOutput,
    );

    final raw = await _callSelectedProviderRaw(
      userContent: userContent,
      systemPrompt: '$prompt${_depthPhotoContext(depthFacts, depthPhotoIndex)}',
      images: attachDepthMap ? [...images, depthMap] : images,
      temperature: 0.3,
      usageCollector: usageCollector,
      structuredOutput: structuredOutput,
    );

    return _parseMealCandidateFromContent(raw);
  }

  /// Decode a recorded direct-nutrition provider response using the same parser
  /// and nutrition preparation as the live provider path. This supports
  /// deterministic offline demos without making a network request.
  Future<AiMealCandidate> parseDirectNutritionProviderResponse(String content) async =>
      _attachDirectEstimateFoods(await _parseMealCandidateFromContent(content));

  /// Analyzes a text-only meal description and returns an AI suggested meal candidate.
  Future<AiMealCandidate> analyzeText(
    String description, {
    String? languageCode,
    AiMatchingContext? matchingContext,
    AiUsageCollector? usageCollector,
  }) async {
    final structuredOutput = await _supportsMealSchema();
    final prompt = _AiPrompts.buildSystemPrompt(
      languageCode: languageCode,
      appLanguage: matchingContext?.appLanguage,
      catalogLanguage: matchingContext?.catalogLanguage,
      structuredOutput: structuredOutput,
    );

    final raw = await _callSelectedProviderRaw(
      userContent: description,
      systemPrompt: prompt,
      temperature: 0.3,
      usageCollector: usageCollector,
      structuredOutput: structuredOutput,
    );

    return _parseMealCandidateFromContent(raw);
  }

  /// Estimates each ingredient directly from the capture without consulting
  /// the product or base-food catalog. The response contains macros per 100 g;
  /// calories are derived with the same 4/4/9 calculation used by macro logs.
  Future<AiMealCandidate> analyzeDirectNutritionImages(
    List<File> images, {
    String? textHint,
    String? languageCode,
    DepthScaleFacts? depthFacts,
    int? depthPhotoIndex,
    File? depthMap,
    String? depthMapLegend,
    AiUsageCollector? usageCollector,
  }) async {
    final provider = await getSelectedProvider();
    final isApple = provider == AiProvider.appleFoundation;
    final attachDepthMap = !isApple &&
        depthMap != null &&
        depthMapLegend != null &&
        depthMapLegend.trim().isNotEmpty;
    final systemPrompt = isApple
        ? _buildAppleDirectNutritionPrompt(languageCode: languageCode)
        : '${_buildDirectNutritionPrompt(
            languageCode: languageCode,
            depthFacts: depthFacts,
            depthMapLegend: attachDepthMap ? depthMapLegend : null,
          )}${_depthPhotoContext(depthFacts, depthPhotoIndex)}';
    final trimmedHint = textHint?.trim();
    final userContent = isApple
        ? (trimmedHint != null && trimmedHint.isNotEmpty
            ? 'Meal description: $trimmedHint'
            : 'Analyze this meal.')
        : (trimmedHint != null && trimmedHint.isNotEmpty
            ? 'Meal description: $trimmedHint. Estimate the visible ingredients and their nutrition.'
            : 'Analyze the meal and estimate each ingredient and its nutrition.');
    final raw = await _callSelectedProviderRaw(
      userContent: userContent,
      systemPrompt: systemPrompt,
      images: attachDepthMap ? [...images, depthMap] : images,
      temperature: 0.25,
      usageCollector: usageCollector,
      directNutritionGuided: isApple,
      greedy: isApple,
    );
    return _attachDirectEstimateFoods(
      await _parseMealCandidateFromContent(raw),
    );
  }

  Future<AiMealCandidate> analyzeDirectNutritionText(
    String description, {
    String? languageCode,
    AiUsageCollector? usageCollector,
  }) async {
    final isApple = await getSelectedProvider() == AiProvider.appleFoundation;
    final raw = await _callSelectedProviderRaw(
      userContent: description,
      systemPrompt: isApple
          ? _buildAppleDirectNutritionPrompt(languageCode: languageCode)
          : _buildDirectNutritionPrompt(languageCode: languageCode),
      temperature: 0.25,
      usageCollector: usageCollector,
      directNutritionGuided: isApple,
      greedy: isApple,
    );
    return _attachDirectEstimateFoods(
      await _parseMealCandidateFromContent(raw),
    );
  }

  Future<AiMealCandidate> retryDirectNutrition({
    required List<AiMealCandidateItem> previousItems,
    required String feedback,
    List<File>? images,
    String? languageCode,
    AiUsageCollector? usageCollector,
  }) async {
    final isApple = await getSelectedProvider() == AiProvider.appleFoundation;
    final previousPayload = isApple
        ? jsonEncode(
            previousItems
                .map(
                  (item) => {
                    'name': item.name,
                    'grams': item.servedGrams ?? item.grams,
                    'isFluid': item.isFluid,
                    if (item.confidence != null) 'confidence': item.confidence,
                    if (item.nutritionPer100g != null)
                      'nutritionPer100g': item.nutritionPer100g,
                  },
                )
                .toList(growable: false),
          )
        : jsonEncode(
            {'items': previousItems.map((item) => item.toJson()).toList()},
          );
    final raw = await _callSelectedProviderRaw(
      userContent: '''Previous meal estimate:
$previousPayload

User correction: $feedback
Update the ingredient quantities and nutrient estimates to follow this correction.''',
      systemPrompt: isApple
          ? _buildAppleDirectNutritionPrompt(languageCode: languageCode)
          : _buildDirectNutritionPrompt(languageCode: languageCode),
      images: images,
      temperature: 0.2,
      usageCollector: usageCollector,
      directNutritionGuided: isApple,
      greedy: isApple,
    );
    return _attachDirectEstimateFoods(
      await _parseMealCandidateFromContent(raw),
    );
  }

  AiMealCandidate _attachDirectEstimateFoods(AiMealCandidate candidate) {
    if (candidate.items.isEmpty) throw const AiParseException();
    final items = <AiMealCandidateItem>[];
    for (var index = 0; index < candidate.items.length; index++) {
      final original = candidate.items[index];
      // Direct estimates describe the food as eaten. Some models still return
      // a raw equivalent in estimatedGrams despite the prompt.
      final served = original.servedGrams;
      final grams = served != null && served > 0 ? served : original.grams;
      final item = original.copyWith(grams: grams, servedGrams: grams);
      final nutrition = item.nutritionPer100g;
      if (item.grams <= 0 || nutrition == null) {
        throw const AiParseException(
          'The direct nutrition estimate is incomplete.',
        );
      }
      double core(String key) {
        final value = nutrition[key];
        if (value == null || !value.isFinite || value < 0 || value > 110) {
          throw const AiParseException(
            'The direct nutrition estimate contains invalid values.',
          );
        }
        return value;
      }

      var protein = core('protein');
      var carbs = core('carbs');
      var fat = core('fat');
      final macroSum = protein + carbs + fat;
      if (macroSum > 100.0) {
        final scale = 100.0 / macroSum;
        protein = (protein * scale * 10).roundToDouble() / 10;
        carbs = (carbs * scale * 10).roundToDouble() / 10;
        fat = (fat * scale * 10).roundToDouble() / 10;
      }
      final calculation = MacroEntryCalculator.calculate({
        'protein': protein,
        'carbs': carbs,
        'fat': fat,
      });
      if (calculation == null || !calculation.calories.isFinite) {
        throw const AiParseException();
      }
      double? extra(String key, {double? maxOverride}) {
        final value = nutrition[key];
        if (value == null) return null;
        final maxValue =
            maxOverride ?? (key == 'caffeine' ? 2000.0 : 110.0);
        if (!value.isFinite || value < 0 || value > maxValue) {
          return null;
        }
        return value;
      }

      final rawSugar = extra('sugar');
      final sugar =
          rawSugar == null ? null : (rawSugar > carbs ? carbs : rawSugar);
      final fiber = extra('fiber');
      final salt = extra('salt');
      final sodium = salt != null ? (salt / 2.5 * 1000).roundToDouble() / 1000 : null;
      final caffeine = extra('caffeine');

      final syntheticFood = FoodItem(
        barcode:
            'ai-estimate-$index-${Object.hash(item.name, protein, carbs, fat, sugar, fiber, salt, caffeine, item.isFluid)}',
        name: item.name,
        nameDe: item.name,
        calories: calculation.calories.round(),
        protein: protein,
        carbs: carbs,
        fat: fat,
        fiber: fiber,
        sugar: sugar,
        salt: salt,
        sodium: sodium,
        isFluid: item.isFluid,
        caffeineMgPer100ml: item.isFluid ? caffeine : null,
        caffeineMgPer100g: item.isFluid ? null : caffeine,
      );
      items.add(item.copyWith(selectedFood: syntheticFood));
    }
    return candidate.copyWith(items: items);
  }

  @visibleForTesting
  AiMealCandidate attachDirectEstimateFoodsForTesting(
          AiMealCandidate candidate) =>
      _attachDirectEstimateFoods(candidate);

  /// Concise system instructions for Apple Intelligence direct nutrition
  /// estimation. Structural JSON formatting and numeric bounds are enforced
  /// natively via Swift `@Generable` / `@Guide` guided generation so the
  /// compact on-device context window stays focused on food & macro accuracy.
  String _buildAppleDirectNutritionPrompt({String? languageCode}) {
    final language = (languageCode == null || languageCode.trim().isEmpty)
        ? 'de'
        : languageCode.trim();
    return '''Estimate each visible or described food and drink component as eaten.
Write dishType and all food names in $language.
Rules:
- Split composite meals into main eaten ingredients; do not invent invisible minor ingredients.
- Respect explicit user quantities; otherwise estimate realistic eaten portions in grams (or ml when isFluid is true).
- Estimate nutrients per 100g (or 100ml for drinks) as eaten: protein, carbs, and fat (their sum must not exceed 100g).
- Also estimate sugar, fiber, salt (g), and caffeine (mg) whenever reasonable; use nil if unknown or not applicable.
- Set confidence between 0 and 1.
- If no food or drink is visible or described, return an empty items list.''';
  }

  String _buildDirectNutritionPrompt({
    String? languageCode,
    DepthScaleFacts? depthFacts,
    String? depthMapLegend,
  }) {
    final language = languageCode ?? 'de';
    final depth = depthFacts == null || !depthFacts.isValid
        ? ''
        : '\nUse this approximate LiDAR scene scale as a size cue: ${depthFacts.toMap()}. Frame dimensions apply at the central subject distance, not directly to the plate or food.';
    final depthMap = depthMapLegend == null
        ? ''
        : '\nA depth image follows the meal photos. It shows camera-to-surface distance, not food height or volume; camera angle and background affect it. Use it cautiously as a size cue: $depthMapLegend.';
    return '''You are a nutrition estimation engine. Analyze the meal and return atomic ingredients with estimated eaten weight and nutrient values per 100 g. Write all food names and meal title in $language.$depth$depthMap

Do not search, cite, or imitate any food database or branded catalog entry. Estimate the actual visible/prepared food. Break composite meals into useful ingredients without inventing tiny ingredients that cannot be distinguished.
Estimate the entire visible or described serving, including heaped, deep, stacked or unusually large portions. Use visible dimensions, depth cues when available, and reasonable food density; do not assume a standard serving or cap the total. Respect explicit user-provided quantities. Check that component weights plausibly account for the whole serving without double counting.
Consider each component's footprint and average thickness, including layers and the interior of mounds, before estimating its eaten weight. Use only supported scale cues; do not invent a precise size when scale is uncertain. In this mode both gram fields describe the same eaten weight and nutrition is per 100 g of that food as eaten.
Include every consumed food and drink. For each item include `name`, `estimatedGrams` (positive integer, or millilitres for drinks), `servedGrams` (positive integer), `isFluid` (true for drinks, false for foods), `confidence` (0..1), and `nutritionPer100g` (or per 100ml for drinks) with `protein`, `carbs`, and `fat` as non-negative numbers. Include `sugar`, `fiber`, `salt`, or `caffeine` only when you can make a reasonable estimate; otherwise use null or omit the field. Do not return calories: the app calculates calories from the three macros using 4/4/9.
Return only JSON, with a top-level `dishType` and `items` array:
{"dishType":"Meal title","items":[{"name":"ingredient","estimatedGrams":120,"servedGrams":120,"isFluid":false,"confidence":0.8,"nutritionPer100g":{"protein":10.2,"carbs":15.5,"fat":6.1,"sugar":2.0,"fiber":1.3,"salt":0.4,"caffeine":0}}]}''';
  }

  String _depthPhotoContext(DepthScaleFacts? facts, int? index) => facts
                  ?.isValid ==
              true &&
          index != null &&
          index >= 0
      ? '\nThe LiDAR scene scale corresponds to meal photo ${index + 1} (counting meal photos in order).'
      : '';

  /// Turns a raw dictation transcript into bullets, correcting mishearings.
  ///
  /// Returns null when there is nothing to tidy or the provider is unavailable
  /// — dictation has to keep working without an API key, so every failure here
  /// falls back to the locally cleaned transcript rather than surfacing.
  Future<VoiceTranscriptSummary?> tidyVoiceTranscript(String transcript) async {
    final trimmed = transcript.trim();
    if (trimmed.isEmpty) return null;

    final stopwatch = Stopwatch()..start();
    try {
      // Capped well below the configured request timeout. Tidying is a nicety
      // on top of a transcript the user can already read and send; holding them
      // on a spinner for a minute to get it would be a bad trade.
      final raw = await _callSelectedProviderRaw(
        userContent: trimmed,
        systemPrompt: _AiPrompts.buildVoiceTidyPrompt(),
        temperature: 0.1,
      ).timeout(const Duration(seconds: 15));
      stopwatch.stop();
      final summary = _parseVoiceSummary(raw, stopwatch.elapsed);
      if (summary == null || summary.isEmpty) return null;
      return summary;
    } catch (e) {
      debugPrint('[AiService] transcript tidy failed: $e');
      return null;
    }
  }

  @visibleForTesting
  VoiceTranscriptSummary? parseVoiceSummaryForTesting(String content) =>
      _parseVoiceSummary(content, Duration.zero);

  VoiceTranscriptSummary? _parseVoiceSummary(String content, Duration elapsed) {
    var cleaned = content.trim();
    if (cleaned.startsWith('```')) {
      cleaned = cleaned.replaceFirst(RegExp(r'^```\w*\n?'), '');
      cleaned = cleaned.replaceFirst(RegExp(r'\n?```$'), '');
      cleaned = cleaned.trim();
    }
    final start = cleaned.indexOf('{');
    final end = cleaned.lastIndexOf('}');
    if (start < 0 || end <= start) return null;

    try {
      final decoded =
          jsonDecode(cleaned.substring(start, end + 1)) as Map<String, dynamic>;
      final rawBullets = decoded['bullets'];
      if (rawBullets is! List) return null;

      final bullets = <VoiceTranscriptBullet>[];
      for (final entry in rawBullets) {
        if (entry is! Map) continue;
        final text = (entry['text'] as String?)?.trim();
        if (text == null || text.isEmpty) continue;
        final notes = <String>[];
        final rawNotes = entry['notes'];
        if (rawNotes is List) {
          for (final note in rawNotes) {
            final value = note?.toString().trim();
            if (value != null && value.isNotEmpty) notes.add(value);
          }
        }
        bullets.add(VoiceTranscriptBullet(text: text, notes: notes));
      }

      final context = (decoded['context'] as String?)?.trim();
      return VoiceTranscriptSummary(
        bullets: bullets,
        context: (context == null || context.isEmpty) ? null : context,
        elapsed: elapsed,
      );
    } catch (e) {
      debugPrint('[AiService] transcript tidy parse failed: $e');
      return null;
    }
  }

  /// Retries analysis with user feedback to refine the results.
  Future<AiMealCandidate> retry({
    required List<AiSuggestedItem> previousResults,
    required String feedback,
    List<File>? images,
    String? languageCode,
    AiMatchingContext? matchingContext,
    AiUsageCollector? usageCollector,
  }) async {
    final structuredOutput = await _supportsMealSchema();
    final previousJson = jsonEncode(
      previousResults.map((e) => e.toJson()).toList(),
    );
    final userContent = '''
Previous analysis result:
$previousJson

User correction/feedback: $feedback

Please provide an updated analysis incorporating the user's feedback. Return the corrected JSON object containing mealContext and items.''';

    final prompt = _AiPrompts.buildSystemPrompt(
      languageCode: languageCode,
      appLanguage: matchingContext?.appLanguage,
      catalogLanguage: matchingContext?.catalogLanguage,
      structuredOutput: structuredOutput,
    );

    final raw = await _callSelectedProviderRaw(
      userContent: userContent,
      systemPrompt: prompt,
      images: images,
      temperature: 0.3,
      usageCollector: usageCollector,
      structuredOutput: structuredOutput,
    );

    return _parseMealCandidateFromContent(raw);
  }

  /// Tests whether the API key is valid by sending a minimal request.
  Future<bool> testConnection() async {
    try {
      if (await getSelectedProvider() == AiProvider.appleFoundation) {
        await analyzeDirectNutritionText('100g Apfel', languageCode: 'de');
        return true;
      }
      await analyzeText(
        'Test: reply with [{"name":"Test","estimatedGrams":1,"confidence":1.0}]',
      );
      return true;
    } on AiServiceException {
      rethrow;
    } catch (_) {
      return false;
    }
  }

  // ---------------------------------------------------------------------------
  // Repair
  // ---------------------------------------------------------------------------

  Future<AiMealCandidate> repairMealCaptureCandidate({
    required AiMealCandidate candidate,
    required AiValidationResult validation,
    List<File>? images,
    String? languageCode,
    AiMatchingContext? matchingContext,
    AiMealContext? mealContext,
    DepthScaleFacts? depthFacts,
    AiUsageCollector? usageCollector,
  }) async {
    final actionable = validation.allIssues
        .where((issue) => issue.severity != AiValidationSeverity.info)
        .toList(growable: false);
    final scoped = actionable.isNotEmpty &&
        actionable.every((issue) => issue.itemIndex != null);
    final affectedIndices = scoped
        ? (actionable.map((issue) => issue.itemIndex!).toSet().toList()..sort())
        : List<int>.generate(candidate.items.length, (index) => index);
    final semanticOnly = actionable.isNotEmpty &&
        scoped &&
        actionable.every(
          (issue) =>
              issue.code == 'ambiguous_nutrition_match' ||
              issue.code == 'ambiguous_db_match',
        );
    final userContent = '''
Requested meal items (itemIndex is zero-based and must be returned unchanged):
${jsonEncode([
          for (final index in affectedIndices)
            {
              ...candidate.items[index].toJson(),
              'estimatedGrams': candidate.items[index].grams,
              'itemIndex': index,
              'catalogLocked': !validation.items[index].needsCatalogRepair
            },
        ])}

Deterministic validation feedback (totals include unchanged items):
${validation.toRepairFeedback(itemIndices: affectedIndices.toSet())}

Return exactly these ${affectedIndices.length} items, identified by itemIndex.
${semanticOnly ? 'Select only catalog entries; preserve quantities and preparation state.' : 'Repair only the requested items. Preserve valid quantities; do not resize portions to fit the meal context. For catalogLocked items the food selection is fixed.'}
Use only the candidate IDs supplied for that particular item. If none are supplied, return matchedBarcode: null. Return catalogSearchTerm: null when it is no longer relevant. Original packaged-product evidence cannot be added or changed by this repair.
''';

    final raw = await _callSelectedProviderRaw(
      userContent: userContent,
      images: semanticOnly ? null : images,
      systemPrompt: _AiPrompts.buildRepairPrompt(
        languageCode: languageCode,
        appLanguage: matchingContext?.appLanguage,
        catalogLanguage: matchingContext?.catalogLanguage,
        mealContext: mealContext,
        depthFacts: depthFacts,
      ),
      temperature: 0.1,
      usageCollector: usageCollector,
    );
    final repaired = await _parseItemsFromContent(raw);
    final byIndex = {for (final item in repaired) item.repairItemIndex: item};
    if (repaired.length != affectedIndices.length ||
        byIndex.length != affectedIndices.length ||
        !affectedIndices.every(byIndex.containsKey)) {
      // Never guess a correspondence after an omitted or reordered response.
      throw const AiParseException();
    }

    final updated = List<AiMealCandidateItem>.from(candidate.items);
    for (final index in affectedIndices) {
      final previous = candidate.items[index];
      final checked = validation.items[index];
      final response = byIndex[index]!;
      final preserveQuantity = previous.grams > 0;
      final grams = preserveQuantity || response.estimatedGrams <= 0
          ? previous.grams
          : response.estimatedGrams;
      final served = preserveQuantity
          ? previous.servedGrams
          : response.servedGrams ?? previous.servedGrams;
      if (!checked.needsCatalogRepair) {
        // A meal-level calorie repair may change grams, never the food identity
        // or source of a healthy item. This also preserves its BLS selection.
        updated[index] = previous.copyWith(
          grams: grams,
          servedGrams: served,
          selectedFood: checked.match.bestMatch,
        );
        continue;
      }

      final supplied = checked.repairFoods;
      final requestedId = response.matchedBarcode?.trim();
      final selections = requestedId != null && requestedId.isNotEmpty
          ? supplied.where((food) => food.barcode == requestedId).toList()
          : supplied
              .where(
                (food) => food.getLocalizedName(null) == response.name.trim(),
              )
              .toList();
      if (requestedId != null &&
          requestedId.isNotEmpty &&
          selections.length != 1) {
        // Reject the item's catalog change, including its new name, rather than
        // letting an arbitrary/stale ID become a fresh unrestricted DB lookup.
        updated[index] = previous.copyWith(
          matchedBarcode: null,
          selectedFood: null,
          catalogSearchTerm: null,
        );
        continue;
      }
      final selected = selections.length == 1 ? selections.single : null;
      updated[index] = previous.copyWith(
        name: selected?.getLocalizedName(null) ?? response.name,
        grams: grams,
        servedGrams: served,
        confidence: response.confidence,
        stateHint: semanticOnly ? previous.stateHint : response.stateHint,
        matchedBarcode: selected?.barcode,
        selectedFood: selected,
        catalogSearchTerm: response.catalogSearchTerm,
        searchTerms: response.searchTerms,
        // Retain only evidence and fallback permission established before
        // repair. AI catalog selection cannot manufacture source eligibility.
      );
    }
    return candidate.copyWith(items: updated);
  }

  Future<String> _callSelectedProviderRaw({
    required String userContent,
    required String systemPrompt,
    List<File>? images,
    double temperature = 0.3,
    AiUsageCollector? usageCollector,
    bool structuredOutput = false,
    bool directNutritionGuided = false,
    bool greedy = false,
    bool modelRefreshAttempted = false,
  }) async {
    final usageRequestId = usageCollector?.startRequest();
    try {
      if (AiCancellation.current?.isCancelled ?? false) {
        throw const AiCancelledException();
      }
      final providerEnum = await getSelectedProvider();
      if (providerEnum == AiProvider.appleFoundation &&
          images != null &&
          images.isNotEmpty &&
          !await AppleFoundationService.instance.supportsImageInput()) {
        throw const AiUnsupportedFeatureException();
      }
      if (images != null &&
          images.isNotEmpty &&
          !getProviderMetadata(providerEnum).supportsVision) {
        throw const AiUnsupportedFeatureException(
          'The selected AI provider does not support image inputs.',
        );
      }
      String? apiKey;
      final isOfflineProvider = providerEnum == AiProvider.ollama ||
          providerEnum == AiProvider.custom ||
          providerEnum == AiProvider.appleFoundation;
      if (!isOfflineProvider) {
        apiKey = await getApiKey(providerEnum);
        if (apiKey == null || apiKey.isEmpty) {
          throw const AiKeyMissingException();
        }
      }
      // The settings screen already resolves the selection. A network model
      // listing here added one provider round-trip to every scan and repair.
      final model = await getSelectedModel(providerEnum);

      // Scaled before encoding: the raw camera file is 3–8 MB, base64 adds a
      // third on top, and the models resize to about 1024 px anyway — four
      // untouched photos meant tens of megabytes uploaded over mobile data for
      // pixels the provider throws away. The capture screen has usually
      // prepared these already, so this is a cache hit by the time it runs.
      final imageDataList = images == null
          ? <String>[]
          : await Future.wait(
              images.map(
                (img) async =>
                    (await MealImageProcessor.instance.prepareForAnalysis(img))
                        .base64,
              ),
            );

      if (AiCancellation.current?.isCancelled ?? false) {
        throw const AiCancelledException();
      }

      final _AiRawResponse rawResult;
      switch (providerEnum) {
        case AiProvider.appleFoundation:
          final timeout = Duration(seconds: await getAiTimeoutSeconds());
          final response = directNutritionGuided
              ? await AppleFoundationService.instance
                  .generateDirectMealEstimate(
                  prompt: userContent,
                  systemPrompt: systemPrompt,
                  imagesBase64: imageDataList,
                  timeout: timeout,
                  greedy: greedy,
                  temperature: greedy ? null : temperature,
                )
              : await AppleFoundationService.instance.generateMealJson(
                  prompt: userContent,
                  systemPrompt: systemPrompt,
                  imagesBase64: imageDataList,
                  timeout: timeout,
                  temperature: temperature,
                  greedy: greedy,
                );
          rawResult = _AiRawResponse(response, null);
          break;
        case AiProvider.openai:
          rawResult = await _callOpenAiRaw(
            apiKey!,
            model,
            userContent,
            imageDataList,
            systemPrompt: systemPrompt,
            temperature: temperature,
            structuredOutput: structuredOutput,
          );
          break;
        case AiProvider.ollama:
          rawResult = await _callOpenAiRaw(
            '',
            model,
            userContent,
            imageDataList,
            systemPrompt: systemPrompt,
            temperature: temperature,
            baseUrlOverride: 'http://localhost:11434/v1',
            provider: providerEnum,
          );
          break;
        case AiProvider.custom:
          final customUrl = await getCustomBaseUrl();
          rawResult = await _callOpenAiRaw(
            apiKey ?? '',
            model,
            userContent,
            imageDataList,
            systemPrompt: systemPrompt,
            temperature: temperature,
            baseUrlOverride: customUrl,
            provider: providerEnum,
          );
          break;
        case AiProvider.gemini:
          rawResult = await _callGeminiRaw(
            apiKey!,
            model,
            userContent,
            imageDataList,
            systemPrompt: systemPrompt,
            temperature: temperature,
            structuredOutput: structuredOutput,
          );
          break;
        case AiProvider.anthropic:
          rawResult = await _callAnthropicRaw(
            apiKey!,
            model,
            userContent,
            imageDataList,
            systemPrompt: systemPrompt,
            temperature: temperature,
            structuredOutput: structuredOutput,
          );
          break;
        case AiProvider.mistral:
          rawResult = await _callMistralRaw(
            apiKey!,
            model,
            userContent,
            imageDataList,
            systemPrompt: systemPrompt,
            temperature: temperature,
            structuredOutput: structuredOutput,
          );
          break;
        case AiProvider.xai:
          rawResult = await _callXaiRaw(
            apiKey!,
            model,
            userContent,
            imageDataList,
            systemPrompt: systemPrompt,
            temperature: temperature,
          );
          break;
        case AiProvider.deepseek:
          rawResult = await _callOpenAiRaw(
            apiKey!,
            model,
            userContent,
            imageDataList,
            systemPrompt: systemPrompt,
            temperature: temperature,
            baseUrlOverride: 'https://api.deepseek.com',
            provider: providerEnum,
          );
          break;
      }

      usageCollector?.finishRequest(rawResult.usage, requestId: usageRequestId);
      if (kDebugMode) {
        debugPrint(
          '[AiService] Provider ($providerEnum, model: $model) raw output:\n${rawResult.text}',
        );
      }
      return rawResult.text;
    } catch (e) {
      usageCollector?.finishRequest(null, requestId: usageRequestId);
      final isModelMissingError =
          e is AiModelNotFoundException ||
          (e is AiServiceException &&
              (e is AiNetworkException || e is AiBadRequestException) &&
              RegExp(
                r'(model not found|model does not exist|unknown model|invalid model|model is not supported)',
                caseSensitive: false,
              ).hasMatch(e.message));
      if (!modelRefreshAttempted && isModelMissingError) {
        final provider = await getSelectedProvider();
        if (provider != AiProvider.ollama && provider != AiProvider.custom) {
          final rejected = await getSelectedModel(provider);
          final options = await loadModelOptions(provider);
          final alternatives = options.options.where(
            (option) => option.id != rejected,
          );
          if (alternatives.isNotEmpty) {
            await setSelectedModel(provider, alternatives.first.id);
            return _callSelectedProviderRaw(
              userContent: userContent,
              systemPrompt: systemPrompt,
              images: images,
              temperature: temperature,
              usageCollector: usageCollector,
              structuredOutput: structuredOutput,
              directNutritionGuided: directNutritionGuided,
              greedy: greedy,
              modelRefreshAttempted: true,
            );
          }
        }
      }
      rethrow;
    }
  }
}
