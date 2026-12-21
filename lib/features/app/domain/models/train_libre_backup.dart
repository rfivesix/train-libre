// lib/models/train_libre_backup.dart

import '../../../exercise_catalog/domain/models/exercise.dart';
import '../../../diary/domain/models/food_entry.dart';
import '../../../diary/domain/models/food_item.dart';
import '../../../profile/domain/models/measurement.dart';
import '../../../profile/domain/models/measurement_session.dart';
import '../../../workout/domain/models/routine.dart';
import '../../../workout/domain/models/routine_exercise.dart';
import '../../../workout/domain/models/set_log.dart';
import '../../../workout/domain/models/set_template.dart';
import '../../../diary/domain/models/fluid_entry.dart';
import '../../../diary/domain/models/macro_entry.dart';
import '../../../workout/domain/models/workout_log.dart';
import '../../../supplements/domain/models/supplement.dart';
import '../../../supplements/domain/models/supplement_log.dart';

/// Represents a complete backup of the Train Libre application data.
///
/// Contains all user-generated data, including food logs, workouts, routines,
/// measurements, supplements, and preferences.
class TrainLibreBackup {
  /// The version of the database schema when the backup was created.
  final int schemaVersion;

  /// A list of all recorded food intake events.
  final List<FoodEntry> foodEntries;

  /// Saved meal templates and their items.
  final List<Map<String, dynamic>> mealTemplates;

  /// A list of all recorded fluid intake events.
  final List<FluidEntry> fluidEntries;

  /// Macro-only entries without a catalog food reference.
  final List<MacroEntry> macroEntries;

  /// A list of barcodes for food items marked as favorites by the user.
  final List<String> favoriteBarcodes;

  /// A list of food items created or modified by the user.
  final List<FoodItem> customFoodItems;

  /// A list of all body measurement sessions.
  final List<MeasurementSession> measurementSessions;

  /// A list of all user-defined workout routines.
  final List<Routine> routines;

  /// A list of all completed workout logs.
  final List<WorkoutLog> workoutLogs;

  /// A map containing various user settings and preferences.
  final Map<String, dynamic> userPreferences;

  /// A list of all supplements defined in the system.
  final List<Supplement> supplements;

  /// A list of all recorded supplement intake events.
  final List<SupplementLog> supplementLogs;

  /// A list of exercises created or modified by the user.
  final List<Exercise> customExercises;

  /// Historical daily goal snapshots (DailyGoalsHistory table).
  final List<Map<String, dynamic>> dailyGoalsHistory;

  /// Historical supplement settings snapshots (SupplementSettingsHistory table).
  final List<Map<String, dynamic>> supplementSettingsHistory;

  /// Current app settings row (AppSettings table), nullable for backward compat.
  final Map<String, dynamic>? appSettings;

  /// User profile row (Profiles table), nullable for backward compat.
  final Map<String, dynamic>? profile;

  /// User food overrides.
  final List<Map<String, dynamic>> userFoodOverrides;

  /// User food override translations.
  final List<Map<String, dynamic>> userFoodOverrideTranslations;

  /// Raw imported health step segments for deduplicated restoration.
  final List<Map<String, dynamic>> healthStepSegments;

  /// Import identities and deletion tombstones for Health nutrition diary rows.
  final List<Map<String, dynamic>> healthNutritionImportRecords;

  /// Snapshots of offline OFF products transaction history.
  final List<Map<String, dynamic>> offProductsArchive;

  /// User goals records.
  final List<Map<String, dynamic>> userGoals;

  /// Audit log events for goals.
  final List<Map<String, dynamic>> goalEvents;

  /// Goal reviews history.
  final List<Map<String, dynamic>> goalReviews;

  /// Creates a new [TrainLibreBackup] instance.
  TrainLibreBackup({
    required this.schemaVersion,
    required this.foodEntries,
    this.mealTemplates = const [],
    required this.fluidEntries,
    this.macroEntries = const [],
    required this.favoriteBarcodes,
    required this.customFoodItems,
    required this.measurementSessions,
    required this.routines,
    required this.workoutLogs,
    required this.userPreferences, // Added
    required this.supplements,
    required this.supplementLogs,
    required this.customExercises,
    this.dailyGoalsHistory = const [],
    this.supplementSettingsHistory = const [],
    this.appSettings,
    this.profile,
    this.userFoodOverrides = const [],
    this.userFoodOverrideTranslations = const [],
    this.healthStepSegments = const [],
    this.healthNutritionImportRecords = const [],
    this.offProductsArchive = const [],
    this.userGoals = const [],
    this.goalEvents = const [],
    this.goalReviews = const [],
  });

  /// Creates a [TrainLibreBackup] instance from a JSON map.
  ///
  /// This factory method handles complex nested deserialization for all data types.
  factory TrainLibreBackup.fromJson(Map<String, dynamic> json) {
    return TrainLibreBackup(
      schemaVersion: json['schemaVersion'] as int? ?? 1,
      foodEntries:
          (json['foodEntries'] as List<dynamic>?)
              ?.map(
                (e) => FoodEntry(
                  id: e['id'],
                  barcode: e['barcode'],
                  timestamp: DateTime.parse(e['timestamp']),
                  quantityInGrams: e['quantity_in_grams'],
                  mealType: e['meal_type'],
                  archiveLocalId: e['archive_local_id'],
                  // Dropped until now, which meant every restored AI meal came
                  // back as loose ingredients with no meal to belong to.
                  mealEntryId: e['meal_entry_id'] as String?,
                ),
              )
              .toList() ??
          [],
      mealTemplates:
          (json['mealTemplates'] as List<dynamic>?)
              ?.map((e) => Map<String, dynamic>.from(e as Map))
              .toList() ??
          [],
      fluidEntries:
          (json['fluidEntries'] as List<dynamic>?)
              ?.map((e) => FluidEntry.fromMap(e as Map<String, dynamic>))
              .toList() ??
          [],
      macroEntries:
          (json['macroEntries'] as List<dynamic>?)
              ?.map((e) => MacroEntry.fromMap(Map<String, dynamic>.from(e)))
              .toList() ??
          [],
      favoriteBarcodes: List<String>.from(json['favoriteBarcodes'] ?? []),
      customFoodItems:
          (json['customFoodItems'] as List<dynamic>?)
              ?.map(
                (e) => FoodItem.fromMap(
                  e as Map<String, dynamic>,
                  source: FoodItemSource.user,
                ),
              )
              .toList() ??
          [],
      measurementSessions:
          (json['measurementSessions'] as List<dynamic>?)?.map((s) {
            final sessionMap = s as Map<String, dynamic>;
            final measurements =
                (sessionMap['measurements'] as List<dynamic>?)
                    ?.map((m) => Measurement.fromMap(m as Map<String, dynamic>))
                    .toList() ??
                [];
            return MeasurementSession(
              id: sessionMap['id'],
              timestamp: DateTime.parse(sessionMap['timestamp']),
              measurements: measurements,
            );
          }).toList() ??
          [],

      // FIXED: Detailed deserialization for routines
      routines:
          (json['routines'] as List<dynamic>?)?.map((r) {
            final routineMap = r as Map<String, dynamic>;
            return Routine(
              id: routineMap['id'],
              name: routineMap['name'],
              lastUsedAt: routineMap['last_used_at'] is String
                  ? DateTime.tryParse(routineMap['last_used_at'] as String)
                  : null,
              createdAt: routineMap['created_at'] is String
                  ? DateTime.tryParse(routineMap['created_at'] as String)
                  : null,
              folderId: routineMap['folder_id'] as String?,
              sortOrder: (routineMap['sort_order'] as num?)?.toInt(),
              exercises:
                  (routineMap['exercises'] as List<dynamic>?)?.map((re) {
                    final reMap = re as Map<String, dynamic>;
                    return RoutineExercise(
                      progressionData:
                          reMap['progression_data'] ?? reMap['progressionData'],
                      id: reMap['id'],
                      // Recursive call to the .fromMap constructors
                      exercise: Exercise.fromMap(
                        reMap['exercise'] as Map<String, dynamic>,
                      ),
                      setTemplates:
                          (reMap['setTemplates'] as List<dynamic>?)
                              ?.map(
                                (st) => SetTemplate.fromMap(
                                  st as Map<String, dynamic>,
                                ),
                              )
                              .toList() ??
                          [],
                      pauseSeconds:
                          (reMap['pause_seconds'] as num?)?.toInt() ??
                          (reMap['pauseSeconds'] as num?)?.toInt(),
                      supersetGroup:
                          (reMap['superset_group'] as num?)?.toInt() ??
                          (reMap['supersetGroup'] as num?)?.toInt(),
                      notes: reMap['notes'] as String?,
                    );
                  }).toList() ??
                  [],
            );
          }).toList() ??
          [],

      workoutLogs:
          (json['workoutLogs'] as List<dynamic>?)?.map((log) {
            final logMap = log as Map<String, dynamic>;
            final sets =
                (logMap['sets'] as List<dynamic>?)
                    ?.map((set) => SetLog.fromMap(set as Map<String, dynamic>))
                    .toList() ??
                [];
            return WorkoutLog.fromMap(logMap, sets: sets);
          }).toList() ??
          [],
      userPreferences: Map<String, dynamic>.from(json['userPreferences'] ?? {}),
      supplements:
          (json['supplements'] as List<dynamic>?)
              ?.map((e) => Supplement.fromMap(e as Map<String, dynamic>))
              .toList() ??
          [],
      supplementLogs:
          (json['supplementLogs'] as List<dynamic>?)
              ?.map((e) => SupplementLog.fromMap(e as Map<String, dynamic>))
              .toList() ??
          [],
      customExercises:
          (json['customExercises'] as List<dynamic>?)
              ?.map((e) => Exercise.fromMap(e as Map<String, dynamic>))
              .toList() ??
          [],
      dailyGoalsHistory:
          (json['dailyGoalsHistory'] as List<dynamic>?)
              ?.map((e) => Map<String, dynamic>.from(e as Map))
              .toList() ??
          [],
      supplementSettingsHistory:
          (json['supplementSettingsHistory'] as List<dynamic>?)
              ?.map((e) => Map<String, dynamic>.from(e as Map))
              .toList() ??
          [],
      appSettings: json['appSettings'] != null
          ? Map<String, dynamic>.from(json['appSettings'] as Map)
          : null,
      profile: json['profile'] != null
          ? Map<String, dynamic>.from(json['profile'] as Map)
          : null,
      userFoodOverrides:
          (json['userFoodOverrides'] as List<dynamic>?)
              ?.map((e) => Map<String, dynamic>.from(e as Map))
              .toList() ??
          [],
      userFoodOverrideTranslations:
          (json['userFoodOverrideTranslations'] as List<dynamic>?)
              ?.map((e) => Map<String, dynamic>.from(e as Map))
              .toList() ??
          [],
      healthStepSegments:
          (json['healthStepSegments'] as List<dynamic>?)
              ?.map((e) => Map<String, dynamic>.from(e as Map))
              .toList() ??
          [],
      healthNutritionImportRecords:
          (json['healthNutritionImportRecords'] as List<dynamic>?)
              ?.map((e) => Map<String, dynamic>.from(e as Map))
              .toList() ??
          [],
      offProductsArchive:
          (json['offProductsArchive'] as List<dynamic>?)
              ?.map((e) => Map<String, dynamic>.from(e as Map))
              .toList() ??
          [],
      userGoals:
          (json['userGoals'] as List<dynamic>?)
              ?.map((e) => Map<String, dynamic>.from(e as Map))
              .toList() ??
          [],
      goalEvents:
          (json['goalEvents'] as List<dynamic>?)
              ?.map((e) => Map<String, dynamic>.from(e as Map))
              .toList() ??
          [],
      goalReviews:
          (json['goalReviews'] as List<dynamic>?)
              ?.map((e) => Map<String, dynamic>.from(e as Map))
              .toList() ??
          [],
    );
  }

  /// Converts the [TrainLibreBackup] instance to a JSON map for storage or export.
  Map<String, dynamic> toJson() {
    return {
      'schemaVersion': schemaVersion,
      'foodEntries': foodEntries.map((e) => e.toMap()).toList(),
      'mealTemplates': mealTemplates,
      'fluidEntries': fluidEntries.map((e) => e.toMap()).toList(),
      'macroEntries': macroEntries.map((e) => e.toMap()).toList(),
      'favoriteBarcodes': favoriteBarcodes,
      'customFoodItems': customFoodItems.map((e) => e.toMap()).toList(),
      'measurementSessions': measurementSessions
          .map(
            (s) => {
              'id': s.id,
              'timestamp': s.timestamp.toIso8601String(),
              'measurements': s.measurements.map((m) => m.toMap()).toList(),
            },
          )
          .toList(),
      // Placeholder for complex routine serialization
      'routines': routines.map((r) => r.toMap()).toList(),
      'workoutLogs': workoutLogs
          .map(
            (log) => {
              ...log.toMap(), // Uses the existing toMap method
              'sets': log.sets
                  .map((s) => s.toMap())
                  .toList(), // Appends the sets
            },
          )
          .toList(),
      'userPreferences': userPreferences,
      'supplements': supplements.map((e) => e.toMap()).toList(),
      'supplementLogs': supplementLogs.map((e) => e.toMap()).toList(),
      'customExercises': customExercises.map((e) => e.toMap()).toList(),
      'dailyGoalsHistory': dailyGoalsHistory,
      'supplementSettingsHistory': supplementSettingsHistory,
      'appSettings': appSettings,
      'profile': profile,
      'userFoodOverrides': userFoodOverrides,
      'userFoodOverrideTranslations': userFoodOverrideTranslations,
      'healthStepSegments': healthStepSegments,
      'healthNutritionImportRecords': healthNutritionImportRecords,
      'offProductsArchive': offProductsArchive,
      'userGoals': userGoals,
      'goalEvents': goalEvents,
      'goalReviews': goalReviews,
    };
  }
}
