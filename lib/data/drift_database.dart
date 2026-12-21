import 'dart:io';

import 'food_search_index.dart';

import 'dart:convert';

import 'package:crypto/crypto.dart';

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:uuid/uuid.dart';

import '../features/workout/domain/parsers/rep_range_parser.dart';
import '../services/telemetry/telemetry_service.dart';

part 'drift_database.g.dart';

/// Assistant history is local app data. Requests have no shared payload until
/// the provider dispatch has actually started.
Future<void> _createAssistantSchema(AppDatabase database) async {
  await database.customStatement('''
    CREATE TABLE IF NOT EXISTS assistant_conversations (
      id TEXT PRIMARY KEY,
      title TEXT NOT NULL,
      created_at TEXT NOT NULL,
      updated_at TEXT NOT NULL
    )
  ''');
  await database.customStatement('''
    CREATE TABLE IF NOT EXISTS assistant_messages (
      id TEXT PRIMARY KEY,
      conversation_id TEXT NOT NULL REFERENCES assistant_conversations(id) ON DELETE CASCADE,
      role TEXT NOT NULL CHECK(role IN ('user', 'assistant')),
      content TEXT NOT NULL,
      created_at TEXT NOT NULL,
      provider_id TEXT,
      model_id TEXT,
      status TEXT NOT NULL,
      error TEXT
    )
  ''');
  await database.customStatement('''
    CREATE TABLE IF NOT EXISTS assistant_data_access (
      id TEXT PRIMARY KEY,
      conversation_id TEXT NOT NULL REFERENCES assistant_conversations(id) ON DELETE CASCADE,
      message_id TEXT NOT NULL REFERENCES assistant_messages(id) ON DELETE CASCADE,
      categories_json TEXT NOT NULL,
      scope_json TEXT NOT NULL,
      requested_at TEXT NOT NULL,
      decided_at TEXT,
      status TEXT NOT NULL,
      provider_id TEXT,
      model_id TEXT,
      shared_at TEXT,
      shared_manifest_json TEXT NOT NULL DEFAULT '{}',
      error TEXT
    )
  ''');
  await database.customStatement('''
    CREATE TABLE IF NOT EXISTS assistant_message_attachments (
      id TEXT PRIMARY KEY,
      message_id TEXT NOT NULL REFERENCES assistant_messages(id) ON DELETE CASCADE,
      file_path TEXT NOT NULL,
      thumb_path TEXT,
      mime_type TEXT NOT NULL,
      created_at TEXT NOT NULL
    )
  ''');
  final attachmentColumns = await database
      .customSelect('PRAGMA table_info(assistant_message_attachments)')
      .get();
  if (!attachmentColumns.any(
    (row) => row.read<String>('name') == 'thumb_path',
  )) {
    await database.customStatement(
      'ALTER TABLE assistant_message_attachments ADD COLUMN thumb_path TEXT',
    );
  }
  await database.customStatement(
    'CREATE INDEX IF NOT EXISTS assistant_messages_conversation_idx ON assistant_messages(conversation_id, created_at)',
  );
  await database.customStatement(
    'CREATE INDEX IF NOT EXISTS assistant_access_conversation_idx ON assistant_data_access(conversation_id, requested_at)',
  );
  await database.customStatement(
    'CREATE INDEX IF NOT EXISTS assistant_attachments_message_idx ON assistant_message_attachments(message_id, created_at)',
  );
}

// --- Mixins for recurring columns ---

/// Guarantees the hybrid architecture:
/// - [localId]: Internal local ID for performance and local relations.
/// - [id]: UUID for sync and server communication.
mixin HybridId on Table {
  IntColumn get localId => integer().autoIncrement()();
  TextColumn get id => text().clientDefault(() => const Uuid().v4()).unique()();
}

/// Standard metadata for sync logic.
mixin MetaColumns on Table {
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get deletedAt => dateTime().nullable()();
}

// --- Table definitions ---

// 1. Profiles
/// Table definition for user profiles.
class Profiles extends Table with HybridId, MetaColumns {
  TextColumn get username => text().nullable()();
  BoolColumn get isCoach => boolean().withDefault(const Constant(false))();
  TextColumn get visibility => text().withDefault(
    const Constant('private'),
  )(); // 'public', 'private', 'friends'
  DateTimeColumn get birthday => dateTime().nullable()();
  IntColumn get height => integer().nullable()(); // in cm
  TextColumn get gender => text().nullable()(); // 'male', 'female', 'diverse'
  // From old code: store profile image path
  TextColumn get profileImagePath => text().nullable()();
}

// 2. AppSettings
class AppSettings extends Table with HybridId, MetaColumns {
  TextColumn get userId => text().references(Profiles, #id)();
  TextColumn get themeMode => text().withDefault(const Constant('system'))();
  TextColumn get unitSystem => text().withDefault(const Constant('metric'))();

  // From old code: daily goals (previously in SharedPreferences, better kept here for sync)
  IntColumn get targetCalories => integer().withDefault(const Constant(2500))();
  IntColumn get targetProtein => integer().withDefault(const Constant(180))();
  IntColumn get targetCarbs => integer().withDefault(const Constant(250))();
  IntColumn get targetFat => integer().withDefault(const Constant(80))();
  IntColumn get targetWater => integer().withDefault(const Constant(3000))();
  IntColumn get targetSteps => integer().withDefault(const Constant(8000))();

  /// Autonomy level for training ('off', 'suggest', 'automatic').
  TextColumn get trainingAutonomyLevel =>
      text().withDefault(const Constant('off'))();

  /// Autonomy level for nutrition ('off', 'suggest', 'automatic').
  TextColumn get nutritionAutonomyLevel =>
      text().withDefault(const Constant('suggest'))();

  /// User experience level ('beginner', 'intermediate', 'pro').
  TextColumn get experienceLevel => text().withDefault(const Constant('pro'))();
}

// 3. Exercises
/// Table definition for exercises.
class Exercises extends Table with HybridId, MetaColumns {
  TextColumn get createdBy =>
      text().nullable()(); // Nullable for system exercises
  TextColumn get categoryName => text().nullable()();
  TextColumn get imagePath => text().nullable()();

  TextColumn get musclesPrimary => text().nullable()(); // JSON String
  TextColumn get musclesSecondary =>
      text().nullable()(); // JSON string (carried over from old code)

  BoolColumn get isCustom => boolean().withDefault(const Constant(false))();
  TextColumn get source => text().withDefault(const Constant('user'))();

  IntColumn get usageCount => integer().withDefault(const Constant(0))();

  TextColumn get replacesExerciseId =>
      text().nullable().references(Exercises, #id)();

  // --- Catalog schema v2 -----------------------------------------------
  //
  // Every one of these is nullable on purpose. `reconcileSchema` can repair a
  // missing nullable or defaulted column on a device that skipped a version,
  // and cannot repair a NOT NULL column with no default. The catalog itself
  // still carries NULLs here (metadata.nullable_columns lists seven), and
  // user-created exercises carry NULLs permanently — so "unset" has to be a
  // representable state anyway.

  /// `active` | `deprecated` | `merged`. NULL on rows written before v2 and on
  /// user-created exercises; both are treated as active.
  TextColumn get status => text().nullable()();

  /// Target of a merge. The user-data rewrite lives in the importer, not here.
  TextColumn get mergedInto => text().nullable()();

  /// What the exercise *is*: strength, cardio, plyometric, mobility, stretch,
  /// balance. Drives which sets count towards volume and recovery.
  TextColumn get modality => text().nullable()();

  /// compound | isolation.
  TextColumn get mechanic => text().nullable()();

  /// push | pull | static. Derived upstream from [movementPattern]; NULL for
  /// the eight patterns that are honestly neither.
  TextColumn get forceVector => text().nullable()();

  TextColumn get movementPattern => text().nullable()();

  /// bilateral | unilateral | alternating.
  TextColumn get laterality => text().nullable()();

  /// beginner | intermediate | advanced.
  TextColumn get difficulty => text().nullable()();

  /// Shape of the log mask: weight_reps, bodyweight_reps, time, time_weight,
  /// distance_time, distance_only.
  TextColumn get trackingType => text().nullable()();

  /// What the logged number *means*: external, bodyweight, assisted, variable.
  /// `assisted` inverts progression — more kilos is easier.
  TextColumn get loadMode => text().nullable()();

  BoolColumn get supportsAddedWeight =>
      boolean().withDefault(const Constant(false))();

  /// The load-bearing implement, as opposed to the furniture in [setup].
  TextColumn get primaryEquipment => text().nullable()();

  /// Derived upstream from the primary muscles. Currently NULL for every row
  /// the build produces; nothing in the app may depend on it.
  TextColumn get bodyRegion => text().nullable()();
}

/// Muscle vocabulary shipped with the catalog: group -> muscle -> head.
///
/// This is the table that lets the anatomy live in the data repo instead of in
/// Dart. A vocabulary change used to be an app release; with this it is a data
/// release.
class Muscles extends Table {
  TextColumn get id => text()();
  TextColumn get parentId => text().nullable()();

  /// group | muscle | head.
  TextColumn get level => text()();

  /// The group this node resolves to. Statistics and recovery compute on this.
  TextColumn get groupId => text()();

  /// The group the pre-v2 app would have assigned. Differs deliberately for
  /// `serratus_anterior` and `hip_flexors`.
  TextColumn get legacyGroup => text().nullable()();

  /// JSON array of body-highlighter slugs. May be empty.
  TextColumn get bodySlugs => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}

class MuscleTranslations extends Table {
  TextColumn get muscleId => text()();
  TextColumn get languageCode => text()();
  TextColumn get name => text()();

  @override
  Set<Column> get primaryKey => {muscleId, languageCode};
}

@DataClassName('EquipmentEntry')
class Equipment extends Table {
  TextColumn get id => text()();
  TextColumn get kind => text()();

  @override
  Set<Column> get primaryKey => {id};
}

class EquipmentTranslations extends Table {
  TextColumn get equipmentId => text()();
  TextColumn get languageCode => text()();
  TextColumn get name => text()();

  @override
  Set<Column> get primaryKey => {equipmentId, languageCode};
}

/// Muscle assignments at whatever depth the annotation was confident about.
///
/// For `modality: stretch` rows, `primary` names the muscle being *stretched*,
/// not the one contracting — which is why stretches must not contribute to
/// volume or recovery.
class ExerciseMuscles extends Table {
  TextColumn get exerciseId => text()();
  TextColumn get muscleId => text()();

  /// primary | secondary.
  TextColumn get role => text()();

  /// Reserved; the catalog deliberately ships this unset.
  RealColumn get contribution => real().nullable()();

  @override
  Set<Column> get primaryKey => {exerciseId, muscleId};
}

@DataClassName('ExerciseEquipmentEntry')
class ExerciseEquipment extends Table {
  TextColumn get exerciseId => text()();
  TextColumn get equipmentId => text()();

  /// primary | setup. The split is what makes "what can I do in a hotel room"
  /// a query rather than a guess.
  TextColumn get kind => text()();

  @override
  Set<Column> get primaryKey => {exerciseId, equipmentId, kind};
}

/// `usage_tags`: warmup, activation, main_lift, accessory, conditioning,
/// finisher, cooldown, prehab. Multi-valued on purpose.
class ExerciseTags extends Table {
  TextColumn get exerciseId => text()();
  TextColumn get tag => text()();

  @override
  Set<Column> get primaryKey => {exerciseId, tag};
}

/// Language registry shipped with the catalog.
///
/// Named `CatalogLanguages` rather than `Languages` to keep it distinct from
/// the app's own UI locales, which are a different and smaller set.
class CatalogLanguages extends Table {
  TextColumn get code => text()();

  /// curated | assisted | machine | upstream.
  TextColumn get tier => text()();

  RealColumn get completeness => real().withDefault(const Constant(0))();

  /// Whether the data repo considers this language fit to show. The app reads
  /// this rather than second-guessing it from [completeness].
  BoolColumn get displayable => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {code};
}

/// The migration path for user data: old exercise id -> surviving id.
///
/// Deliberately carries no foreign keys. It is a historical register that may
/// name ids a partial catalog does not contain, and a failed foreign key here
/// would abort the whole import batch on a device. Referential integrity is
/// asserted in the contract test instead, where it is actionable.
class ExerciseAliases extends Table {
  TextColumn get oldId => text()();
  TextColumn get newId => text()();

  /// merged | renamed_id | split.
  TextColumn get reason => text().nullable()();
  TextColumn get sinceVersion => text().nullable()();

  @override
  Set<Column> get primaryKey => {oldId};
}

class ExerciseTranslations extends Table with HybridId, MetaColumns {
  TextColumn get exerciseId =>
      text().references(Exercises, #id, onDelete: KeyAction.cascade)();

  /// Any code the catalog ships. The catalog carries 22 languages; which of
  /// them are shown is decided by [CatalogLanguages.displayable].
  TextColumn get languageCode => text()();
  TextColumn get name => text()();
  TextColumn get description => text().nullable()();

  // --- Catalog schema v2, all nullable ---------------------------------

  /// JSON array. A step list rather than prose, so it can be rendered as steps.
  TextColumn get instructions => text().nullable()();
  TextColumn get cues => text().nullable()();
  TextColumn get commonMistakes => text().nullable()();

  /// JSON array of synonyms and common misspellings. Searched, never shown.
  TextColumn get searchTerms => text().nullable()();

  /// human | ai_reviewed | ai_raw | upstream_unreviewed.
  TextColumn get translationStatus => text().nullable()();
  TextColumn get sourceLang => text().nullable()();

  /// Per-translation licence provenance. wger licenses per translation, not
  /// per repo, so this cannot live on the exercise.
  TextColumn get license => text().nullable()();
  TextColumn get licenseAuthor => text().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {exerciseId, languageCode},
  ];
}

// 4. RoutineFolders & Routines
class RoutineFolders extends Table with HybridId, MetaColumns {
  TextColumn get name => text()();
  IntColumn get orderIndex => integer().withDefault(const Constant(0))();
}

class Routines extends Table with HybridId, MetaColumns {
  TextColumn get userId =>
      text().nullable()(); // Nullable for local use without login
  TextColumn get name => text()();
  BoolColumn get isPublic => boolean().withDefault(const Constant(false))();
  DateTimeColumn get lastUsedAt => dateTime().nullable()();
  TextColumn get folderId => text().nullable().references(
    RoutineFolders,
    #id,
    onDelete: KeyAction.setNull,
  )();
  IntColumn get sortOrder => integer().nullable()();
}

// 5. RoutineExercises
class RoutineExercises extends Table with HybridId, MetaColumns {
  TextColumn get progressionData => text().nullable()();
  TextColumn get routineId =>
      text().references(Routines, #id, onDelete: KeyAction.cascade)();
  TextColumn get exerciseId => text().references(Exercises, #id)();
  IntColumn get orderIndex => integer()();
  IntColumn get pauseSeconds => integer().nullable()();
  IntColumn get supersetGroup => integer().nullable()();
  TextColumn get notes => text().nullable()();
}

// 6. RoutineSetTemplates
class RoutineSetTemplates extends Table with HybridId, MetaColumns {
  TextColumn get routineExerciseId =>
      text().references(RoutineExercises, #id, onDelete: KeyAction.cascade)();
  TextColumn get setType => text().withDefault(
    const Constant('normal'),
  )(); // normal, warmup, dropset, failure
  TextColumn get targetReps =>
      text().nullable()(); // String because values like "8-12" are possible
  RealColumn get targetWeight => real().nullable()();
  IntColumn get targetRir => integer().nullable()();
  RealColumn get targetRpe => real().nullable()();
  IntColumn get targetRepMin => integer().nullable()();
  IntColumn get targetRepMax => integer().nullable()();
}

// 7. WorkoutLogs
/// Table definition for historical workout logs.
class WorkoutLogs extends Table with HybridId, MetaColumns {
  TextColumn get userId => text().nullable()();
  TextColumn get routineId => text().nullable().references(Routines, #id)();

  // From old code: routine name as fallback if the routine was deleted
  TextColumn get routineNameSnapshot => text().nullable()();

  DateTimeColumn get startTime => dateTime()();
  DateTimeColumn get endTime => dateTime().nullable()();
  TextColumn get status =>
      text().withDefault(const Constant('ongoing'))(); // ongoing, completed
  TextColumn get visibility => text().withDefault(const Constant('private'))();
  TextColumn get notes => text().nullable()();

  /// First photo of the session, relative to the application support
  /// directory. Its own column rather than part of [photoExtraPaths] so that
  /// everything showing a single picture reads a column instead of parsing
  /// JSON.
  TextColumn get photoPath => text().nullable()();
  TextColumn get photoThumbPath => text().nullable()();

  /// Photos two to four, as a JSON array of relative paths. Their previews are
  /// found by convention (`AppMediaStore.thumbPathFor`) rather than stored a
  /// second time.
  TextColumn get photoExtraPaths => text().nullable()();
}

// 8. SetLogs
class SetLogs extends Table with HybridId, MetaColumns {
  TextColumn get progressionData => text().nullable()();
  TextColumn get workoutLogId =>
      text().references(WorkoutLogs, #id, onDelete: KeyAction.cascade)();
  TextColumn get exerciseId => text().nullable().references(Exercises, #id)();

  // From old code: fallback name if exercise was deleted or not mapped
  TextColumn get exerciseNameSnapshot => text().nullable()();

  RealColumn get weight => real().nullable()();
  IntColumn get reps => integer().nullable()();
  RealColumn get rpe => real().nullable()();
  IntColumn get rir => integer().nullable()();
  // From old code: fields that were essential.
  TextColumn get setType => text().withDefault(const Constant('normal'))();
  IntColumn get restTimeSeconds => integer().nullable()();
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
  IntColumn get logOrder => integer().withDefault(const Constant(0))();

  /// Which exercise block of a live session this set belongs to.
  ///
  /// A running workout is reconstructed from these rows after the app is
  /// killed. Grouping them by exercise name cannot tell two entries of the
  /// same exercise apart and falls apart entirely once the order is off, so
  /// the block a set belongs to is written down rather than guessed.
  /// Null on rows written before this column existed; the restore falls back
  /// to the old name-based grouping for those.
  IntColumn get exerciseBlock => integer().nullable()();
  IntColumn get supersetGroup => integer().nullable()();
  RealColumn get distance => real().nullable()(); // For cardio in the set
  IntColumn get durationSeconds => integer().nullable()(); // For cardio/static
  TextColumn get notes => text().nullable()();

  /// Prescription origin ('none', 'routine', 'engine').
  TextColumn get prescriptionOrigin =>
      text().withDefault(const Constant('none'))();

  /// Prescribed minimum repetitions.
  IntColumn get prescribedRepMin => integer().nullable()();

  /// Prescribed maximum repetitions.
  IntColumn get prescribedRepMax => integer().nullable()();

  /// Prescribed target weight in kg.
  RealColumn get prescribedWeight => real().nullable()();

  /// Prescribed Reps in Reserve.
  IntColumn get prescribedRir => integer().nullable()();
  RealColumn get prescribedRpe => real().nullable()();

  /// Whether the prescription was overridden by the user.
  BoolColumn get prescriptionOverridden =>
      boolean().withDefault(const Constant(false))();

  /// Whether values were auto-filled from target template upon completion.
  BoolColumn get valuesAutoFilled =>
      boolean().withDefault(const Constant(false))();

  /// ID of the exercise for which this exercise was substituted, if any.
  TextColumn get substitutedForExerciseId => text().nullable()();

  /// Human-readable explanation of the progression rationale.
  TextColumn get progressionReason => text().nullable()();

  /// Version of the algorithm that produced the prescription.
  TextColumn get progressionAlgorithmVersion => text().nullable()();
}

// 9. CardioActivities (new in target schema)
class CardioActivities extends Table with HybridId, MetaColumns {
  TextColumn get workoutLogId =>
      text().references(WorkoutLogs, #id, onDelete: KeyAction.cascade)();
  TextColumn get type => text()(); // Run, Bike, etc.
  RealColumn get distance => real().nullable()();
  IntColumn get durationSeconds => integer().nullable()();
  IntColumn get kcal => integer().nullable()();
  TextColumn get source => text().nullable()(); // Manual, AppleHealth, etc.
}

// 10. CardioSamples (new in target schema)
class CardioSamples extends Table with HybridId, MetaColumns {
  TextColumn get cardioActivityId =>
      text().references(CardioActivities, #id, onDelete: KeyAction.cascade)();
  TextColumn get dataType => text()(); // HeartRate, Speed, Elevation
  TextColumn get dataJson => text()(); // JSON array of samples
}

// 11. Products (replaces parts of food_entries / FoodItem)
/// Table definition for food products.
class Products extends Table with HybridId, MetaColumns {
  TextColumn get barcode => text().unique()(); // Eindeutiger Identifier
  TextColumn get name => text()();
  TextColumn get nameDe => text().nullable()();
  TextColumn get nameEn => text().nullable()();
  TextColumn get brand => text().nullable()();

  // Nutrients per 100g/ml
  IntColumn get calories => integer()();
  RealColumn get protein => real()();
  RealColumn get carbs => real()();
  RealColumn get fat => real()();

  // Optional nutrients (carried over from old code)
  RealColumn get sugar => real().nullable()();
  RealColumn get fiber => real().nullable()();
  RealColumn get salt => real().nullable()();
  RealColumn get caffeine =>
      real().nullable()(); // Important for supplement logic
  RealColumn get caffeineMgPer100g =>
      real().named('caffeine_mg_per_100g').nullable()();
  TextColumn get ingredientsText => text().nullable()();
  TextColumn get ingredientsAnalysisTags => text().nullable()();
  TextColumn get additivesTags => text().nullable()();
  RealColumn get productQuantity => real().nullable()();
  TextColumn get productQuantityUnit => text().nullable()();
  BoolColumn get isFluid => boolean().withDefault(const Constant(false))();

  BoolColumn get isLiquid => boolean().withDefault(const Constant(false))();
  TextColumn get source =>
      text().withDefault(const Constant('user'))(); // off, user, base

  TextColumn get category => text().nullable()();

  IntColumn get usageCount => integer().withDefault(const Constant(0))();

  // Multi-Language Flat Columns (Version 23)
  TextColumn get nameFr => text().nullable()();
  TextColumn get categoryFr => text().nullable()();
  TextColumn get nameIt => text().nullable()();
  TextColumn get categoryIt => text().nullable()();
  TextColumn get nameJa => text().nullable()();
  TextColumn get categoryJa => text().nullable()();
  TextColumn get nameEs => text().nullable()();
  TextColumn get categoryEs => text().nullable()();
  TextColumn get nameNl => text().nullable()();
  TextColumn get categoryNl => text().nullable()();
  TextColumn get nameSv => text().nullable()();
  TextColumn get categorySv => text().nullable()();
}

// 12. NutritionLogs (replaces food_entries)
/// Table definition for nutrition consumption logs.
class OffProductsArchive extends Table with HybridId, MetaColumns {
  TextColumn get barcode => text()();
  TextColumn get productName => text()();
  TextColumn get brand => text().nullable()();

  // Nutrients per 100g/ml
  IntColumn get calories => integer()();
  RealColumn get protein => real()();
  RealColumn get carbs => real()();
  RealColumn get fat => real()();

  RealColumn get sugar => real().nullable()();
  RealColumn get fiber => real().nullable()();
  RealColumn get salt => real().nullable()();
  RealColumn get caffeine => real().nullable()();
  RealColumn get caffeineMgPer100g =>
      real().named('caffeine_mg_per_100g').nullable()();
  RealColumn get productQuantity => real().nullable()();
  TextColumn get productQuantityUnit => text().nullable()();
  BoolColumn get isFluid => boolean().withDefault(const Constant(false))();
  BoolColumn get isLiquid => boolean().withDefault(const Constant(false))();
  TextColumn get category => text().nullable()();

  TextColumn get contentHash => text()();
  TextColumn get source => text()();
  BoolColumn get hadUserOverride =>
      boolean().withDefault(const Constant(false))();
}

@TableIndex(name: 'idx_meal_entries_consumed_at', columns: {#consumedAt})
class MealEntries extends Table with HybridId, MetaColumns {
  TextColumn get userId => text().nullable()();
  DateTimeColumn get consumedAt => dateTime()();
  TextColumn get mealType => text()(); // Breakfast, Lunch, Dinner, Snack
  TextColumn get title => text().nullable()(); // e.g., "Hähnchen mit Reis"
  TextColumn get source =>
      text()(); // aiPhoto, aiVoice, aiText, barcode, manual, template
  TextColumn get photoPath =>
      text().nullable()(); // Relative to app support dir
  TextColumn get photoThumbPath => text().nullable()();
  TextColumn get voiceTranscript => text().nullable()();
  TextColumn get captureMeta => text()
      .nullable()(); // JSON: DepthScaleFacts, provider/model, extra photos
}

class IncompleteNutritionDays extends Table {
  TextColumn get day => text()();

  @override
  Set<Column> get primaryKey => {day};
}

@TableIndex(name: 'idx_nutrition_consumed_at', columns: {#consumedAt})
class NutritionLogs extends Table with HybridId, MetaColumns {
  TextColumn get userId => text().nullable()();
  TextColumn get productId => text().nullable().references(Products, #id)();

  // From old code: barcode as fallback for migration/sync
  TextColumn get legacyBarcode => text().nullable()();

  DateTimeColumn get consumedAt => dateTime()();
  RealColumn get amount => real()(); // In grams or ml
  TextColumn get mealType =>
      text().withDefault(const Constant('Snack'))(); // Breakfast, Lunch, etc.

  IntColumn get archiveLocalId =>
      integer().nullable().references(OffProductsArchive, #localId)();

  TextColumn get mealEntryId => text().nullable().references(
    MealEntries,
    #id,
    onDelete: KeyAction.setNull,
  )();
}

/// A manually logged macro snapshot that does not depend on a food catalog
/// entry. Nutrient values are stored either for the whole consumed amount
/// (`amount == null`) or per 100 g/ml (`amount != null`).
@TableIndex(name: 'idx_macro_entries_consumed_at', columns: {#consumedAt})
class MacroEntries extends Table with HybridId, MetaColumns {
  TextColumn get userId => text().nullable()();
  DateTimeColumn get consumedAt => dateTime()();
  TextColumn get mealType => text()();
  TextColumn get name => text().nullable()();
  TextColumn get mealEntryId => text().nullable().references(
    MealEntries,
    #id,
    onDelete: KeyAction.setNull,
  )();

  /// If present, nutrient fields are per 100 [amountUnit].
  RealColumn get amount => real().nullable()();
  TextColumn get amountUnit => text().nullable()(); // g | ml
  BoolColumn get isFluid => boolean().withDefault(const Constant(false))();

  RealColumn get calories => real()();
  RealColumn get protein => real()();
  RealColumn get carbs => real()();
  RealColumn get fat => real()();

  RealColumn get sugar => real().nullable()();
  RealColumn get fiber => real().nullable()();
  RealColumn get salt => real().nullable()();
  RealColumn get caffeine => real().nullable()();

  /// One of calories, protein, carbs, or fat. Keeps the calculated value
  /// identifiable when the entry is edited or reviewed later.
  TextColumn get calculatedNutrient => text()();
}

// 13. Supplements
class Supplements extends Table with HybridId, MetaColumns {
  TextColumn get code =>
      text().nullable().unique()(); // e.g., 'caffeine' for logic
  TextColumn get name => text()();
  RealColumn get dose => real()(); // Standard dose
  TextColumn get unit => text()(); // mg, g, ml, pill

  // From old code
  RealColumn get dailyGoal => real().nullable()();
  RealColumn get dailyLimit => real().nullable()();
  TextColumn get notes => text().nullable()();
  BoolColumn get isBuiltin => boolean().withDefault(const Constant(false))();
  BoolColumn get isTracked => boolean().withDefault(const Constant(true))();
  BoolColumn get isInOverview => boolean().withDefault(const Constant(true))();
  TextColumn get schedule => text().nullable()();
}

// 14. SupplementLogs
class SupplementLogs extends Table with HybridId, MetaColumns {
  TextColumn get supplementId =>
      text().references(Supplements, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get takenAt => dateTime()();
  RealColumn get amount => real()(); // Amount actually consumed
  TextColumn get unit => text().nullable()();

  // Links (carried over from old code for auto logic for coffee, etc.)
  TextColumn get sourceNutritionLogId => text().nullable().references(
    NutritionLogs,
    #id,
    onDelete: KeyAction.setNull,
  )();
  // Standalone drinks have no nutrition log. A timestamp is not an identity.
  TextColumn get sourceFluidLogId => text().nullable().references(
    FluidLogs,
    #id,
    onDelete: KeyAction.cascade,
  )();
}

// --- Addition: FluidLogs (missing from target schema, but essential for FluidEntry) ---
@TableIndex(name: 'idx_fluid_consumed_at', columns: {#consumedAt})
class FluidLogs extends Table with HybridId, MetaColumns {
  DateTimeColumn get consumedAt => dateTime()();
  IntColumn get amountMl => integer()();
  TextColumn get name => text()(); // "Water", "Coke", etc.

  // Macros for fluids (carried over from old code)
  IntColumn get kcal => integer().nullable()();
  RealColumn get sugarPer100ml => real().nullable()();
  RealColumn get carbsPer100ml => real().nullable()();
  RealColumn get caffeinePer100ml => real().nullable()();
  // Link to NutritionLogs if it was a logged drink
  TextColumn get linkedNutritionLogId => text().nullable().references(
    NutritionLogs,
    #id,
    onDelete: KeyAction.cascade,
  )();
  TextColumn get linkedMacroEntryId => text().nullable().references(
    MacroEntries,
    #id,
    onDelete: KeyAction.cascade,
  )();
}

// 15. Measurements
class Measurements extends Table with HybridId, MetaColumns {
  TextColumn get userId => text().nullable()();
  TextColumn get type => text()(); // weight, chest, etc.
  RealColumn get value => real()();
  TextColumn get unit => text()(); // kg, cm, % (carried over from old code)
  DateTimeColumn get date => dateTime()();

  // From old code: session concept (grouping measurements on the same day)
  // Resolve this by date here, but legacy_session_id helps with migration.
  IntColumn get legacySessionId => integer().nullable()();
}

// 16. Posts (Social)
class Posts extends Table with HybridId, MetaColumns {
  TextColumn get userId => text()();
  TextColumn get type => text()(); // workout_share, achievement
  TextColumn get referenceId => text().nullable()(); // Workout ID, etc.
  TextColumn get metadata => text().nullable()(); // JSON
  TextColumn get content => text().nullable()();
}

// 17. SocialInteractions
class SocialInteractions extends Table with HybridId, MetaColumns {
  TextColumn get postId =>
      text().references(Posts, #id, onDelete: KeyAction.cascade)();
  TextColumn get userId => text()();
  TextColumn get type => text()(); // like, comment
  TextColumn get content => text().nullable()(); // Kommentartext
}

class Meals extends Table with HybridId, MetaColumns {
  TextColumn get userId => text().nullable()(); // For future multi-user logic
  TextColumn get name => text()();
  TextColumn get notes => text().nullable()();
  IntColumn get servingCount => integer().nullable()();
  IntColumn get cookedWeightInGrams => integer().nullable()();
}

class MealItems extends Table with HybridId, MetaColumns {
  TextColumn get mealId =>
      text().references(Meals, #id, onDelete: KeyAction.cascade)();

  // Store either the barcode (legacy) or the product UUID.
  TextColumn get productBarcode => text().nullable()();
  TextColumn get productId => text().nullable().references(Products, #id)();

  IntColumn get quantityInGrams => integer()();
}

class FoodCategories extends Table {
  TextColumn get key => text()(); // z.B. "obst"
  TextColumn get nameDe => text().nullable()();
  TextColumn get nameEn => text().nullable()();
  TextColumn get emoji => text().nullable()();
  TextColumn get nameFr => text().nullable()();
  TextColumn get nameIt => text().nullable()();
  TextColumn get nameJa => text().nullable()();
  TextColumn get nameEs => text().nullable()();
  TextColumn get nameNl => text().nullable()();
  TextColumn get nameSv => text().nullable()();

  @override
  Set<Column> get primaryKey => {key};
}

class Favorites extends Table with MetaColumns {
  TextColumn get barcode => text()();
  // createdAt is now included via MetaColumns
  // updatedAt (modified_at) is now included
  // deletedAt is now included

  @override
  Set<Column> get primaryKey => {barcode};
}

// 18. DailyGoalsHistory (new for historical goals)
class DailyGoalsHistory extends Table with HybridId, MetaColumns {
  IntColumn get targetCalories => integer()();
  IntColumn get targetProtein => integer()();
  IntColumn get targetCarbs => integer()();
  IntColumn get targetFat => integer()();
  IntColumn get targetWater => integer()();
  IntColumn get targetSteps => integer().withDefault(const Constant(8000))();
  // createdAt serves here as the valid-from timestamp
}

// 19. SupplementSettingsHistory
class SupplementSettingsHistory extends Table with HybridId, MetaColumns {
  TextColumn get unit => text().nullable()();
  TextColumn get supplementId =>
      text().references(Supplements, #id, onDelete: KeyAction.cascade)();
  BoolColumn get isTracked => boolean().withDefault(const Constant(true))();
  RealColumn get dose => real()();
  RealColumn get dailyGoal => real().nullable()();
  RealColumn get dailyLimit => real().nullable()();
  TextColumn get schedule => text().nullable()();
  BoolColumn get isInOverview => boolean().withDefault(const Constant(true))();
  // createdAt serves as the valid-from timestamp
}

class HealthStepSegments extends Table with HybridId, MetaColumns {
  TextColumn get provider => text()();
  TextColumn get sourceId => text().nullable()();
  DateTimeColumn get startAt => dateTime()();
  DateTimeColumn get endAt => dateTime()();
  IntColumn get stepCount => integer()();
  TextColumn get externalKey => text().unique()();
}

// 20. WorkoutExerciseLogs
class WorkoutExerciseLogs extends Table with HybridId, MetaColumns {
  TextColumn get workoutLogId =>
      text().references(WorkoutLogs, #id, onDelete: KeyAction.cascade)();
  TextColumn get exerciseId => text().nullable().references(Exercises, #id)();
  TextColumn get exerciseNameSnapshot => text().nullable()();
  TextColumn get notes => text().nullable()();
  IntColumn get exerciseBlock => integer().nullable()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {workoutLogId, exerciseBlock},
  ];
}

/// User-authored pinned notes attached to a stable exercise identity. Kept
/// separate from catalog metadata so catalog refreshes cannot overwrite them.
class PinnedExerciseNotes extends Table with HybridId, MetaColumns {
  TextColumn get exerciseId =>
      text().unique().references(Exercises, #id, onDelete: KeyAction.cascade)();
  TextColumn get notes => text()();
}

// 21. UserFoodOverrides
class UserFoodOverrides extends Table with HybridId, MetaColumns {
  TextColumn get barcode => text().unique()();
  TextColumn get name => text()();
  TextColumn get brand => text().nullable()();
  IntColumn get calories => integer()();
  RealColumn get protein => real()();
  RealColumn get carbs => real()();
  RealColumn get fat => real()();
  RealColumn get sugar => real().nullable()();
  RealColumn get fiber => real().nullable()();
  RealColumn get salt => real().nullable()();
  RealColumn get caffeine => real().nullable()();
  RealColumn get caffeineMgPer100g =>
      real().named('caffeine_mg_per_100g').nullable()();
  TextColumn get ingredientsText => text().nullable()();
  TextColumn get ingredientsAnalysisTags => text().nullable()();
  TextColumn get additivesTags => text().nullable()();
  RealColumn get productQuantity => real().nullable()();
  TextColumn get productQuantityUnit => text().nullable()();
  BoolColumn get isFluid => boolean().withDefault(const Constant(false))();
  BoolColumn get isLiquid => boolean().withDefault(const Constant(false))();
  TextColumn get category => text().nullable()();
}

class UserFoodOverrideTranslations extends Table with HybridId, MetaColumns {
  TextColumn get userFoodOverrideId =>
      text().references(UserFoodOverrides, #id, onDelete: KeyAction.cascade)();
  TextColumn get languageCode => text()(); // 'en', 'de', 'ja', 'fr', 'it'
  TextColumn get name => text()();

  @override
  List<Set<Column>> get uniqueKeys => [
    {userFoodOverrideId, languageCode},
  ];
}

// 22. UserGoals
class UserGoals extends Table with HybridId, MetaColumns {
  TextColumn get userId => text().nullable()();
  TextColumn get area =>
      text().withDefault(const Constant('body_composition'))();
  TextColumn get preset => text()(); // 'loseWeight', 'gainWeight', 'maintainWeight', 'recomposition', 'custom'
  TextColumn get title => text()();
  TextColumn get reason => text().nullable()();
  TextColumn get status => text().withDefault(
    const Constant('active'),
  )(); // 'active', 'retired', 'superseded', 'draft'
  DateTimeColumn get startDate => dateTime()();
  TextColumn get trackingMode =>
      text().withDefault(const Constant('weeklyRate'))();
  TextColumn get baselineMeasurementId => text().nullable().references(
    Measurements,
    #id,
    onDelete: KeyAction.setNull,
  )();
  RealColumn get baselineValueKg => real().nullable()();
  DateTimeColumn get baselineDate => dateTime().nullable()();
  DateTimeColumn get targetDate => dateTime().nullable()();
  TextColumn get targetMetric =>
      text().nullable()(); // 'weight', 'body_fat', 'waist', etc.
  RealColumn get targetValue => real().nullable()();
  TextColumn get targetUnit =>
      text().nullable()(); // 'kg', 'lbs', '%', 'cm', 'in'
  RealColumn get desiredWeeklyRateKg => real().nullable()();
  BoolColumn get isNutritionDriver =>
      boolean().withDefault(const Constant(false))();
  TextColumn get predecessorGoalId =>
      text().nullable().references(UserGoals, #id)();
  DateTimeColumn get retiredAt => dateTime().nullable()();
}

// 23. GoalEvents
class GoalEvents extends Table with HybridId, MetaColumns {
  TextColumn get goalId =>
      text().references(UserGoals, #id, onDelete: KeyAction.cascade)();
  TextColumn get eventType =>
      text()(); // 'created', 'superseded', 'retired', 'resumed'
  TextColumn get actor => text().withDefault(
    const Constant('user'),
  )(); // 'user', 'user_accepted_recommendation', 'engine'
  DateTimeColumn get occurredAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get recommendationId => text().nullable()();
  TextColumn get reason => text().nullable()();
  TextColumn get algorithmVersion => text().nullable()();
}

// 24. GoalReviews
class GoalReviews extends Table with HybridId, MetaColumns {
  TextColumn get goalId =>
      text().references(UserGoals, #id, onDelete: KeyAction.cascade)();
  DateTimeColumn get windowStart => dateTime()();
  DateTimeColumn get windowEnd => dateTime()();
  TextColumn get status => text().withDefault(
    const Constant('pending'),
  )(); // 'pending', 'applied', 'deferred', 'dismissed', 'goal_changed'
  TextColumn get trajectoryStatus =>
      text().nullable()(); // 'on_track', 'slower', 'faster', 'calibrating'
  RealColumn get observedRateKgPerWeek => real().nullable()();
  TextColumn get confidenceLevel =>
      text().nullable()(); // 'high', 'moderate', 'low', 'uncalibrated'
  RealColumn get tdeeEstimate => real().nullable()();
  IntColumn get recommendedCalories => integer().nullable()();
  IntColumn get recommendedProtein => integer().nullable()();
  IntColumn get recommendedCarbs => integer().nullable()();
  IntColumn get recommendedFat => integer().nullable()();
  TextColumn get decision => text().nullable()();
  TextColumn get algorithmVersion => text()();
  TextColumn get explanation => text().nullable()();
  TextColumn get assessmentJson => text().nullable()();
}

/// A manually authored calendar. Only one row may be active at a time.
class TrainingPlans extends Table with HybridId, MetaColumns {
  TextColumn get name => text()();
  TextColumn get kind => text()(); // week, sequence
  IntColumn get lengthDays => integer()();
  BoolColumn get isActive => boolean().withDefault(const Constant(false))();
  DateTimeColumn get startedOn => dateTime().nullable()();
  DateTimeColumn get pausedOn => dateTime().nullable()();
  IntColumn get sequenceCursor => integer().withDefault(const Constant(0))();
  IntColumn get sequenceCycle => integer().withDefault(const Constant(0))();
}

/// Immutable authored content. A new edit appends a row instead of replacing it.
class TrainingPlanRevisions extends Table with HybridId, MetaColumns {
  TextColumn get planId => text().references(TrainingPlans, #id)();
  IntColumn get number => integer()();
  DateTimeColumn get effectiveOn => dateTime()();
  IntColumn get effectiveCycle => integer().nullable()();
  TextColumn get daysJson => text()();
}

/// Every activation has its own timeline; resetting never erases old cycles.
class TrainingPlanActivations extends Table with HybridId, MetaColumns {
  TextColumn get planId => text().references(TrainingPlans, #id)();
  DateTimeColumn get startedOn => dateTime()();
  DateTimeColumn get endedOn => dateTime().nullable()();
  IntColumn get initialCursor => integer().withDefault(const Constant(0))();
  IntColumn get initialCycle => integer().withDefault(const Constant(0))();
}

/// One resolution of a scheduled slot, including explicit skips and partials.
class TrainingPlanOccurrences extends Table with HybridId, MetaColumns {
  TextColumn get planId => text().references(TrainingPlans, #id)();
  TextColumn get activationId =>
      text().references(TrainingPlanActivations, #id)();
  TextColumn get revisionId => text().references(TrainingPlanRevisions, #id)();
  DateTimeColumn get scheduledOn => dateTime()();
  IntColumn get slotIndex => integer()();
  TextColumn get status => text()(); // ongoing, completed, partial, skipped
  TextColumn get workoutLogId => text().nullable().references(
    WorkoutLogs,
    #id,
    onDelete: KeyAction.setNull,
  )();
  TextColumn get routineSnapshotJson => text().nullable()();
  DateTimeColumn get resolvedAt => dateTime().nullable()();
}

/// Origin of a user's editable copy of a published training template.
class CuratedTemplateImports extends Table {
  TextColumn get templateId => text()();
  IntColumn get templateVersion => integer()();
  TextColumn get entityType => text()();
  TextColumn get entityId => text()();
  TextColumn get authorId => text()();
  DateTimeColumn get importedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {entityType, entityId};
}

@TableIndex(name: 'idx_wellbeing_occurred_at', columns: {#occurredAt})
class WellbeingEntries extends Table with HybridId, MetaColumns {
  TextColumn get kind => text()();
  TextColumn get symptom => text().nullable()();
  DateTimeColumn get occurredAt => dateTime()();
  TextColumn get timePrecision => text()();
  TextColumn get dayPart => text().nullable()();
  IntColumn get severity => integer().nullable()();
  IntColumn get value => integer().nullable()();
  TextColumn get status => text().nullable()();
  DateTimeColumn get endedAt => dateTime().nullable()();
  TextColumn get endPrecision => text().nullable()();
  IntColumn get durationMinutes => integer().nullable()();
  TextColumn get note => text().nullable()();
  BoolColumn get urgency => boolean().nullable()();
  BoolColumn get straining => boolean().nullable()();
}

@DriftDatabase(
  tables: [
    Profiles,
    AppSettings,
    Exercises,
    RoutineFolders,
    Routines,
    RoutineExercises,
    RoutineSetTemplates,
    WorkoutLogs,
    SetLogs,
    CardioActivities,
    CardioSamples,
    Products,
    IncompleteNutritionDays,
    NutritionLogs,
    MacroEntries,
    Supplements,
    SupplementLogs,
    FluidLogs, // Added
    Measurements,
    Posts,
    SocialInteractions,
    Meals,
    MealItems,
    FoodCategories,
    Favorites,
    DailyGoalsHistory,
    SupplementSettingsHistory,
    HealthStepSegments,
    WorkoutExerciseLogs,
    PinnedExerciseNotes,
    UserFoodOverrides,
    ExerciseTranslations,
    Muscles,
    MuscleTranslations,
    Equipment,
    EquipmentTranslations,
    ExerciseMuscles,
    ExerciseEquipment,
    ExerciseTags,
    CatalogLanguages,
    ExerciseAliases,
    UserFoodOverrideTranslations,
    OffProductsArchive, // Added
    MealEntries, // Added
    UserGoals,
    GoalEvents,
    GoalReviews,
    TrainingPlans,
    TrainingPlanRevisions,
    TrainingPlanActivations,
    TrainingPlanOccurrences,
    CuratedTemplateImports,
    WellbeingEntries,
  ],
)
/// The central Drift database class for the application.
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  /// Called before committing a restore while constraints are still disabled.
  Future<void> checkRestoredReferences() async {
    final broken = await customSelect(
      'SELECT "table", parent FROM pragma_foreign_key_check LIMIT 1',
    ).getSingleOrNull();
    if (broken != null) {
      throw StateError(
        'The restored database contains orphaned records in '
        '${broken.read<String>("table")} referencing ${broken.read<String>("parent")}.',
      );
    }
  }

  // The iCloud copy path imports old rows into an already migrated database.
  // Share the data migrations with onUpgrade so both upgrade paths agree.
  Future<void> backfillSupplementUnits() async {
    await customStatement(
      'UPDATE supplement_logs SET unit = (SELECT unit FROM supplements WHERE supplements.id = supplement_logs.supplement_id) WHERE unit IS NULL',
    );
    await customStatement(
      'UPDATE supplement_settings_history SET unit = (SELECT unit FROM supplements WHERE supplements.id = supplement_settings_history.supplement_id) WHERE unit IS NULL',
    );
  }

  Future<void> backfillCaffeineSources() async {
    // Older standalone drinks had no source key. Only infer one-to-one
    // matches with the same timestamp and calculated caffeine amount.
    await customStatement('''
            WITH candidates AS (
              SELECT l.id AS log_id, f.id AS fluid_id,
                     COUNT(*) OVER (PARTITION BY l.id) AS drinks,
                     COUNT(*) OVER (PARTITION BY f.id) AS doses
              FROM supplement_logs l
              JOIN supplements s ON s.id = l.supplement_id
              JOIN fluid_logs f ON f.consumed_at = l.taken_at
              WHERE s.code = 'caffeine' AND l.unit = 'mg' AND l.source_fluid_log_id IS NULL
                AND l.source_nutrition_log_id IS NULL
                AND f.linked_nutrition_log_id IS NULL
                AND f.linked_macro_entry_id IS NULL
                AND f.caffeine_per100ml > 0 AND l.amount > 0
                AND ABS(l.amount - f.caffeine_per100ml * f.amount_ml / 100.0) < 0.000001
            )
            UPDATE supplement_logs SET source_fluid_log_id = (
              SELECT fluid_id FROM candidates
              WHERE log_id = supplement_logs.id AND drinks = 1 AND doses = 1
            ) WHERE id IN (SELECT log_id FROM candidates WHERE drinks = 1 AND doses = 1)
          ''');
  }

  @override
  int get schemaVersion => 58;

  /// Adds whatever the file is missing compared to the generated tables.
  ///
  /// A drift migration only runs when `user_version` changes. While a feature
  /// is being built the same version number gets extended more than once, and a
  /// device that already recorded that version never sees the later additions.
  /// That is not hypothetical: it left `nutrition_logs.meal_entry_id` missing on
  /// an installed build, so every query touching that table threw and nothing
  /// could be logged at all — with a reinstall, and losing the diary, as the
  /// only way out.
  ///
  /// Runs on every open and does nothing when the schema already agrees. Only
  /// additive repairs: a missing table is created, a missing nullable or
  /// defaulted column is added. Anything else is reported and left alone, since
  /// guessing a value for an existing row is not this function's decision to
  /// make.
  Future<List<String>> reconcileSchema() async {
    final repaired = <String>[];
    final migrator = createMigrator();

    for (final table in allTables) {
      final name = table.actualTableName;
      final existing = await _columnsOf(this, name);

      if (existing.isEmpty) {
        await migrator.createTable(table);
        repaired.add('table $name');
        continue;
      }

      for (final column in table.$columns) {
        if (existing.contains(column.name)) continue;

        final canBeAdded =
            column.$nullable ||
            column.defaultValue != null ||
            column.clientDefault != null;
        if (!canBeAdded) {
          // A NOT NULL column with no default cannot be filled in for rows that
          // already exist; that needs a real migration, not a repair.
          debugPrint(
            '[AppDatabase] cannot repair $name.${column.name}: '
            'not nullable and has no default',
          );
          continue;
        }

        await migrator.addColumn(table, column);
        repaired.add('$name.${column.name}');
      }
    }

    if (repaired.isNotEmpty) {
      debugPrint('[AppDatabase] repaired schema: ${repaired.join(', ')}');
      // Indexes belong to the columns that were just restored.
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_meal_entries_consumed_at ON meal_entries (consumed_at);',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_nutrition_logs_meal_entry_id ON nutrition_logs (meal_entry_id);',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_macro_entries_consumed_at ON macro_entries (consumed_at);',
      );
      await customStatement(
        'CREATE UNIQUE INDEX IF NOT EXISTS idx_training_plan_active ON training_plans (is_active) WHERE is_active = 1;',
      );
      await customStatement(
        'CREATE UNIQUE INDEX IF NOT EXISTS idx_training_occurrence_slot ON training_plan_occurrences (activation_id, scheduled_on, slot_index);',
      );
    }
    return repaired;
  }

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (details) async {
      // Also enforce references for injected/test executors. The production
      // connection enables this pragma during setup, but database semantics
      // must not depend on how the executor was constructed.
      await customStatement('PRAGMA busy_timeout = 30000;');
      await customStatement('PRAGMA foreign_keys = ON;');
      // Keep derived search indexes correct for INSERT OR REPLACE deletes.
      await customStatement('PRAGMA recursive_triggers = ON;');
      await reconcileSchema();
      await customStatement('''
        CREATE TRIGGER IF NOT EXISTS curated_import_plan_deleted
        AFTER DELETE ON training_plans BEGIN
          DELETE FROM curated_template_imports
          WHERE entity_type = 'plan' AND entity_id = OLD.id;
        END
      ''');
      await customStatement('''
        CREATE TRIGGER IF NOT EXISTS curated_import_routine_deleted
        AFTER DELETE ON routines BEGIN
          DELETE FROM curated_template_imports
          WHERE entity_type = 'routine' AND entity_id = OLD.id;
        END
      ''');
      await _createAssistantSchema(this);
      await customStatement('''
            CREATE TABLE IF NOT EXISTS bls_food_alias_index (
              barcode TEXT NOT NULL,
              language_code TEXT NOT NULL,
              alias TEXT NOT NULL,
              normalized_alias TEXT NOT NULL,
              kind TEXT NOT NULL,
              method TEXT NOT NULL,
              match_scope TEXT NOT NULL,
              review_status TEXT NOT NULL,
              PRIMARY KEY (barcode, language_code, alias)
            )
          ''');
      await customStatement('''
            CREATE TABLE IF NOT EXISTS bls_food_alias_index_state (
              id INTEGER NOT NULL PRIMARY KEY CHECK (id = 1),
              catalog_version TEXT NOT NULL,
              alias_count INTEGER NOT NULL
            )
          ''');
      await customStatement(
        'CREATE INDEX IF NOT EXISTS bls_alias_lookup_idx ON bls_food_alias_index(language_code, normalized_alias)',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS bls_alias_normalized_lookup_idx ON bls_food_alias_index(normalized_alias, language_code)',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_supplement_history_latest '
        'ON supplement_settings_history (supplement_id, created_at DESC, local_id DESC)',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_supplement_logs_taken_at ON supplement_logs (taken_at)',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_supplement_logs_fluid ON supplement_logs (source_fluid_log_id)',
      );
      await FoodSearchIndex.ensure(this);
    },
    onCreate: (Migrator m) async {
      await m.createAll();
      await _createAssistantSchema(this);
      await customStatement(
        'CREATE UNIQUE INDEX IF NOT EXISTS idx_training_plan_active ON training_plans (is_active) WHERE is_active = 1;',
      );
      await customStatement(
        'CREATE UNIQUE INDEX IF NOT EXISTS idx_training_occurrence_slot ON training_plan_occurrences (activation_id, scheduled_on, slot_index);',
      );
      await _createSleepPersistenceSchema(this);
      await customStatement('''
          CREATE TABLE IF NOT EXISTS health_export_records (
            local_id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
            id TEXT NOT NULL UNIQUE,
            platform TEXT NOT NULL,
            domain TEXT NOT NULL,
            idempotency_key TEXT NOT NULL,
            exported_at INTEGER NOT NULL,
            UNIQUE(platform, domain, idempotency_key)
          )
        ''');
      await customStatement('''
          CREATE TABLE IF NOT EXISTS health_import_records (
            platform TEXT NOT NULL,
            domain TEXT NOT NULL,
            external_record_id TEXT NOT NULL,
            local_measurement_id INTEGER NOT NULL,
            last_modified_at INTEGER NULL,
            payload_fingerprint TEXT NOT NULL,
            PRIMARY KEY (platform, domain, external_record_id),
            FOREIGN KEY (local_measurement_id) REFERENCES measurements(local_id) ON DELETE CASCADE
          )
        ''');
      await _createHealthNutritionImportTable();
      await customStatement('''
          CREATE TABLE IF NOT EXISTS health_export_identities (
            platform TEXT NOT NULL,
            domain TEXT NOT NULL,
            source_key TEXT NOT NULL,
            external_id TEXT NOT NULL,
            revision INTEGER NOT NULL DEFAULT -1,
            payload_fingerprint TEXT NULL,
            is_legacy INTEGER NOT NULL DEFAULT 0,
            exported_at INTEGER NULL,
            PRIMARY KEY (platform, domain, source_key),
            UNIQUE(platform, domain, external_id)
          )
        ''');
      await _createPulsePersistenceSchema(this);
      await _createHrvPersistenceSchema(this);
      await customStatement(
        'CREATE INDEX IF NOT EXISTS exercises_usage_count_idx ON exercises (usage_count);',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS products_usage_count_idx ON products (usage_count);',
      );
      await customStatement(
        'CREATE UNIQUE INDEX IF NOT EXISTS idx_archive_content_hash ON off_products_archive (content_hash);',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_archive_barcode ON off_products_archive (barcode);',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_meal_entries_consumed_at ON meal_entries (consumed_at);',
      );
      await customStatement(
        'CREATE INDEX IF NOT EXISTS idx_nutrition_logs_meal_entry_id ON nutrition_logs (meal_entry_id);',
      );
      await customStatement(
        'CREATE UNIQUE INDEX IF NOT EXISTS idx_goal_reviews_window ON goal_reviews (goal_id, window_start, window_end);',
      );
    },
    onUpgrade: (Migrator m, int from, int to) async {
      try {
        if (from < 53 &&
            !await _tableExists(this, curatedTemplateImports.actualTableName)) {
          await m.createTable(curatedTemplateImports);
        }
        if (from < 44) await _createHealthNutritionImportTable();
        if (from < 42) await _createAssistantSchema(this);
        if (from < 39) {
          final cols = await _columnsOf(this, meals.actualTableName);
          if (!cols.contains('serving_count')) {
            await m.addColumn(meals, meals.servingCount);
          }

          if (!cols.contains('cooked_weight_in_grams')) {
            await m.addColumn(meals, meals.cookedWeightInGrams);
          }
        }
        if (from < 38) {
          await customStatement('''
                CREATE TABLE IF NOT EXISTS health_export_identities (
                  platform TEXT NOT NULL,
                  domain TEXT NOT NULL,
                  source_key TEXT NOT NULL,
                  external_id TEXT NOT NULL,
                  revision INTEGER NOT NULL DEFAULT -1,
                  payload_fingerprint TEXT NULL,
                  is_legacy INTEGER NOT NULL DEFAULT 0,
                  exported_at INTEGER NULL,
                  PRIMARY KEY (platform, domain, source_key),
                  UNIQUE(platform, domain, external_id)
                )
              ''');
        }
        if (from < 37) {
          await customStatement('''
                CREATE TABLE IF NOT EXISTS health_import_records (
                  platform TEXT NOT NULL,
                  domain TEXT NOT NULL,
                  external_record_id TEXT NOT NULL,
                  local_measurement_id INTEGER NOT NULL,
                  last_modified_at INTEGER NULL,
                  payload_fingerprint TEXT NOT NULL,
                  PRIMARY KEY (platform, domain, external_record_id),
                  FOREIGN KEY (local_measurement_id) REFERENCES measurements(local_id) ON DELETE CASCADE
                )
              ''');
        }
        if (from < 36) {
          final cols = await _columnsOf(this, routines.actualTableName);
          if (!cols.contains('last_used_at')) {
            await m.addColumn(routines, routines.lastUsedAt);
          }
        }
        if (from < 35) {
          if (!await _tableExists(this, trainingPlans.actualTableName)) {
            await m.createTable(trainingPlans);
          }
          if (!await _tableExists(
            this,
            trainingPlanRevisions.actualTableName,
          )) {
            await m.createTable(trainingPlanRevisions);
          }
          if (!await _tableExists(
            this,
            trainingPlanActivations.actualTableName,
          )) {
            await m.createTable(trainingPlanActivations);
          }
          if (!await _tableExists(
            this,
            trainingPlanOccurrences.actualTableName,
          )) {
            await m.createTable(trainingPlanOccurrences);
          }
          await customStatement(
            'CREATE UNIQUE INDEX IF NOT EXISTS idx_training_plan_active ON training_plans (is_active) WHERE is_active = 1;',
          );
          await customStatement(
            'CREATE UNIQUE INDEX IF NOT EXISTS idx_training_occurrence_slot ON training_plan_occurrences (activation_id, scheduled_on, slot_index);',
          );
        }
        if (from < 2) {
          await m.createTable(favorites);
          // Important: add the missing column.
          await m.addColumn(products, products.category);
        }
        // Migration V2 -> V3 (sync columns & RIR)
        if (from < 3) {
          // Add RIR to SetLogs
          await m.addColumn(setLogs, setLogs.rir);

          // Make favorites syncable (add missing columns)
          // MetaColumns adds: createdAt, updatedAt, deletedAt
          // Favorites already had barcode and createdAt manually before.
          // Only updatedAt and deletedAt need to be added.
          await m.addColumn(favorites, favorites.updatedAt);
          await m.addColumn(favorites, favorites.deletedAt);
        }
        if (from < 4) {
          await m.addColumn(profiles, profiles.birthday);
        }
        if (from < 5) {
          await m.addColumn(profiles, profiles.height);
          await m.addColumn(profiles, profiles.gender);
        }
        if (from < 6) {
          await m.createTable(dailyGoalsHistory);
        }
        if (from < 7) {
          await m.addColumn(supplements, supplements.isTracked);
          await m.createTable(supplementSettingsHistory);
        }
        if (from < 8) {
          await customStatement(
            'ALTER TABLE app_settings ADD COLUMN target_steps INTEGER NOT NULL DEFAULT 8000',
          );
          await customStatement(
            'ALTER TABLE daily_goals_history ADD COLUMN target_steps INTEGER NOT NULL DEFAULT 8000',
          );
          await customStatement('''
          CREATE TABLE IF NOT EXISTS health_step_segments (
            local_id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
            id TEXT NOT NULL UNIQUE,
            created_at INTEGER NOT NULL DEFAULT (strftime('%s', 'now')),
            updated_at INTEGER NOT NULL DEFAULT (strftime('%s', 'now')),
            deleted_at INTEGER NULL,
            provider TEXT NOT NULL,
            source_id TEXT NULL,
            start_at INTEGER NOT NULL,
            end_at INTEGER NOT NULL,
            step_count INTEGER NOT NULL,
            external_key TEXT NOT NULL UNIQUE
          )
        ''');
        }
        if (from < 9) {
          await _createSleepPersistenceSchema(this);
        }
        if (from >= 9 && from < 10) {
          await customStatement(
            'ALTER TABLE sleep_nightly_analyses ADD COLUMN interruptions_count INTEGER NULL',
          );
          await customStatement(
            'ALTER TABLE sleep_nightly_analyses ADD COLUMN interruptions_wake_minutes INTEGER NULL',
          );
        }
        if (from >= 10 && from < 11) {
          await customStatement(
            'ALTER TABLE sleep_nightly_analyses ADD COLUMN score_completeness REAL NULL',
          );
          await customStatement(
            'ALTER TABLE sleep_nightly_analyses ADD COLUMN regularity_sri REAL NULL',
          );
          await customStatement(
            'ALTER TABLE sleep_nightly_analyses ADD COLUMN regularity_valid_days INTEGER NULL',
          );
          await customStatement(
            'ALTER TABLE sleep_nightly_analyses ADD COLUMN regularity_is_stable INTEGER NULL',
          );
        }
        if (from < 12) {
          await customStatement('''
          CREATE TABLE IF NOT EXISTS health_export_records (
            local_id INTEGER NOT NULL PRIMARY KEY AUTOINCREMENT,
            id TEXT NOT NULL UNIQUE,
            platform TEXT NOT NULL,
            domain TEXT NOT NULL,
            idempotency_key TEXT NOT NULL,
            exported_at INTEGER NOT NULL,
            UNIQUE(platform, domain, idempotency_key)
          )
        ''');
        }
        if (from < 13) {
          await _createPulsePersistenceSchema(this);
        }
        if (from < 14) {
          await customStatement(
            'ALTER TABLE products ADD COLUMN name_de TEXT NULL',
          );
          await customStatement(
            'ALTER TABLE products ADD COLUMN name_en TEXT NULL',
          );
          // Back-fill: copy existing name into name_de for base products
          // so they have a value until the next re-import.
          await customStatement(
            "UPDATE products SET name_de = name WHERE source = 'base'",
          );
        }
        if (from < 15) {
          await m.addColumn(exercises, exercises.usageCount);
          await m.addColumn(products, products.usageCount);
          await customStatement(
            'CREATE INDEX IF NOT EXISTS exercises_usage_count_idx ON exercises (usage_count);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS products_usage_count_idx ON products (usage_count);',
          );
        }
        if (from < 16) {
          // Defensive migration: Check if columns exist before adding them.
          final productsColumns = await customSelect(
            'PRAGMA table_info(products)',
          ).get();
          final names = productsColumns
              .map((c) => c.read<String>('name'))
              .toSet();

          if (!names.contains('caffeine_mg_per_100g')) {
            await m.addColumn(products, products.caffeineMgPer100g);
          }
          if (!names.contains('ingredients_text')) {
            await m.addColumn(products, products.ingredientsText);
          }
          if (!names.contains('ingredients_analysis_tags')) {
            await m.addColumn(products, products.ingredientsAnalysisTags);
          }
          if (!names.contains('additives_tags')) {
            await m.addColumn(products, products.additivesTags);
          }
          if (!names.contains('product_quantity')) {
            await m.addColumn(products, products.productQuantity);
          }
          if (!names.contains('product_quantity_unit')) {
            await m.addColumn(products, products.productQuantityUnit);
          }
          if (!names.contains('is_fluid')) {
            await m.addColumn(products, products.isFluid);
          }
        }
        if (from < 17) {
          await m.addColumn(fluidLogs, fluidLogs.carbsPer100ml);
        }
        if (from < 18) {
          await m.addColumn(routineExercises, routineExercises.notes);
          await m.createTable(workoutExerciseLogs);
        }
        if (from < 19) {
          // Defensive migration for auto-restored databases
          final columns = await customSelect(
            'PRAGMA table_info(sleep_nightly_analyses)',
          ).get();
          final names = columns.map((c) => c.read<String>('name')).toSet();

          if (!names.contains('score_breakdown_json')) {
            await customStatement(
              'ALTER TABLE sleep_nightly_analyses ADD COLUMN score_breakdown_json TEXT NULL',
            );
          }
        }
        if (from < 20) {
          // Defensive migration for auto-restored databases / existing installs at v19
          final columns = await customSelect(
            'PRAGMA table_info(sleep_nightly_analyses)',
          ).get();
          final names = columns.map((c) => c.read<String>('name')).toSet();

          if (!names.contains('score_breakdown_json')) {
            await customStatement(
              'ALTER TABLE sleep_nightly_analyses ADD COLUMN score_breakdown_json TEXT NULL',
            );
          }
        }
        if (from < 21) {
          await m.createTable(userFoodOverrides);
        }
        if (from < 22) {
          await m.addColumn(exercises, exercises.replacesExerciseId);
          await customStatement(
            "UPDATE exercises SET source = 'wger' WHERE source = 'base'",
          );
        }
        if (from < 23) {
          // 1. Create translation tables
          await m.createTable(exerciseTranslations);
          await m.createTable(userFoodOverrideTranslations);

          // 2. Backfill exercise translations
          await customStatement('''
              INSERT INTO exercise_translations (id, created_at, updated_at, exercise_id, language_code, name, description)
              SELECT lower(hex(randomblob(16))), strftime('%s','now')*1000, strftime('%s','now')*1000, id, 'de', name_de, description_de
              FROM exercises WHERE name_de IS NOT NULL AND name_de != '';
            ''');
          await customStatement('''
              INSERT INTO exercise_translations (id, created_at, updated_at, exercise_id, language_code, name, description)
              SELECT lower(hex(randomblob(16))), strftime('%s','now')*1000, strftime('%s','now')*1000, id, 'en', name_en, description_en
              FROM exercises WHERE name_en IS NOT NULL AND name_en != '';
            ''');

          // 3. Backfill user food override translations
          await customStatement('''
              INSERT INTO user_food_override_translations (id, created_at, updated_at, user_food_override_id, language_code, name)
              SELECT lower(hex(randomblob(16))), strftime('%s','now')*1000, strftime('%s','now')*1000, id, 'de', name_de
              FROM user_food_overrides WHERE name_de IS NOT NULL AND name_de != '';
            ''');
          await customStatement('''
              INSERT INTO user_food_override_translations (id, created_at, updated_at, user_food_override_id, language_code, name)
              SELECT lower(hex(randomblob(16))), strftime('%s','now')*1000, strftime('%s','now')*1000, id, 'en', name_en
              FROM user_food_overrides WHERE name_en IS NOT NULL AND name_en != '';
            ''');

          // 4. Alter products (base foods) and food_categories tables to add the flat columns
          await m.addColumn(products, products.nameFr);
          await m.addColumn(products, products.categoryFr);
          await m.addColumn(products, products.nameIt);
          await m.addColumn(products, products.categoryIt);
          await m.addColumn(products, products.nameJa);
          await m.addColumn(products, products.categoryJa);

          await m.addColumn(foodCategories, foodCategories.nameFr);
          await m.addColumn(foodCategories, foodCategories.nameIt);
          await m.addColumn(foodCategories, foodCategories.nameJa);

          // 5. Drop legacy columns
          await customStatement('ALTER TABLE exercises DROP COLUMN name_de;');
          await customStatement('ALTER TABLE exercises DROP COLUMN name_en;');
          await customStatement(
            'ALTER TABLE exercises DROP COLUMN description_de;',
          );
          await customStatement(
            'ALTER TABLE exercises DROP COLUMN description_en;',
          );

          await customStatement(
            'ALTER TABLE user_food_overrides DROP COLUMN name_de;',
          );
          await customStatement(
            'ALTER TABLE user_food_overrides DROP COLUMN name_en;',
          );
        }
        if (from < 24) {
          // Phase 1: CREATE new table
          await m.createTable(offProductsArchive);

          // Phase 2: ADD new column to NutritionLogs
          await m.addColumn(nutritionLogs, nutritionLogs.archiveLocalId);

          // Phase 3: BACKFILL archive from existing Products + NutritionLogs
          final productsToArchive = await customSelect('''
              SELECT DISTINCT p.* FROM products p
              WHERE p.barcode IN (SELECT DISTINCT legacy_barcode FROM nutrition_logs WHERE legacy_barcode IS NOT NULL AND legacy_barcode != '')
                 OR p.id IN (SELECT DISTINCT product_id FROM nutrition_logs WHERE product_id IS NOT NULL)
            ''').get();

          final overridesRows = await customSelect(
            'SELECT * FROM user_food_overrides',
          ).get();
          final overridesMap = {
            for (final row in overridesRows) row.read<String>('barcode'): row,
          };

          final productIdToHash = <String, String>{};
          final barcodeToHash = <String, String>{};

          for (final row in productsToArchive) {
            final id = row.read<String>('id');
            final barcode = row.read<String>('barcode');
            final pName = row.read<String>('name');
            final pBrand = row.read<String?>('brand');
            final pCalories = row.read<int>('calories');
            final pProtein = row.read<double>('protein');
            final pCarbs = row.read<double>('carbs');
            final pFat = row.read<double>('fat');
            final pSugar = row.read<double?>('sugar');
            final pFiber = row.read<double?>('fiber');
            final pSalt = row.read<double?>('salt');
            final pCaffeine = row.read<double?>('caffeine');
            final pCaffeineMgPer100g = row.read<double?>(
              'caffeine_mg_per_100g',
            );
            final pProductQuantity = row.read<double?>('product_quantity');
            final pProductQuantityUnit = row.read<String?>(
              'product_quantity_unit',
            );
            final pIsFluid = row.read<bool>('is_fluid');
            final pIsLiquid = row.read<bool>('is_liquid');
            final pSource = row.read<String>('source');
            final pCategory = row.read<String?>('category');

            final o = overridesMap[barcode];
            final hadOverride = o != null;

            final name = o?.read<String>('name') ?? pName;
            final brand = o?.read<String?>('brand') ?? pBrand;
            final calories = o?.read<int>('calories') ?? pCalories;
            final protein = o?.read<double>('protein') ?? pProtein;
            final carbs = o?.read<double>('carbs') ?? pCarbs;
            final fat = o?.read<double>('fat') ?? pFat;
            final sugar = o?.read<double?>('sugar') ?? pSugar;
            final fiber = o?.read<double?>('fiber') ?? pFiber;
            final salt = o?.read<double?>('salt') ?? pSalt;
            final caffeine = o?.read<double?>('caffeine') ?? pCaffeine;
            final caffeineMgPer100g =
                o?.read<double?>('caffeine_mg_per_100g') ?? pCaffeineMgPer100g;
            final productQuantity =
                o?.read<double?>('product_quantity') ?? pProductQuantity;
            final productQuantityUnit =
                o?.read<String?>('product_quantity_unit') ??
                pProductQuantityUnit;
            final isFluid = o?.read<bool>('is_fluid') ?? pIsFluid;
            final isLiquid = o?.read<bool>('is_liquid') ?? pIsLiquid;
            final category = o?.read<String?>('category') ?? pCategory;

            final contentHash = calculateProductContentHash(
              barcode: barcode,
              name: name,
              brand: brand,
              calories: calories,
              protein: protein,
              carbs: carbs,
              fat: fat,
              sugar: sugar,
              fiber: fiber,
              salt: salt,
              caffeine: caffeine,
              caffeineMgPer100g: caffeineMgPer100g,
              productQuantity: productQuantity,
              productQuantityUnit: productQuantityUnit,
              isFluid: isFluid,
              isLiquid: isLiquid,
              hadUserOverride: hadOverride,
            );

            productIdToHash[id] = contentHash;
            barcodeToHash[barcode] = contentHash;

            await customStatement(
              '''
                INSERT OR IGNORE INTO off_products_archive (
                  id, barcode, product_name, brand, calories, protein, carbs, fat,
                  sugar, fiber, salt, caffeine, caffeine_mg_per_100g, product_quantity, product_quantity_unit,
                  is_fluid, is_liquid, category, content_hash, source, had_user_override, created_at, updated_at
                ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
              ''',
              [
                const Uuid().v4(),
                barcode,
                name,
                brand,
                calories,
                protein,
                carbs,
                fat,
                sugar,
                fiber,
                salt,
                caffeine,
                caffeineMgPer100g,
                productQuantity,
                productQuantityUnit,
                isFluid ? 1 : 0,
                isLiquid ? 1 : 0,
                category,
                contentHash,
                pSource,
                hadOverride ? 1 : 0,
                DateTime.now().millisecondsSinceEpoch,
                DateTime.now().millisecondsSinceEpoch,
              ],
            );
          }

          final archiveRows = await customSelect(
            'SELECT local_id, content_hash FROM off_products_archive',
          ).get();
          final hashToLocalId = {
            for (final row in archiveRows)
              row.read<String>('content_hash'): row.read<int>('local_id'),
          };

          final logs = await customSelect(
            'SELECT local_id, product_id, legacy_barcode FROM nutrition_logs',
          ).get();
          for (final log in logs) {
            final logLocalId = log.read<int>('local_id');
            final productId = log.read<String?>('product_id');
            final legacyBarcode = log.read<String?>('legacy_barcode');

            String? matchedHash;
            if (productId != null) {
              matchedHash = productIdToHash[productId];
            }
            if (matchedHash == null && legacyBarcode != null) {
              matchedHash = barcodeToHash[legacyBarcode];
            }

            if (matchedHash != null) {
              final archiveLocalId = hashToLocalId[matchedHash];
              if (archiveLocalId != null) {
                await customStatement(
                  'UPDATE nutrition_logs SET archive_local_id = ? WHERE local_id = ?',
                  [archiveLocalId, logLocalId],
                );
              }
            }
          }

          // Phase 4: CREATE indexes
          await customStatement(
            'CREATE UNIQUE INDEX IF NOT EXISTS idx_archive_content_hash ON off_products_archive (content_hash);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_archive_barcode ON off_products_archive (barcode);',
          );
        }
        if (from < 25) {
          // Guarded rather than plain: a run that got as far as the table and
          // then failed would otherwise throw "table already exists" on every
          // later attempt, and the upgrade could never complete.
          if (!await _tableExists(this, mealEntries.actualTableName)) {
            await m.createTable(mealEntries);
          }
          if (!await _columnExists(
            this,
            nutritionLogs.actualTableName,
            'meal_entry_id',
          )) {
            await m.addColumn(nutritionLogs, nutritionLogs.mealEntryId);
          }
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_meal_entries_consumed_at ON meal_entries (consumed_at);',
          );
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_nutrition_logs_meal_entry_id ON nutrition_logs (meal_entry_id);',
          );
        }
        if (from < 26) {
          await m.addColumn(workoutLogs, workoutLogs.photoPath);
          await m.addColumn(workoutLogs, workoutLogs.photoThumbPath);
          await m.addColumn(workoutLogs, workoutLogs.photoExtraPaths);
        }
        if (from < 28) {
          // Catalog schema v2. Written out rather than left to
          // reconcileSchema so the upgrade is explicit and traceable in
          // telemetry; reconcileSchema still covers devices that recorded
          // 28 before all of this landed.
          for (final column in [
            exercises.status,
            exercises.mergedInto,
            exercises.modality,
            exercises.mechanic,
            exercises.forceVector,
            exercises.movementPattern,
            exercises.laterality,
            exercises.difficulty,
            exercises.trackingType,
            exercises.loadMode,
            exercises.supportsAddedWeight,
            exercises.primaryEquipment,
            exercises.bodyRegion,
          ]) {
            await m.addColumn(exercises, column);
          }
          for (final column in [
            exerciseTranslations.instructions,
            exerciseTranslations.cues,
            exerciseTranslations.commonMistakes,
            exerciseTranslations.searchTerms,
            exerciseTranslations.translationStatus,
            exerciseTranslations.sourceLang,
            exerciseTranslations.license,
            exerciseTranslations.licenseAuthor,
          ]) {
            await m.addColumn(exerciseTranslations, column);
          }
          await m.createTable(muscles);
          await m.createTable(muscleTranslations);
          await m.createTable(equipment);
          await m.createTable(equipmentTranslations);
          await m.createTable(exerciseMuscles);
          await m.createTable(exerciseEquipment);
          await m.createTable(exerciseTags);
          await m.createTable(catalogLanguages);
          await m.createTable(exerciseAliases);
        }
        if (from < 29) {
          if (!await _columnExists(
            this,
            routineExercises.actualTableName,
            'superset_group',
          )) {
            await m.addColumn(routineExercises, routineExercises.supersetGroup);
          }
          if (!await _columnExists(
            this,
            setLogs.actualTableName,
            'superset_group',
          )) {
            await m.addColumn(setLogs, setLogs.supersetGroup);
          }
        }
        if (from < 30) {
          Future<void> addColIfNotExists(
            TableInfo table,
            GeneratedColumn column,
          ) async {
            if (!await _columnExists(
              this,
              table.actualTableName,
              column.name,
            )) {
              await m.addColumn(table, column);
            }
          }

          // 1. AppSettings: Add autonomy levels & experience level
          await addColIfNotExists(
            appSettings,
            appSettings.trainingAutonomyLevel,
          );
          await addColIfNotExists(
            appSettings,
            appSettings.nutritionAutonomyLevel,
          );
          await addColIfNotExists(appSettings, appSettings.experienceLevel);

          // 2. RoutineSetTemplates: Add targetRepMin and targetRepMax
          await addColIfNotExists(
            routineSetTemplates,
            routineSetTemplates.targetRepMin,
          );
          await addColIfNotExists(
            routineSetTemplates,
            routineSetTemplates.targetRepMax,
          );

          // 3. SetLogs: Add 10 prescription columns
          await addColIfNotExists(setLogs, setLogs.prescriptionOrigin);
          await addColIfNotExists(setLogs, setLogs.prescribedRepMin);
          await addColIfNotExists(setLogs, setLogs.prescribedRepMax);
          await addColIfNotExists(setLogs, setLogs.prescribedWeight);
          await addColIfNotExists(setLogs, setLogs.prescribedRir);
          await addColIfNotExists(setLogs, setLogs.prescriptionOverridden);
          await addColIfNotExists(setLogs, setLogs.valuesAutoFilled);
          await addColIfNotExists(setLogs, setLogs.substitutedForExerciseId);
          await addColIfNotExists(setLogs, setLogs.progressionReason);
          await addColIfNotExists(setLogs, setLogs.progressionAlgorithmVersion);

          // 4. Backfill SetLogs.prescription_origin = 'none' where null
          await customStatement('''
                UPDATE set_logs SET prescription_origin = 'none'
                WHERE prescription_origin IS NULL;
              ''');

          // 5. Backfill RoutineSetTemplates.target_rep_min/max from target_reps
          final templates = await customSelect(
            'SELECT local_id, target_reps FROM routine_set_templates WHERE target_reps IS NOT NULL',
          ).get();
          for (final row in templates) {
            final localId = row.read<int>('local_id');
            final targetReps = row.read<String?>('target_reps');
            final parsed = parseRepRange(targetReps);
            if (parsed != null) {
              await customStatement(
                'UPDATE routine_set_templates SET target_rep_min = ?, target_rep_max = ? WHERE local_id = ?',
                [parsed.min, parsed.max, localId],
              );
            }
          }
        }
        if (from < 31) {
          if (!await _columnExists(
            this,
            routineExercises.actualTableName,
            'progression_data',
          )) {
            await m.addColumn(
              routineExercises,
              routineExercises.progressionData,
            );
          }
          if (!await _columnExists(
            this,
            setLogs.actualTableName,
            'progression_data',
          )) {
            await m.addColumn(setLogs, setLogs.progressionData);
          }
        }
        if (from < 34) {
          // Released v1.4.x and some development v32/v33 databases may
          // have none, some, or all goal tables. Always establish the
          // complete base schema before cleanup, indexes, or columns.
          if (!await _tableExists(this, userGoals.actualTableName)) {
            await m.createTable(userGoals);
          }
          if (!await _tableExists(this, goalEvents.actualTableName)) {
            await m.createTable(goalEvents);
          }
          if (!await _tableExists(this, goalReviews.actualTableName)) {
            await m.createTable(goalReviews);
          }
        }
        if (from < 32) {
          // Keep the newest row if a development build managed to create
          // duplicates before window-level idempotency was enforced.
          await customStatement('''
                DELETE FROM goal_reviews
                WHERE local_id NOT IN (
                  SELECT MAX(local_id) FROM goal_reviews
                  GROUP BY goal_id, window_start, window_end
                );
              ''');
          await customStatement(
            'CREATE UNIQUE INDEX IF NOT EXISTS idx_goal_reviews_window ON goal_reviews (goal_id, window_start, window_end);',
          );
        }
        if (from < 33 &&
            !await _columnExists(
              this,
              goalReviews.actualTableName,
              'assessment_json',
            )) {
          await m.addColumn(goalReviews, goalReviews.assessmentJson);
        }
        if (from < 34) {
          Future<void> addGoalColumnIfMissing(GeneratedColumn column) async {
            if (!await _columnExists(
              this,
              userGoals.actualTableName,
              column.name,
            )) {
              await m.addColumn(userGoals, column);
            }
          }

          await addGoalColumnIfMissing(userGoals.trackingMode);
          await addGoalColumnIfMissing(userGoals.baselineMeasurementId);
          await addGoalColumnIfMissing(userGoals.baselineValueKg);
          await addGoalColumnIfMissing(userGoals.baselineDate);

          // Snapshot the historical baseline once. It must not drift when
          // measurements are later added, edited or deleted.
          await customStatement('''
                UPDATE user_goals
                SET baseline_measurement_id = (
                      SELECT id FROM measurements
                      WHERE type = 'weight' AND date <= user_goals.start_date
                      ORDER BY date DESC, local_id DESC LIMIT 1
                    ),
                    baseline_value_kg = (
                      SELECT value FROM measurements
                      WHERE type = 'weight' AND date <= user_goals.start_date
                      ORDER BY date DESC, local_id DESC LIMIT 1
                    ),
                    baseline_date = (
                      SELECT date FROM measurements
                      WHERE type = 'weight' AND date <= user_goals.start_date
                      ORDER BY date DESC, local_id DESC LIMIT 1
                    )
                WHERE baseline_value_kg IS NULL;
              ''');
          await customStatement(
            'CREATE UNIQUE INDEX IF NOT EXISTS idx_goal_reviews_window ON goal_reviews (goal_id, window_start, window_end);',
          );
        }
        if (from < 40) {
          final setLogColumns = await _columnsOf(this, setLogs.actualTableName);
          if (!setLogColumns.contains('exercise_block')) {
            await m.addColumn(setLogs, setLogs.exerciseBlock);
          }
          final workoutNoteColumns = await _columnsOf(
            this,
            workoutExerciseLogs.actualTableName,
          );
          if (!workoutNoteColumns.contains('exercise_block')) {
            await m.addColumn(
              workoutExerciseLogs,
              workoutExerciseLogs.exerciseBlock,
            );
          }
          if (!await _tableExists(this, pinnedExerciseNotes.actualTableName)) {
            await m.createTable(pinnedExerciseNotes);
          }

          // Older history has no exercise_block. Reconstruct the same
          // contiguous exercise groups the session restore uses, then
          // persist those groups so notes can be attached per instance.
          final legacySetRows =
              await (select(setLogs)
                    ..where((row) => row.exerciseBlock.isNull())
                    ..orderBy([
                      (row) => OrderingTerm.asc(row.workoutLogId),
                      (row) => OrderingTerm.asc(row.logOrder),
                      (row) => OrderingTerm.asc(row.localId),
                    ]))
                  .get();
          final legacySetGroups = <String, List<SetLog>>{};
          for (final set in legacySetRows) {
            legacySetGroups.putIfAbsent(set.workoutLogId, () => []).add(set);
          }
          for (final entry in legacySetGroups.entries) {
            final maxRows = await customSelect(
              'SELECT MAX(exercise_block) AS block FROM set_logs WHERE workout_log_id = ?',
              variables: [Variable.withString(entry.key)],
              readsFrom: {setLogs},
            ).getSingle();
            var nextBlock = (maxRows.read<int?>('block') ?? -1) + 1;
            String? previousIdentity;
            int? currentBlock;
            for (final set in entry.value) {
              final identity =
                  set.exerciseId ??
                  set.exerciseNameSnapshot ??
                  'unknown:${set.localId}';
              if (identity != previousIdentity) {
                currentBlock = nextBlock++;
                previousIdentity = identity;
              }
              await (update(setLogs)
                    ..where((row) => row.localId.equals(set.localId)))
                  .write(SetLogsCompanion(exerciseBlock: Value(currentBlock)));
            }
          }

          // Legacy workout notes were stored once per exercise name. Copy
          // that value to every matching exercise block, preserving the
          // old detail screen's behavior for repeated exercises.
          final legacyRows = await select(workoutExerciseLogs).get();
          for (final legacy in legacyRows) {
            if (legacy.exerciseBlock != null) continue;
            final name = legacy.exerciseNameSnapshot;
            if (name == null || name.isEmpty) continue;
            final blocks = await customSelect(
              '''SELECT DISTINCT exercise_block FROM set_logs
                     WHERE workout_log_id = ? AND exercise_name_snapshot = ?
                     AND exercise_block IS NOT NULL ORDER BY exercise_block''',
              variables: [
                Variable.withString(legacy.workoutLogId),
                Variable.withString(name),
              ],
              readsFrom: {setLogs},
            ).get();
            final blockIds = blocks
                .map((row) => row.read<int>('exercise_block'))
                .toList();
            if (blockIds.isEmpty) continue;
            for (var index = 0; index < blockIds.length; index++) {
              final block = blockIds[index];
              final existing =
                  await (select(workoutExerciseLogs)
                        ..where(
                          (row) =>
                              row.workoutLogId.equals(legacy.workoutLogId) &
                              row.exerciseBlock.equals(block),
                        )
                        ..limit(1))
                      .getSingleOrNull();
              if (existing != null) {
                final existingText = existing.notes?.trim() ?? '';
                final incomingText = legacy.notes?.trim() ?? '';
                final mergedText = existingText.isEmpty
                    ? legacy.notes
                    : incomingText.isEmpty || existingText == incomingText
                    ? existing.notes
                    : '$existingText\n\n$incomingText';
                await (update(
                  workoutExerciseLogs,
                )..where((row) => row.localId.equals(existing.localId))).write(
                  WorkoutExerciseLogsCompanion(
                    notes: Value(mergedText),
                    updatedAt: Value(DateTime.now()),
                  ),
                );
                await (delete(
                  workoutExerciseLogs,
                )..where((row) => row.localId.equals(legacy.localId))).go();
                break;
              }

              if (index == 0) {
                await (update(
                  workoutExerciseLogs,
                )..where((row) => row.localId.equals(legacy.localId))).write(
                  WorkoutExerciseLogsCompanion(exerciseBlock: Value(block)),
                );
              } else {
                await into(workoutExerciseLogs).insert(
                  WorkoutExerciseLogsCompanion(
                    id: Value(const Uuid().v4()),
                    workoutLogId: Value(legacy.workoutLogId),
                    exerciseId: Value(legacy.exerciseId),
                    exerciseNameSnapshot: Value(name),
                    notes: Value(legacy.notes),
                    exerciseBlock: Value(block),
                  ),
                );
              }
            }
          }
          await customStatement('''
                CREATE UNIQUE INDEX IF NOT EXISTS
                  idx_workout_exercise_logs_workout_block
                ON workout_exercise_logs (workout_log_id, exercise_block)
                WHERE exercise_block IS NOT NULL
              ''');
        }
        if (from < 43) {
          if (!await _tableExists(this, macroEntries.actualTableName)) {
            await m.createTable(macroEntries);
          }
          if (!await _columnExists(
            this,
            fluidLogs.actualTableName,
            'linked_macro_entry_id',
          )) {
            await m.addColumn(fluidLogs, fluidLogs.linkedMacroEntryId);
          }
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_macro_entries_consumed_at ON macro_entries (consumed_at);',
          );
        }
        // Version 45 added the meal link to macro entries. Keep this
        // repair after the version 43 table creation: installations
        // upgrading directly from v42 do not have macro_entries yet.
        // A v46 database may also already contain either object (for
        // example after a restored or partially migrated database), so
        // make this migration safe to retry.
        if (from < 46) {
          if (!await _tableExists(this, macroEntries.actualTableName)) {
            await m.createTable(macroEntries);
          } else if (!await _columnExists(
            this,
            macroEntries.actualTableName,
            'meal_entry_id',
          )) {
            await m.addColumn(macroEntries, macroEntries.mealEntryId);
          }
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_macro_entries_consumed_at ON macro_entries (consumed_at);',
          );
        }
        if (from < 47) {
          Future<void> addColumnIfMissing(
            String tableName,
            String columnName,
            Future<void> Function() addColumn,
          ) async {
            if (!await _columnExists(this, tableName, columnName)) {
              await addColumn();
            }
          }

          await addColumnIfMissing(
            products.actualTableName,
            products.nameEs.name,
            () => m.addColumn(products, products.nameEs),
          );
          await addColumnIfMissing(
            products.actualTableName,
            products.categoryEs.name,
            () => m.addColumn(products, products.categoryEs),
          );
          await addColumnIfMissing(
            products.actualTableName,
            products.nameNl.name,
            () => m.addColumn(products, products.nameNl),
          );
          await addColumnIfMissing(
            products.actualTableName,
            products.categoryNl.name,
            () => m.addColumn(products, products.categoryNl),
          );
          await addColumnIfMissing(
            foodCategories.actualTableName,
            foodCategories.nameEs.name,
            () => m.addColumn(foodCategories, foodCategories.nameEs),
          );
          await addColumnIfMissing(
            foodCategories.actualTableName,
            foodCategories.nameNl.name,
            () => m.addColumn(foodCategories, foodCategories.nameNl),
          );
        }
        if (from < 48) {
          await _createHrvPersistenceSchema(this);
        }
        if (from < 49 &&
            (await _columnsOf(
              this,
              incompleteNutritionDays.actualTableName,
            )).isEmpty) {
          await m.createTable(incompleteNutritionDays);
        }
        if (from < 50) {
          // SQLite INTEGER affinity also stores fractional REAL values. Keeping
          // the existing column avoids rebuilding a heavily referenced table.
          // Keep RIR intact for lossless export and old-client compatibility.
          final templateColumns = await _columnsOf(
            this,
            routineSetTemplates.actualTableName,
          );
          if (templateColumns.isNotEmpty &&
              !templateColumns.contains('target_rpe')) {
            await m.addColumn(
              routineSetTemplates,
              routineSetTemplates.targetRpe,
            );
          }
          if (templateColumns.contains('target_rir')) {
            await customStatement(
              'UPDATE routine_set_templates SET target_rpe = 10.0 - target_rir WHERE target_rpe IS NULL AND target_rir BETWEEN 0 AND 10',
            );
          }
          final columns = await _columnsOf(this, setLogs.actualTableName);
          if (columns.isNotEmpty && !columns.contains('prescribed_rpe')) {
            await m.addColumn(setLogs, setLogs.prescribedRpe);
          }
          if (columns.contains('prescribed_rir')) {
            await customStatement(
              'UPDATE set_logs SET prescribed_rpe = 10.0 - prescribed_rir WHERE prescribed_rpe IS NULL AND prescribed_rir BETWEEN 0 AND 10',
            );
          }
          if (columns.contains('rpe') && columns.contains('rir')) {
            await customStatement('''
              UPDATE set_logs SET rpe = 10.0 - rir
              WHERE rpe IS NULL AND rir BETWEEN 0 AND 10
            ''');
          }
        }
        if (from < 51) {
          if ((await _columnsOf(
            this,
            wellbeingEntries.actualTableName,
          )).isEmpty) {
            await m.createTable(wellbeingEntries);
          }
          await customStatement(
            'CREATE INDEX IF NOT EXISTS idx_wellbeing_occurred_at ON wellbeing_entries (occurred_at)',
          );
        }
        if (from < 52) {
          Future<void> addColumnIfMissing(
            String tableName,
            String columnName,
            Future<void> Function() addColumn,
          ) async {
            if (!await _columnExists(this, tableName, columnName)) {
              await addColumn();
            }
          }

          await addColumnIfMissing(
            products.actualTableName,
            products.nameSv.name,
            () => m.addColumn(products, products.nameSv),
          );
          await addColumnIfMissing(
            products.actualTableName,
            products.categorySv.name,
            () => m.addColumn(products, products.categorySv),
          );
          await addColumnIfMissing(
            foodCategories.actualTableName,
            foodCategories.nameSv.name,
            () => m.addColumn(foodCategories, foodCategories.nameSv),
          );
        }
        if (from < 54) {
          if (!await _tableExists(this, routineFolders.actualTableName)) {
            await m.createTable(routineFolders);
          }
          if (!await _columnExists(
            this,
            routines.actualTableName,
            routines.folderId.name,
          )) {
            await m.addColumn(routines, routines.folderId);
          }
          if (!await _columnExists(
            this,
            routines.actualTableName,
            routines.sortOrder.name,
          )) {
            await m.addColumn(routines, routines.sortOrder);
          }
        }
        if (from < 55 &&
            !await _columnExists(
              this,
              supplements.actualTableName,
              supplements.isInOverview.name,
            )) {
          await m.addColumn(supplements, supplements.isInOverview);
        }
        if (from < 56) {
          if (!await _columnExists(
            this,
            supplements.actualTableName,
            supplements.schedule.name,
          )) {
            await m.addColumn(supplements, supplements.schedule);
          }
          if (!await _columnExists(
            this,
            supplementSettingsHistory.actualTableName,
            supplementSettingsHistory.schedule.name,
          )) {
            await m.addColumn(
              supplementSettingsHistory,
              supplementSettingsHistory.schedule,
            );
          }
          if (!await _columnExists(
            this,
            supplementSettingsHistory.actualTableName,
            supplementSettingsHistory.isInOverview.name,
          )) {
            await m.addColumn(
              supplementSettingsHistory,
              supplementSettingsHistory.isInOverview,
            );
          }
          await customStatement(
            'UPDATE supplement_settings_history SET is_in_overview = '
            '(SELECT is_in_overview FROM supplements WHERE supplements.id = supplement_settings_history.supplement_id) '
            'WHERE EXISTS (SELECT 1 FROM supplements WHERE supplements.id = supplement_settings_history.supplement_id)',
          );
        }
        if (from < 57) {
          if (!await _columnExists(
            this,
            supplementLogs.actualTableName,
            supplementLogs.unit.name,
          )) {
            await m.addColumn(supplementLogs, supplementLogs.unit);
          }
          if (!await _columnExists(
            this,
            supplementSettingsHistory.actualTableName,
            supplementSettingsHistory.unit.name,
          )) {
            await m.addColumn(
              supplementSettingsHistory,
              supplementSettingsHistory.unit,
            );
          }
          await backfillSupplementUnits();
        }
        if (from < 58 &&
            !await _columnExists(
              this,
              supplementLogs.actualTableName,
              supplementLogs.sourceFluidLogId.name,
            )) {
          await m.addColumn(supplementLogs, supplementLogs.sourceFluidLogId);
          await backfillCaffeineSources();
        }
        unawaited(
          TelemetryService.instance.trackDbMigrationStatus(
            fromVersion: from,
            toVersion: to,
            success: true,
          ),
        );
      } catch (e) {
        unawaited(
          TelemetryService.instance.trackDbMigrationStatus(
            fromVersion: from,
            toVersion: to,
            success: false,
          ),
        );
        rethrow;
      }
    },
  );
  Future<void> _createHealthNutritionImportTable() async {
    await customStatement('''
      CREATE TABLE IF NOT EXISTS health_nutrition_import_records (
        platform TEXT NOT NULL,
        external_record_id TEXT NOT NULL,
        local_macro_entry_id TEXT NOT NULL,
        payload_fingerprint TEXT NOT NULL,
        sync_state TEXT NOT NULL DEFAULT 'active',
        imported_at INTEGER NOT NULL,
        PRIMARY KEY (platform, external_record_id),
        UNIQUE (local_macro_entry_id)
      )
    ''');
  }
}

Future<void> _createHrvPersistenceSchema(GeneratedDatabase db) async {
  await db.customStatement('''
    CREATE TABLE IF NOT EXISTS pulse_hrv_samples (
      native_id TEXT PRIMARY KEY NOT NULL,
      source_id TEXT NOT NULL,
      start_ms INTEGER NOT NULL,
      end_ms INTEGER NOT NULL,
      sdnn_ms REAL NOT NULL
    )
  ''');
  await db.customStatement(
    'CREATE INDEX IF NOT EXISTS idx_pulse_hrv_start ON pulse_hrv_samples(start_ms)',
  );
}

Future<void> _createPulsePersistenceSchema(GeneratedDatabase db) async {
  await db.customStatement('''
    CREATE TABLE IF NOT EXISTS pulse_hourly_aggregates (
      bucket_start_ms INTEGER NOT NULL PRIMARY KEY,
      bucket_end_ms INTEGER NOT NULL,
      sample_count INTEGER NOT NULL,
      min_bpm REAL NOT NULL,
      max_bpm REAL NOT NULL,
      sum_bpm REAL NOT NULL,
      first_sample_ms INTEGER NOT NULL,
      last_sample_ms INTEGER NOT NULL,
      source TEXT NOT NULL DEFAULT 'platform',
      aggregation_version INTEGER NOT NULL DEFAULT 1,
      updated_at_ms INTEGER NOT NULL
    )
  ''');
  await db.customStatement(
    'CREATE INDEX IF NOT EXISTS idx_pulse_hourly_range ON pulse_hourly_aggregates(bucket_start_ms, bucket_end_ms)',
  );
  await db.customStatement('''
    CREATE TABLE IF NOT EXISTS pulse_aggregate_metadata (
      key TEXT NOT NULL PRIMARY KEY,
      value TEXT NOT NULL,
      updated_at_ms INTEGER NOT NULL
    )
  ''');
}

/// Sleep persistence schema foundations.
///
/// This follows a strict three-layer storage architecture:
/// 1) raw imports (`sleep_raw_imports`) for archival/provenance/debugging,
/// 2) canonical normalized records (`sleep_canonical_*`),
/// 3) derived nightly outputs (`sleep_nightly_analyses`).
///
/// Versioning fields (`normalization_version`, `analysis_version`) are stored
/// on canonical/derived records to support deterministic recomputation.
Future<void> _createSleepPersistenceSchema(GeneratedDatabase db) async {
  await db.customStatement('''
    CREATE TABLE IF NOT EXISTS sleep_raw_imports (
      id TEXT NOT NULL PRIMARY KEY,
      source_platform TEXT NOT NULL,
      source_app_id TEXT NULL,
      source_confidence TEXT NULL,
      source_record_hash TEXT NOT NULL,
      import_status TEXT NOT NULL,
      error_code TEXT NULL,
      error_message TEXT NULL,
      imported_at INTEGER NOT NULL,
      payload_json TEXT NOT NULL,
      created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', 'now') AS INTEGER) * 1000),
      updated_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', 'now') AS INTEGER) * 1000)
    )
  ''');

  await db.customStatement('''
    CREATE TABLE IF NOT EXISTS sleep_canonical_sessions (
      id TEXT NOT NULL PRIMARY KEY,
      raw_import_id TEXT NULL REFERENCES sleep_raw_imports(id) ON DELETE SET NULL,
      source_platform TEXT NOT NULL,
      source_app_id TEXT NULL,
      source_confidence TEXT NULL,
      source_record_hash TEXT NOT NULL,
      normalization_version TEXT NOT NULL,
      session_type TEXT NOT NULL,
      started_at INTEGER NOT NULL,
      ended_at INTEGER NOT NULL,
      timezone TEXT NULL,
      imported_at INTEGER NOT NULL,
      normalized_at INTEGER NOT NULL,
      created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', 'now') AS INTEGER) * 1000),
      updated_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', 'now') AS INTEGER) * 1000)
    )
  ''');

  await db.customStatement('''
    CREATE TABLE IF NOT EXISTS sleep_canonical_stage_segments (
      id TEXT NOT NULL PRIMARY KEY,
      session_id TEXT NOT NULL REFERENCES sleep_canonical_sessions(id) ON DELETE CASCADE,
      source_platform TEXT NOT NULL,
      source_app_id TEXT NULL,
      source_confidence TEXT NULL,
      source_record_hash TEXT NOT NULL,
      normalization_version TEXT NOT NULL,
      stage TEXT NOT NULL,
      started_at INTEGER NOT NULL,
      ended_at INTEGER NOT NULL,
      imported_at INTEGER NOT NULL,
      normalized_at INTEGER NOT NULL,
      created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', 'now') AS INTEGER) * 1000),
      updated_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', 'now') AS INTEGER) * 1000)
    )
  ''');

  await db.customStatement('''
    CREATE TABLE IF NOT EXISTS sleep_canonical_heart_rate_samples (
      id TEXT NOT NULL PRIMARY KEY,
      session_id TEXT NOT NULL REFERENCES sleep_canonical_sessions(id) ON DELETE CASCADE,
      source_platform TEXT NOT NULL,
      source_app_id TEXT NULL,
      source_confidence TEXT NULL,
      source_record_hash TEXT NOT NULL,
      normalization_version TEXT NOT NULL,
      sampled_at INTEGER NOT NULL,
      bpm REAL NOT NULL,
      imported_at INTEGER NOT NULL,
      normalized_at INTEGER NOT NULL,
      created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', 'now') AS INTEGER) * 1000),
      updated_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', 'now') AS INTEGER) * 1000)
    )
  ''');

  await db.customStatement('''
    CREATE TABLE IF NOT EXISTS sleep_nightly_analyses (
      id TEXT NOT NULL PRIMARY KEY,
      session_id TEXT NOT NULL REFERENCES sleep_canonical_sessions(id) ON DELETE CASCADE,
      source_platform TEXT NOT NULL,
      source_app_id TEXT NULL,
      source_confidence TEXT NULL,
      source_record_hash TEXT NOT NULL,
      normalization_version TEXT NOT NULL,
      analysis_version TEXT NOT NULL,
      night_date TEXT NOT NULL,
      score REAL NULL,
      total_sleep_minutes INTEGER NULL,
      sleep_efficiency_pct REAL NULL,
      resting_heart_rate_bpm REAL NULL,
      interruptions_count INTEGER NULL,
      interruptions_wake_minutes INTEGER NULL,
      score_completeness REAL NULL,
      regularity_sri REAL NULL,
      regularity_valid_days INTEGER NULL,
      regularity_is_stable INTEGER NULL,
      score_breakdown_json TEXT NULL,
      analyzed_at INTEGER NOT NULL,
      created_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', 'now') AS INTEGER) * 1000),
      updated_at INTEGER NOT NULL DEFAULT (CAST(strftime('%s', 'now') AS INTEGER) * 1000)
    )
  ''');

  // Optional physiological signals are planned as nullable scalar columns in
  // canonical/derived tables (e.g. HRV/SpO₂/resp/temp delta) in future
  // migrations instead of opaque blobs, except raw archival payload JSON.
  await db.customStatement(
    'CREATE INDEX IF NOT EXISTS idx_sleep_raw_imports_imported_at ON sleep_raw_imports(imported_at)',
  );
  await db.customStatement(
    'CREATE INDEX IF NOT EXISTS idx_sleep_raw_imports_status_hash ON sleep_raw_imports(import_status, source_record_hash)',
  );
  await db.customStatement(
    'CREATE INDEX IF NOT EXISTS idx_sleep_sessions_range ON sleep_canonical_sessions(started_at, ended_at)',
  );
  await db.customStatement(
    'CREATE INDEX IF NOT EXISTS idx_sleep_sessions_hash ON sleep_canonical_sessions(source_record_hash)',
  );
  await db.customStatement(
    'CREATE INDEX IF NOT EXISTS idx_sleep_segments_session ON sleep_canonical_stage_segments(session_id)',
  );
  await db.customStatement(
    'CREATE INDEX IF NOT EXISTS idx_sleep_segments_range ON sleep_canonical_stage_segments(started_at, ended_at)',
  );
  await db.customStatement(
    'CREATE INDEX IF NOT EXISTS idx_sleep_hr_session_sampled ON sleep_canonical_heart_rate_samples(session_id, sampled_at)',
  );
  await db.customStatement(
    'CREATE INDEX IF NOT EXISTS idx_sleep_analyses_night ON sleep_nightly_analyses(night_date)',
  );
  await db.customStatement(
    'CREATE INDEX IF NOT EXISTS idx_sleep_analyses_session ON sleep_nightly_analyses(session_id)',
  );
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'app_hybrid.sqlite'));
    return NativeDatabase.createInBackground(
      file,
      setup: (rawDb) {
        rawDb.execute('PRAGMA busy_timeout = 30000;');
        rawDb.execute('PRAGMA foreign_keys = ON;');
      },
    );
  });
}

String calculateProductContentHash({
  required String barcode,
  required String name,
  required String? brand,
  required int calories,
  required double protein,
  required double carbs,
  required double fat,
  required double? sugar,
  required double? fiber,
  required double? salt,
  required double? caffeine,
  required double? caffeineMgPer100g,
  required double? productQuantity,
  required String? productQuantityUnit,
  required bool isFluid,
  required bool isLiquid,
  required bool hadUserOverride,
}) {
  final parts = [
    barcode,
    name,
    brand ?? 'null',
    calories.toString(),
    protein.toString(),
    carbs.toString(),
    fat.toString(),
    sugar?.toString() ?? 'null',
    fiber?.toString() ?? 'null',
    salt?.toString() ?? 'null',
    caffeine?.toString() ?? 'null',
    caffeineMgPer100g?.toString() ?? 'null',
    productQuantity?.toString() ?? 'null',
    productQuantityUnit ?? 'null',
    isFluid.toString(),
    isLiquid.toString(),
    hadUserOverride.toString(),
  ];
  final bytes = utf8.encode(parts.join('|'));
  return sha256.convert(bytes).toString();
}

final _safeIdentifier = RegExp(r'^[a-zA-Z0-9_]+$');

/// Column names of [table], or an empty set when the table does not exist.
Future<Set<String>> _columnsOf(GeneratedDatabase db, String table) async {
  if (!_safeIdentifier.hasMatch(table)) return const {};
  final rows = await db.customSelect('PRAGMA table_info($table);').get();
  return rows.map((row) => row.read<String>('name')).toSet();
}

Future<bool> _tableExists(GeneratedDatabase db, String table) async {
  final columns = await _columnsOf(db, table);
  return columns.isNotEmpty;
}

Future<bool> _columnExists(
  GeneratedDatabase db,
  String table,
  String column,
) async {
  final columns = await _columnsOf(db, table);
  return columns.contains(column);
}
