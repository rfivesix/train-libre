@TestOn('vm')
library;

import 'dart:io';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:train_libre/core/infrastructure/basis_data_manager.dart';
import 'package:train_libre/data/database_helper.dart';
import 'package:train_libre/data/drift_database.dart';
import 'package:train_libre/features/exercise_catalog/domain/exercise_locale_chain.dart';
import 'package:train_libre/features/exercise_catalog/domain/exercise_search_index.dart';
import 'package:train_libre/features/workout/data/sources/workout_local_data_source.dart';

const String kFixturePath = 'test/fixtures/exercise_catalog/v2_min.db';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();

  group('Intelligent multilingual & semantic exercise search (v2 fixture)', () {
    late AppDatabase db;
    late WorkoutLocalDataSource source;

    setUpAll(() async {
      sqflite.databaseFactory = databaseFactoryFfi;
      db = AppDatabase(NativeDatabase.memory());
      DatabaseHelper.setDriftDb(db);
      BasisDataManager.instance.invalidateCatalogPresenceCache();
      ExerciseLocaleChain.invalidate();
      await BasisDataManager.instance.importExerciseCatalogFromFileForTesting(
        File(kFixturePath).absolute.path,
      );
      ExerciseLocaleChain.invalidate();
      source = WorkoutLocalDataSource.forTesting(db);

      // Seed representative chest, pull, dumbbell, and cable exercises so
      // semantic combinations can be tested deterministically on top of v2_min.
      Future<void> seedExercise({
        required String id,
        required String nameDe,
        required String nameEn,
        String? nameFr,
        String? nameIt,
        String? nameEs,
        String? nameSv,
        required String category,
        required String forceVector,
        required String movementPattern,
        required String primaryEquipment,
        required String mechanic,
        List<String> primaryMuscles = const [],
        List<String> secondaryMuscles = const [],
        List<String> tags = const [],
      }) async {
        await db.into(db.exercises).insertOnConflictUpdate(
          ExercisesCompanion.insert(
            id: Value(id),
            source: const Value('wger'),
            status: const Value('active'),
            categoryName: Value(category),
            forceVector: Value(forceVector),
            movementPattern: Value(movementPattern),
            primaryEquipment: Value(primaryEquipment),
            mechanic: Value(mechanic),
            musclesPrimary: Value('["${primaryMuscles.join('","')}"]'),
            musclesSecondary: Value('["${secondaryMuscles.join('","')}"]'),
          ),
        );
        final translations = <String, String>{
          'de': nameDe,
          'en': nameEn,
          'fr': ?nameFr,
          'it': ?nameIt,
          'es': ?nameEs,
          'sv': ?nameSv,
        };
        for (final entry in translations.entries) {
          await db.into(db.exerciseTranslations).insertOnConflictUpdate(
            ExerciseTranslationsCompanion.insert(
              exerciseId: id,
              languageCode: entry.key,
              name: entry.value,
            ),
          );
        }
        for (final m in primaryMuscles) {
          await db.into(db.exerciseMuscles).insertOnConflictUpdate(
            ExerciseMusclesCompanion.insert(
              exerciseId: id,
              muscleId: m,
              role: 'primary',
            ),
          );
        }
        for (final m in secondaryMuscles) {
          await db.into(db.exerciseMuscles).insertOnConflictUpdate(
            ExerciseMusclesCompanion.insert(
              exerciseId: id,
              muscleId: m,
              role: 'secondary',
            ),
          );
        }
        await db.into(db.exerciseEquipment).insertOnConflictUpdate(
          ExerciseEquipmentCompanion.insert(
            exerciseId: id,
            equipmentId: primaryEquipment,
            kind: 'primary',
          ),
        );
        for (final tag in tags) {
          await db.into(db.exerciseTags).insertOnConflictUpdate(
            ExerciseTagsCompanion.insert(exerciseId: id, tag: tag),
          );
        }
      }

      await seedExercise(
        id: 'sem-bench-bb',
        nameDe: 'Bankdrücken',
        nameEn: 'Barbell Bench Press',
        nameFr: 'Développé couché',
        nameIt: 'Panca piana',
        nameEs: 'Press de banca',
        nameSv: 'Bänkpress',
        category: 'Chest',
        forceVector: 'push',
        movementPattern: 'horizontal_push',
        primaryEquipment: 'barbell',
        mechanic: 'compound',
        primaryMuscles: ['pectoralis_major'],
        secondaryMuscles: ['triceps'],
        tags: ['main_lift'],
      );
      await seedExercise(
        id: 'sem-chest-press',
        nameDe: 'Brustpresse',
        nameEn: 'Chest Press',
        category: 'Chest',
        forceVector: 'push',
        movementPattern: 'horizontal_push',
        primaryEquipment: 'machine',
        mechanic: 'compound',
        primaryMuscles: ['pectoralis_major'],
        secondaryMuscles: ['triceps'],
      );
      await seedExercise(
        id: 'sem-fly-db',
        nameDe: 'Fliegende mit Kurzhanteln',
        nameEn: 'Dumbbell Flyes',
        category: 'Chest',
        forceVector: 'push',
        movementPattern: 'horizontal_push',
        primaryEquipment: 'dumbbell',
        mechanic: 'isolation',
        primaryMuscles: ['pectoralis_major'],
      );
      await seedExercise(
        id: 'sem-dips',
        nameDe: 'Dips am Holm',
        nameEn: 'Parallel Bar Dips',
        category: 'Arms',
        forceVector: 'push',
        movementPattern: 'vertical_push',
        primaryEquipment: 'bodyweight',
        mechanic: 'compound',
        primaryMuscles: ['triceps'],
        secondaryMuscles: ['pectoralis_major'],
      );
      await seedExercise(
        id: 'sem-lat-cable',
        nameDe: 'Latzug zur Brust',
        nameEn: 'Lat Pulldown',
        category: 'Back',
        forceVector: 'pull',
        movementPattern: 'vertical_pull',
        primaryEquipment: 'cable',
        mechanic: 'compound',
        primaryMuscles: ['latissimus_dorsi'],
        secondaryMuscles: ['biceps'],
      );
    });

    tearDownAll(() async {
      await db.close();
      ExerciseLocaleChain.invalidate();
      ExerciseSearchIndex.invalidateAll();
    });

    Future<List<String>> searchIds(String q, {String lang = 'de'}) async {
      final res = await source.searchExercises(query: q, languageCode: lang);
      return res.map((e) => e.uuid ?? '').toList();
    }

    test('category and primary muscle terms find exercises across languages', () async {
      for (final term in [
        'Brust',
        'Chest',
        'Pecs',
        'Poitrine',
        'Petto',
        'Pecho',
        'Bröst',
        '胸部',
      ]) {
        final ids = await searchIds(term);
        expect(
          ids,
          containsAll(['sem-chest-press', 'sem-bench-bb', 'sem-fly-db']),
          reason: 'Query "$term" should match all chest exercises',
        );
      }

      // Direct name match ("Brustpresse") outranks category/muscle matches ("Bankdrücken").
      final brustIds = await searchIds('Brust');
      expect(
        brustIds.indexOf('sem-chest-press'),
        lessThan(brustIds.indexOf('sem-bench-bb')),
      );
      // Primary muscle ("Bankdrücken") outranks secondary muscle ("Dips am Holm").
      expect(
        brustIds.indexOf('sem-bench-bb'),
        lessThan(brustIds.indexOf('sem-dips')),
      );
    });

    test('force vectors and movement patterns match semantically', () async {
      final pullIds = await searchIds('Pull');
      expect(pullIds, contains('sem-lat-cable'));
      expect(pullIds, isNot(contains('sem-bench-bb')));

      final ziehenIds = await searchIds('Ziehen');
      expect(ziehenIds, contains('sem-lat-cable'));

      final pushIds = await searchIds('Push');
      expect(pushIds, containsAll(['sem-bench-bb', 'sem-chest-press', 'sem-fly-db']));
      expect(pushIds, isNot(contains('sem-lat-cable')));
    });

    test('compositional multi-token queries combine region + equipment / force + equipment', () async {
      final brustKh = await searchIds('Brust Kurzhantel');
      expect(brustKh, contains('sem-fly-db'));
      expect(brustKh, isNot(contains('sem-bench-bb')));
      expect(brustKh, isNot(contains('sem-chest-press')));

      final pullKabel = await searchIds('Pull Kabel');
      expect(pullKabel, contains('sem-lat-cable'));
      expect(pullKabel, isNot(contains('sem-fly-db')));

      final oberkoerper = await searchIds('Oberkörper');
      expect(oberkoerper, containsAll(['sem-bench-bb', 'sem-lat-cable']));

      final brustIsolation = await searchIds('Brust Isolation');
      expect(brustIsolation, contains('sem-fly-db'));
      expect(brustIsolation, isNot(contains('sem-bench-bb')));
    });

    test('typo tolerance finds misspelled names and concepts', () async {
      expect(await searchIds('Bankdrüken'), contains('sem-bench-bb'));
      expect(await searchIds('Brustprese'), contains('sem-chest-press'));
      expect(await searchIds('Brsut'), contains('sem-bench-bb'));
    });

    test('short acronyms do not match unrelated interior substrings', () async {
      // "kh" (Kurzhantel) should match dumbbell exercises, not words containing "kh".
      final khIds = await searchIds('kh');
      expect(khIds, contains('sem-fly-db'));
      expect(khIds, isNot(contains('sem-bench-bb')));
    });

    test('direct DB inserts are automatically detected via fingerprint', () async {
      await db.into(db.exercises).insert(
        ExercisesCompanion.insert(
          id: const Value('direct-insert-1'),
          source: const Value('user'),
          isCustom: const Value(true),
          categoryName: const Value('Chest'),
        ),
      );
      await db.into(db.exerciseTranslations).insert(
        ExerciseTranslationsCompanion.insert(
          exerciseId: 'direct-insert-1',
          languageCode: 'de',
          name: 'Überzug Spezial',
        ),
      );

      final ids = await searchIds('Überzug Spezial');
      expect(ids, contains('direct-insert-1'));
    });

    test('workout history prioritizes frequently/recently trained exercises within tier', () async {
      await db.into(db.workoutLogs).insert(
        WorkoutLogsCompanion.insert(
          id: const Value('w-hist-1'),
          startTime: DateTime.now().subtract(const Duration(days: 2)),
          status: const Value('completed'),
        ),
      );
      await db.into(db.setLogs).insert(
        SetLogsCompanion.insert(
          workoutLogId: 'w-hist-1',
          exerciseId: const Value('sem-fly-db'),
          exerciseNameSnapshot: const Value('Fliegende mit Kurzhanteln'),
          weight: const Value(20),
          reps: const Value(12),
          logOrder: const Value(1),
          isCompleted: const Value(true),
          setType: const Value('normal'),
        ),
      );

      // Querying "Brust": sem-chest-press has name match (tier 3), while
      // sem-fly-db and sem-bench-bb are both category/primary-muscle (tier 4).
      // History should place sem-fly-db ahead of sem-bench-bb!
      final brustIds = await searchIds('Brust');
      expect(
        brustIds.indexOf('sem-fly-db'),
        lessThan(brustIds.indexOf('sem-bench-bb')),
      );
    });
  });

  group('Performance & scaling with 1000 exercises + 5000 set_logs', () {
    late AppDatabase db;
    late WorkoutLocalDataSource source;

    setUpAll(() async {
      sqflite.databaseFactory = databaseFactoryFfi;
      db = AppDatabase(NativeDatabase.memory());
      DatabaseHelper.setDriftDb(db);
      source = WorkoutLocalDataSource.forTesting(db);

      await db.transaction(() async {
        for (var i = 0; i < 1000; i++) {
          final id = 'perf-ex-$i';
          final cat = i % 4 == 0 ? 'Chest' : (i % 4 == 1 ? 'Back' : 'Legs');
          await db.into(db.exercises).insert(
            ExercisesCompanion.insert(
              id: Value(id),
              source: const Value('wger'),
              status: const Value('active'),
              categoryName: Value(cat),
              forceVector: Value(i % 2 == 0 ? 'push' : 'pull'),
              primaryEquipment: Value(i % 3 == 0 ? 'dumbbell' : 'barbell'),
            ),
          );
          await db.into(db.exerciseTranslations).insert(
            ExerciseTranslationsCompanion.insert(
              exerciseId: id,
              languageCode: 'de',
              name: 'Übung Nummer $i',
            ),
          );
          await db.into(db.exerciseTranslations).insert(
            ExerciseTranslationsCompanion.insert(
              exerciseId: id,
              languageCode: 'en',
              name: 'Exercise Number $i',
            ),
          );
        }

        await db.into(db.workoutLogs).insert(
          WorkoutLogsCompanion.insert(
            id: const Value('perf-w-1'),
            startTime: DateTime.now(),
            status: const Value('completed'),
          ),
        );
        for (var s = 0; s < 5000; s++) {
          final exIdx = s % 250;
          await db.into(db.setLogs).insert(
            SetLogsCompanion.insert(
              workoutLogId: 'perf-w-1',
              exerciseId: Value('perf-ex-$exIdx'),
              exerciseNameSnapshot: Value('Übung Nummer $exIdx'),
              weight: const Value(60),
              reps: const Value(10),
              logOrder: Value(s),
              isCompleted: const Value(true),
              setType: const Value('normal'),
            ),
          );
        }
      });
    });

    tearDownAll(() async {
      await db.close();
      ExerciseSearchIndex.invalidateAll();
    });

    test('cold load + warm searches complete rapidly', () async {
      final coldSw = Stopwatch()..start();
      final initial = await source.searchExercises(languageCode: 'de');
      coldSw.stop();
      expect(initial.length, 200);

      final warmSw = Stopwatch()..start();
      final chestDb = await source.searchExercises(
        query: 'Brust Kurzhantel',
        languageCode: 'de',
      );
      warmSw.stop();
      expect(chestDb, isNotEmpty);
      expect(warmSw.elapsedMilliseconds, lessThan(500));
      // Record timings for visibility in test output.
      // ignore: avoid_print
      print(
        '[ExerciseSearch Perf] 1000 exercises / 5000 sets: '
        'cold=${coldSw.elapsedMilliseconds}ms, warm=${warmSw.elapsedMilliseconds}ms',
      );
    });
  });
}
