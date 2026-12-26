// lib/services/telemetry/telemetry_service_noop.dart

import 'telemetry_service.dart';

/// A zero-overhead, completely silent TelemetryService stub.
/// Contains ZERO tracking footprint and NO dependencies on posthog_flutter.
/// Used for F-Droid builds or when telemetry is disabled at compile time.
class NoOpTelemetryService implements TelemetryService {
  const NoOpTelemetryService();

  @override
  Future<void> init() async {}

  @override
  Future<void> optIn() async {}

  @override
  Future<void> optOut() async {}

  @override
  Future<bool> isOptedIn() async => false;

  @override
  Future<bool> isInternalUser() async => false;

  @override
  Future<void> setInternalUser(bool value) async {}

  @override
  Future<void> recordActiveActionDay({DateTime? at}) async {}

  @override
  Future<void> resetLocalData() async {}

  @override
  Future<void> forgetLocalIdentity() async {}

  @override
  Future<void> track(
    String eventName, {
    Map<String, dynamic>? properties,
  }) async {}

  @override
  Future<void> trackAppLaunched({
    required String appVersion,
    required String osVersion,
    required String platform,
    required String locale,
    required String country,
    String? installSource,
  }) async {}

  @override
  Future<void> trackWorkoutStarted({
    required String workoutSessionId,
    required String workoutType,
    bool fromTrainingPlan = false,
  }) async {}

  @override
  Future<void> trackWorkoutDiscarded({
    required String workoutSessionId,
    required String workoutType,
    required int durationMinutes,
    required int completedSetCount,
    required int completedExerciseCount,
  }) async {}

  @override
  Future<void> trackWorkoutDeleted({
    required String source,
    required bool wasCompleted,
  }) async {}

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
  }) async {}

  @override
  Future<void> trackScreenView({required String screenName}) async {}

  @override
  Future<void> trackFeatureUsed({
    required String featureKey,
    Map<String, dynamic>? extraProps,
  }) async {}

  @override
  Future<void> incrementFoodLogCount({required String source}) async {}

  @override
  Future<void> flushDailyFoodLog() async {}

  @override
  Future<void> trackSettingToggled({
    required String settingKey,
    required dynamic value,
  }) async {}

  @override
  Future<void> trackOnboardingStep({
    required int stepIndex,
    required String stepName,
    required String screenName,
    required int durationSeconds,
    required String sessionId,
  }) async {}

  @override
  Future<void> trackOnboardingCompleted({
    required int totalDurationSeconds,
    required bool restoredFromBackup,
    required String sessionId,
  }) async {}

  @override
  Future<void> trackOnboardingAbandoned({
    required int lastStepIndex,
    required String lastStepName,
    required String sessionId,
  }) async {}

  @override
  Future<void> trackAiMealScanRequested({
    required String requestId,
    required String provider,
    String? inputMode,
    int? photoCount,
    bool? hasLidar,
    bool? hasVoiceInput,
    bool? hasTextInput,
  }) async {}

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
  }) async {}

  @override
  Future<void> trackVoiceDictationCompleted({
    required String durationBucket,
    required bool aiTidyUpEnabled,
    required String surface,
    required bool success,
    String? errorCode,
  }) async {}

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
  }) async {}

  @override
  Future<void> trackDbMigrationStatus({
    required int fromVersion,
    required int toVersion,
    required bool success,
  }) async {}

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
  }) async {}

  @override
  Future<void> trackFeedbackReportSubmitted({
    required List<String> includedSections,
    required bool hasUserNote,
    required int userNoteLength,
    required String submissionMethod,
    Map<String, dynamic>? diagnosticsSummary,
  }) async {}

  @override
  Future<bool> sendFeedbackReport({
    required String reportText,
    required List<String> includedSections,
    required int userNoteLength,
    required Map<String, dynamic> reportProperties,
  }) async => false;

  @override
  Future<void> trackPerformanceStall({
    required Map<String, dynamic> properties,
  }) async {}

  @override
  Future<void> trackAppReviewRequest({
    required ReviewTrigger trigger,
    required ReviewOpening opening,
    required String screen,
    required bool repeat,
    required ReviewRequestResult result,
  }) async {}

  @override
  Future<void> trackTrainingPlanCreated({
    required String kind,
    required int dayCount,
    required int workoutDaysCount,
    required int restDaysCount,
    required bool isActive,
  }) async {}

  @override
  Future<void> trackTrainingPlanUpdated({
    required String kind,
    required int dayCount,
    required int workoutDaysCount,
    required int restDaysCount,
    required String effectiveTiming,
  }) async {}

  @override
  Future<void> trackTrainingPlanToggled({
    required String action,
    required String kind,
  }) async {}

  @override
  Future<void> trackTrainingPlanDeleted({required String kind}) async {}

  @override
  Future<void> trackTrainingPlanSessionStarted({
    required String kind,
    required bool isRestDayOverride,
    required int dayIndex,
  }) async {}

  @override
  Future<void> trackNutritionGoalCreated({
    required String preset,
    required String trackingMode,
    required bool isNutritionDriver,
    required bool hasTargetDate,
    required bool hasNumericTarget,
    required String rateDirection,
    required String source,
  }) async {}

  @override
  Future<void> trackNutritionGoalAdjusted({
    required String adjustmentType,
    required bool isNutritionDriver,
    required String rateDirection,
  }) async {}

  @override
  Future<void> trackNutritionGoalRetired({
    required String reason,
    required String durationDaysBucket,
  }) async {}

  @override
  Future<void> trackWeeklyGoalReviewCompleted({
    required String trajectoryStatus,
    required String confidenceLevel,
    required String decision,
    required String weightObservationCountBucket,
    required String loggedIntakeDaysBucket,
    required String calorieAdjustmentDirection,
    required bool hasMacroAdjustments,
  }) async {}
}
