import 'dart:convert';

import 'package:drift/drift.dart' as drift;
import 'package:uuid/uuid.dart';

import '../../../data/database_helper.dart';
import '../../../data/drift_database.dart' as db;
import '../diary/data/sources/product_local_data_source.dart';
import '../diary/domain/models/food_item.dart';
import '../exercise_catalog/domain/models/exercise.dart';
import '../workout/data/manual_training_plan_repository.dart';
import '../workout/data/workout_exercise_matcher.dart';
import '../workout/data/sources/workout_local_data_source.dart';
import '../workout/domain/models/manual_training_plan.dart';
import '../workout/domain/models/routine.dart';
import '../workout/domain/models/set_template.dart';
import '../workout/domain/models/set_log.dart';
import '../workout/domain/parsers/rep_range_parser.dart';
import 'share_link_codec.dart';

class ShareLinkRepository {
  const ShareLinkRepository({this.reviewExercises});

  final ReviewWorkoutExercises? reviewExercises;

  Future<ShareLinkPayload> forRecipe(Map<String, dynamic> meal) async {
    final id = meal['id'] as int;
    final rows = await DatabaseHelper.instance.getMealItems(id);
    final items = <Map<String, dynamic>>[];
    for (final row in rows) {
      final barcode = row['barcode'] as String?;
      final product = barcode == null
          ? null
          : await ProductLocalDataSource.instance.getProductByBarcode(barcode);
      if (product == null) {
        throw const FormatException('A recipe ingredient is unavailable');
      }
      items.add({
        'barcode': product.barcode,
        'name': product.name,
        'grams': row['quantity_in_grams'],
        'unit': product.isLiquid == true || product.isFluid ? 'ml' : 'g',
        'kcal': product.calories,
        'protein': product.protein,
        'carbs': product.carbs,
        'fat': product.fat,
      });
    }
    if (items.isEmpty) throw const FormatException('Recipe has no items');
    return ShareLinkPayload('recipe', meal['name'] as String, {
      'notes': meal['notes'],
      'portions': (meal['serving_count'] as num?)?.toInt(),
      'cookedWeightInGrams': meal['cooked_weight_in_grams'],
      'items': items,
    });
  }

  /// Validates the payload before writing and imports under fresh local IDs.
  Future<void> import(ShareLinkPayload payload) async {
    payload = ShareLinkPayload.fromJson(payload.toJson());
    // Resolve the entire file before opening the write transaction, including
    // repeated exercises across plan days. Never wait for UI inside Drift.
    final exercises = await _SharedExercises.resolve(payload, reviewExercises);
    await DatabaseHelper.instance.dbInstance.transaction(() async {
      switch (payload.type) {
        case 'routine':
          await _importRoutine(payload, exercises: exercises);
        case 'plan':
          await _importPlan(payload, exercises: exercises);
        case 'recipe':
          await _importRecipe(payload);
        case 'workout':
          await _importWorkout(payload, exercises);
        default:
          throw const FormatException('Unsupported share type');
      }
    });
  }

  /// Imports a routine as a new item and returns the created local model.
  Future<Routine> importRoutine(ShareLinkPayload payload) async {
    payload = ShareLinkPayload.fromJson(payload.toJson());
    if (payload.type != 'routine') {
      throw const FormatException('Expected a routine');
    }
    final exercises = await _SharedExercises.resolve(payload, reviewExercises);
    return DatabaseHelper.instance.dbInstance.transaction(
      () => _importRoutine(payload, exercises: exercises),
    );
  }

  /// Imports a plan as a new inactive local plan and returns its identity.
  Future<String> importPlan(ShareLinkPayload payload) async {
    payload = ShareLinkPayload.fromJson(payload.toJson());
    if (payload.type != 'plan') {
      throw const FormatException('Expected a training plan');
    }
    final exercises = await _SharedExercises.resolve(payload, reviewExercises);
    return DatabaseHelper.instance.dbInstance.transaction(
      () => _importPlan(payload, exercises: exercises),
    );
  }

  /// Appends an immutable plan revision while preserving the plan identity.
  Future<void> replacePlan(
    String planId,
    ShareLinkPayload payload, {
    bool nextCycle = true,
  }) async {
    payload = ShareLinkPayload.fromJson(payload.toJson());
    if (payload.type != 'plan') {
      throw const FormatException('Expected a training plan');
    }
    final decoded = await decodePlanForEditor(payload);
    await ManualTrainingPlanRepository().revisePlan(
      planId: planId,
      name: payload.name,
      kind: decoded.kind,
      days: decoded.days,
      nextCycle: nextCycle,
    );
  }

  /// Replaces only the saved routine template. Workout logs and their
  /// routine reference remain attached to the same stable routine ID.
  Future<void> replaceRoutine(int routineId, ShareLinkPayload payload) async {
    payload = ShareLinkPayload.fromJson(payload.toJson());
    if (payload.type != 'routine') {
      throw const FormatException('Expected a routine');
    }
    final exercises = await _SharedExercises.resolve(payload, reviewExercises);
    final database = DatabaseHelper.instance.dbInstance;
    await database.transaction(() async {
      final target = await (database.select(
        database.routines,
      )..where((row) => row.localId.equals(routineId))).getSingleOrNull();
      if (target == null) throw StateError('Routine no longer exists');

      // Stage through the normal, validated importer so exercise matching,
      // set templates and metadata follow exactly the existing import rules.
      final staged = await _importRoutine(payload, exercises: exercises);
      final stagedRow = await (database.select(
        database.routines,
      )..where((row) => row.localId.equals(staged.id!))).getSingle();
      final incomingRows =
          await (database.select(database.routineExercises)
                ..where((row) => row.routineId.equals(stagedRow.id))
                ..orderBy([(row) => drift.OrderingTerm.asc(row.orderIndex)]))
              .get();

      await (database.delete(
        database.routineExercises,
      )..where((row) => row.routineId.equals(target.id))).go();
      for (var index = 0; index < incomingRows.length; index++) {
        final row = incomingRows[index];
        await (database.update(
          database.routineExercises,
        )..where((item) => item.localId.equals(row.localId))).write(
          db.RoutineExercisesCompanion(
            routineId: drift.Value(target.id),
            orderIndex: drift.Value(index),
          ),
        );
      }
      await (database.update(database.routines)
            ..where((row) => row.id.equals(target.id)))
          .write(db.RoutinesCompanion(name: drift.Value(payload.name.trim())));
      await (database.delete(
        database.routines,
      )..where((row) => row.id.equals(stagedRow.id))).go();
    });
  }

  /// Resolves routines embedded in a plan to local exercise IDs and builds
  /// detached snapshots suitable for a plan editor draft.
  Future<({TrainingPlanKind kind, List<TrainingPlanDay> days})>
  decodePlanForEditor(ShareLinkPayload payload) async {
    payload = ShareLinkPayload.fromJson(payload.toJson());
    if (payload.type != 'plan') {
      throw const FormatException('Expected a training plan');
    }
    final kind = TrainingPlanKind.values.byName(payload.data['kind'] as String);
    final exercises = await _SharedExercises.resolve(payload, reviewExercises);
    final database = DatabaseHelper.instance.dbInstance;
    return database.transaction(() async {
      final days = <TrainingPlanDay>[];
      for (final raw in payload.data['days'] as List) {
        if (raw == null) {
          days.add(const TrainingPlanDay());
          continue;
        }
        final nested = ShareLinkPayload.fromJson(
          Map<String, dynamic>.from(raw as Map),
        );
        final staged = await _importRoutine(nested, exercises: exercises);
        final snapshotExercises = staged.exercises.map((entry) {
          return {
            'exercise': entry.exercise.toMap(),
            'setTemplates': entry.setTemplates
                .map((set) => {...set.toMap(), 'id': null})
                .toList(),
            'pause_seconds': entry.pauseSeconds,
            'superset_group': entry.supersetGroup,
            'notes': entry.notes,
            'progression_data': entry.progressionData,
          };
        }).toList();
        final routine = {'name': staged.name, 'exercises': snapshotExercises};
        days.add(TrainingPlanDay(routineSnapshot: routine));
        await (database.delete(
          database.routines,
        )..where((row) => row.localId.equals(staged.id!))).go();
      }
      return (kind: kind, days: days);
    });
  }

  Future<Routine> _importRoutine(
    ShareLinkPayload payload, {
    required _SharedExercises exercises,
  }) async {
    final source = WorkoutLocalDataSource.instance;
    final rows = payload.data['exercises'] as List;
    final parsed = rows.map((raw) {
      final row = Map<String, dynamic>.from(raw as Map);
      final name = row['name'];
      final sets = row['sets'];
      if (name is! String ||
          name.trim().isEmpty ||
          sets is! List ||
          sets.length > 100) {
        throw const FormatException('Invalid routine exercise');
      }
      return row;
    }).toList();

    final routine = await source.createRoutine(payload.name.trim());
    for (final row in parsed) {
      final uuid = row['uuid'] as String?;
      final name = row['name'] as String;
      var exercise = exercises.find(uuid, name);
      if (exercise == null) {
        exercise = await source.insertExercise(
          Exercise.single(
            languageCode: 'en',
            name: name,
            categoryName: row['category'] as String? ?? 'Strength',
            primaryMuscles:
                (row['muscles'] as List?)?.cast<String>() ?? const [],
            secondaryMuscles:
                (row['secondaryMuscles'] as List?)?.cast<String>() ?? const [],
            trackingType: row['tracking'] as String?,
            loadMode: row['loadMode'] as String?,
            primaryEquipment: row['equipment'] as String?,
          ),
        );
        exercises.byName[name] = exercise;
      }
      if (exercise.id == null) throw StateError('Exercise import failed');
      final entry = await source.addExerciseToRoutine(
        routine.id!,
        exercise.id!,
        initialSetCount: 0,
      );
      if (entry == null || entry.id == null) {
        throw StateError('Routine exercise import failed');
      }
      final templates = (row['sets'] as List).map((raw) {
        final set = Map<String, dynamic>.from(raw as Map);
        final rawReps = set['reps'] as String?;
        final resolvedRange = resolveRepRange(
          targetReps: rawReps,
          targetRepMin: set['repMin'] as int?,
          targetRepMax: set['repMax'] as int?,
        );
        final canonicalReps = resolvedRange != null
            ? formatRepTarget(min: resolvedRange.min, max: resolvedRange.max)
            : rawReps;
        return SetTemplate(
          setType: set['type'] as String? ?? 'normal',
          targetReps: canonicalReps,
          targetWeight: (set['weight'] as num?)?.toDouble(),
          targetRir: (set['rir'] as num?)?.toInt(),
          targetRpe: (set['rpe'] as num?)?.toDouble(),
          targetRepMin: resolvedRange?.min,
          targetRepMax: resolvedRange?.max,
        );
      }).toList();
      await source.replaceSetTemplatesForExercise(entry.id!, templates);
      await source.updatePauseTime(entry.id!, (row['pause'] as num?)?.toInt());
      await source.updateSupersetGroup(
        entry.id!,
        (row['superset'] as num?)?.toInt(),
      );
      await source.updateRoutineExerciseNotes(
        entry.id!,
        row['notes'] as String?,
      );
      await source.updateProgressionData(
        entry.id!,
        row['progression'] as String?,
      );
    }
    return (await source.getRoutineById(routine.id!))!;
  }

  Future<String> _importPlan(
    ShareLinkPayload payload, {
    bool activate = false,
    required _SharedExercises exercises,
  }) async {
    final kind = TrainingPlanKind.values.byName(payload.data['kind'] as String);
    final rows = payload.data['days'] as List;
    if (rows.isEmpty ||
        rows.length > 14 ||
        (kind == TrainingPlanKind.week && rows.length != 7)) {
      throw const FormatException('Invalid plan length');
    }
    final repository = ManualTrainingPlanRepository();
    final days = <TrainingPlanDay>[];
    final imported = <String, TrainingPlanDay>{};
    for (final raw in rows) {
      if (raw == null) {
        days.add(const TrainingPlanDay());
        continue;
      }
      final nested = ShareLinkPayload.fromJson(
        Map<String, dynamic>.from(raw as Map),
      );
      if (nested.type != 'routine') {
        throw const FormatException('Invalid plan day');
      }
      final key = jsonEncode(nested.toJson());
      var day = imported[key];
      if (day == null) {
        day = await repository.dayFromRoutine(
          await _importRoutine(nested, exercises: exercises),
        );
        imported[key] = day;
      }
      days.add(day);
    }
    return repository.createPlan(
      name: payload.name,
      kind: kind,
      days: days,
      activate: activate,
    );
  }

  Future<void> replaceRecipe(int mealId, ShareLinkPayload payload) async {
    payload = ShareLinkPayload.fromJson(payload.toJson());
    if (payload.type != 'recipe') {
      throw const FormatException('Expected a recipe');
    }
    await DatabaseHelper.instance.dbInstance.transaction(
      () => _importRecipe(payload, existingMealId: mealId),
    );
  }

  Future<void> _importRecipe(
    ShareLinkPayload payload, {
    int? existingMealId,
  }) async {
    final rows = payload.data['items'] as List;
    if (rows.isEmpty) throw const FormatException('Recipe has no items');
    final items = rows.map((raw) {
      final item = Map<String, dynamic>.from(raw as Map);
      if (item['barcode'] is! String ||
          item['name'] is! String ||
          item['grams'] is! num ||
          (item['grams'] as num) <= 0) {
        throw const FormatException('Invalid recipe ingredient');
      }
      return item;
    }).toList();
    final products = ProductLocalDataSource.instance;
    final importedBarcodes = <String, String>{};
    for (final item in items) {
      final barcode = item['barcode'] as String;
      if (importedBarcodes.containsKey(barcode)) continue;
      final existing = await products.getProductByBarcode(barcode);
      final calories = (item['kcal'] as num?)?.round() ?? 0;
      final protein = (item['protein'] as num?)?.toDouble() ?? 0;
      final carbs = (item['carbs'] as num?)?.toDouble() ?? 0;
      final fat = (item['fat'] as num?)?.toDouble() ?? 0;
      if (existing != null &&
          existing.name == item['name'] &&
          existing.calories == calories &&
          existing.protein == protein &&
          existing.carbs == carbs &&
          existing.fat == fat) {
        importedBarcodes[barcode] = barcode;
        continue;
      }
      final targetBarcode = existing == null
          ? barcode
          : 'shared:${const Uuid().v4()}';
      await products.insertProduct(
        FoodItem(
          barcode: targetBarcode,
          name: item['name'] as String,
          calories: calories,
          protein: protein,
          carbs: carbs,
          fat: fat,
          isLiquid: item['unit'] == 'ml',
          isFluid: item['unit'] == 'ml',
        ),
      );
      importedBarcodes[barcode] = targetBarcode;
    }
    final mealId =
        existingMealId ??
        await DatabaseHelper.instance.insertMeal(
          name: payload.name,
          notes: payload.data['notes'] as String?,
          servingCount: (payload.data['portions'] as num?)?.toInt(),
          cookedWeightInGrams: (payload.data['cookedWeightInGrams'] as num?)
              ?.toInt(),
        );
    if (existingMealId != null) {
      await DatabaseHelper.instance.updateMeal(
        mealId,
        name: payload.name.trim(),
        notes: payload.data['notes'] as String?,
        servingCount: (payload.data['portions'] as num?)?.toInt(),
        cookedWeightInGrams: (payload.data['cookedWeightInGrams'] as num?)
            ?.toInt(),
      );
      await DatabaseHelper.instance.clearMealItems(mealId);
    }
    for (final item in items) {
      await DatabaseHelper.instance.addMealItem(
        mealId: mealId,
        barcode: importedBarcodes[item['barcode']]!,
        amount: (item['grams'] as num).toDouble(),
      );
    }
  }

  Future<void> _importWorkout(
    ShareLinkPayload payload,
    _SharedExercises exercises,
  ) async {
    final database = DatabaseHelper.instance.dbInstance;
    final data = payload.data;
    final startedAt = DateTime.parse(data['start'] as String);
    final endedAt = data['end'] == null
        ? null
        : DateTime.parse(data['end'] as String);
    final row = await database
        .into(database.workoutLogs)
        .insertReturning(
          db.WorkoutLogsCompanion(
            routineNameSnapshot: drift.Value(payload.name),
            startTime: drift.Value(startedAt),
            endTime: drift.Value(endedAt),
            status: const drift.Value('completed'),
            notes: drift.Value(data['notes'] as String?),
          ),
        );
    final source = WorkoutLocalDataSource.instance;
    for (final raw in data['sets'] as List) {
      final set = Map<String, dynamic>.from(raw as Map);
      final uuid = set['exercise_id'] as String?;
      final name = set['exercise_name'] as String;
      final exercise = exercises.find(uuid, name);
      set.remove('id');
      set.remove('workoutLogId');
      set.remove('exerciseId');
      set['workout_log_id'] = row.localId;
      set['exercise_id'] = exercise?.uuid;
      await source.insertSetLog(SetLog.fromMap(set), resolveByName: false);
    }

    final rawNotes = data['exercise_notes_by_block'];
    if (rawNotes is Map) {
      for (final entry in rawNotes.entries) {
        final block = int.tryParse(entry.key.toString());
        final note = entry.value;
        if (block == null || note is! String || note.trim().isEmpty) continue;
        var exerciseName = '';
        for (final rawSet in data['sets'] as List) {
          if (rawSet is Map && rawSet['exercise_block'] == block) {
            exerciseName = rawSet['exercise_name'] as String? ?? '';
            break;
          }
        }
        await source.saveWorkoutExerciseNote(
          workoutLogId: row.localId,
          exerciseBlock: block,
          exerciseName: exerciseName,
          notes: note,
        );
      }
    }
  }
}

/// Explicit IDs are authoritative, even when two rows share a display name.
/// Only rows without a locally resolvable ID participate in name review.
class _SharedExercises {
  final Map<String, Exercise> byId;
  final Map<String, Exercise> byName;
  _SharedExercises(this.byId, this.byName);

  Exercise? find(String? id, String name) => byId[id] ?? byName[name];

  static Iterable<(String?, String)> _references(
    ShareLinkPayload payload,
  ) sync* {
    switch (payload.type) {
      case 'plan':
        for (final day in (payload.data['days'] as List).whereType<Map>()) {
          yield* _references(
            ShareLinkPayload.fromJson(Map<String, dynamic>.from(day)),
          );
        }
      case 'routine':
        for (final row in payload.data['exercises'] as List) {
          yield (row['uuid'] as String?, row['name'] as String);
        }
      case 'workout':
        for (final row in payload.data['sets'] as List) {
          yield (row['exercise_id'] as String?, row['exercise_name'] as String);
        }
    }
  }

  static Future<_SharedExercises> resolve(
    ShareLinkPayload payload,
    ReviewWorkoutExercises? review,
  ) async {
    final refs = _references(payload).toSet();
    if (refs.isEmpty) return _SharedExercises({}, {});
    final source = WorkoutLocalDataSource.instance;
    final byId = <String, Exercise>{};
    for (final id in refs.map((r) => r.$1).nonNulls.toSet()) {
      final exercise = await source.getExerciseByUuid(id);
      if (exercise != null) byId[id] = exercise;
    }
    final matches = await WorkoutExerciseMatcher.match(await source.database, [
      for (final (id, name) in refs)
        if (!byId.containsKey(id)) name,
    ]);
    return _SharedExercises(byId, {...await matches.resolve(review)});
  }
}
