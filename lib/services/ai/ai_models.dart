part of '../ai_service.dart';

/// Supported AI providers for meal analysis.
enum AiProvider {
  openai,
  gemini,
  anthropic,
  mistral,
  xai,
  deepseek,
  ollama,
  custom,
  appleFoundation,
}

/// How the meal capture flow turns an AI result into diary items.
enum AiMealNutritionMode { directEstimate, localCatalog }

/// Usage reported by a provider, never inferred from prompt length.
class AiTokenUsage {
  final int? inputTokens;
  final int? outputTokens;
  final int? totalTokens;

  const AiTokenUsage({this.inputTokens, this.outputTokens, this.totalTokens});

  bool get isComplete =>
      inputTokens != null && outputTokens != null && totalTokens != null;
}

/// Scan-scoped counter. A late hedged response can update the review screen.
class AiUsageCollector extends ChangeNotifier {
  AiUsageCollector({this.onRequestCompleted});

  final void Function(AiUsageRequestReport report)? onRequestCompleted;
  final Map<int, Stopwatch> _requestWatches = {};
  int inputTokens = 0;
  int outputTokens = 0;
  int totalTokens = 0;
  int requestCount = 0;
  int pendingCount = 0;
  bool usageComplete = true;
  Completer<void>? _idleCompleter;

  Future<void> get whenIdle => pendingCount == 0
      ? Future<void>.value()
      : (_idleCompleter ??= Completer<void>()).future;

  int startRequest() {
    requestCount++;
    pendingCount++;
    _requestWatches[requestCount] = Stopwatch()..start();
    notifyListeners();
    return requestCount;
  }

  void finishRequest(AiTokenUsage? usage, {int? requestId}) {
    final completedId = requestId ?? _requestWatches.keys.firstOrNull;
    final watch = _requestWatches.remove(completedId);
    watch?.stop();
    pendingCount = pendingCount > 0 ? pendingCount - 1 : 0;
    if (usage == null || !usage.isComplete) {
      usageComplete = false;
    }
    inputTokens += usage?.inputTokens ?? 0;
    outputTokens += usage?.outputTokens ?? 0;
    totalTokens += usage?.totalTokens ?? 0;
    if (completedId != null) {
      onRequestCompleted?.call(
        AiUsageRequestReport(
          requestIndex: completedId,
          durationMilliseconds: watch?.elapsedMilliseconds ?? 0,
          usage: usage,
        ),
      );
    }
    if (pendingCount == 0) {
      _idleCompleter?.complete();
      _idleCompleter = null;
    }
    notifyListeners();
  }
}

class AiUsageRequestReport {
  final int requestIndex;
  final int durationMilliseconds;
  final AiTokenUsage? usage;

  const AiUsageRequestReport({
    required this.requestIndex,
    required this.durationMilliseconds,
    required this.usage,
  });
}

class _AiRawResponse {
  final String text;
  final AiTokenUsage? usage;

  const _AiRawResponse(this.text, this.usage);
}

/// Provider registry metadata.
class AiProviderMetadata {
  final AiProvider provider;
  final String displayName;
  final String keyHint;
  final String defaultModel;
  final List<String> rankingHints;
  final List<String> emergencyFallbackModels;
  final bool supportsVision;
  final bool supportsDynamicModelLoading;

  const AiProviderMetadata({
    required this.provider,
    required this.displayName,
    required this.keyHint,
    required this.defaultModel,
    required this.rankingHints,
    required this.emergencyFallbackModels,
    required this.supportsVision,
    required this.supportsDynamicModelLoading,
  });
}

/// Model option for settings selection.
class AiModelOption {
  final String id;
  final String label;
  final bool isFallback;

  const AiModelOption({
    required this.id,
    required this.label,
    this.isFallback = false,
  });
}

/// Why a provider's live model list could not be loaded.
///
/// The settings screen turns this into one sentence so the user learns *why*
/// they are looking at a hardcoded list instead of the provider's own. A
/// silently swallowed 401 is indistinguishable from "the provider really only
/// offers these three models", which is exactly how a stale fallback list ends
/// up looking like the truth.
enum AiModelListErrorKind {
  /// No API key stored yet, so nothing could be requested.
  missingKey,

  /// The provider has no model-listing endpoint we speak (Ollama, custom).
  unsupported,

  /// The connection failed outright — offline, DNS, TLS, refused.
  network,

  /// The request ran past the configured AI timeout.
  timeout,

  /// 401/403 — key rejected, revoked, or lacking permission.
  auth,

  /// 429 — rate limited or out of quota.
  rateLimit,

  /// Any other non-200 status.
  http,

  /// 200, but the body was not the JSON shape we expect.
  response,
}

/// Why [AiService.loadModelOptions] fell back to the hardcoded list.
class AiModelListError {
  final AiModelListErrorKind kind;

  /// HTTP status for the [AiModelListErrorKind.auth],
  /// [AiModelListErrorKind.rateLimit] and [AiModelListErrorKind.http] kinds;
  /// null otherwise.
  final int? statusCode;

  /// The provider's own `error.message`, when it sent one.
  final String? providerMessage;

  const AiModelListError(this.kind, {this.statusCode, this.providerMessage});

  /// True for the two "nothing was even attempted" kinds, which describe a
  /// normal state rather than a failure.
  bool get isBenign =>
      kind == AiModelListErrorKind.missingKey ||
      kind == AiModelListErrorKind.unsupported;

  @override
  String toString() {
    final parts = <String>[kind.name];
    if (statusCode != null) parts.add('HTTP $statusCode');
    if (providerMessage != null) parts.add(providerMessage!);
    return parts.join(': ');
  }
}

/// A model list plus the reason it may be a fallback.
///
/// [AiService.getModelOptions] drops the reason for callers that only need the
/// ids; the settings screen uses [AiService.loadModelOptions] so it can show
/// [error] to the user.
class AiModelListResult {
  final List<AiModelOption> options;

  /// True when [options] came from `emergencyFallbackModels` rather than from
  /// the provider.
  final bool isFallback;

  /// Why the live list is missing. Null on the happy path.
  final AiModelListError? error;

  const AiModelListResult({
    required this.options,
    required this.isFallback,
    this.error,
  });
}

/// A raw model-id fetch: either ids, or the reason there are none.
class AiModelIdsFetch {
  final Set<String>? ids;
  final AiModelListError? error;

  const AiModelIdsFetch.success(Set<String> this.ids) : error = null;
  const AiModelIdsFetch.failure(AiModelListError this.error) : ids = null;
}

/// A single food component suggested by the AI.
class AiSuggestedItem {
  /// Display name of the detected food component.
  String name;

  /// Estimated weight in grams.
  int estimatedGrams;

  /// The visible portion when [estimatedGrams] is a raw-equivalent amount.
  int? servedGrams;

  /// Whether this suggestion is a drink measured in millilitres.
  bool isFluid;

  /// Confidence score between 0.0 and 1.0.
  double confidence;

  /// Barcode of a matched product in the local database (filled after fuzzy matching).
  String? matchedBarcode;
  String? stateHint;
  String? catalogSearchTerm;
  List<String> searchTerms;
  String? packagedProductEvidence;
  Map<String, double?>? nutritionPer100g;
  final int? repairItemIndex;

  AiSuggestedItem({
    required this.name,
    required this.estimatedGrams,
    required this.confidence,
    this.servedGrams,
    this.isFluid = false,
    this.matchedBarcode,
    this.stateHint,
    this.catalogSearchTerm,
    this.searchTerms = const [],
    this.packagedProductEvidence,
    this.nutritionPer100g,
    this.repairItemIndex,
  });

  factory AiSuggestedItem.fromJson(Map<String, dynamic> json) {
    return AiSuggestedItem(
      name: json['name'] as String? ?? 'Unknown',
      estimatedGrams: (json['estimatedGrams'] as num?)?.toInt() ??
          (json['grams'] as num?)?.toInt() ??
          (json['servedGrams'] as num?)?.toInt() ??
          100,
      servedGrams: (json['servedGrams'] as num?)?.toInt() ??
          (json['estimatedGrams'] as num?)?.toInt() ??
          (json['grams'] as num?)?.toInt(),
      isFluid: json['isFluid'] == true,
      confidence:
          (json['confidence'] as num?)?.toDouble().clamp(0.0, 1.0) ?? 0.5,
      matchedBarcode: json['matchedBarcode'] as String?,
      stateHint: json['stateHint'] as String?,
      catalogSearchTerm: json['catalogSearchTerm'] as String?,
      packagedProductEvidence: json['packagedProductEvidence'] as String?,
      nutritionPer100g: (json['nutritionPer100g'] as Map?)?.map(
        (key, value) =>
            MapEntry(key.toString(), value is num ? value.toDouble() : null),
      ),
      repairItemIndex:
          json['itemIndex'] is int ? json['itemIndex'] as int : null,
      searchTerms: (json['searchTerms'] as List?)
              ?.whereType<String>()
              .map((term) => term.trim())
              .where((term) => term.isNotEmpty)
              .toSet()
              .toList(growable: false) ??
          const [],
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'estimatedGrams': estimatedGrams,
        if (servedGrams != null) 'servedGrams': servedGrams,
        if (isFluid) 'isFluid': true,
        'confidence': confidence,
        if (matchedBarcode != null) 'matchedBarcode': matchedBarcode,
        if (stateHint != null) 'stateHint': stateHint,
        if (catalogSearchTerm != null) 'catalogSearchTerm': catalogSearchTerm,
        if (searchTerms.isNotEmpty) 'searchTerms': searchTerms,
        if (packagedProductEvidence != null)
          'packagedProductEvidence': packagedProductEvidence,
        if (nutritionPer100g != null) 'nutritionPer100g': nutritionPer100g,
      };
}

/// Base exception for AI service errors.
sealed class AiServiceException implements Exception {
  final String message;
  const AiServiceException(this.message);
  @override
  String toString() => message;
}

class AiKeyMissingException extends AiServiceException {
  const AiKeyMissingException()
      : super('No API key configured for the selected provider.');
}

class AiAuthException extends AiServiceException {
  const AiAuthException([
    super.message = 'Authentication failed. Please check your API key.',
  ]);
}

class AiNetworkException extends AiServiceException {
  const AiNetworkException([
    super.message = 'Network error. Please check your connection.',
  ]);
}

class AiTimeoutException extends AiServiceException {
  const AiTimeoutException() : super('AI request timed out. Please try again.');
}

class AiParseException extends AiServiceException {
  const AiParseException([super.message = 'Could not parse the AI response.']);
}

class AiEmptyMealException extends AiServiceException {
  const AiEmptyMealException() : super('No foods were recognized.');
}

class AiAppleUnavailableException extends AiServiceException {
  const AiAppleUnavailableException()
      : super('Apple Intelligence is unavailable.');
}

class AiAppleGenerationException extends AiServiceException {
  const AiAppleGenerationException()
      : super('Apple Intelligence could not complete the request.');
}

class AiCancelledException extends AiServiceException {
  const AiCancelledException() : super('The request was cancelled.');
}

class AiRateLimitException extends AiServiceException {
  const AiRateLimitException([
    super.message = 'Rate limit exceeded. Please wait a moment.',
  ]);
}

class AiServerOverloadedException extends AiServiceException {
  const AiServerOverloadedException([
    super.message =
        'The AI provider is temporarily overloaded. Please try again in a moment.',
  ]);
}

class AiServerException extends AiServiceException {
  const AiServerException([
    super.message = 'The AI provider returned a server error. Please try again.',
  ]);
}

class AiBadRequestException extends AiServiceException {
  const AiBadRequestException([
    super.message =
        'The AI provider rejected the request. Try another model or check your settings.',
  ]);
}

class AiModelNotFoundException extends AiServiceException {
  const AiModelNotFoundException([
    super.message =
        'The selected AI model is unavailable. Please choose another model in AI settings.',
  ]);
}

class AiUnsupportedFeatureException extends AiServiceException {
  const AiUnsupportedFeatureException([
    super.message = 'Feature not supported.',
  ]);
}

/// Fixed telemetry vocabulary; provider error text is never transmitted.
String aiServiceErrorCode(AiServiceException error) => switch (error) {
      AiKeyMissingException() => 'key_missing',
      AiAuthException() => 'auth',
      AiNetworkException() => 'network',
      AiTimeoutException() => 'timeout',
      AiParseException() => 'parse',
      AiEmptyMealException() => 'empty_meal',
      AiAppleUnavailableException() => 'apple_unavailable',
      AiAppleGenerationException() => 'apple_generation',
      AiCancelledException() => 'cancelled',
      AiRateLimitException() => 'rate_limit',
      AiServerOverloadedException() => 'server_overloaded',
      AiServerException() => 'server_error',
      AiBadRequestException() => 'bad_request',
      AiModelNotFoundException() => 'model_not_found',
      AiUnsupportedFeatureException() => 'unsupported',
    };

/// One bullet of a tidied dictation transcript.
class VoiceTranscriptBullet {
  /// The food and its amount, e.g. "500 g Hähnchen".
  final String text;

  /// What the user said about *this* food and nothing else — "Trockengewicht",
  /// "in zwei Esslöffeln Olivenöl gebraten". Kept apart from [text] so a
  /// qualifier never gets mistaken for part of the food's name.
  final List<String> notes;

  const VoiceTranscriptBullet({required this.text, this.notes = const []});

  Map<String, dynamic> toJson() => {
        'text': text,
        if (notes.isNotEmpty) 'notes': notes,
      };
}

/// A dictation transcript turned into readable bullets.
class VoiceTranscriptSummary {
  final List<VoiceTranscriptBullet> bullets;

  /// Anything the user said that belongs to the meal as a whole rather than to
  /// one food — "zum Mittagessen", "im Restaurant".
  final String? context;

  /// How long the request took, so the wait can be judged rather than guessed.
  final Duration elapsed;

  const VoiceTranscriptSummary({
    required this.bullets,
    this.context,
    this.elapsed = Duration.zero,
  });

  bool get isEmpty => bullets.isEmpty;

  /// The bullets as Markdown.
  ///
  /// Markdown rather than a flat sentence because this is what leaves the
  /// sheet: it lands in the note field, the user still sees the structure they
  /// just approved, and the analysis gets one food per line with that food's
  /// qualifiers attached to it instead of a run-on sentence it has to
  /// re-segment.
  String toMarkdown() {
    final lines = <String>[];
    for (final bullet in bullets) {
      lines.add('- ${bullet.text}');
      for (final note in bullet.notes) {
        lines.add('  - $note');
      }
    }
    if (context != null && context!.trim().isNotEmpty) {
      lines.add('');
      lines.add(context!.trim());
    }
    return lines.join('\n');
  }
}
