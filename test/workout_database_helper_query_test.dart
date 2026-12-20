import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:train_libre/data/drift_database.dart' as db;
import 'package:train_libre/data/drift_database.dart';
import 'package:train_libre/features/statistics/domain/recovery_domain_service.dart';
import 'package:train_libre/features/workout/data/sources/workout_local_data_source.dart';
import 'package:train_libre/features/workout/domain/models/set_log.dart'
    as domain_set;
import 'package:train_libre/features/workout/domain/models/set_template.dart';
import 'package:train_libre/features/exercise_catalog/domain/models/exercise.dart'
    as model;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('WorkoutLocalDataSource query semantics', () {
    late AppDatabase database;
    late WorkoutLocalDataSource helper;

    setUp(() async {
      database = AppDatabase(NativeDatabase.memory());
      helper = WorkoutLocalDataSource.forTesting(database);
    });

    tearDown(() async {
      await database.close();
    });

    test(
      'getAllCategories returns sorted unique non-empty categories',
      () async {
        await database
            .into(database.exercises)
            .insert(
              db.ExercisesCompanion(
                categoryName: const drift.Value('Strength'),
              ),
            );
        await database
            .into(database.exercises)
            .insert(
              db.ExercisesCompanion(categoryName: const drift.Value('Cardio')),
            );
        await database
            .into(database.exercises)
            .insert(
              db.ExercisesCompanion(
                categoryName: const drift.Value('Strength'),
              ),
            );
        await database
            .into(database.exercises)
            .insert(db.ExercisesCompanion(categoryName: const drift.Value('')));

        final categories = await helper.getAllCategories();

        expect(categories, ['Cardio', 'Strength']);
      },
    );

    test(
      'overview counts completed workouts and sets with fixed 30-day bounds',
      () async {
        final now = DateTime(2026, 11, 21, 12);
        Future<void> workout(DateTime start, {bool completed = true}) async {
          final log = await helper.startWorkout(routineName: 'Overview');
          await (database.update(
            database.workoutLogs,
          )..where((t) => t.localId.equals(log.id!))).write(
            db.WorkoutLogsCompanion(
              status: drift.Value(completed ? 'completed' : 'ongoing'),
              startTime: drift.Value(start),
              endTime: drift.Value(start.add(const Duration(hours: 1))),
            ),
          );
          for (final isCompleted in [true, false]) {
            await helper.insertSetLog(
              domain_set.SetLog(
                workoutLogId: log.id!,
                exerciseName: 'Bench',
                setType: 'normal',
                weightKg: 50,
                reps: 10,
                isCompleted: isCompleted,
              ),
            );
          }
        }

        await workout(DateTime(2026, 10, 23));
        await workout(DateTime(2026, 10, 22));
        await workout(DateTime(2026, 11, 22));
        await workout(now, completed: false);
        final totals = await helper.getOverviewTotals(now);
        expect(totals.workouts, 3);
        expect(totals.recentWorkouts, 1);
        expect(totals.sets, 3);
        expect(totals.seconds, 3 * 3600);
        expect(totals.volume, 1500);
      },
    );

    test('recent workout count includes only completed workouts in the last six weeks', () async {
      final now = DateTime.now();
      for (final entry in [(0, true), (41, true), (42, true), (0, false)]) {
        final log = await helper.startWorkout(routineName: 'Recent');
        await (database.update(
          database.workoutLogs,
        )..where((t) => t.localId.equals(log.id!))).write(
          db.WorkoutLogsCompanion(
            status: drift.Value(entry.$2 ? 'completed' : 'ongoing'),
            startTime: drift.Value(
              DateTime(now.year, now.month, now.day - entry.$1),
            ),
          ),
        );
      }
      expect(await helper.getRecentCompletedWorkoutCount(days: 42), 2);
    });

    test('getExercisePRs calculates correct brackets and estimated 1RM', () async {
      final log = await helper.startWorkout(routineName: 'PR Test');

      // 1 RM: 100kg
      await helper.insertSetLog(
        domain_set.SetLog(
          workoutLogId: log.id!,
          exerciseName: 'Bench Press',
          setType: 'normal',
          weightKg: 100,
          reps: 1,
          isCompleted: true,
          logOrder: 0,
        ),
      );
      // 5 RM: 90kg (Bracket 4-6 RM)
      await helper.insertSetLog(
        domain_set.SetLog(
          workoutLogId: log.id!,
          exerciseName: 'Bench Press',
          setType: 'normal',
          weightKg: 90,
          reps: 5,
          isCompleted: true,
          logOrder: 1,
        ),
      );

      // 12 RM: 70kg (Bracket 11-15 RM)
      await helper.insertSetLog(
        domain_set.SetLog(
          workoutLogId: log.id!,
          exerciseName: 'Bench Press',
          setType: 'normal',
          weightKg: 70,
          reps: 12,
          isCompleted: true,
          logOrder: 2,
        ),
      );

      final prs = await helper.getExercisePRs('Bench Press');

      expect(prs['1 RM']?.weightKg, 100);
      expect(prs['4-6 RM']?.weightKg, 90);
      expect(prs['11-15 RM']?.weightKg, 70);
      expect(prs['2-3 RM'], isNull);

      // Brzycki for 90kg x 5: 90 / (1.0278 - 0.0278 * 5) = 90 / 0.8888 = 101.26
      // Brzycki for 100kg x 1: 100 / (1.0278 - 0.0278 * 1) = 100 / 1.0 = 100
      // So Est. 1RM should be from the 90x5 set.
      expect(prs['Est. 1RM']?.weightKg, 90);
      expect(prs['Est. 1RM']?.reps, 5);
    });

    test(
      'getWeeklyVolumeData aggregates tonnage and sets correctly by week',
      () async {
        final now = DateTime.now();

        // Workout this week
        final log1 = await helper.startWorkout(routineName: 'Week 0');
        await (database.update(
          database.workoutLogs,
        )..where((t) => t.localId.equals(log1.id!))).write(
          db.WorkoutLogsCompanion(
            status: const drift.Value('completed'),
            startTime: drift.Value(now),
          ),
        );

        await helper.insertSetLog(
          domain_set.SetLog(
            workoutLogId: log1.id!,
            exerciseName: 'Bench Press',
            setType: 'normal',
            weightKg: 100,
            reps: 10,
            isCompleted: true,
            logOrder: 0,
          ),
        );

        // Workout last week
        final lastWeek = now.subtract(const Duration(days: 7));
        final log2 = await helper.startWorkout(routineName: 'Week -1');
        await (database.update(
          database.workoutLogs,
        )..where((t) => t.localId.equals(log2.id!))).write(
          db.WorkoutLogsCompanion(
            status: const drift.Value('completed'),
            startTime: drift.Value(lastWeek),
          ),
        );

        await helper.insertSetLog(
          domain_set.SetLog(
            workoutLogId: log2.id!,
            exerciseName: 'Bench Press',
            setType: 'normal',
            weightKg: 50,
            reps: 10,
            isCompleted: true,
            logOrder: 0,
          ),
        );

        final data = await helper.getWeeklyVolumeData(weeksBack: 4);

        // Check if we found both entries
        final thisWeekEntry = data.firstWhere(
          (e) => (e['tonnage'] as double) > 900,
        );
        final lastWeekEntry = data.firstWhere(
          (e) => (e['tonnage'] as double) == 500,
        );

        expect(thisWeekEntry['tonnage'], 1000.0);
        expect(thisWeekEntry['setCount'], 1);
        expect(lastWeekEntry['tonnage'], 500.0);
        expect(lastWeekEntry['setCount'], 1);
      },
    );

    test('editing a completed workout start preserves its duration', () async {
      final originalStart = DateTime(2026, 9, 10, 9, 0);
      final originalEnd = originalStart.add(const Duration(minutes: 75));
      final id = await database
          .into(database.workoutLogs)
          .insert(
            db.WorkoutLogsCompanion.insert(
              startTime: originalStart,
              endTime: drift.Value(originalEnd),
              status: const drift.Value('completed'),
            ),
          );
      final editedStart = DateTime(2026, 9, 10, 15, 30);

      await helper.updateWorkoutLogDetails(id, editedStart, 'Updated note');

      final updated = await helper.getWorkoutLogById(id);
      expect(updated?.startTime, editedStart);
      expect(updated?.endTime, editedStart.add(const Duration(minutes: 75)));
      expect(
        updated?.endTime?.difference(updated.startTime),
        const Duration(minutes: 75),
      );
    });

    test('editing a completed workout duration updates its end time', () async {
      final start = DateTime(2026, 9, 10, 9, 0);
      final id = await database
          .into(database.workoutLogs)
          .insert(
            db.WorkoutLogsCompanion.insert(
              startTime: start,
              endTime: drift.Value(start.add(const Duration(minutes: 45))),
              status: const drift.Value('completed'),
            ),
          );

      await helper.updateWorkoutLogDetails(
        id,
        start,
        null,
        duration: const Duration(minutes: 95),
      );

      final updated = await helper.getWorkoutLogById(id);
      expect(updated?.endTime, start.add(const Duration(minutes: 95)));
    });

    test('getMuscleGroupAnalytics counts primary working sets only', () async {
      final now = DateTime.now();

      // Create an exercise with muscles
      await helper.insertExercise(
        const model.Exercise(
          texts: {
            'de': model.ExerciseText(name: 'Bankdruecken', description: ''),
            'en': model.ExerciseText(name: 'Bench Press', description: ''),
          },
          categoryName: 'Strength',
          primaryMuscles: ['chest'],
          secondaryMuscles: ['triceps'],
          movementPattern: 'horizontal_push',
        ),
      );

      final log = await helper.startWorkout(routineName: 'Muscle Test');
      await (database.update(
        database.workoutLogs,
      )..where((t) => t.localId.equals(log.id!))).write(
        db.WorkoutLogsCompanion(
          status: const drift.Value('completed'),
          startTime: drift.Value(now),
        ),
      );

      await helper.insertSetLog(
        domain_set.SetLog(
          workoutLogId: log.id!,
          exerciseName: 'Bench Press',
          setType: 'normal',
          weightKg: 100,
          reps: 10,
          isCompleted: true,
          logOrder: 0,
        ),
      );
      await helper.insertSetLog(
        domain_set.SetLog(
          workoutLogId: log.id!,
          exerciseName: 'Bench Press',
          setType: 'failure',
          weightKg: 100,
          reps: 8,
          isCompleted: true,
          logOrder: 1,
        ),
      );
      await helper.insertSetLog(
        domain_set.SetLog(
          workoutLogId: log.id!,
          exerciseName: 'Bench Press',
          setType: 'warmup',
          weightKg: 50,
          reps: 10,
          isCompleted: true,
          logOrder: 2,
        ),
      );
      await helper.insertSetLog(
        domain_set.SetLog(
          workoutLogId: log.id!,
          exerciseName: 'Bench Press',
          setType: 'dropset',
          weightKg: 50,
          reps: 10,
          isCompleted: true,
          logOrder: 3,
        ),
      );
      await helper.insertSetLog(
        domain_set.SetLog(
          workoutLogId: log.id!,
          exerciseName: 'Unclassified Lift',
          setType: 'normal',
          weightKg: 50,
          reps: 10,
          isCompleted: true,
          logOrder: 4,
        ),
      );

      final earlier = await helper.getMuscleGroupAnalytics(
        daysBack: 7,
        startAt: now.subtract(const Duration(days: 14)),
        endAt: now.subtract(const Duration(days: 7)),
      );
      expect(earlier['muscles'], isEmpty);
      final included = await helper.getMuscleGroupAnalytics(
        daysBack: 7,
        startAt: now.subtract(const Duration(days: 1)),
        endAt: now.add(const Duration(seconds: 1)),
      );
      expect(included['muscles'], isNotEmpty);

      final result = await helper.getMuscleGroupAnalytics(daysBack: 7);

      expect(result['muscles'], isNotEmpty);
      final muscles = result['muscles'] as List;
      final chestEntry = muscles.firstWhere((e) => e['muscleGroup'] == 'chest');
      // Only primary muscles receive coverage credit.
      expect(chestEntry['equivalentSets'], 2.0);
      expect(muscles.where((e) => e['muscleGroup'] == 'triceps'), isEmpty);
      expect(
        result['movementPatterns'],
        contains(
          predicate<Map>(
            (entry) =>
                entry['movementPattern'] == 'horizontal_push' &&
                entry['setCount'] == 2.0,
          ),
        ),
      );
      expect(
        muscles.where((entry) => entry['muscleGroup'] == 'unclassified'),
        isEmpty,
      );
      expect(
        (result['movementPatterns'] as List).where(
          (entry) => entry['movementPattern'] == 'unclassified',
        ),
        isEmpty,
      );
    });

    test(
      'searchExercises applies query + category filters and keeps name order',
      () async {
        await helper.insertExercise(
          const model.Exercise(
            texts: {
              'de': model.ExerciseText(name: 'Biceps Curl', description: ''),
              'en': model.ExerciseText(name: 'Biceps Curl', description: ''),
            },
            categoryName: 'Strength',
            primaryMuscles: ['biceps'],
            secondaryMuscles: [],
          ),
        );
        await helper.insertExercise(
          const model.Exercise(
            texts: {
              'de': model.ExerciseText(name: 'Bench Press', description: ''),
              'en': model.ExerciseText(name: 'Bench Press', description: ''),
            },
            categoryName: 'Strength',
            primaryMuscles: ['chest'],
            secondaryMuscles: ['triceps'],
          ),
        );
        await helper.insertExercise(
          const model.Exercise(
            texts: {
              'de': model.ExerciseText(name: 'Burpee', description: ''),
              'en': model.ExerciseText(name: 'Burpee', description: ''),
            },
            categoryName: 'Cardio',
            primaryMuscles: ['legs'],
            secondaryMuscles: [],
          ),
        );

        final strengthB = await helper.searchExercises(
          query: 'B',
          selectedCategories: const ['Strength'],
        );

        expect(strengthB.map((e) => e.localizedNameFor('de')).toList(), [
          'Bench Press',
          'Biceps Curl',
        ]);
      },
    );

    test(
      'getAllMuscleGroups parses json and csv-style lists and deduplicates',
      () async {
        await database
            .into(database.exercises)
            .insert(
              db.ExercisesCompanion(
                categoryName: const drift.Value('Strength'),
                musclesPrimary: const drift.Value('["lats","biceps"]'),
                musclesSecondary: const drift.Value('rear_delts, traps'),
              ),
            );
        await database
            .into(database.exercises)
            .insert(
              db.ExercisesCompanion(
                categoryName: const drift.Value('Strength'),
                musclesPrimary: const drift.Value('["chest","front_delts"]'),
                musclesSecondary: const drift.Value('["triceps"]'),
              ),
            );

        final groups = await helper.getAllMuscleGroups();

        expect(groups, [
          'biceps',
          'chest',
          'front_delts',
          'lats',
          'rear_delts',
          'traps',
          'triceps',
        ]);
      },
    );

    test(
      'catalog-style upsert updates metadata for existing exercise id',
      () async {
        await database
            .into(database.exercises)
            .insert(
              db.ExercisesCompanion(
                id: const drift.Value('catalog-1'),
                categoryName: const drift.Value('Strength'),
                musclesPrimary: const drift.Value('["chest"]'),
                musclesSecondary: const drift.Value('["triceps"]'),
                source: const drift.Value('base'),
                isCustom: const drift.Value(false),
              ),
            );
        await database
            .into(database.exerciseTranslations)
            .insert(
              db.ExerciseTranslationsCompanion.insert(
                exerciseId: 'catalog-1',
                languageCode: 'de',
                name: 'Bankdruecken Alt',
                description: const drift.Value('alt'),
              ),
            );
        await database
            .into(database.exerciseTranslations)
            .insert(
              db.ExerciseTranslationsCompanion.insert(
                exerciseId: 'catalog-1',
                languageCode: 'en',
                name: 'Bench Press Old',
                description: const drift.Value('old'),
              ),
            );

        final refreshedCompanion = db.ExercisesCompanion(
          id: const drift.Value('catalog-1'),
          categoryName: const drift.Value('Strength'),
          musclesPrimary: const drift.Value('["chest"]'),
          musclesSecondary: const drift.Value('["front_delts","triceps"]'),
          source: const drift.Value('base'),
          isCustom: const drift.Value(false),
        );

        await database
            .into(database.exercises)
            .insert(
              refreshedCompanion,
              onConflict: drift.DoUpdate(
                (_) => refreshedCompanion,
                target: [database.exercises.id],
              ),
            );
        final deCompanion = db.ExerciseTranslationsCompanion.insert(
          exerciseId: 'catalog-1',
          languageCode: 'de',
          name: 'Bankdruecken Neu',
          description: const drift.Value('neu'),
        );
        await database
            .into(database.exerciseTranslations)
            .insert(
              deCompanion,
              onConflict: drift.DoUpdate(
                (old) => deCompanion,
                target: [
                  database.exerciseTranslations.exerciseId,
                  database.exerciseTranslations.languageCode,
                ],
              ),
            );

        final enCompanion = db.ExerciseTranslationsCompanion.insert(
          exerciseId: 'catalog-1',
          languageCode: 'en',
          name: 'Bench Press New',
          description: const drift.Value('new'),
        );
        await database
            .into(database.exerciseTranslations)
            .insert(
              enCompanion,
              onConflict: drift.DoUpdate(
                (old) => enCompanion,
                target: [
                  database.exerciseTranslations.exerciseId,
                  database.exerciseTranslations.languageCode,
                ],
              ),
            );

        final refreshed = await helper.getExerciseByUuid('catalog-1');
        expect(refreshed, isNotNull);
        expect(refreshed!.canonicalName, 'Bench Press New');
        expect(refreshed.secondaryMuscles, contains('front_delts'));
      },
    );

    test(
      'catalog-style refresh remains non-destructive for exercises not present',
      () async {
        await database
            .into(database.exercises)
            .insert(
              db.ExercisesCompanion(
                id: const drift.Value('catalog-keep'),
                categoryName: const drift.Value('Strength'),
                source: const drift.Value('base'),
                isCustom: const drift.Value(false),
              ),
            );
        await database
            .into(database.exerciseTranslations)
            .insert(
              db.ExerciseTranslationsCompanion.insert(
                exerciseId: 'catalog-keep',
                languageCode: 'de',
                name: 'Historische Uebung',
              ),
            );
        await database
            .into(database.exerciseTranslations)
            .insert(
              db.ExerciseTranslationsCompanion.insert(
                exerciseId: 'catalog-keep',
                languageCode: 'en',
                name: 'Historical Exercise',
              ),
            );
        await database
            .into(database.exercises)
            .insert(
              db.ExercisesCompanion(
                id: const drift.Value('catalog-update'),
                categoryName: const drift.Value('Strength'),
                source: const drift.Value('base'),
                isCustom: const drift.Value(false),
              ),
            );
        await database
            .into(database.exerciseTranslations)
            .insert(
              db.ExerciseTranslationsCompanion.insert(
                exerciseId: 'catalog-update',
                languageCode: 'de',
                name: 'Rudern Alt',
              ),
            );
        await database
            .into(database.exerciseTranslations)
            .insert(
              db.ExerciseTranslationsCompanion.insert(
                exerciseId: 'catalog-update',
                languageCode: 'en',
                name: 'Row Old',
              ),
            );

        final refreshedCompanion = db.ExercisesCompanion(
          id: const drift.Value('catalog-update'),
          categoryName: const drift.Value('Strength'),
          source: const drift.Value('base'),
          isCustom: const drift.Value(false),
        );
        await database
            .into(database.exercises)
            .insert(
              refreshedCompanion,
              onConflict: drift.DoUpdate(
                (_) => refreshedCompanion,
                target: [database.exercises.id],
              ),
            );
        final deCompanion = db.ExerciseTranslationsCompanion.insert(
          exerciseId: 'catalog-update',
          languageCode: 'de',
          name: 'Rudern Neu',
        );
        await database
            .into(database.exerciseTranslations)
            .insert(
              deCompanion,
              onConflict: drift.DoUpdate(
                (old) => deCompanion,
                target: [
                  database.exerciseTranslations.exerciseId,
                  database.exerciseTranslations.languageCode,
                ],
              ),
            );

        final enCompanion = db.ExerciseTranslationsCompanion.insert(
          exerciseId: 'catalog-update',
          languageCode: 'en',
          name: 'Row New',
        );
        await database
            .into(database.exerciseTranslations)
            .insert(
              enCompanion,
              onConflict: drift.DoUpdate(
                (old) => enCompanion,
                target: [
                  database.exerciseTranslations.exerciseId,
                  database.exerciseTranslations.languageCode,
                ],
              ),
            );

        final names = (await helper.searchExercises(
          query: '',
          selectedCategories: const [],
        )).map((e) => e.canonicalName).toList();
        expect(names, containsAll(['Historical Exercise', 'Row New']));
      },
    );

    group('Exercise Catalog Overhaul Overrides', () {
      test('Exercise.duplicateAsCustom creates a valid custom copy', () {
        final original = model.Exercise(
          id: 42,
          uuid: 'orig-uuid',
          source: 'wger',
          texts: {
            'de': model.ExerciseText(name: 'Kniebeuge', description: 'Desc DE'),
            'en': model.ExerciseText(name: 'Squat', description: 'Desc EN'),
          },
          categoryName: 'Strength',
          primaryMuscles: const ['Quadriceps'],
          secondaryMuscles: const ['Glutes'],
        );

        final duplicate = model.Exercise.duplicateAsCustom(
          original,
          newUuid: 'new-uuid',
        );

        expect(duplicate.id, isNull);
        expect(duplicate.uuid, 'new-uuid');
        expect(duplicate.source, 'user');
        expect(duplicate.replacesExerciseId, 'orig-uuid');
        expect(duplicate.localizedNameFor('de'), 'Kniebeuge');
        expect(duplicate.canonicalName, 'Squat');
        expect(duplicate.localizedDescriptionFor('de'), 'Desc DE');
        expect(duplicate.localizedDescriptionFor('en'), 'Desc EN');
        expect(duplicate.categoryName, 'Strength');
        expect(duplicate.primaryMuscles, const ['Quadriceps']);
        expect(duplicate.secondaryMuscles, const ['Glutes']);
      });

      test('searchExercises excludes overridden wger exercises', () async {
        // 1. Insert a wger exercise
        await database
            .into(database.exercises)
            .insert(
              db.ExercisesCompanion(
                id: const drift.Value('system-1'),
                categoryName: const drift.Value('Strength'),
                source: const drift.Value('wger'),
                isCustom: const drift.Value(false),
              ),
            );
        await database
            .into(database.exerciseTranslations)
            .insert(
              db.ExerciseTranslationsCompanion.insert(
                exerciseId: 'system-1',
                languageCode: 'de',
                name: 'Bench Press (System)',
              ),
            );
        await database
            .into(database.exerciseTranslations)
            .insert(
              db.ExerciseTranslationsCompanion.insert(
                exerciseId: 'system-1',
                languageCode: 'en',
                name: 'Bench Press (System)',
              ),
            );

        // Verify it shows up in search
        var results = await helper.searchExercises(query: 'Bench');
        expect(results.any((e) => e.uuid == 'system-1'), isTrue);

        // 2. Insert user override
        await database
            .into(database.exercises)
            .insert(
              db.ExercisesCompanion(
                id: const drift.Value('custom-override-1'),
                replacesExerciseId: const drift.Value('system-1'),
                categoryName: const drift.Value('Strength'),
                source: const drift.Value('user'),
                isCustom: const drift.Value(true),
              ),
            );
        await database
            .into(database.exerciseTranslations)
            .insert(
              db.ExerciseTranslationsCompanion.insert(
                exerciseId: 'custom-override-1',
                languageCode: 'de',
                name: 'Bench Press (Custom Override)',
              ),
            );
        await database
            .into(database.exerciseTranslations)
            .insert(
              db.ExerciseTranslationsCompanion.insert(
                exerciseId: 'custom-override-1',
                languageCode: 'en',
                name: 'Bench Press (Custom Override)',
              ),
            );

        // Verify the system one is hidden and the override is shown
        results = await helper.searchExercises(query: 'Bench');
        expect(results.any((e) => e.uuid == 'system-1'), isFalse);
        expect(results.any((e) => e.uuid == 'custom-override-1'), isTrue);
      });

      test('getExerciseByUuid resolves to override if present', () async {
        await database
            .into(database.exercises)
            .insert(
              db.ExercisesCompanion(
                id: const drift.Value('system-2'),
                categoryName: const drift.Value('Strength'),
                source: const drift.Value('wger'),
                isCustom: const drift.Value(false),
              ),
            );

        // Direct UUID resolution of system-2 should yield the system one when no override exists
        var resolved = await helper.getExerciseByUuid('system-2');
        expect(resolved?.uuid, 'system-2');
        expect(resolved?.source, 'wger');

        // Insert override
        await database
            .into(database.exercises)
            .insert(
              db.ExercisesCompanion(
                id: const drift.Value('custom-override-2'),
                replacesExerciseId: const drift.Value('system-2'),
                categoryName: const drift.Value('Strength'),
                source: const drift.Value('user'),
                isCustom: const drift.Value(true),
              ),
            );

        // Direct UUID resolution of system-2 should now yield the custom override
        resolved = await helper.getExerciseByUuid('system-2');
        expect(resolved?.uuid, 'custom-override-2');
        expect(resolved?.source, 'user');
        expect(resolved?.replacesExerciseId, 'system-2');
      });

      test(
        'getExerciseByName prefers custom/user exercises and overrides',
        () async {
          // Case A: Custom and system exercise sharing same name (without explicit replacesExerciseId link)
          await database
              .into(database.exercises)
              .insert(
                db.ExercisesCompanion(
                  id: const drift.Value('system-3a'),
                  categoryName: const drift.Value('Strength'),
                  source: const drift.Value('wger'),
                  isCustom: const drift.Value(false),
                ),
              );
          await database
              .into(database.exerciseTranslations)
              .insert(
                db.ExerciseTranslationsCompanion.insert(
                  exerciseId: 'system-3a',
                  languageCode: 'de',
                  name: 'Deadlift',
                ),
              );
          await database
              .into(database.exerciseTranslations)
              .insert(
                db.ExerciseTranslationsCompanion.insert(
                  exerciseId: 'system-3a',
                  languageCode: 'en',
                  name: 'Deadlift',
                ),
              );
          await database
              .into(database.exercises)
              .insert(
                db.ExercisesCompanion(
                  id: const drift.Value('custom-3b'),
                  categoryName: const drift.Value('Strength'),
                  source: const drift.Value('user'),
                  isCustom: const drift.Value(true),
                ),
              );
          await database
              .into(database.exerciseTranslations)
              .insert(
                db.ExerciseTranslationsCompanion.insert(
                  exerciseId: 'custom-3b',
                  languageCode: 'de',
                  name: 'Deadlift',
                ),
              );
          await database
              .into(database.exerciseTranslations)
              .insert(
                db.ExerciseTranslationsCompanion.insert(
                  exerciseId: 'custom-3b',
                  languageCode: 'en',
                  name: 'Deadlift',
                ),
              );

          var resolved = await helper.getExerciseByName('Deadlift');
          expect(resolved?.uuid, 'custom-3b');
          expect(resolved?.source, 'user');

          // Case B: System exercise override (different names, but linked via replacesExerciseId)
          await database
              .into(database.exercises)
              .insert(
                db.ExercisesCompanion(
                  id: const drift.Value('system-4'),
                  categoryName: const drift.Value('Strength'),
                  source: const drift.Value('wger'),
                  isCustom: const drift.Value(false),
                ),
              );
          await database
              .into(database.exerciseTranslations)
              .insert(
                db.ExerciseTranslationsCompanion.insert(
                  exerciseId: 'system-4',
                  languageCode: 'de',
                  name: 'Overhead Press (System)',
                ),
              );
          await database
              .into(database.exerciseTranslations)
              .insert(
                db.ExerciseTranslationsCompanion.insert(
                  exerciseId: 'system-4',
                  languageCode: 'en',
                  name: 'Overhead Press (System)',
                ),
              );
          await database
              .into(database.exercises)
              .insert(
                db.ExercisesCompanion(
                  id: const drift.Value('custom-override-4'),
                  replacesExerciseId: const drift.Value('system-4'),
                  categoryName: const drift.Value('Strength'),
                  source: const drift.Value('user'),
                  isCustom: const drift.Value(true),
                ),
              );
          await database
              .into(database.exerciseTranslations)
              .insert(
                db.ExerciseTranslationsCompanion.insert(
                  exerciseId: 'custom-override-4',
                  languageCode: 'de',
                  name: 'Overhead Press (Custom)',
                ),
              );
          await database
              .into(database.exerciseTranslations)
              .insert(
                db.ExerciseTranslationsCompanion.insert(
                  exerciseId: 'custom-override-4',
                  languageCode: 'en',
                  name: 'Overhead Press (Custom)',
                ),
              );

          // Lookup by system name resolves to override
          resolved = await helper.getExerciseByName('Overhead Press (System)');
          expect(resolved?.uuid, 'custom-override-4');
          expect(resolved?.source, 'user');
        },
      );

      test('updateCustomExercise updates user exercise but throws on wger exercise', () async {
        final systemRow = await database
            .into(database.exercises)
            .insertReturning(
              db.ExercisesCompanion(
                id: const drift.Value('system-5'),
                categoryName: const drift.Value('Strength'),
                source: const drift.Value('wger'),
                isCustom: const drift.Value(false),
              ),
            );
        await database
            .into(database.exerciseTranslations)
            .insert(
              db.ExerciseTranslationsCompanion.insert(
                exerciseId: 'system-5',
                languageCode: 'en',
                name: 'Pullup',
              ),
            );
        final systemModel = model.Exercise.fromMap({
          'id': systemRow.localId,
          'uuid': systemRow.id,
          'source': systemRow.source,
          'name_de': 'Pullup',
          'name_en': 'Pullup',
          'category_name': systemRow.categoryName,
        });

        final userRow = await database
            .into(database.exercises)
            .insertReturning(
              db.ExercisesCompanion(
                id: const drift.Value('custom-5'),
                categoryName: const drift.Value('Strength'),
                source: const drift.Value('user'),
                isCustom: const drift.Value(true),
              ),
            );
        await database
            .into(database.exerciseTranslations)
            .insert(
              db.ExerciseTranslationsCompanion.insert(
                exerciseId: 'custom-5',
                languageCode: 'en',
                name: 'Chinup',
              ),
            );
        final userModel = model.Exercise.fromMap({
          'id': userRow.localId,
          'uuid': userRow.id,
          'source': userRow.source,
          'name_de': 'Chinup',
          'name_en': 'Chinup',
          'category_name': userRow.categoryName,
        });

        // 1. Try to update wger exercise - should fail
        final updatedSystemModel = systemModel.withText(
          'en',
          const model.ExerciseText(name: 'Pullup (Updated)'),
        );
        expect(
          () => helper.updateCustomExercise(updatedSystemModel),
          throwsA(isA<Exception>()),
        );

        // Verify name not changed
        final verifySystem = await helper.getExerciseByUuid('system-5');
        expect(verifySystem?.canonicalName, 'Pullup');

        // 2. Try to update user exercise - should succeed
        final updatedUserModel = userModel
            .withText('en', const model.ExerciseText(name: 'Chinup (Updated)'))
            .copyWith(
              mechanic: 'compound',
              forceVector: 'pull',
              movementPattern: 'vertical_pull',
              laterality: 'bilateral',
              difficulty: 'intermediate',
            );
        await helper.updateCustomExercise(updatedUserModel);

        // Verify name changed
        final verifyUser = await helper.getExerciseByUuid('custom-5');
        expect(verifyUser?.canonicalName, 'Chinup (Updated)');
        expect(verifyUser?.mechanic, 'compound');
        expect(verifyUser?.forceVector, 'pull');
        expect(verifyUser?.movementPattern, 'vertical_pull');
        expect(verifyUser?.laterality, 'bilateral');
        expect(verifyUser?.difficulty, 'intermediate');
      });
    });

    group('Exercise Catalog Search Overhaul', () {
      test('searchExercises applies tokenization and word-order invariant matching', () async {
        await helper.insertExercise(
          const model.Exercise(
            texts: {
              'de': model.ExerciseText(
                name: 'Barbell Bench Press',
                description: '',
              ),
              'en': model.ExerciseText(
                name: 'Barbell Bench Press',
                description: '',
              ),
            },
            categoryName: 'Strength',
            primaryMuscles: [],
            secondaryMuscles: [],
          ),
        );
        await helper.insertExercise(
          const model.Exercise(
            texts: {
              'de': model.ExerciseText(
                name: 'Incline Bench Press',
                description: '',
              ),
              'en': model.ExerciseText(
                name: 'Incline Bench Press',
                description: '',
              ),
            },
            categoryName: 'Strength',
            primaryMuscles: [],
            secondaryMuscles: [],
          ),
        );

        // Word-order invariant: "Press Bench Barbell"
        final results = await helper.searchExercises(
          query: 'Press Bench Barbell',
        );

        expect(results.length, 1);
        expect(results.first.canonicalName, 'Barbell Bench Press');
      });

      test('searchExercises scores and ranks by 90-day training history and hierarchical priority', () async {
        // Insert system exercises (source = 'wger', isCustom = false)
        await database
            .into(database.exercises)
            .insert(
              db.ExercisesCompanion(
                id: const drift.Value('bench-press-uuid'),
                categoryName: const drift.Value('Strength'),
                source: const drift.Value('wger'),
                isCustom: const drift.Value(false),
              ),
            );
        await database
            .into(database.exerciseTranslations)
            .insert(
              db.ExerciseTranslationsCompanion.insert(
                exerciseId: 'bench-press-uuid',
                languageCode: 'en',
                name: 'Bench Press',
              ),
            );
        await database
            .into(database.exercises)
            .insert(
              db.ExercisesCompanion(
                id: const drift.Value('incline-bench-press-uuid'),
                categoryName: const drift.Value('Strength'),
                source: const drift.Value('wger'),
                isCustom: const drift.Value(false),
              ),
            );
        await database
            .into(database.exerciseTranslations)
            .insert(
              db.ExerciseTranslationsCompanion.insert(
                exerciseId: 'incline-bench-press-uuid',
                languageCode: 'en',
                name: 'Incline Bench Press',
              ),
            );
        await database
            .into(database.exercises)
            .insert(
              db.ExercisesCompanion(
                id: const drift.Value('dumbbell-bench-press-uuid'),
                categoryName: const drift.Value('Strength'),
                source: const drift.Value('wger'),
                isCustom: const drift.Value(false),
              ),
            );
        await database
            .into(database.exerciseTranslations)
            .insert(
              db.ExerciseTranslationsCompanion.insert(
                exerciseId: 'dumbbell-bench-press-uuid',
                languageCode: 'en',
                name: 'Dumbbell Bench Press',
              ),
            );

        // Log workout and sets:
        // Set log 1: Dumbbell Bench Press, 10 days ago (within 90-day window)
        final workoutLog1 = await _insertWorkout(
          database,
          id: 'workout-1',
          startTime: DateTime.now().subtract(const Duration(days: 10)),
        );
        await _insertSet(
          database,
          workoutId: workoutLog1,
          exerciseId: 'dumbbell-bench-press-uuid',
          exerciseName: 'Dumbbell Bench Press',
        );

        // Set log 2: Incline Bench Press, 100 days ago (outside 90-day window)
        final workoutLog2 = await _insertWorkout(
          database,
          id: 'workout-2',
          startTime: DateTime.now().subtract(const Duration(days: 100)),
        );
        await _insertSet(
          database,
          workoutId: workoutLog2,
          exerciseId: 'incline-bench-press-uuid',
          exerciseName: 'Incline Bench Press',
        );

        // Search for "Bench Press".
        // 1st: Exact match: "Bench Press" (bench-press-uuid)
        // 2nd: History priority (logged in last 90 days): "Dumbbell Bench Press" (dumbbell-bench-press-uuid)
        // 3rd: Fallback prefix match (or custom/alphabetical): "Incline Bench Press" (incline-bench-press-uuid)
        final results = await helper.searchExercises(query: 'Bench Press');

        expect(results.length, 3);
        expect(results[0].uuid, 'bench-press-uuid');
        expect(results[1].uuid, 'dumbbell-bench-press-uuid');
        expect(results[2].uuid, 'incline-bench-press-uuid');
      });

      test('searchExercises matches German umlaut transliterations (ae, oe, ue, ss)', () async {
        await helper.insertExercise(
          const model.Exercise(
            uuid: 'bankdruecken-uuid',
            texts: {
              'de': model.ExerciseText(name: 'Langhantel-Bankdrücken'),
              'en': model.ExerciseText(name: 'Barbell Bench Press'),
            },
            categoryName: 'Chest',
            primaryMuscles: ['chest'],
            secondaryMuscles: [],
          ),
        );
        await helper.insertExercise(
          const model.Exercise(
            uuid: 'ueberkopf-uuid',
            texts: {
              'de': model.ExerciseText(name: 'Überkopfdrücken'),
              'en': model.ExerciseText(name: 'Overhead Press'),
            },
            categoryName: 'Shoulders',
            primaryMuscles: ['shoulders'],
            secondaryMuscles: [],
          ),
        );

        final benchResults = await helper.searchExercises(
          query: 'bankdruecken',
          languageCode: 'de',
        );
        expect(benchResults.any((e) => e.uuid == 'bankdruecken-uuid'), isTrue);

        final ohpResults = await helper.searchExercises(
          query: 'ueberkopfdruecken',
          languageCode: 'de',
        );
        expect(ohpResults.any((e) => e.uuid == 'ueberkopf-uuid'), isTrue);
      });

      test(
        'searchExercises matches singular/plural and gym synonyms',
        () async {
          await helper.insertExercise(
            const model.Exercise(
              uuid: 'klimmzug-uuid',
              texts: {
                'de': model.ExerciseText(name: 'Klimmzug'),
                'en': model.ExerciseText(name: 'Pull-Up'),
              },
              categoryName: 'Back',
              primaryMuscles: ['lats'],
              secondaryMuscles: [],
            ),
          );
          await helper.insertExercise(
            const model.Exercise(
              uuid: 'pushup-uuid',
              texts: {
                'de': model.ExerciseText(name: 'Liegestütz'),
                'en': model.ExerciseText(name: 'Push-Up'),
              },
              categoryName: 'Chest',
              primaryMuscles: ['chest'],
              secondaryMuscles: [],
            ),
          );

          // German plural "Klimmzüge" finds singular "Klimmzug"
          final pullupResults = await helper.searchExercises(
            query: 'Klimmzüge',
            languageCode: 'de',
          );
          expect(pullupResults.any((e) => e.uuid == 'klimmzug-uuid'), isTrue);

          // German plural without umlauts "klimmzuege"
          final pullupNoUmlaut = await helper.searchExercises(
            query: 'klimmzuege',
            languageCode: 'de',
          );
          expect(pullupNoUmlaut.any((e) => e.uuid == 'klimmzug-uuid'), isTrue);

          // English plural "pushups" finds "Liegestütz"
          final pushupResults = await helper.searchExercises(
            query: 'pushups',
            languageCode: 'de',
          );
          expect(pushupResults.any((e) => e.uuid == 'pushup-uuid'), isTrue);
        },
      );

      test('searchExercises prioritizes cross-language exact match ahead of partial matches', () async {
        await helper.insertExercise(
          const model.Exercise(
            uuid: 'bench-press-canonical',
            texts: {
              'de': model.ExerciseText(name: 'Langhantel-Bankdrücken'),
              'en': model.ExerciseText(name: 'Bench Press'),
            },
            categoryName: 'Chest',
            primaryMuscles: ['chest'],
            secondaryMuscles: [],
          ),
        );
        await helper.insertExercise(
          const model.Exercise(
            uuid: 'incline-bench-press',
            texts: {
              'de': model.ExerciseText(name: 'Schrägbankdrücken'),
              'en': model.ExerciseText(name: 'Incline Bench Press'),
            },
            categoryName: 'Chest',
            primaryMuscles: ['chest'],
            secondaryMuscles: [],
          ),
        );

        // In German locale, user types English exact name "Bench Press"
        final results = await helper.searchExercises(
          query: 'Bench Press',
          languageCode: 'de',
        );
        expect(results, isNotEmpty);
        expect(results.first.uuid, 'bench-press-canonical');
      });

      test(
        'searchExercises acronym search (RDL) avoids false-positive substrings',
        () async {
          await helper.insertExercise(
            const model.Exercise(
              uuid: 'rdl-uuid',
              texts: {
                'de': model.ExerciseText(name: 'Rumänisches Kreuzheben'),
                'en': model.ExerciseText(name: 'Romanian Deadlift'),
              },
              categoryName: 'Legs',
              primaryMuscles: ['hamstrings'],
              secondaryMuscles: [],
            ),
          );
          await helper.insertExercise(
            const model.Exercise(
              uuid: 'dutch-running-uuid',
              texts: {
                'de': model.ExerciseText(name: 'Rennen'),
                'nl': model.ExerciseText(name: 'Hardlopen'),
              },
              categoryName: 'Cardio',
              primaryMuscles: ['legs'],
              secondaryMuscles: [],
            ),
          );

          final results = await helper.searchExercises(
            query: 'RDL',
            languageCode: 'de',
          );
          expect(results.any((e) => e.uuid == 'rdl-uuid'), isTrue);
          expect(results.any((e) => e.uuid == 'dutch-running-uuid'), isFalse);
        },
      );

      test('searchExercises with onlyPerformed: true filters out unperformed exercises and populates history metadata', () async {
        final squatUuid = await _insertExercise(
          database,
          id: 'perf-squat-uuid',
          name: 'Kniebeuge',
          category: 'Strength',
          primaryMuscles: '["quads"]',
          insertTranslations: true,
        );
        final benchUuid = await _insertExercise(
          database,
          id: 'perf-bench-uuid',
          name: 'Bankdrücken',
          category: 'Strength',
          primaryMuscles: '["chest"]',
          insertTranslations: true,
        );
        final ohpUuid = await _insertExercise(
          database,
          id: 'perf-ohp-uuid',
          name: 'Schulterdrücken',
          category: 'Strength',
          primaryMuscles: '["shoulders"]',
          insertTranslations: true,
        );

        final workoutTime = DateTime.now().subtract(const Duration(days: 3));
        final workoutId = await _insertWorkout(
          database,
          id: 'perf-workout-1',
          startTime: workoutTime,
        );

        // 2 sets for Squat, 1 set for Bench, 0 for OHP
        await _insertSet(
          database,
          workoutId: workoutId,
          exerciseId: squatUuid,
          exerciseName: 'Kniebeuge',
        );
        await _insertSet(
          database,
          workoutId: workoutId,
          exerciseId: squatUuid,
          exerciseName: 'Kniebeuge',
        );
        await _insertSet(
          database,
          workoutId: workoutId,
          exerciseId: benchUuid,
          exerciseName: 'Bankdrücken',
        );

        final allResults = await helper.searchExercises();
        expect(allResults.any((e) => e.uuid == squatUuid), isTrue);
        expect(allResults.any((e) => e.uuid == benchUuid), isTrue);
        expect(allResults.any((e) => e.uuid == ohpUuid), isTrue);

        final performedOnly = await helper.searchExercises(onlyPerformed: true);
        expect(performedOnly.length, 2);
        expect(performedOnly.any((e) => e.uuid == squatUuid), isTrue);
        expect(performedOnly.any((e) => e.uuid == benchUuid), isTrue);
        expect(performedOnly.any((e) => e.uuid == ohpUuid), isFalse);

        final squat = performedOnly.firstWhere((e) => e.uuid == squatUuid);
        expect(squat.hasHistory, isTrue);
        expect(squat.totalLoggedSets, 2);
        expect(squat.lastPerformedAt, isNotNull);

        final ohpSearchPerformed = await helper.searchExercises(
          query: 'Schulter',
          onlyPerformed: true,
        );
        expect(ohpSearchPerformed, isEmpty);

        final ohpSearchAll = await helper.searchExercises(
          query: 'Schulter',
          onlyPerformed: false,
        );
        expect(ohpSearchAll.any((e) => e.uuid == ohpUuid), isTrue);
        final ohp = ohpSearchAll.firstWhere((e) => e.uuid == ohpUuid);
        expect(ohp.hasHistory, isFalse);
        expect(ohp.totalLoggedSets, 0);
        expect(ohp.lastPerformedAt, isNull);
      });

      test('searchExercises ranks exercises performed >90 days ago ahead of never-performed catalog entries', () async {
        final alphaNeverUuid = await _insertExercise(
          database,
          id: 'alpha-never-performed',
          name: 'Alpha Routine Press',
          category: 'Strength',
          primaryMuscles: '["chest"]',
          insertTranslations: true,
        );
        final zetaOldUuid = await _insertExercise(
          database,
          id: 'zeta-old-performed',
          name: 'Zeta Routine Press',
          category: 'Strength',
          primaryMuscles: '["chest"]',
          insertTranslations: true,
        );

        final oldWorkoutTime = DateTime.now().subtract(
          const Duration(days: 150),
        );
        final oldWorkoutId = await _insertWorkout(
          database,
          id: 'old-workout-150d',
          startTime: oldWorkoutTime,
        );
        await _insertSet(
          database,
          workoutId: oldWorkoutId,
          exerciseId: zetaOldUuid,
          exerciseName: 'Zeta Routine Press',
        );

        final results = await helper.searchExercises(query: 'Routine Press');
        expect(results.length, 2);
        // Zeta was performed (even >90d ago) so receives baseline history priority score (+25)
        // Alpha was never performed (score 0), so Zeta ranks first despite Z > A alphabetical order
        expect(results[0].uuid, zetaOldUuid);
        expect(results[1].uuid, alphaNeverUuid);
      });
    });

    test(
      'getRecoveryAnalytics counts bodyweight and weighted strength only',
      () async {
        final now = DateTime.now();
        final workoutId = await _insertWorkout(
          database,
          id: 'recovery-workout-main',
          startTime: now.subtract(const Duration(hours: 2)),
        );
        final ongoingWorkoutId = await _insertWorkout(
          database,
          id: 'recovery-workout-ongoing',
          startTime: now.subtract(const Duration(hours: 1)),
          status: 'ongoing',
        );

        final pushupId = await _insertExercise(
          database,
          id: 'recovery-pushup',
          name: 'Push-up',
          category: 'Strength',
          primaryMuscles: '["chest"]',
        );
        final pullupId = await _insertExercise(
          database,
          id: 'recovery-weighted-pullup',
          name: 'Weighted Pull-up',
          category: 'Strength',
          primaryMuscles: '["lats"]',
        );
        final warmupId = await _insertExercise(
          database,
          id: 'recovery-shoulder-raise',
          name: 'Shoulder Raise',
          category: 'Strength',
          primaryMuscles: '["front_delts"]',
        );
        final runId = await _insertExercise(
          database,
          id: 'recovery-running',
          name: 'Running',
          category: 'Cardio',
          primaryMuscles: '["quads","hamstrings"]',
        );
        final incompleteId = await _insertExercise(
          database,
          id: 'recovery-lunge',
          name: 'Lunge',
          category: 'Strength',
          primaryMuscles: '["glutes"]',
        );

        await _insertSet(
          database,
          workoutId: workoutId,
          exerciseId: pushupId,
          exerciseName: 'Push-up',
          weight: 0,
          reps: 12,
        );
        await _insertSet(
          database,
          workoutId: workoutId,
          exerciseId: pullupId,
          exerciseName: 'Weighted Pull-up',
          weight: 10,
          reps: 5,
        );
        await _insertSet(
          database,
          workoutId: workoutId,
          exerciseId: warmupId,
          exerciseName: 'Shoulder Raise',
          setType: 'warmup',
          weight: 5,
          reps: 15,
        );
        await _insertSet(
          database,
          workoutId: workoutId,
          exerciseId: runId,
          exerciseName: 'Running',
          reps: 1,
          distance: 5,
          durationSeconds: 1800,
        );
        await _insertSet(
          database,
          workoutId: workoutId,
          exerciseId: incompleteId,
          exerciseName: 'Lunge',
          reps: 10,
          isCompleted: false,
        );
        await _insertSet(
          database,
          workoutId: ongoingWorkoutId,
          exerciseId: incompleteId,
          exerciseName: 'Lunge',
          reps: 10,
        );

        final analytics = await helper.getRecoveryAnalytics(lookbackDays: 30);
        final muscles = _musclesByName(analytics);

        expect(analytics['hasData'], isTrue);
        // 'lats' is mapped to the 'back' major muscle group.
        expect(muscles.keys, containsAll(['chest', 'back']));
        // Recovery v2 weights missing RIR neutrally instead of treating the set
        // as maximal exposure. Reps 9+ keep the full repetition weight.
        expect(muscles['chest']!['lastEquivalentSets'], 0.7);
        // Five reps add the v2 0.9 repetition factor.
        expect(muscles['back']!['lastEquivalentSets'], closeTo(0.63, 0.0001));
        expect(muscles.keys, isNot(contains('front_delts')));
        expect(muscles['quads']!['lastEquivalentSets'], 0.0);
        expect(muscles['hamstrings']!['lastEquivalentSets'], 0.0);
        expect(muscles['glutes']!['lastEquivalentSets'], 0.0);
      },
    );

    test(
      'getRecoveryAnalytics resolves unlinked sets by exercise name snapshot',
      () async {
        final now = DateTime.now();
        final workoutId = await _insertWorkout(
          database,
          id: 'recovery-unlinked-workout',
          startTime: now.subtract(const Duration(hours: 2)),
        );

        final exerciseId = await _insertExercise(
          database,
          id: 'recovery-unlinked-bench',
          name: 'Bench Press',
          category: 'Strength',
          primaryMuscles: '["chest"]',
        );

        await database
            .into(database.exerciseTranslations)
            .insert(
              db.ExerciseTranslationsCompanion(
                exerciseId: drift.Value(exerciseId),
                languageCode: const drift.Value('en'),
                name: const drift.Value('Bench Press'),
              ),
            );

        await _insertSet(
          database,
          workoutId: workoutId,
          exerciseId: null,
          exerciseName: 'Bench Press',
          weight: 80,
          reps: 6,
        );

        final analytics = await helper.getRecoveryAnalytics(lookbackDays: 30);
        final muscles = _musclesByName(analytics);

        expect(analytics['hasData'], isTrue);
        expect(muscles['chest']!['lastEquivalentSets'], closeTo(0.63, 0.0001));
      },
    );

    test(
      'getRecoveryAnalytics retains bounded secondary-muscle exposure',
      () async {
        final now = DateTime.now();
        final workoutId = await _insertWorkout(
          database,
          id: 'recovery-threshold-workout',
          startTime: now.subtract(const Duration(hours: 2)),
        );
        final exerciseId = await _insertExercise(
          database,
          id: 'recovery-secondary-only',
          name: 'Secondary Only Row',
          category: 'Strength',
          primaryMuscles: '[]',
          secondaryMuscles: '["traps"]',
        );

        await _insertSet(
          database,
          workoutId: workoutId,
          exerciseId: exerciseId,
          exerciseName: 'Secondary Only Row',
          weight: 20,
          reps: 10,
        );

        final analytics = await helper.getRecoveryAnalytics(lookbackDays: 30);

        final muscles = _musclesByName(analytics);
        expect(analytics['hasData'], isTrue);
        // Secondary exposure (0.3) with neutral missing-RIR effort (0.7).
        expect(muscles['back']!['lastEquivalentSets'], closeTo(0.21, 0.0001));
      },
    );

    test(
      'getRecoveryAnalytics shows fresh muscles without recent workouts',
      () async {
        final analytics = await helper.getRecoveryAnalytics();
        expect(analytics['hasData'], isTrue);
        expect(analytics['totals'], {
          'recovering': 0,
          'ready': 0,
          'fresh': 13,
          'tracked': 13,
        });
        expect(
          _musclesByName(analytics).keys,
          unorderedEquals(RecoveryDomainService.trackedMuscleGroups),
        );
      },
    );

    test(
      'getRecoveryAnalytics uses fixed lookback instead of stale history',
      () async {
        final now = DateTime.now();
        final oldWorkoutId = await _insertWorkout(
          database,
          id: 'recovery-old-workout',
          startTime: now.subtract(const Duration(days: 30)),
        );
        final recentWorkoutId = await _insertWorkout(
          database,
          id: 'recovery-recent-workout',
          startTime: now.subtract(const Duration(hours: 2)),
        );
        final chestId = await _insertExercise(
          database,
          id: 'recovery-old-bench',
          name: 'Bench Press',
          category: 'Strength',
          primaryMuscles: '["chest"]',
        );
        final bicepsId = await _insertExercise(
          database,
          id: 'recovery-recent-curl',
          name: 'Curl',
          category: 'Strength',
          primaryMuscles: '["biceps"]',
        );

        await _insertSet(
          database,
          workoutId: oldWorkoutId,
          exerciseId: chestId,
          exerciseName: 'Bench Press',
          weight: 80,
          reps: 8,
        );
        await _insertSet(
          database,
          workoutId: recentWorkoutId,
          exerciseId: bicepsId,
          exerciseName: 'Curl',
          weight: 20,
          reps: 8,
        );

        final analytics = await helper.getRecoveryAnalytics();
        final muscles = _musclesByName(analytics);

        expect(RecoveryDomainService.recoveryLookbackDays, 21);
        expect(muscles.keys, contains('biceps'));
        expect(muscles['chest']!['lastEquivalentSets'], 0.0);
      },
    );

    test('syncRoutineWithWorkout preserves correct template set type order (warmups first) when adding warmup sets', () async {
      final routine = await helper.createRoutine('Sync Routine');
      final exercise = await helper.insertExercise(
        const model.Exercise(
          texts: {
            'de': model.ExerciseText(name: 'Bench Press', description: ''),
            'en': model.ExerciseText(name: 'Bench Press', description: ''),
          },
          categoryName: 'Strength',
          primaryMuscles: ['chest'],
          secondaryMuscles: [],
        ),
      );

      final routineEx = await helper.addExerciseToRoutine(
        routine.id!,
        exercise.id!,
      );
      expect(routineEx, isNotNull);

      // Setup initial template: 1 warmup, 2 normal sets
      final templateSets = [
        SetTemplate(setType: 'warmup', targetReps: '15'),
        SetTemplate(setType: 'normal', targetReps: '10'),
        SetTemplate(setType: 'normal', targetReps: '10'),
      ];
      await helper.replaceSetTemplatesForExercise(routineEx!.id!, templateSets);

      // Start workout log
      final workoutLog = await helper.startWorkout(routineName: 'Sync Routine');

      // Associate with routine
      final routineRow = await (database.select(
        database.routines,
      )..where((tbl) => tbl.localId.equals(routine.id!))).getSingle();

      await (database.update(
        database.workoutLogs,
      )..where((tbl) => tbl.localId.equals(workoutLog.id!))).write(
        db.WorkoutLogsCompanion(routineId: drift.Value(routineRow.id)),
      );

      // Insert completed logs (added a warmup set at the end or logged two warmups)
      await helper.insertSetLog(
        domain_set.SetLog(
          workoutLogId: workoutLog.id!,
          exerciseName: 'Bench Press',
          setType: 'warmup',
          reps: 15,
          isCompleted: true,
          logOrder: 0,
        ),
      );
      await helper.insertSetLog(
        domain_set.SetLog(
          workoutLogId: workoutLog.id!,
          exerciseName: 'Bench Press',
          setType: 'warmup',
          reps: 12,
          isCompleted: true,
          logOrder: 1,
        ),
      );
      await helper.insertSetLog(
        domain_set.SetLog(
          workoutLogId: workoutLog.id!,
          exerciseName: 'Bench Press',
          setType: 'normal',
          reps: 10,
          isCompleted: true,
          logOrder: 2,
        ),
      );
      await helper.insertSetLog(
        domain_set.SetLog(
          workoutLogId: workoutLog.id!,
          exerciseName: 'Bench Press',
          setType: 'normal',
          reps: 10,
          isCompleted: true,
          logOrder: 3,
        ),
      );

      // Synchronize
      await helper.syncRoutineWithWorkout(
        routineUuid: routineRow.id,
        workoutLogId: workoutLog.id!,
      );

      // Verify template order is: warmup, warmup, normal, normal
      final updatedRoutine = await helper.getRoutineById(routine.id!);
      expect(updatedRoutine, isNotNull);
      expect(updatedRoutine!.exercises.length, 1);

      final updatedTemplates = updatedRoutine.exercises.first.setTemplates;
      expect(updatedTemplates.length, 4);
      expect(updatedTemplates[0].setType, 'warmup');
      expect(updatedTemplates[1].setType, 'warmup');
      expect(updatedTemplates[2].setType, 'normal');
      expect(updatedTemplates[3].setType, 'normal');
    });

    test(
      'createRoutineFromWorkout correctly creates a routine from a workout log',
      () async {
        // 1. Setup exercises
        final squatId = await _insertExercise(
          database,
          id: 'squat-uuid',
          name: 'Squat',
          category: 'Strength',
          primaryMuscles: '["quads"]',
        );
        final benchId = await _insertExercise(
          database,
          id: 'bench-uuid',
          name: 'Bench Press',
          category: 'Strength',
          primaryMuscles: '["chest"]',
        );

        // 2. Create a workout log
        final workoutLogIdStr = await _insertWorkout(
          database,
          id: 'workout-for-creation',
          startTime: DateTime.now(),
        );

        // 3. Add sets to the workout log.
        // Exercise 1: Squat. Let's add normal set, warmup set (out of order, e.g. normal first then warmup), and an incomplete set (which should be skipped, isCompleted: false).
        // Normal set 1 (order 0)
        await _insertSet(
          database,
          workoutId: workoutLogIdStr,
          exerciseId: squatId,
          exerciseName: 'Squat',
          setType: 'normal',
          weight: 100.0,
          reps: 5,
          isCompleted: true,
        );
        // Warmup set 1 (order 1)
        await _insertSet(
          database,
          workoutId: workoutLogIdStr,
          exerciseId: squatId,
          exerciseName: 'Squat',
          setType: 'warmup',
          weight: 60.0,
          reps: 8,
          isCompleted: true,
        );
        // Incomplete set (order 2) - should not be included
        await _insertSet(
          database,
          workoutId: workoutLogIdStr,
          exerciseId: squatId,
          exerciseName: 'Squat',
          setType: 'normal',
          weight: 100.0,
          reps: 5,
          isCompleted: false,
        );

        // Exercise 2: Bench Press. Add completed sets with rest times.
        // Normal set 1 (order 3) with rest time 90s (mapped to restTimeSeconds)
        await database
            .into(database.setLogs)
            .insert(
              db.SetLogsCompanion(
                workoutLogId: drift.Value(workoutLogIdStr),
                exerciseId: drift.Value(benchId),
                exerciseNameSnapshot: drift.Value('Bench Press'),
                setType: drift.Value('normal'),
                weight: drift.Value(80.0),
                reps: drift.Value(10),
                isCompleted: drift.Value(true),
                restTimeSeconds: drift.Value(90),
              ),
            );

        // We need localId (int) of workoutLog. Let's find it.
        final workoutLog = await database
            .select(database.workoutLogs)
            .getSingle();

        // 4. Create routine from workout log
        final routine = await helper.createRoutineFromWorkout(
          workoutLogId: workoutLog.localId,
          name: 'New Custom Routine',
        );

        expect(routine, isNotNull);
        expect(routine.name, 'New Custom Routine');

        // 5. Verify database records
        // Verify Routine is created
        final dbRoutine = await helper.getRoutineById(routine.id!);
        expect(dbRoutine, isNotNull);
        expect(dbRoutine!.name, 'New Custom Routine');

        // Verify RoutineExercises
        expect(dbRoutine.exercises.length, 2);

        // Exercise 1 (Index 0): Squat
        final squatExercise = dbRoutine.exercises[0];
        expect(squatExercise.exercise.uuid, squatId);

        // Check set templates for squat: warmup first (weight 60, reps 8), normal second (weight 100, reps 5)
        expect(squatExercise.setTemplates.length, 2); // Excluded incomplete
        expect(squatExercise.setTemplates[0].setType, 'warmup');
        expect(squatExercise.setTemplates[0].targetWeight, 60.0);
        expect(squatExercise.setTemplates[0].targetReps, '8');

        expect(squatExercise.setTemplates[1].setType, 'normal');
        expect(squatExercise.setTemplates[1].targetWeight, 100.0);
        expect(squatExercise.setTemplates[1].targetReps, '5');

        // Exercise 2 (Index 1): Bench Press
        final benchExercise = dbRoutine.exercises[1];
        expect(benchExercise.exercise.uuid, benchId);
        expect(benchExercise.pauseSeconds, 90); // Mapped rest time

        expect(benchExercise.setTemplates.length, 1);
        expect(benchExercise.setTemplates[0].setType, 'normal');
        expect(benchExercise.setTemplates[0].targetWeight, 80.0);
        expect(benchExercise.setTemplates[0].targetReps, '10');
      },
    );
  });
}

Future<String> _insertExercise(
  db.AppDatabase database, {
  required String id,
  required String name,
  required String category,
  required String primaryMuscles,
  String secondaryMuscles = '[]',
  bool insertTranslations = false,
}) async {
  final row = await database
      .into(database.exercises)
      .insertReturning(
        db.ExercisesCompanion(
          id: drift.Value(id),
          categoryName: drift.Value(category),
          musclesPrimary: drift.Value(primaryMuscles),
          musclesSecondary: drift.Value(secondaryMuscles),
        ),
      );
  if (insertTranslations) {
    await database
        .into(database.exerciseTranslations)
        .insert(
          db.ExerciseTranslationsCompanion.insert(
            exerciseId: row.id,
            languageCode: 'de',
            name: name,
          ),
          mode: drift.InsertMode.insertOrReplace,
        );
    await database
        .into(database.exerciseTranslations)
        .insert(
          db.ExerciseTranslationsCompanion.insert(
            exerciseId: row.id,
            languageCode: 'en',
            name: name,
          ),
          mode: drift.InsertMode.insertOrReplace,
        );
  }
  return row.id;
}

Future<String> _insertWorkout(
  db.AppDatabase database, {
  required String id,
  required DateTime startTime,
  String status = 'completed',
}) async {
  final row = await database
      .into(database.workoutLogs)
      .insertReturning(
        db.WorkoutLogsCompanion(
          id: drift.Value(id),
          startTime: drift.Value(startTime),
          endTime: drift.Value(startTime.add(const Duration(hours: 1))),
          status: drift.Value(status),
        ),
      );
  return row.id;
}

Future<void> _insertSet(
  db.AppDatabase database, {
  required String workoutId,
  required String? exerciseId,
  required String exerciseName,
  String setType = 'normal',
  double? weight,
  int? reps,
  bool isCompleted = true,
  double? distance,
  int? durationSeconds,
}) async {
  await database
      .into(database.setLogs)
      .insert(
        db.SetLogsCompanion(
          workoutLogId: drift.Value(workoutId),
          exerciseId: exerciseId == null
              ? const drift.Value.absent()
              : drift.Value(exerciseId),
          exerciseNameSnapshot: drift.Value(exerciseName),
          setType: drift.Value(setType),
          weight: weight == null
              ? const drift.Value.absent()
              : drift.Value(weight),
          reps: reps == null ? const drift.Value.absent() : drift.Value(reps),
          isCompleted: drift.Value(isCompleted),
          distance: distance == null
              ? const drift.Value.absent()
              : drift.Value(distance),
          durationSeconds: durationSeconds == null
              ? const drift.Value.absent()
              : drift.Value(durationSeconds),
        ),
      );
}

Map<String, Map<String, dynamic>> _musclesByName(
  Map<String, dynamic> analytics,
) {
  return {
    for (final muscle
        in (analytics['muscles'] as List<dynamic>).cast<Map<String, dynamic>>())
      muscle['muscleGroup'] as String: muscle,
  };
}
