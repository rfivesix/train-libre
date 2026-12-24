// lib/services/telemetry/telemetry_service_posthog.dart

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:posthog_flutter/posthog_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import 'telemetry_service.dart';

/// PostHog EU TelemetryService implementation with strict opt-in,
/// IP anonymization and separated identifiers. Explicitly submitted feedback
/// reports may contain personal or health data.
class PostHogTelemetryService implements TelemetryService {
  PostHogTelemetryService({
    this.feedbackClient,
    this.feedbackDistinctId,
    this.launchClient,
    this.allowDebugTelemetryOverride,
    this.nowProvider,
  });

  @visibleForTesting
  final http.Client? feedbackClient;
  @visibleForTesting
  final Future<String> Function()? feedbackDistinctId;
  @visibleForTesting
  final http.Client? launchClient;
  @visibleForTesting
  final bool? allowDebugTelemetryOverride;
  @visibleForTesting
  final DateTime Function()? nowProvider;

  static const String _prefOptInKey = 'telemetry_opt_in';
  static const String _prefDeviceIdKey = 'telemetry_persistent_device_id';
  static const String _prefFoodLogCountKey = 'telemetry_daily_food_count';
  static const String _prefFoodLogSourcesKey = 'telemetry_daily_food_sources';
  static const String _healthExportDatePrefix = 'telemetry_health_export_date_';
  static const String prefInternalUserKey = 'telemetry_is_internal_user';
  static const String _prefActiveActionDaysKey = 'telemetry_active_action_days';

  static const bool _enableDebugTelemetry = bool.fromEnvironment(
    'ENABLE_DEBUG_TELEMETRY',
    defaultValue: false,
  );

  static const String _defaultApiKey = String.fromEnvironment(
    'POSTHOG_API_KEY',
    defaultValue: 'phc_vmLGxjjWfVB58y7smThJX9mQte9Y97Kff62EmLDtNWTB',
  );
  static const String _postHogEuHost = 'https://eu.i.posthog.com';

  /// Reported as `$lib_version` on the direct-HTTP `app_launched` payload so it
  /// lines up with what the SDK stamps on its own events. Keep in sync with the
  /// `posthog_flutter` constraint in pubspec.yaml.
  static const String _libVersion = '6.4.1';

  /// Events that must never leave the device. All of these are emitted by the
  /// native iOS/Android SDKs or by PostHog's own subsystems and would carry
  /// touch coordinates, view hierarchies or person-profile writes that this
  /// app's privacy contract forbids (see TELEMETRY.md section 3).
  static const Set<String> _deniedEvents = {
    r'$rageclick',
    r'$autocapture',
    r'$identify',
    r'$set',
    r'$create_alias',
    r'$groupidentify',
    r'$feature_flag_called',
    r'$snapshot',
    r'$push_notification_opened',
    r'$web_vitals',
    'survey shown',
    'survey sent',
    'survey dismissed',
  };

  bool _initialized = false;

  /// Whether `Posthog().setup()` has run. Stays false for the entire lifetime of
  /// an install that never opts in, so the SDK never opens a connection.
  bool _sdkConfigured = false;
  bool _optedIn = false;
  bool _isInternalUser = false;
  String? _persistentDeviceId;
  CountryMetadata? _cachedCountryMetadata;
  late final bool _cachedIsEmulator = _isEmulator();

  bool get _isDebugSuppressed =>
      kDebugMode && !(allowDebugTelemetryOverride ?? _enableDebugTelemetry);

  String get _buildMode =>
      kReleaseMode ? 'release' : (kProfileMode ? 'profile' : 'debug');

  bool get _effectiveInternalUser =>
      _isInternalUser || kDebugMode || _cachedIsEmulator;

  DateTime _now() => nowProvider?.call() ?? DateTime.now();

  /// Privacy properties that must ride along on *every* payload, whether it is
  /// captured through the SDK or posted directly to the PostHog EU capture API.
  ///
  /// `$geoip_disable` is what actually stops PostHog's server-side GeoIP
  /// transformation from resolving city / postal code / lat-long out of the
  /// request IP. `$ip: 0.0.0.0` alone does NOT prevent that.
  Map<String, Object> get _privacyProperties {
    final meta = _cachedCountryMetadata;
    return {
      r'$process_person_profile': false,
      r'$ip': '0.0.0.0',
      r'$geoip_disable': true,
      'is_internal_user': _effectiveInternalUser,
      'build_mode': _buildMode,
      if (meta != null) ...{
        r'$geoip_country_code': meta.countryCode,
        r'$geoip_country_name': meta.countryName,
        r'$geoip_continent_code': meta.continentCode,
        r'$geoip_continent_name': meta.continentName,
        'country': meta.countryCode,
        'country_code': meta.countryCode,
      },
    };
  }

  @visibleForTesting
  PostHogEvent? filterSdkEvent(PostHogEvent event) {
    if (_deniedEvents.contains(event.event) ||
        event.event.startsWith(r'$rage') ||
        event.event.startsWith(r'$auto') ||
        event.event.startsWith('survey ')) {
      return null;
    }
    // SDK 6 supplies merged properties and separate processing options.
    // Direct HTTP requests still use the legacy property.
    event.properties = {...?event.properties, ..._privacyProperties}
      ..remove(r'$process_person_profile');
    event.options = {
      ...?event.options,
      'process_person_profile': event.event == r'$delete_person',
    };
    return event;
  }

  @override
  Future<void> init() async {
    if (_initialized) return;

    try {
      final prefs = await SharedPreferences.getInstance();
      _optedIn = prefs.getBool(_prefOptInKey) ?? false;
      _isInternalUser = prefs.getBool(prefInternalUserKey) ?? false;

      // Ensure persistent device ID exists (generated locally, stored in prefs, never hardware derived)
      _persistentDeviceId = prefs.getString(_prefDeviceIdKey);
      if (_persistentDeviceId == null || _persistentDeviceId!.isEmpty) {
        _persistentDeviceId = const Uuid().v4();
        await prefs.setString(_prefDeviceIdKey, _persistentDeviceId!);
      }

      final (_, countryCode) = TelemetryService.resolveSystemLocaleAndCountry();
      _cachedCountryMetadata = TelemetryService.getCountryMetadata(countryCode);

      _initialized = true;

      // The SDK is deliberately NOT touched for users who have not opted in.
      // `Posthog().setup()` unconditionally triggers the native SDK's remote
      // config fetch — `PostHogRemoteConfig.preloadRemoteConfig()` is gated only
      // by a testing flag and ignores the opt-out state entirely — so merely
      // setting it up would open a connection to PostHog EU and expose the
      // device's IP address before any consent was given. Setup is deferred to
      // [optIn].
      if (_optedIn) {
        await _configureSdk();
        unawaited(flushDailyFoodLog());
      }
    } catch (e) {
      debugPrint('PostHogTelemetryService init error: $e');
    }
  }

  /// Performs the one-time PostHog SDK setup. Only ever called once the user has
  /// opted in; the native SDK ignores a second `setup()` call, so the flag also
  /// guards an opt-out/opt-in cycle within the same app session.
  Future<void> _configureSdk() async {
    if (_sdkConfigured || _isDebugSuppressed) return;
    try {
      final config = PostHogConfig(_defaultApiKey)
        ..host = _postHogEuHost
        ..captureApplicationLifecycleEvents = false
        // Never let PostHog build person profiles, identity graphs or user
        // timelines from our events.
        ..personProfiles = PostHogPersonProfiles.never
        // Every one of these subsystems emits its own events that bypass
        // `beforeSend` (they are native-initiated), so they are switched off at
        // the source rather than filtered after the fact.
        ..sessionReplay = false
        ..surveys = false
        ..sendFeatureFlagEvent = false
        ..preloadFeatureFlags = false
        ..capturePushNotificationSubscriptions = false
        ..capturePushNotificationOpened = false
        ..debug = kDebugMode
        ..beforeSend = [filterSdkEvent];

      // iOS/macCatalyst rage-click autocapture is ON by default in the native
      // SDK and emits `$rageclick` with raw touch coordinates through a channel
      // `beforeSend` cannot reach. It has to be disabled in the config itself.
      config.rageClickConfig.enabled = false;

      await Posthog().setup(config);
      _sdkConfigured = true;

      // Rotate the in-app SDK distinct_id on every app launch for privacy.
      // `reset()` discards the stored anonymous ID and the native SDK mints a
      // fresh one — unlike `identify()`, which marks the user as identified and
      // makes PostHog create a person profile complete with IP-derived city,
      // postal code and coordinates.
      await Posthog().reset();
      await Posthog().optIn();
    } catch (e) {
      debugPrint('PostHogTelemetryService _configureSdk error: $e');
    }
  }

  @override
  Future<void> forgetLocalIdentity() async {
    await optOut();
    await _serializeFoodLog(() async {});
    await _serializeHealthExport(() async {});
    await _serializeActiveDays(() async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_prefActiveActionDaysKey);
    });
    _persistentDeviceId = null;
    _initialized = false;
    if (_sdkConfigured) {
      await Posthog().reset();
      await Posthog().optOut();
    }
  }

  @override
  Future<void> resetLocalData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _persistentDeviceId ??= prefs.getString(_prefDeviceIdKey);

      // Send deletion requests to PostHog EU server for the persistent device ID
      // and active SDK distinct ID before wiping locally
      if (_persistentDeviceId != null && _persistentDeviceId!.isNotEmpty) {
        try {
          final url = Uri.parse('$_postHogEuHost/capture/');
          final body = jsonEncode({
            'api_key': _defaultApiKey,
            'event': r'$delete_person',
            'distinct_id': _persistentDeviceId,
            'properties': {
              'token': _defaultApiKey,
              // `$process_person_profile` is deliberately NOT set to false here:
              // it would tell the ingestion pipeline to skip person processing,
              // which is exactly the step that carries out the deletion.
              r'$ip': '0.0.0.0',
              r'$geoip_disable': true,
              r'$delete_person': true,
            },
          });
          await http.post(
            url,
            headers: {'Content-Type': 'application/json'},
            body: body,
          );
        } catch (e) {
          debugPrint('PostHog delete_person HTTP error: $e');
        }
      }

      // Only meaningful when the SDK was ever configured; an install that never
      // opted in has no SDK-side events to erase.
      if (_sdkConfigured) {
        try {
          await Posthog().capture(
            eventName: r'$delete_person',
            properties: {
              r'$ip': '0.0.0.0',
              r'$geoip_disable': true,
              r'$delete_person': true,
            },
          );
        } catch (e) {
          debugPrint('PostHog capture delete_person error: $e');
        }
      }

      // Clear local SharedPreferences storage
      await prefs.remove(_prefDeviceIdKey);
      await prefs.remove(_prefFoodLogCountKey);
      await prefs.remove(_prefFoodLogSourcesKey);
      await _serializeActiveDays(() async {
        await prefs.remove(_prefActiveActionDaysKey);
      });
      await _serializeHealthExport(() async {
        for (final feature in [
          FeatureKey.appleHealthExported,
          FeatureKey.healthConnectExported,
        ]) {
          await prefs.remove('$_healthExportDatePrefix$feature');
        }
      });

      // Re-generate fresh persistent device ID and reset PostHog SDK identity
      _persistentDeviceId = const Uuid().v4();
      await prefs.setString(_prefDeviceIdKey, _persistentDeviceId!);

      // Discards the stored anonymous ID; the native SDK mints a fresh one.
      if (_sdkConfigured) {
        await Posthog().reset();
      }
    } catch (e) {
      debugPrint('PostHogTelemetryService resetLocalData error: $e');
    }
  }

  @override
  Future<void> optIn() async {
    try {
      _optedIn = true;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefOptInKey, true);
      // First contact with PostHog happens here, never earlier.
      await _configureSdk();
      if (_sdkConfigured) {
        await Posthog().optIn();
      }
    } catch (e) {
      debugPrint('PostHogTelemetryService optIn error: $e');
    }
  }

  @override
  Future<void> optOut() async {
    try {
      _optedIn = false;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefOptInKey, false);
      if (_sdkConfigured) {
        await Posthog().optOut();
      }
    } catch (e) {
      debugPrint('PostHogTelemetryService optOut error: $e');
    }
  }

  @override
  Future<bool> isOptedIn() async {
    final prefs = await SharedPreferences.getInstance();
    _optedIn = prefs.getBool(_prefOptInKey) ?? false;
    return _optedIn;
  }

  @override
  Future<bool> isInternalUser() async {
    final prefs = await SharedPreferences.getInstance();
    _isInternalUser = prefs.getBool(prefInternalUserKey) ?? false;
    return _isInternalUser;
  }

  @override
  Future<void> setInternalUser(bool value) async {
    _isInternalUser = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(prefInternalUserKey, value);
  }

  Future<void> _activeDaysQueue = Future<void>.value();

  Future<T> _serializeActiveDays<T>(Future<T> Function() action) {
    final completer = Completer<T>();
    _activeDaysQueue = _activeDaysQueue.then((_) async {
      try {
        completer.complete(await action());
      } catch (e, st) {
        completer.completeError(e, st);
      }
    });
    return completer.future;
  }

  static String _isoDate(DateTime dt) {
    final y = dt.year.toString().padLeft(4, '0');
    final m = dt.month.toString().padLeft(2, '0');
    final d = dt.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static List<String> _pruneActiveDays(List<String> raw, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final cutoff = today.subtract(const Duration(days: 29));
    final kept = <String>{};
    for (final entry in raw) {
      final parsed = DateTime.tryParse(entry);
      if (parsed == null) continue;
      final day = DateTime(parsed.year, parsed.month, parsed.day);
      if (!day.isBefore(cutoff) && !day.isAfter(today)) {
        kept.add(_isoDate(day));
      }
    }
    final sorted = kept.toList()..sort();
    return sorted;
  }

  static String _activeDaysBucket(int count) {
    if (count <= 0) return '0';
    if (count == 1) return '1';
    if (count <= 3) return '2-3';
    if (count <= 9) return '4-9';
    return '10+';
  }

  @override
  Future<void> recordActiveActionDay({DateTime? at}) async {
    if (!_optedIn) return;
    await _serializeActiveDays(() async {
      final prefs = await SharedPreferences.getInstance();
      final effectiveNow = at ?? _now();
      final existing =
          prefs.getStringList(_prefActiveActionDaysKey) ?? <String>[];
      final pruned = _pruneActiveDays(existing, effectiveNow);
      final dayKey = _isoDate(effectiveNow);
      if (!pruned.contains(dayKey)) {
        pruned.add(dayKey);
        pruned.sort();
      }
      await prefs.setStringList(_prefActiveActionDaysKey, pruned);
    });
  }

  Future<(String bucket, bool isRegularActive)> _readActiveDaysSummary() async {
    return _serializeActiveDays(() async {
      final prefs = await SharedPreferences.getInstance();
      final existing =
          prefs.getStringList(_prefActiveActionDaysKey) ?? <String>[];
      final pruned = _pruneActiveDays(existing, _now());
      if (pruned.length != existing.length) {
        await prefs.setStringList(_prefActiveActionDaysKey, pruned);
      }
      final count = pruned.length;
      return (_activeDaysBucket(count), count >= 4);
    });
  }

  @override
  Future<void> track(
    String eventName, {
    Map<String, dynamic>? properties,
  }) async {
    if (!_optedIn || !_sdkConfigured || _isDebugSuppressed) return;
    try {
      // Privacy properties are applied centrally in `beforeSend`, so every
      // Dart-captured event gets them regardless of which helper produced it.
      await Posthog().capture(
        eventName: eventName,
        properties: {
          if (properties != null)
            ...properties.map((key, value) => MapEntry(key, value as Object)),
        },
      );
    } catch (e) {
      debugPrint('PostHogTelemetryService track error ($eventName): $e');
    }
  }

  bool _isEmulator() {
    if (kIsWeb) return false;
    try {
      final tempPath = Directory.systemTemp.path;
      if (tempPath.contains('CoreSimulator') ||
          tempPath.contains('Simulator') ||
          tempPath.contains('simulator')) {
        return true;
      }
      final osVersion = Platform.operatingSystemVersion.toLowerCase();
      if (osVersion.contains('simulator') ||
          osVersion.contains('emulator') ||
          osVersion.contains('sdk') ||
          osVersion.contains('gphone') ||
          osVersion.contains('goldfish') ||
          osVersion.contains('ranchu') ||
          osVersion.contains('vbox86') ||
          osVersion.contains('x86')) {
        return true;
      }
      final env = Platform.environment;
      for (final key in env.keys) {
        if (key.toUpperCase().contains('SIMULATOR') ||
            key.toUpperCase().contains('EMULATOR')) {
          return true;
        }
      }
    } catch (_) {}
    return false;
  }

  @override
  Future<void> trackAppLaunched({
    required String appVersion,
    required String osVersion,
    required String platform,
    required String locale,
    required String country,
    String? installSource,
  }) async {
    if (!_optedIn || (_isDebugSuppressed && launchClient == null)) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      _isInternalUser = prefs.getBool(prefInternalUserKey) ?? _isInternalUser;
      _persistentDeviceId ??= prefs.getString(_prefDeviceIdKey);
      if (_persistentDeviceId == null || _persistentDeviceId!.isEmpty) {
        _persistentDeviceId = const Uuid().v4();
        await prefs.setString(_prefDeviceIdKey, _persistentDeviceId!);
      }

      PackageInfo? packageInfo;
      try {
        packageInfo = await PackageInfo.fromPlatform();
      } catch (_) {}

      final appBuild = packageInfo != null
          ? (int.tryParse(packageInfo.buildNumber) ?? packageInfo.buildNumber)
          : null;
      final isEmulator = _cachedIsEmulator;
      final timeZone = _now().timeZoneName;
      final osName = platform == 'ios'
          ? 'iOS'
          : (platform == 'android' ? 'Android' : platform);

      final meta = TelemetryService.getCountryMetadata(country);
      _cachedCountryMetadata = meta;
      final (activeDaysBucket, isRegularActive) =
          await _readActiveDaysSummary();

      // Option B: Direct HTTP POST call to PostHog EU with isolated persistent device ID
      // This allows PostHog to calculate DAU/MAU uniqueness without building Person Profiles
      // and without contaminating the SDK state for in-app events.
      final url = Uri.parse('$_postHogEuHost/capture/');
      final body = jsonEncode({
        'api_key': _defaultApiKey,
        'event': 'app_launched',
        'distinct_id': _persistentDeviceId,
        'properties': {
          'token': _defaultApiKey,
          ..._privacyProperties,

          // PostHog Native Feature / Metadata fields for GeoIP & Locale
          r'$locale': locale,

          // Environment metadata. Only values we can actually observe are sent —
          // device manufacturer/model/name and the TestFlight/sideload flags
          // used to be filled in with guesses derived from `platform`, which put
          // fabricated hardware data ("Apple"/"arm64"/"iPhone" for every iOS
          // device, "Android"/"Mobile" for every Android one) into analytics.
          r'$app_build': ?appBuild,
          r'$app_name': 'Train Libre',
          r'$app_version': appVersion,
          r'$app_namespace': 'com.rfivesix.trainlibre',
          r'$device_type': 'Mobile',
          r'$is_emulator': isEmulator,
          r'$lib': 'posthog-flutter',
          r'$lib_version': _libVersion,
          r'$os': osName,
          r'$os_name': osName,
          r'$os_version': osVersion,
          r'$sent_at': _now().toUtc().toIso8601String(),
          r'$timezone': timeZone,

          'app_version': appVersion,
          'os_version': osVersion,
          'platform': platform,
          'locale': locale,
          'country': country,
          'install_source': ?installSource,
          'active_action_days_30d_bucket': activeDaysBucket,
          'is_regular_active_user': isRegularActive,
        },
      });

      final client = launchClient ?? http.Client();
      try {
        final response = await client.post(
          url,
          headers: {'Content-Type': 'application/json'},
          body: body,
        );

        if (kDebugMode && response.statusCode != 200) {
          debugPrint(
            'trackAppLaunched PostHog response code: ${response.statusCode}',
          );
        }
      } finally {
        if (launchClient == null) client.close();
      }
    } catch (e) {
      debugPrint('PostHogTelemetryService trackAppLaunched error: $e');
    }
  }

  @override
  Future<void> trackWorkoutStarted({
    required String workoutSessionId,
    required String workoutType,
    bool fromTrainingPlan = false,
  }) async {
    final safeType = workoutType == 'routine' ? 'routine' : 'custom';
    await track(
      'workout_started',
      properties: {
        'workout_session_id': workoutSessionId,
        'workout_type': safeType,
        'from_training_plan': fromTrainingPlan,
      },
    );
  }

  @override
  Future<void> trackWorkoutDiscarded({
    required String workoutSessionId,
    required String workoutType,
    required int durationMinutes,
    required int completedSetCount,
    required int completedExerciseCount,
  }) async {
    final safeType = workoutType == 'routine' ? 'routine' : 'custom';
    await track(
      'workout_discarded',
      properties: {
        'workout_session_id': workoutSessionId,
        'workout_type': safeType,
        'duration_minutes': durationMinutes,
        'completed_set_count': completedSetCount,
        'completed_exercise_count': completedExerciseCount,
      },
    );
  }

  @override
  Future<void> trackWorkoutDeleted({
    required String source,
    required bool wasCompleted,
  }) async {
    await track(
      'workout_deleted',
      properties: {
        'source': _sanitizeEnumValue(source),
        'was_completed': wasCompleted,
      },
    );
  }

  @override
  Future<void> trackWorkoutCompleted({
    required String workoutType,
    required int exerciseCount,
    required int setCount,
    required int durationMinutes,
    String? workoutSessionId,
    int? completedExerciseCount,
    bool isBackdated = false,
    bool hasRestTimer = false,
    int restTimerCount = 0,
    bool hasRir = false,
    int rirSetsCount = 0,
    bool hasSupersets = false,
    int supersetCount = 0,
    bool hasWarmupSets = false,
    bool hasDropSets = false,
    bool hasFailureSets = false,
    bool usedPlateCalculator = false,
    bool hasWorkoutNotes = false,
    bool fromTrainingPlan = false,
  }) async {
    unawaited(recordActiveActionDay());
    // Force workoutType to enum 'routine' or 'custom' ONLY to prevent custom title leaks
    final safeType = workoutType == 'routine' ? 'routine' : 'custom';
    await track(
      'workout_completed',
      properties: {
        'workout_type': safeType,
        'workout_session_id': ?workoutSessionId,
        'exercise_count': exerciseCount,
        'completed_exercise_count': ?completedExerciseCount,
        'set_count': setCount,
        'duration_minutes': durationMinutes,
        'is_backdated': isBackdated,
        'has_rest_timer': hasRestTimer,
        'rest_timer_count': restTimerCount,
        'has_rir': hasRir,
        'rir_sets_count': rirSetsCount,
        'has_supersets': hasSupersets,
        'superset_count': supersetCount,
        'has_warmup_sets': hasWarmupSets,
        'has_drop_sets': hasDropSets,
        'has_failure_sets': hasFailureSets,
        'used_plate_calculator': usedPlateCalculator,
        'has_workout_notes': hasWorkoutNotes,
        'from_training_plan': fromTrainingPlan,
      },
    );
  }

  /// Shape every enum-like telemetry value must have: lower_snake_case ASCII.
  ///
  /// User-authored text (routine names, food names) never matches, so this
  /// catches the class of leak that once sent a routine title as
  /// `workout_type`. Checking the shape rather than a hard-coded allow-list
  /// keeps the guard from silently rotting as [ScreenName] gains entries.
  static final RegExp _enumValuePattern = RegExp(r'^[a-z][a-z0-9_]*$');

  static String _sanitizeEnumValue(String value) =>
      _enumValuePattern.hasMatch(value) ? value : 'unknown';

  @override
  Future<void> trackScreenView({required String screenName}) async {
    await track(
      'screen_viewed',
      properties: {'screen_name': _sanitizeEnumValue(screenName)},
    );
  }

  @override
  Future<void> trackFeatureUsed({
    required String featureKey,
    Map<String, dynamic>? extraProps,
  }) async {
    Future<void> capture() => track(
      'feature_used',
      properties: {
        'feature_key': _sanitizeEnumValue(featureKey),
        ...?extraProps,
      },
    );
    if (featureKey == FeatureKey.bodyMeasurementLogged) {
      unawaited(recordActiveActionDay());
    }
    if (featureKey != FeatureKey.appleHealthExported &&
        featureKey != FeatureKey.healthConnectExported) {
      await capture();
      return;
    }
    if (!_optedIn) return;
    await _serializeHealthExport(() async {
      if (!_optedIn) return;
      final prefs = await SharedPreferences.getInstance();
      if (!_optedIn) return;
      final now = DateTime.now();
      final date = '${now.year}-${now.month}-${now.day}';
      final key = '$_healthExportDatePrefix$featureKey';
      if (prefs.getString(key) == date) return;
      // Store before capture to prevent duplicate events if capture fails.
      await prefs.setString(key, date);
      if (_optedIn) await capture();
    });
  }

  Future<void> _healthExportQueue = Future<void>.value();

  Future<void> _serializeHealthExport(Future<void> Function() action) {
    final result = _healthExportQueue.then((_) => action());
    _healthExportQueue = result.catchError((Object error) {
      debugPrint('health export telemetry error: $error');
    });
    return result;
  }

  /// Serializes the read-modify-write cycles on the food-log counter.
  ///
  /// Logging a saved meal or confirming an AI meal scan inserts every item in a
  /// tight loop, and each insert fires an unawaited increment. Without this
  /// queue those increments interleave — several of them read the same starting
  /// value and write back the same result, so a five-item meal is recorded as a
  /// single entry. It also stops a flush from zeroing the counter while an
  /// increment is still in flight.
  Future<void> _foodLogQueue = Future<void>.value();

  Future<void> _serializeFoodLog(Future<void> Function() action) {
    final completer = Completer<void>();
    _foodLogQueue = _foodLogQueue.then((_) async {
      try {
        await action();
      } catch (e) {
        debugPrint('food log counter error: $e');
      } finally {
        completer.complete();
      }
    });
    return completer.future;
  }

  @override
  Future<void> incrementFoodLogCount({required String source}) {
    if (!_optedIn) return Future<void>.value();
    unawaited(recordActiveActionDay());
    // Sanitized here rather than trusting callers, so no code path can put
    // free-form text (a routine name, a food name) into the sources list.
    final safeSource = FoodLogSource.sanitize(source);
    return _serializeFoodLog(() async {
      final prefs = await SharedPreferences.getInstance();
      final currentCount = prefs.getInt(_prefFoodLogCountKey) ?? 0;
      final currentSources =
          prefs.getStringList(_prefFoodLogSourcesKey) ?? <String>[];

      await prefs.setInt(_prefFoodLogCountKey, currentCount + 1);
      if (!currentSources.contains(safeSource)) {
        currentSources.add(safeSource);
        await prefs.setStringList(_prefFoodLogSourcesKey, currentSources);
      }
    });
  }

  @override
  Future<void> flushDailyFoodLog() {
    if (!_optedIn) return Future<void>.value();
    return _serializeFoodLog(() async {
      final prefs = await SharedPreferences.getInstance();
      final count = prefs.getInt(_prefFoodLogCountKey) ?? 0;
      if (count <= 0) return;

      final sources = prefs.getStringList(_prefFoodLogSourcesKey) ?? <String>[];

      // Clear before sending: a failed capture is preferable to double counting
      // the same entries on the next flush.
      await prefs.setInt(_prefFoodLogCountKey, 0);
      await prefs.setStringList(_prefFoodLogSourcesKey, <String>[]);

      await track(
        'daily_food_logged',
        properties: {'count': count, 'sources': sources},
      );
      // The app is usually on its way to the background at this point, so hand
      // the batch to the network instead of leaving it in the SDK queue.
      if (_sdkConfigured) {
        await Posthog().flush();
      }
    });
  }

  @override
  Future<void> trackSettingToggled({
    required String settingKey,
    required dynamic value,
  }) async {
    await track(
      'setting_toggled',
      properties: {'setting_key': settingKey, 'value': value},
    );
  }

  @override
  Future<void> trackOnboardingStep({
    required int stepIndex,
    required String stepName,
    required String screenName,
    required int durationSeconds,
    required String sessionId,
  }) async {
    await track(
      'onboarding_step_viewed',
      properties: {
        'step_index': stepIndex,
        'step_name': stepName,
        'screen_name': screenName,
        'duration_seconds': durationSeconds,
        'session_id': sessionId,
      },
    );
  }

  @override
  Future<void> trackOnboardingCompleted({
    required int totalDurationSeconds,
    required bool restoredFromBackup,
    required String sessionId,
  }) async {
    await track(
      'onboarding_completed',
      properties: {
        'total_duration_seconds': totalDurationSeconds,
        'restored_from_backup': restoredFromBackup,
        'session_id': sessionId,
      },
    );
  }

  @override
  Future<void> trackOnboardingAbandoned({
    required int lastStepIndex,
    required String lastStepName,
    required String sessionId,
  }) async {
    await track(
      'onboarding_abandoned',
      properties: {
        'last_step_index': lastStepIndex,
        'last_step_name': lastStepName,
        'session_id': sessionId,
      },
    );
  }

  @override
  Future<void> trackAiMealScanRequested({
    required String requestId,
    required String provider,
    String? inputMode,
    int? photoCount,
    bool? hasLidar,
    bool? hasVoiceInput,
    bool? hasTextInput,
  }) async {
    await track(
      'ai_meal_scan_requested',
      properties: {
        'request_id': requestId,
        'provider': provider,
        'input_mode': ?inputMode,
        'photo_count': ?photoCount,
        'has_lidar': ?hasLidar,
        'has_voice_input': ?hasVoiceInput,
        'has_text_input': ?hasTextInput,
      },
    );
  }

  @override
  Future<void> trackAiMealScanCompleted({
    required String requestId,
    required String provider,
    required int durationSeconds,
    int? reviewVisibleSeconds,
    int? preliminaryNutritionSeconds,
    required bool success,
    String? errorCode,
    String? inputMode,
    int? photoCount,
    bool? hasLidar,
    bool? hasVoiceInput,
    bool? hasTextInput,
    bool? validationPassed,
    int? repairAttemptsCount,
    String? suggestedItemsCountBucket,
    int? preparationSeconds,
    int? providerSeconds,
    int? validationSeconds,
    int? repairSeconds,
    int? revealSeconds,
    bool? primaryFirstPassAccepted,
    int? selectedValidationRoundsCount,
    int? validationRunsTotalCount,
    bool? repairLimitReached,
    List<String>? firstPassIssueCategories,
    bool? fastMode,
    bool? hedgeStarted,
  }) async {
    await track(
      'ai_meal_scan_completed',
      properties: {
        'request_id': requestId,
        'provider': provider,
        'duration_seconds': durationSeconds,
        'review_visible_seconds': ?reviewVisibleSeconds,
        'preliminary_nutrition_seconds': ?preliminaryNutritionSeconds,
        'success': success,
        'error_code': ?errorCode,
        'input_mode': ?inputMode,
        'photo_count': ?photoCount,
        'has_lidar': ?hasLidar,
        'has_voice_input': ?hasVoiceInput,
        'has_text_input': ?hasTextInput,
        'validation_passed': ?validationPassed,
        'repair_rounds_count': ?repairAttemptsCount,
        'suggested_items_count_bucket': ?suggestedItemsCountBucket,
        'preparation_seconds': ?preparationSeconds,
        'provider_seconds': ?providerSeconds,
        'validation_seconds': ?validationSeconds,
        'repair_seconds': ?repairSeconds,
        'reveal_seconds': ?revealSeconds,
        'primary_first_pass_accepted': ?primaryFirstPassAccepted,
        'selected_validation_rounds_count': ?selectedValidationRoundsCount,
        'validation_runs_total_count': ?validationRunsTotalCount,
        'repair_limit_reached': ?repairLimitReached,
        'first_pass_issue_categories': ?firstPassIssueCategories,
        'fast_mode': ?fastMode,
        'hedge_started': ?hedgeStarted,
      },
    );
  }

  @override
  Future<void> trackVoiceDictationCompleted({
    required String durationBucket,
    required bool aiTidyUpEnabled,
    required String surface,
    required bool success,
    String? errorCode,
  }) async {
    await track(
      'voice_dictation_completed',
      properties: {
        'duration_bucket': durationBucket,
        'ai_tidy_up_enabled': aiTidyUpEnabled,
        'surface': surface,
        'success': success,
        'error_code': ?errorCode,
      },
    );
  }

  @override
  Future<void> trackAiMealCorrectionCompleted({
    required bool hasImages,
    required int durationSeconds,
    required bool success,
    int? repairAttemptsCount,
    String? errorCode,
    int? inputTokens,
    int? outputTokens,
    int? totalTokens,
    bool? usageComplete,
  }) async {
    await track(
      'ai_meal_correction_completed',
      properties: {
        'has_images': hasImages,
        'duration_seconds': durationSeconds,
        'success': success,
        'repair_attempts_count': ?repairAttemptsCount,
        'error_code': ?errorCode,
        'input_tokens': ?inputTokens,
        'output_tokens': ?outputTokens,
        'total_tokens': ?totalTokens,
        'usage_complete': ?usageComplete,
      },
    );
  }

  @override
  Future<void> trackDbMigrationStatus({
    required int fromVersion,
    required int toVersion,
    required bool success,
  }) async {
    await track(
      'db_migration_status',
      properties: {
        'from_version': fromVersion,
        'to_version': toVersion,
        'success': success,
      },
    );
  }

  @override
  Future<void> trackRecommendationGenerated({
    required int weightLogCount,
    required int intakeLoggedDays,
    required int windowDays,
    required double effectiveSampleSize,
    required bool hasSlope,
    required bool hasIntake,
    required String confidence,
    required String confidenceScoreBucket,
    required String warningLevel,
    required List<String> qualityFlags,
    required bool isPriorOnly,
  }) async {
    await track(
      'recommendation_generated',
      properties: {
        'weight_log_count': weightLogCount,
        'intake_logged_days': intakeLoggedDays,
        'window_days': windowDays,
        'effective_sample_size': double.parse(
          effectiveSampleSize.toStringAsFixed(1),
        ),
        'has_slope': hasSlope,
        'has_intake': hasIntake,
        'confidence': confidence,
        'confidence_score_bucket': confidenceScoreBucket,
        'warning_level': warningLevel,
        'quality_flags': qualityFlags,
        'is_prior_only': isPriorOnly,
      },
    );
  }

  @override
  Future<void> trackFeedbackReportSubmitted({
    required List<String> includedSections,
    required bool hasUserNote,
    required int userNoteLength,
    required String submissionMethod,
    Map<String, dynamic>? diagnosticsSummary,
  }) async {
    await track(
      'feedback_report_submitted',
      properties: {
        'included_sections': includedSections,
        'has_user_note': hasUserNote,
        'user_note_length': userNoteLength,
        'submission_method': submissionMethod,
        ...?diagnosticsSummary,
      },
    );
  }

  @override
  Future<bool> sendFeedbackReport({
    required String reportText,
    required List<String> includedSections,
    required int userNoteLength,
    required Map<String, dynamic> reportProperties,
  }) async {
    if (!_optedIn ||
        reportText.isEmpty ||
        (_isDebugSuppressed && feedbackClient == null)) {
      return false;
    }
    String distinctId;
    try {
      if (feedbackDistinctId == null && !_sdkConfigured) return false;
      distinctId =
          await (feedbackDistinctId?.call() ?? Posthog().getDistinctId());
    } catch (_) {
      return false;
    }
    if (!_optedIn || distinctId.trim().isEmpty) return false;
    final now = DateTime.now().toUtc().toIso8601String();
    final eventId = const Uuid().v7();
    final body = jsonEncode({
      'created_at': now,
      'batch': [
        {
          'event': 'feedback_report_submitted',
          'uuid': eventId,
          'distinct_id': distinctId,
          'timestamp': now,
          'options': {'process_person_profile': false},
          'properties': {
            for (final entry in reportProperties.entries)
              if (entry.key.startsWith('diag_') ||
                  entry.key.startsWith('perf_') ||
                  const {
                    'user_note',
                    'report_generated_at',
                    'app_version',
                    'build_number',
                    'platform',
                    'os_version',
                  }.contains(entry.key))
                entry.key: entry.value,
            ..._privacyProperties,
            'submission_method': 'posthog_direct',
            'included_sections': includedSections,
            'has_user_note': userNoteLength > 0,
            'user_note_length': userNoteLength,
          },
        },
      ],
    });
    // Leave room for server-side metadata. Never silently truncate a report.
    if (utf8.encode(body).length > 850000) return false;
    final client = feedbackClient ?? http.Client();
    try {
      final response = await client
          .post(
            Uri.parse('$_postHogEuHost/i/v1/analytics/events'),
            headers: {
              'Authorization': 'Bearer $_defaultApiKey',
              'Content-Type': 'application/json',
              'User-Agent': 'train-libre-feedback/1.0',
              'PostHog-Sdk-Info': 'train-libre-feedback/1.0',
              'PostHog-Request-Id': const Uuid().v4(),
              'PostHog-Attempt': '1',
              'PostHog-Request-Timestamp': now,
            },
            body: body,
          )
          .timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) return false;
      final decoded = jsonDecode(response.body);
      final result = decoded is Map ? decoded['results'] : null;
      final event = result is Map ? result[eventId] : null;
      return event is Map &&
          (event['result'] == 'ok' ||
              (event['result'] == 'warning' &&
                  event['details'] == 'person_processing_disabled'));
    } catch (_) {
      return false;
    } finally {
      if (feedbackClient == null) client.close();
    }
  }

  @override
  Future<void> trackPerformanceStall({
    required Map<String, dynamic> properties,
  }) async {
    await track('performance_stall', properties: properties);
  }

  @override
  Future<void> trackAppReviewPromptResponded({required String response}) async {
    await track(
      'app_review_prompt_responded',
      properties: {'response': AppReviewPromptResponse.sanitize(response)},
    );
  }

  @override
  Future<void> trackTrainingPlanCreated({
    required String kind,
    required int dayCount,
    required int workoutDaysCount,
    required int restDaysCount,
    required bool isActive,
  }) async {
    final safeKind = kind == 'sequence' ? 'sequence' : 'week';
    await track(
      'training_plan_created',
      properties: {
        'kind': safeKind,
        'day_count': dayCount,
        'workout_days_count': workoutDaysCount,
        'rest_days_count': restDaysCount,
        'is_active': isActive,
      },
    );
  }

  @override
  Future<void> trackTrainingPlanUpdated({
    required String kind,
    required int dayCount,
    required int workoutDaysCount,
    required int restDaysCount,
    required String effectiveTiming,
  }) async {
    final safeKind = kind == 'sequence' ? 'sequence' : 'week';
    final safeTiming = effectiveTiming == 'next_cycle'
        ? 'next_cycle'
        : 'from_today';
    await track(
      'training_plan_updated',
      properties: {
        'kind': safeKind,
        'day_count': dayCount,
        'workout_days_count': workoutDaysCount,
        'rest_days_count': restDaysCount,
        'effective_timing': safeTiming,
      },
    );
  }

  @override
  Future<void> trackTrainingPlanToggled({
    required String action,
    required String kind,
  }) async {
    final safeAction = action == 'activated' ? 'activated' : 'deactivated';
    final safeKind = kind == 'sequence' ? 'sequence' : 'week';
    await track(
      'training_plan_toggled',
      properties: {'action': safeAction, 'kind': safeKind},
    );
  }

  @override
  Future<void> trackTrainingPlanDeleted({required String kind}) async {
    final safeKind = kind == 'sequence' ? 'sequence' : 'week';
    await track('training_plan_deleted', properties: {'kind': safeKind});
  }

  @override
  Future<void> trackTrainingPlanSessionStarted({
    required String kind,
    required bool isRestDayOverride,
    required int dayIndex,
  }) async {
    final safeKind = kind == 'sequence' ? 'sequence' : 'week';
    await track(
      'training_plan_session_started',
      properties: {
        'kind': safeKind,
        'is_rest_day_override': isRestDayOverride,
        'day_index': dayIndex,
      },
    );
  }

  @override
  Future<void> trackNutritionGoalCreated({
    required String preset,
    required String trackingMode,
    required bool isNutritionDriver,
    required bool hasTargetDate,
    required bool hasNumericTarget,
    required String rateDirection,
    required String source,
  }) async {
    const validPresets = {
      'lose_weight',
      'gain_weight',
      'maintain_weight',
      'recomposition',
      'custom',
    };
    const validTrackingModes = {'open', 'weekly_rate', 'target_weight'};
    const validRateDirections = {
      'deficit',
      'surplus',
      'maintenance',
      'neutral',
    };
    const validSources = {'profile', 'onboarding'};

    final safePreset = validPresets.contains(preset) ? preset : 'custom';
    final safeMode = validTrackingModes.contains(trackingMode)
        ? trackingMode
        : 'weekly_rate';
    final safeDirection = validRateDirections.contains(rateDirection)
        ? rateDirection
        : 'neutral';
    final safeSource = validSources.contains(source) ? source : 'profile';

    await track(
      'nutrition_goal_created',
      properties: {
        'preset': safePreset,
        'tracking_mode': safeMode,
        'is_nutrition_driver': isNutritionDriver,
        'has_target_date': hasTargetDate,
        'has_numeric_target': hasNumericTarget,
        'rate_direction': safeDirection,
        'source': safeSource,
      },
    );
  }

  @override
  Future<void> trackNutritionGoalAdjusted({
    required String adjustmentType,
    required bool isNutritionDriver,
    required String rateDirection,
  }) async {
    const validTypes = {'pace', 'target', 'timeline'};
    const validRateDirections = {
      'deficit',
      'surplus',
      'maintenance',
      'neutral',
    };

    final safeType = validTypes.contains(adjustmentType)
        ? adjustmentType
        : 'pace';
    final safeDirection = validRateDirections.contains(rateDirection)
        ? rateDirection
        : 'neutral';

    await track(
      'nutrition_goal_adjusted',
      properties: {
        'adjustment_type': safeType,
        'is_nutrition_driver': isNutritionDriver,
        'rate_direction': safeDirection,
      },
    );
  }

  @override
  Future<void> trackNutritionGoalRetired({
    required String reason,
    required String durationDaysBucket,
  }) async {
    const validReasons = {'completed', 'abandoned', 'superseded', 'manual'};
    final safeReason = validReasons.contains(reason) ? reason : 'manual';
    await track(
      'nutrition_goal_retired',
      properties: {
        'reason': safeReason,
        'duration_days_bucket': durationDaysBucket,
      },
    );
  }

  @override
  Future<void> trackWeeklyGoalReviewCompleted({
    required String trajectoryStatus,
    required String confidenceLevel,
    required String decision,
    required String weightObservationCountBucket,
    required String loggedIntakeDaysBucket,
    required String calorieAdjustmentDirection,
    required bool hasMacroAdjustments,
  }) async {
    const validTrajectories = {'on_track', 'slower', 'faster', 'calibrating'};
    const validConfidences = {'high', 'moderate', 'low', 'uncalibrated'};
    const validDecisions = {'applied', 'deferred', 'dismissed', 'goal_changed'};
    const validCalorieDirections = {'increase', 'decrease', 'maintain', 'none'};

    final safeTrajectory = validTrajectories.contains(trajectoryStatus)
        ? trajectoryStatus
        : 'calibrating';
    final safeConfidence = validConfidences.contains(confidenceLevel)
        ? confidenceLevel
        : 'uncalibrated';
    final safeDecision = validDecisions.contains(decision)
        ? decision
        : 'dismissed';
    final safeCalorieDirection =
        validCalorieDirections.contains(calorieAdjustmentDirection)
        ? calorieAdjustmentDirection
        : 'none';

    await track(
      'weekly_goal_review_completed',
      properties: {
        'trajectory_status': safeTrajectory,
        'confidence_level': safeConfidence,
        'decision': safeDecision,
        'weight_observation_count_bucket': weightObservationCountBucket,
        'logged_intake_days_bucket': loggedIntakeDaysBucket,
        'calorie_adjustment_direction': safeCalorieDirection,
        'has_macro_adjustments': hasMacroAdjustments,
      },
    );
  }
}
