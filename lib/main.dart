// lib/main.dart

import 'dart:async';
import 'demo/ios_demo_frame.dart';
import 'demo/web_theme_bridge_stub.dart'
    if (dart.library.js_interop) 'demo/web_theme_bridge.dart';
import 'features/workout/domain/models/manual_training_plan.dart';
import 'dart:io';

import 'package:dynamic_color/dynamic_color.dart';

import 'util/design_constants.dart';
import 'theme/app_glass_theme.dart';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'features/sleep/presentation/sleep_navigation.dart';
import 'features/ai_assistant/data/ai_overlay_demo_settings.dart';
import 'features/ai_assistant/presentation/ai_global_cloud_visibility.dart';
import 'features/ai_assistant/presentation/widgets/draggable_ai_cloud.dart';
import 'generated/app_localizations.dart';
import 'l10n/app_localization_delegates.dart';
import 'navigation/app_route_observer.dart';
import 'core/performance/device_label.dart';
import 'core/performance/jank_recorder.dart';
import 'core/performance/performance_telemetry.dart';
import 'core/performance/jank_route_observer.dart';
import 'core/performance/startup_trace.dart';
// App startup routing is delegated to the dedicated initializer screen.
import 'features/app/presentation/app_initializer_screen.dart';
import 'services/experience_level_service.dart';
import 'services/profile_service.dart';
import 'features/body_model_3d/data/body_3d_settings_service.dart';
import 'features/body_model_3d/data/exercise_record_load.dart';
import 'services/training_autonomy_service.dart';
import 'services/unit_service.dart';
import 'features/workout/domain/services/workout_progression_service.dart';
import 'features/workout/presentation/live_workout_view_model.dart';
import 'features/workout/presentation/live_workout_screen.dart';
import 'features/workout/presentation/workout_morph_route.dart';

import 'package:provider/provider.dart';

import 'services/theme_service.dart';
import 'theme/app_colors.dart';
import 'theme/app_color_choice.dart';

import 'package:intl/date_symbol_data_local.dart'; // FIX: Initialize intl formatting
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

import 'package:shared_preferences/shared_preferences.dart';

import 'features/onboarding/presentation/initial_consent_screen.dart';
import 'features/onboarding/presentation/legal_update_consent_screen.dart';
import 'features/whats_new/data/whats_new_service.dart';
import 'features/whats_new/data/ai_assistant_update_intro_service.dart';
import 'features/app/presentation/legal_screen.dart';
import 'core/infrastructure/icloud_sync_service.dart';

import 'features/diary/data/meal_photo_store.dart';
import 'features/diary/domain/repositories/diary_repository.dart';
import 'features/diary/data/nutrition_repository.dart';
import 'features/workout/domain/repositories/workout_repository.dart';
import 'features/workout/data/workout_repository.dart';
import 'features/workout/data/manual_training_plan_repository.dart';
import 'features/exercise_catalog/domain/repositories/exercise_catalog_repository.dart';
import 'features/exercise_catalog/data/exercise_catalog_repository.dart';
import 'features/profile/domain/repositories/profile_repository.dart';
import 'data/drift_database.dart' as db;
import 'data/database_helper.dart';
import 'features/profile/data/profile_repository.dart';
import 'features/profile/domain/repositories/goal_repository.dart';
import 'features/profile/data/goal_repository_impl.dart';
import 'features/diary/data/sources/diary_local_data_source.dart';
import 'features/workout/data/sources/workout_local_data_source.dart';
import 'features/exercise_catalog/data/sources/exercise_catalog_local_data_source.dart';
import 'features/profile/data/sources/profile_local_data_source.dart';
import 'features/supplements/domain/repositories/supplement_repository.dart';
import 'features/supplements/data/supplement_repository_impl.dart';
import 'features/supplements/data/sources/supplement_local_data_source.dart';
import 'features/home_widgets/application/home_widget_sync_service.dart';
import 'features/home_widgets/home_widget_deep_link.dart';
import 'features/sharing/share_link_codec.dart';
import 'features/sharing/share_link_preview_screen.dart';
import 'features/sharing/share_file_import_screen.dart';
import 'features/analytics/presentation/recovery_tracker_screen.dart';
import 'features/steps/presentation/steps_module_screen.dart';
import 'features/profile/presentation/measurements_screen.dart';
import 'features/workout/presentation/workout_log_detail_screen.dart';
import 'features/app/presentation/main_screen.dart';

import 'package:workmanager/workmanager.dart';

import 'features/nutrition_recommendation/data/recommendation_service.dart';
import 'services/ai_service.dart';
import 'services/local_notification_service.dart';
import 'services/diary_reminder_service.dart';
import 'features/profile/domain/services/goal_notification_orchestrator.dart';
import 'features/workout/domain/services/workout_plan_notification_orchestrator.dart';
import 'services/telemetry/telemetry_service.dart';
import 'features/community_survey/data/community_survey.dart';
import 'services/health/health_connect_weight_import.dart';
import 'services/health/apple_health_weight_import.dart';
import 'features/health_export/health_export_coordinator.dart';

@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      WidgetsFlutterBinding.ensureInitialized();

      final database = db.AppDatabase();
      DatabaseHelper.setDriftDb(database);

      await LocalNotificationService.instance.initialize();

      final service = AdaptiveNutritionRecommendationService(
        databaseHelper: DatabaseHelper.instance,
      );

      // Attempt to generate/refresh if due, which will also notify the user
      // via the stream in LocalNotificationService.
      await service.refreshRecommendationIfDue();
      await GoalNotificationOrchestrator(
        goalRepository: GoalRepositoryImpl(database: database),
      ).synchronize();
      await WorkoutPlanNotificationOrchestrator(
        repository: ManualTrainingPlanRepository(database: database),
      ).synchronize();

      await DiaryReminderService(database).synchronize();
      return true;
    } catch (e) {
      debugPrint("Background task error: $e");
      return false;
    }
  });
}

void main() async {
  if (kIsWeb) {
    await launchDemo();
    return;
  }
  WidgetsFlutterBinding.ensureInitialized();

  // Opened before anything else runs, so the phases below are measured against
  // the earliest point this code can observe. Closed by the first frame that
  // actually reaches the screen.
  StartupTrace.instance.beginColdStart();
  unawaited(StartupTrace.instance.attach());

  // Frame timings are the only way to see jank on the devices it actually
  // happens on; a development machine renders these screens well inside budget.
  final stallReporter = StallTelemetryReporter(
    recorder: JankRecorder.instance,
    deviceLabelResolver: DeviceLabel.load,
    sender: (properties) =>
        TelemetryService.instance.trackPerformanceStall(properties: properties),
  );
  // The send is a no-op while the user is opted out — `track` drops everything
  // before it reaches PostHog — so no consent check is needed here.
  JankRecorder.instance.onStall = (stall) =>
      unawaited(stallReporter.report(stall));
  unawaited(JankRecorder.instance.start());

  // Initialize Liquid Glass shaders and pipeline
  await StartupTrace.instance.measure(
    'glass_init',
    LiquidGlassWidgets.initialize,
  );

  // FIX: Ensures DateFormat does not throw LocaleDataException on non-en_US locales.
  await StartupTrace.instance.measure(
    'date_formatting',
    () => initializeDateFormatting(),
  );

  // Meal photos are stored as paths relative to the support directory; caching
  // it once here lets widgets resolve them synchronously while building.
  await StartupTrace.instance.measure(
    'meal_photo_store',
    MealPhotoStore.instance.ensureInitialized,
  );

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Move any keychain items still stored with backup-eligible accessibility
  // onto the device-only class before anything reads them.
  await StartupTrace.instance.measure(
    'keychain_migration',
    AiService.migrateSecureStorageToDeviceOnly,
  );

  final prefs = await StartupTrace.instance.measure(
    'prefs',
    SharedPreferences.getInstance,
  );
  AiOverlayDemoSettings.initialize(prefs);
  final hasAcceptedConsent = prefs.getBool('hasAcceptedConsent') ?? false;
  final acceptedLegalVersion = prefs.getString('acceptedLegalVersion');

  final isFreshInstall = !hasAcceptedConsent && acceptedLegalVersion == null;
  final isLegalOutdated = acceptedLegalVersion != kCurrentLegalVersion;

  // A brand new user goes through onboarding and the app tour; release notes
  // for a version they have never used before would be a third greeting with
  // nothing to compare against. Mark them as seen up front.
  await CommunitySurvey.activeDay(fresh: isFreshInstall);
  if (isFreshInstall) {
    await WhatsNewService.instance.seedForFreshInstall();
    await AiAssistantUpdateIntroService.instance.seedForFreshInstall();
  }

  // Load previously settled glass quality to avoid warmup jank on cold starts
  final savedGlassQuality = prefs.getString('glass_quality');
  final initialGlassQuality = savedGlassQuality != null
      ? GlassQuality.values.byName(savedGlassQuality)
      : null;

  final database = db.AppDatabase();
  DatabaseHelper.setDriftDb(database);
  final healthExportCoordinator = HealthExportCoordinator(database: database);
  // Weight imports run only after the user enabled them in Health settings;
  // cold start never opens a permission prompt on either platform.
  unawaited(() async {
    try {
      final WeightImportService weightImport = Platform.isIOS
          ? AppleHealthWeightImportService()
          : HealthConnectWeightImportService();
      await weightImport.importOnColdStart();
    } catch (error) {
      debugPrint('Health weight import failed: $error');
    }
  }());
  await launchApp(database, prefs, initialGlassQuality, healthExportCoordinator,
      isFreshInstall: isFreshInstall, isLegalOutdated: isLegalOutdated);

  // Background update checks are handled by AppInitializerScreen.
  Workmanager().initialize(callbackDispatcher);

  Workmanager().registerPeriodicTask(
    "1",
    "tdeeCalculationTask",
    frequency: const Duration(hours: 12),
    existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
  );
}

Future<void> launchDemo() async {
  WidgetsFlutterBinding.ensureInitialized();
  FlutterError.onError = (details) {
    debugPrint('Demo: ${details.exceptionAsString()}\n${details.stack}');
  };
  await initializeDateFormatting();
  await LiquidGlassWidgets.initialize();
  final demoTheme =
      (isDemoLightThemeRequested() ||
          Uri.base.queryParameters['theme'] == 'light')
      ? ThemeMode.light
      : ThemeMode.dark;
  // Keep the entire demo session ephemeral, including settings.
  // ignore: invalid_use_of_visible_for_testing_member
  SharedPreferences.setMockInitialValues({
    'unit_system': 'metric', 'theme_mode': demoTheme.index,
    'steps_tracking_enabled': true, 'sleep_tracking_enabled': true,
    'pulse_tracking_enabled': true, 'ai_enabled': false,
    'has_prompted_progression_engine': true,
    'is_exercise_catalog_initialized': true,
    'haptics_enabled': false, 'show_workout_e1rm': true,
  });
  final prefs = await SharedPreferences.getInstance();
  AiOverlayDemoSettings.initialize(prefs);
  final database = db.AppDatabase();
  DatabaseHelper.setDriftDb(database);
  final plans = ManualTrainingPlanRepository(database: database);
  final workouts = WorkoutLocalDataSource(database);
  final routines = await database.select(database.routines).get();
  final days = <TrainingPlanDay>[];
  for (final name in ['Pull',null,'Legs',null,'Push',null,null]) {
    if(name == null) {
      days.add(const TrainingPlanDay());
    } else {
      final routine = await workouts.getRoutineById(routines.singleWhere((r)=>r.name==name).localId);
      days.add(await plans.dayFromRoutine(routine!));
    }
  }
  await plans.createPlan(name:'Pull · Legs · Push', kind:TrainingPlanKind.week,days:days);
  await launchApp(database, prefs, null, null,
      isFreshInstall: false, isLegalOutdated: false);
}

Future<void> launchApp(db.AppDatabase database, SharedPreferences prefs,
    GlassQuality? initialGlassQuality, HealthExportCoordinator? healthExportCoordinator,
    {required bool isFreshInstall, required bool isLegalOutdated}) async {
  final diaryLocalDataSource = DiaryLocalDataSource(database);
  final workoutLocalDataSource = WorkoutLocalDataSource(database);
  final exerciseCatalogLocalDataSource = ExerciseCatalogLocalDataSource(
    database,
  );
  final profileLocalDataSource = ProfileLocalDataSource(database);
  final profileRepository = ProfileRepository(
    localDataSource: profileLocalDataSource,
  );
  final profileService = ProfileService();
  await profileService.initialize(profileRepository);
  final body3dSettingsService = Body3dSettingsService();
  await body3dSettingsService.initialize(
    prefs: prefs,
    profileGender: profileService.gender,
  );

  final supplementLocalDataSource = SupplementLocalDataSource(database);

  final workoutRepository = WorkoutRepository(
    localDataSource: workoutLocalDataSource,
  );

  final themeService = ThemeService(isFreshInstall: isFreshInstall);
  if (kIsWeb) {
    registerDemoThemeBridge((isLight) {
      final mode = isLight ? ThemeMode.light : ThemeMode.dark;
      unawaited(prefs.setInt('theme_mode', mode.index));
      unawaited(themeService.setThemeMode(mode));
    });
  }
  final unitService = UnitService();
  final experienceLevelService = ExperienceLevelService();
  final trainingAutonomyService = TrainingAutonomyService(database);
  await trainingAutonomyService.initialize();

  final workoutProgressionService = WorkoutProgressionService(
    repository: workoutRepository,
    unitService: unitService,
  );

  // Create the workout session manager before injecting it. Restoration is
  // handled by AppInitializerScreen after the first frame is visible.
  final workoutSessionManager = LiveWorkoutViewModel(
    repository: workoutRepository,
    unitService: unitService,
    progressionService: workoutProgressionService,
    trainingAutonomyService: trainingAutonomyService,
  );

  // Start the app with all required providers and Liquid Glass Setup.
  runApp(
    LiquidGlassWidgets.wrap(
      theme: const GlassThemeData.ios27(),
      adaptiveQuality: true,
      adaptiveConfig: GlassAdaptiveScopeConfig(
        initialQuality:
            initialGlassQuality ?? DesignConstants.defaultGlassQuality,
        maxQuality: DesignConstants.defaultGlassQuality,
        minQuality: DesignConstants.minGlassQuality,
        allowStepUp: true,
        onQualityChanged: (_, to) => prefs.setString('glass_quality', to.name),
      ),
      child: MultiProvider(
        providers: [
          Provider.value(value: ExerciseRecordLoad(database)),
          Provider<DiaryReminderService>(
            create: (_) => DiaryReminderService(database),
            dispose: (_, service) => service.dispose(),
          ),
          Provider<IDiaryRepository>(
            create: (_) =>
                NutritionRepository(localDataSource: diaryLocalDataSource),
          ),
          Provider<IWorkoutRepository>.value(value: workoutRepository),
          Provider<SupplementRepository>(
            create: (_) => SupplementRepositoryImpl(
              localDataSource: supplementLocalDataSource,
            ),
          ),
          Provider<IExerciseCatalogRepository>(
            create: (_) => ExerciseCatalogRepository(
              localDataSource: exerciseCatalogLocalDataSource,
            ),
          ),
          Provider<IProfileRepository>.value(value: profileRepository),
          Provider<IGoalRepository>(create: (_) => GoalRepositoryImpl()),
          ChangeNotifierProvider.value(value: workoutSessionManager),
          ChangeNotifierProvider.value(value: trainingAutonomyService),
          Provider<WorkoutProgressionService>.value(
            value: workoutProgressionService,
          ),
          ChangeNotifierProvider.value(value: profileService),
          ChangeNotifierProvider.value(value: body3dSettingsService),
          ChangeNotifierProvider.value(value: unitService),
          ChangeNotifierProvider.value(value: themeService),
          ChangeNotifierProvider.value(value: experienceLevelService),
          Provider<HomeWidgetSyncService>(
            create: (context) => HomeWidgetSyncService(
              diaryRepo: context.read<IDiaryRepository>(),
              supplementRepo: context.read<SupplementRepository>(),
              profileRepo: context.read<IProfileRepository>(),
              workoutRepo: context.read<IWorkoutRepository>(),
              unitService: unitService,
            ),
            dispose: (_, service) => service.dispose(),
          ),
        ],
        child: MyApp(
          healthExportCoordinator: healthExportCoordinator,
          home: kIsWeb ? const MainScreen() : isFreshInstall
              ? const InitialConsentScreen(
                  nextScreen: AppInitializerScreen(skipOffDatabase: true),
                )
              : (isLegalOutdated
                    ? const LegalUpdateConsentScreen(
                        nextScreen: AppInitializerScreen(skipOffDatabase: true),
                      )
                    : const AppInitializerScreen(skipOffDatabase: true)),
        ),
      ),
    ),
  );

}

/// The entry point of the Train Libre application.
///
/// This application is a fitness tracker that allows users to log workouts,
/// manage supplements, and track body measurements.
class RestartWidget extends StatefulWidget {
  final Widget child;

  const RestartWidget({super.key, required this.child});

  static void restartApp(BuildContext context) {
    context.findAncestorStateOfType<_RestartWidgetState>()?.restartApp();
  }

  @override
  State<RestartWidget> createState() => _RestartWidgetState();
}

class _RestartWidgetState extends State<RestartWidget> {
  Key key = UniqueKey();

  void restartApp() {
    setState(() {
      key = UniqueKey();
    });
  }

  @override
  Widget build(BuildContext context) {
    return KeyedSubtree(key: key, child: widget.child);
  }
}

class MyApp extends StatefulWidget {
  final Widget home;
  final HealthExportCoordinator? healthExportCoordinator;

  /// Creates the root widget for the application.
  const MyApp({super.key, required this.home, this.healthExportCoordinator});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> with WidgetsBindingObserver {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();
  late final AppLifecycleListener _lifecycleListener;
  bool _isRunningBackgroundWork = false;
  bool _hasHandledCurrentBackground = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _lifecycleListener = AppLifecycleListener(
      onPause: _onAppPause,
      onHide: _onAppPause,
      onResume: () {
        if (kIsWeb) return;
        _hasHandledCurrentBackground = false;
        final reminders = context.read<DiaryReminderService?>();
        if (reminders != null) unawaited(reminders.synchronize());
        final coordinator = widget.healthExportCoordinator;
        if (coordinator != null) unawaited(coordinator.syncNow());
      },
    );
    widget.healthExportCoordinator?.start();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _lifecycleListener.dispose();
    widget.healthExportCoordinator?.dispose();
    super.dispose();
  }

  /// Intercepts platform route pushes before the navigator acts on them.
  ///
  /// Tapping the workout Live Activity sends `trainlibre://workout/live` every
  /// time. Left to the default handling that pushes a fresh
  /// [LiveWorkoutScreen] on each tap, so the screen ends up stacked on top of
  /// itself as many times as the user tapped. If one is already on the stack
  /// we pop back to it instead.
  @override
  Future<bool> didPushRouteInformation(RouteInformation routeInformation) {
    final location = routeInformation.uri.toString();
    if (_handledShareLink(location)) {
      return SynchronousFuture<bool>(true);
    }
    if (_returnedToOpenLiveWorkout(location)) {
      return SynchronousFuture<bool>(true);
    }
    if (_handledHomeWidgetLink(location)) {
      return SynchronousFuture<bool>(true);
    }
    return super.didPushRouteInformation(routeInformation);
  }

  bool _handledShareLink(String location) {
    final uri = Uri.tryParse(location);
    if (uri?.scheme == 'trainlibre' && uri?.host == 'share-file') {
      final fileUri = Uri.tryParse(uri?.queryParameters['uri'] ?? '');
      final navigator = _navigatorKey.currentState;
      if (navigator == null) return false;
      navigator.push(
        MaterialPageRoute<void>(
          builder: (_) => ShareFileImportScreen(uri: fileUri),
        ),
      );
      return true;
    }
    if (uri == null ||
        !(uri.path == '/share' ||
            uri.path == '/share/' ||
            (uri.scheme == 'trainlibre' && uri.host == 'share'))) {
      return false;
    }
    ShareLinkPayload? payload;
    String? error;
    try {
      payload = ShareLinkCodec.fromUri(uri);
    } catch (e) {
      error = e.toString();
    }
    final navigator = _navigatorKey.currentState;
    if (navigator == null) return false;
    navigator.push(
      MaterialPageRoute<void>(
        builder: (_) => ShareLinkPreviewScreen(payload: payload, error: error),
      ),
    );
    return true;
  }

  /// Handles the URLs the iOS Home Screen widgets emit.
  ///
  /// Returns true when the link was consumed, which stops the navigator from
  /// also trying to generate a route for a URL that is a command, not a screen.
  bool _handledHomeWidgetLink(String location) {
    final link = parseHomeWidgetDeepLink(location);
    switch (link) {
      case null:
        return false;
      case OpenDiaryLink():
        // The diary resolves its own day; passing one from the widget would
        // only add a second opinion about what "today" means.
        _navigatorKey.currentState?.popUntil((route) => route.isFirst);
        return true;
      case QuickActionLink(:final actionKey):
        // Park it either way: on a cold launch MainScreen does not exist yet
        // and drains this once mounted, on a warm launch the drain below runs
        // it immediately.
        MainScreen.pendingWidgetAction = actionKey;
        _navigatorKey.currentState?.popUntil((route) => route.isFirst);
        MainScreen.drainPendingWidgetAction?.call();
        return true;
      case OpenRecoveryLink():
        _openFromWidget((_) => const RecoveryTrackerScreen());
        return true;
      case OpenStepsLink():
        _openFromWidget((_) => const StepsModuleScreen());
        return true;
      case OpenMeasurementsLink(:final metricId, :final periodKey):
        _openFromWidget(
          (_) => MeasurementsScreen(
            initialMeasurementType: metricId,
            initialBlock: measurementTimeframeBlockForWidgetPeriod(periodKey),
          ),
        );
        return true;
      case OpenWorkoutLogLink(:final logId):
        _openFromWidget((_) => WorkoutLogDetailScreen(logId: logId));
        return true;
    }
  }

  /// Pushes a widget's destination onto the tab shell.
  ///
  /// Pops back to the shell first: tapping the same widget twice should land on
  /// the screen once, not stack two copies of it — the same rule
  /// `_returnedToOpenLiveWorkout` applies to the live workout.
  void _openFromWidget(WidgetBuilder builder) {
    final navigator = _navigatorKey.currentState;
    if (navigator == null) return;
    navigator.popUntil((route) => route.isFirst);
    navigator.push(MaterialPageRoute(builder: builder));
  }

  bool _returnedToOpenLiveWorkout(String location) {
    if (!location.contains('workout/live')) return false;

    final existing = LiveWorkoutScreen.activeRoute;
    final navigator = _navigatorKey.currentState;
    if (existing == null || !existing.isActive || navigator == null) {
      // Not open yet — let the normal route generation push it once.
      return false;
    }

    navigator.popUntil((route) => identical(route, existing));
    // Coming back from the Dynamic Island should land on the set that is up
    // next, not wherever the list happened to be left.
    LiveWorkoutScreen.onDeepLinkReturn?.call();
    return true;
  }

  /// Silently snapshot and upload the database to iCloud when the app is
  /// backgrounded. Only runs if the user has enabled iCloud sync.
  Future<void> _onAppPause() async {
    if (kIsWeb) return;
    // iOS sends both `hidden` and `paused` for one trip to the background.
    // AppLifecycleListener maps both to this callback, so without this guard
    // the same telemetry flush and iCloud eligibility checks raced twice.
    if (_hasHandledCurrentBackground || _isRunningBackgroundWork) return;
    _hasHandledCurrentBackground = true;
    context.read<DiaryReminderService?>()?.flush();
    _isRunningBackgroundWork = true;

    // Flush the aggregated food-log counter here rather than only from
    // MainScreen, so entries still get reported when the app is backgrounded
    // from onboarding or any other screen outside the tab shell.
    try {
      await TelemetryService.instance.flushDailyFoodLog();

      final db = DatabaseHelper.driftDb;
      if (db == null) return;
      // The database and archive work run outside the UI isolate. Awaiting it
      // here only keeps this lifecycle gate closed until it has settled.
      await ICloudSyncService.instance.syncIfEnabled(db);
    } finally {
      _isRunningBackgroundWork = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(statusBarColor: Colors.transparent),
    );

    const cardDark = Color(0xFF1C1C1E);
    const cardLight = Colors.white;

    return DynamicColorBuilder(
      builder: (lightDynamic, darkDynamic) {
        final themeService = context.watch<ThemeService>();
        final isAndroid =
            !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
        if (isAndroid) {
          themeService.updateDetectedSystemColor(
            darkDynamic?.primary ?? lightDynamic?.primary,
          );
        }
        final colorChoice = themeService.appColorChoice;
        final useSystemColors =
            isAndroid && colorChoice == AppColorChoice.system;
        final Color lightPrimary = colorChoice.primary(
          brightness: Brightness.light,
          customColor: themeService.customAppColor,
          systemColor: useSystemColors ? lightDynamic?.primary : null,
        );
        final Color darkPrimary = colorChoice.primary(
          brightness: Brightness.dark,
          customColor: themeService.customAppColor,
          systemColor: useSystemColors ? darkDynamic?.primary : null,
        );

        // --- Light scheme from seed, but without Material You UI ---
        final lightScheme =
            ColorScheme.fromSeed(
              seedColor: lightPrimary,
              brightness: Brightness.light,
            ).copyWith(
              primary: lightPrimary,
              onPrimary: colorChoice.onPrimary(
                brightness: Brightness.light,
                primary: lightPrimary,
              ),
              surface: Colors.white,
              error: DesignConstants.brandRedColor,
            );

        // --- Dark scheme from seed + OLED black ---
        final seededDark = ColorScheme.fromSeed(
          seedColor: darkPrimary,
          brightness: Brightness.dark,
        );
        final darkScheme = seededDark.copyWith(
          primary: darkPrimary,
          onPrimary: colorChoice.onPrimary(
            brightness: Brightness.dark,
            primary: darkPrimary,
          ),
          surface: Colors.black,
          surfaceDim: Colors.black,
          surfaceBright: Colors.black,
          surfaceContainerLowest: Colors.black,
          surfaceContainerLow: Colors.black,
          surfaceContainer: Colors.black,
          surfaceContainerHigh: Colors.black,
          surfaceContainerHighest: Colors.black,
          error: DesignConstants.brandRedColor,
        );

        // --- Light theme (Material 2, but with ColorScheme from seed) ---
        final baseLightTheme = ThemeData(
          platform: kIsWeb ? TargetPlatform.iOS : null,
          useMaterial3: false, // No Material You
          colorScheme: lightScheme,
          extensions: [
            AppSurfaces(summaryCard: cardLight),
            MacroColors(
              calories: Colors.orange,
              protein: lightScheme.error,
              carbs: Colors.green.shade400,
              fat: Colors.purple.shade300,
              water: Colors.blue,
              sugar: Colors.pink.shade200,
              fiber: Colors.brown.shade400,
              salt: lightScheme.onSurfaceVariant,
              caffeine: Colors.brown,
            ),
          ],
          primaryColor: lightScheme.primary, // Accent in Material 2 contexts
          scaffoldBackgroundColor: const Color(0xFFF2F2F7),
          canvasColor: Colors.white,
          cardColor: cardLight,

          splashFactory: NoSplash.splashFactory,
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          hoverColor: Colors.transparent,

          pageTransitionsTheme: const PageTransitionsTheme(
            builders: {
              TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
              TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
              TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
              TargetPlatform.windows: ZoomPageTransitionsBuilder(),
              TargetPlatform.linux: ZoomPageTransitionsBuilder(),
            },
          ),

          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(
                DesignConstants.borderRadiusM,
              ),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(
                DesignConstants.borderRadiusM,
              ),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(
                DesignConstants.borderRadiusM,
              ),
              borderSide: BorderSide(color: lightScheme.primary, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: DesignConstants.spacingM,
              vertical: DesignConstants.spacingM,
            ),
          ),

          bottomSheetTheme: const BottomSheetThemeData(
            backgroundColor: cardLight,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            elevation: 0,
          ),

          snackBarTheme: SnackBarThemeData(
            backgroundColor: lightScheme.primary,
            contentTextStyle: TextStyle(
              color: lightScheme.onPrimary,
              fontWeight: FontWeight.w600,
            ),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(
                DesignConstants.borderRadiusM,
              ),
            ),
          ),

          dividerTheme: DividerThemeData(
            color: Colors.black.withValues(alpha: 0.08),
            thickness: 1,
            space: 24,
          ),

          textTheme: const TextTheme(
            displayLarge: TextStyle(
              fontFamily: 'Inter',
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
            headlineLarge: TextStyle(
              fontFamily: 'Inter',
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
            headlineMedium: TextStyle(
              fontFamily: 'Inter',
              fontSize: 34,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
            headlineSmall: TextStyle(
              fontFamily: 'Inter',
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
            titleLarge: TextStyle(
              fontFamily: 'Inter',
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
            titleMedium: TextStyle(
              fontFamily: 'Inter',
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
            bodyLarge: TextStyle(
              fontFamily: 'Inter',
              fontSize: 16,
              color: Colors.black87,
            ),
            bodyMedium: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              color: Colors.black87,
            ),
            bodySmall: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              color: Colors.black54,
            ),
            labelLarge: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF757575), // grey[600]
              letterSpacing: 0.2,
            ),
            labelMedium: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.black54,
            ),
            labelSmall: TextStyle(
              fontFamily: 'Inter',
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Colors.black54,
            ),
          ),

          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: lightScheme.primary,
              foregroundColor: lightScheme.onPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(
                  DesignConstants.borderRadiusM,
                ),
              ),
            ),
          ),
          floatingActionButtonTheme: FloatingActionButtonThemeData(
            backgroundColor: lightScheme.primary,
            foregroundColor: lightScheme.onPrimary,
          ),
          progressIndicatorTheme: ProgressIndicatorThemeData(
            color: lightScheme.primary,
          ),
          textSelectionTheme: TextSelectionThemeData(
            cursorColor: lightScheme.primary,
            selectionColor: lightScheme.primary.withValues(alpha: 0.25),
            selectionHandleColor: lightScheme.primary,
          ),
          checkboxTheme: CheckboxThemeData(
            fillColor: WidgetStateProperty.all(lightScheme.primary),
          ),
          radioTheme: RadioThemeData(
            fillColor: WidgetStateProperty.all(lightScheme.primary),
          ),
          switchTheme: SwitchThemeData(
            thumbColor: WidgetStateProperty.resolveWith<Color?>((states) {
              if (states.contains(WidgetState.selected)) {
                return Colors.white;
              }
              return lightScheme.outline;
            }),
            trackColor: WidgetStateProperty.resolveWith<Color?>((states) {
              if (states.contains(WidgetState.selected)) {
                return lightScheme.primary;
              }
              return lightScheme.surfaceContainerHighest;
            }),
            trackOutlineColor: WidgetStateProperty.resolveWith<Color?>((
              states,
            ) {
              if (states.contains(WidgetState.selected)) {
                return Colors.transparent;
              }
              return lightScheme.outline;
            }),
          ),
          dialogTheme: DialogThemeData(
            backgroundColor: cardLight,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        );

        // --- Dark theme (Material 2, OLED, accent from seed) ---
        final baseDarkTheme = ThemeData(
          platform: kIsWeb ? TargetPlatform.iOS : null,
          useMaterial3: false, // No Material You
          colorScheme: darkScheme,
          extensions: [
            AppSurfaces(summaryCard: cardDark),
            MacroColors(
              calories: Colors.orange,
              protein: darkScheme.error,
              carbs: Colors.green.shade400,
              fat: Colors.purple.shade300,
              water: Colors.blue,
              sugar: Colors.pink.shade200,
              fiber: Colors.brown.shade400,
              salt: darkScheme.onSurfaceVariant,
              caffeine: Colors.brown,
            ),
          ],
          primaryColor: darkScheme.primary, // Accent in Material 2 contexts
          scaffoldBackgroundColor: Colors.black,
          canvasColor: Colors.black,
          cardColor: cardDark,

          splashFactory: NoSplash.splashFactory,
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
          hoverColor: Colors.transparent,

          pageTransitionsTheme: const PageTransitionsTheme(
            builders: {
              TargetPlatform.android: PredictiveBackPageTransitionsBuilder(),
              TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
              TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
              TargetPlatform.windows: ZoomPageTransitionsBuilder(),
              TargetPlatform.linux: ZoomPageTransitionsBuilder(),
            },
          ),

          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: const Color(0xFF2C2C2E),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(
                DesignConstants.borderRadiusM,
              ),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(
                DesignConstants.borderRadiusM,
              ),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(
                DesignConstants.borderRadiusM,
              ),
              borderSide: BorderSide(color: darkScheme.primary, width: 2),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: DesignConstants.spacingM,
              vertical: DesignConstants.spacingM,
            ),
          ),

          bottomSheetTheme: const BottomSheetThemeData(
            backgroundColor: cardDark,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            elevation: 0,
          ),

          snackBarTheme: SnackBarThemeData(
            backgroundColor: darkScheme.primary,
            contentTextStyle: TextStyle(
              color: darkScheme.onPrimary,
              fontWeight: FontWeight.w600,
            ),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(
                DesignConstants.borderRadiusM,
              ),
            ),
          ),

          dividerTheme: DividerThemeData(
            color: Colors.white.withValues(alpha: 0.08),
            thickness: 1,
            space: 24,
          ),

          textTheme: const TextTheme(
            displayLarge: TextStyle(
              fontFamily: 'Inter',
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            headlineLarge: TextStyle(
              fontFamily: 'Inter',
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            headlineMedium: TextStyle(
              fontFamily: 'Inter',
              fontSize: 34,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            headlineSmall: TextStyle(
              fontFamily: 'Inter',
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            titleLarge: TextStyle(
              fontFamily: 'Inter',
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            titleMedium: TextStyle(
              fontFamily: 'Inter',
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            bodyLarge: TextStyle(
              fontFamily: 'Inter',
              fontSize: 16,
              color: Colors.white,
            ),
            bodyMedium: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              color: Colors.white,
            ),
            bodySmall: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              color: Colors.white,
            ),
            labelLarge: TextStyle(
              fontFamily: 'Inter',
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 0.2,
            ),
            labelMedium: TextStyle(
              fontFamily: 'Inter',
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            labelSmall: TextStyle(
              fontFamily: 'Inter',
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: darkScheme.primary,
              foregroundColor: darkScheme.onPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(
                  DesignConstants.borderRadiusM,
                ),
              ),
            ),
          ),
          floatingActionButtonTheme: FloatingActionButtonThemeData(
            backgroundColor: darkScheme.primary,
            foregroundColor: darkScheme.onPrimary,
          ),
          progressIndicatorTheme: ProgressIndicatorThemeData(
            color: darkScheme.primary,
          ),
          textSelectionTheme: TextSelectionThemeData(
            cursorColor: darkScheme.primary,
            selectionColor: darkScheme.primary.withValues(alpha: 0.35),
            selectionHandleColor: darkScheme.primary,
          ),
          checkboxTheme: CheckboxThemeData(
            fillColor: WidgetStateProperty.all(darkScheme.primary),
          ),
          radioTheme: RadioThemeData(
            fillColor: WidgetStateProperty.all(darkScheme.primary),
          ),
          switchTheme: SwitchThemeData(
            thumbColor: WidgetStateProperty.resolveWith<Color?>((states) {
              if (states.contains(WidgetState.selected)) {
                return darkScheme.onPrimary;
              }
              return darkScheme.outline;
            }),
            trackColor: WidgetStateProperty.resolveWith<Color?>((states) {
              if (states.contains(WidgetState.selected)) {
                return darkScheme.primary;
              }
              return darkScheme.surfaceContainerHighest;
            }),
            trackOutlineColor: WidgetStateProperty.resolveWith<Color?>((
              states,
            ) {
              if (states.contains(WidgetState.selected)) {
                return Colors.transparent;
              }
              return darkScheme.outline;
            }),
          ),
          dialogTheme: DialogThemeData(
            backgroundColor: cardDark,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        );

        Locale? webDemoLocale;
        if (kIsWeb) {
          final requestedLang = Uri.base.queryParameters['lang']?.toLowerCase();
          if (requestedLang != null && requestedLang.isNotEmpty) {
            for (final supported in AppLocalizations.supportedLocales) {
              if (supported.languageCode.toLowerCase() == requestedLang) {
                webDemoLocale = supported;
                break;
              }
            }
          }
        }

        return MaterialApp(
          navigatorKey: _navigatorKey,
          locale: webDemoLocale,
          navigatorObservers: [appRouteObserver, jankRouteObserver],
          debugShowCheckedModeBanner: false,
          scrollBehavior: NoGlowScrollBehavior(),
          onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
          localizationsDelegates: appLocalizationDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          title: "Train Libre",
          theme: baseLightTheme,
          darkTheme: baseDarkTheme,
          themeMode: themeService.themeMode,
          onGenerateRoute: (settings) {
            final uri = Uri.tryParse(settings.name ?? '');
            if (uri?.scheme == 'trainlibre' && uri?.host == 'share-file') {
              return MaterialPageRoute<void>(
                settings: settings,
                builder: (_) => ShareFileImportScreen(
                  uri: Uri.tryParse(uri?.queryParameters['uri'] ?? ''),
                ),
              );
            }
            if (uri != null &&
                (uri.path == '/share' ||
                    uri.path == '/share/' ||
                    (uri.scheme == 'trainlibre' && uri.host == 'share'))) {
              ShareLinkPayload? payload;
              String? error;
              try {
                payload = ShareLinkCodec.fromUri(uri);
              } catch (e) {
                error = e.toString();
              }
              return MaterialPageRoute<void>(
                settings: settings,
                builder: (_) =>
                    ShareLinkPreviewScreen(payload: payload, error: error),
              );
            }
            final sleepRoute = SleepNavigation.onGenerateRoute(settings);
            if (sleepRoute != null) return sleepRoute;

            if (settings.name == '/workout/live' ||
                settings.name == '/live' ||
                (settings.name?.contains('workout/live') ?? false)) {
              final Uri? uri = Uri.tryParse(settings.name ?? '');
              final action = uri?.queryParameters['action'];
              return WorkoutMorphRoute<void>(
                animateEntrance: false,
                settings: settings,
                builder: (context) {
                  final wsm = Provider.of<LiveWorkoutViewModel>(
                    context,
                    listen: false,
                  );
                  if (wsm.isActive && wsm.workoutLog != null) {
                    return LiveWorkoutScreen(
                      workoutLog: wsm.workoutLog!,
                      routine: null,
                      initialAction: action,
                    );
                  }
                  return widget.home;
                },
              );
            }
            return null;
          },
          onUnknownRoute: (settings) {
            final Uri? uri = Uri.tryParse(settings.name ?? '');
            final action = uri?.queryParameters['action'];
            return WorkoutMorphRoute<void>(
              animateEntrance: false,
              settings: settings,
              builder: (context) {
                final wsm = Provider.of<LiveWorkoutViewModel>(
                  context,
                  listen: false,
                );
                if (wsm.isActive && wsm.workoutLog != null) {
                  return LiveWorkoutScreen(
                    workoutLog: wsm.workoutLog!,
                    routine: null,
                    initialAction: action,
                  );
                }
                return widget.home;
              },
            );
          },
          builder: (context, child) {
            final appTree = AppGlassTheme(
              child: Overlay(
                initialEntries: [
                  OverlayEntry(
                    builder: (overlayContext) => GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onTap: () {
                        final focusedNode = FocusManager.instance.primaryFocus;
                        if (focusedNode?.debugLabel == 'ai-overlay-composer') {
                          return;
                        }
                        focusedNode?.unfocus();
                      },
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          ?child,
                          ValueListenableBuilder<AiOverlayDemoConfiguration>(
                            valueListenable:
                                AiOverlayDemoSettings.configuration,
                            builder: (context, settings, _) =>
                                ValueListenableBuilder<int>(
                                  valueListenable:
                                      AiGlobalCloudVisibility.suppressionCount,
                                  builder: (context, suppressionCount, _) =>
                                      _GlobalAiCloudHost(
                                        settings: settings,
                                        aiEnabled: themeService.isAiEnabled,
                                        suppressionCount: suppressionCount,
                                        navigatorKey: _navigatorKey,
                                      ),
                                ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
            if (kIsWeb && Uri.base.queryParameters['frame'] == 'ios') {
              return IosDemoFrameOverlay(child: appTree);
            }
            return appTree;
          },
          home: widget.home,
        );
      },
    );
  }
}

/// Keeps an active assistant session mounted when its launcher is disabled.
/// The cloud is created after AI features are first enabled, then stays
/// offscreen when appropriate so in-flight prompts can finish and be restored.
class _GlobalAiCloudHost extends StatefulWidget {
  const _GlobalAiCloudHost({
    required this.settings,
    required this.aiEnabled,
    required this.suppressionCount,
    required this.navigatorKey,
  });

  final AiOverlayDemoConfiguration settings;
  final bool aiEnabled;
  final int suppressionCount;
  final GlobalKey<NavigatorState> navigatorKey;

  @override
  State<_GlobalAiCloudHost> createState() => _GlobalAiCloudHostState();
}

class _GlobalAiCloudHostState extends State<_GlobalAiCloudHost> {
  late bool _hasBeenEnabled = widget.aiEnabled;

  @override
  void didUpdateWidget(covariant _GlobalAiCloudHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.aiEnabled) _hasBeenEnabled = true;
  }

  @override
  Widget build(BuildContext context) {
    if (!_hasBeenEnabled) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context)!;
    return Positioned.fill(
      child: Material(
        type: MaterialType.transparency,
        child: DraggableAiCloud(
          navigatorKey: widget.navigatorKey,
          onFullscreenChanged: (isOpen) {
            if (isOpen) {
              unawaited(
                TelemetryService.instance.trackScreenView(
                  screenName: ScreenName.aiAssistantChat,
                ),
              );
            }
          },
          semanticLabel: l10n.developerAiOverlayDemoTitle,
          semanticHint: l10n.aiOverlayDemoCloudHint,
          liveliness: widget.settings.liveliness,
          showResizeHandles: widget.settings.showResizeHandles,
          openDirectlyFullscreen: widget.settings.openDirectlyFullscreen,
          useLiveAi: true,
          isLauncherEnabled: widget.settings.enabled,
          isGloballyVisible: widget.aiEnabled && widget.suppressionCount == 0,
        ),
      ),
    );
  }
}

class NoGlowScrollBehavior extends ScrollBehavior {
  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    // No glow effects
    return child;
  }

  @override
  ScrollPhysics getScrollPhysics(BuildContext context) {
    // iOS-Style: Bouncing, on every platform.
    //
    // This is UIScrollView's own feel, not an approximation of it:
    // [BouncingScrollPhysics] defaults to `ScrollDecelerationRate.normal`,
    // which is the same 0.998 as `UIScrollViewDecelerationRateNormal`.
    //
    // The [RangeMaintainingScrollPhysics] parent is what Flutter's own iOS
    // default wraps, and it is not optional: without it a list jumps when
    // something above the viewport changes size — a chart finishing its load,
    // an expanding card — instead of holding the reader's place.
    return const BouncingScrollPhysics(parent: RangeMaintainingScrollPhysics());
  }
}
