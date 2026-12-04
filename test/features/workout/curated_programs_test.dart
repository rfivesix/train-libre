import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite;
import 'package:train_libre/data/database_helper.dart';
import 'package:train_libre/data/drift_database.dart';
import 'package:train_libre/features/workout/data/curated_library.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('all published programs resolve to the bundled catalog and import with their prescriptions', () async {
    final catalog = sqlite.sqlite3.open(
      'assets/db/train_libre_training.db',
      mode: sqlite.OpenMode.readOnly,
    );
    addTearDown(catalog.close);
    final db = AppDatabase(NativeDatabase.memory());
    DatabaseHelper.setDriftDb(db);
    addTearDown(() async => DatabaseHelper.closeAndResetDriftDb());
    final templates = CuratedLibrary.templates;
    final plans = templates.where((t) => t.type == 'plan').toList();
    final routines = templates.where((t) => t.type == 'routine').toList();
    expect(plans, hasLength(7));
    expect(routines, hasLength(23));
    expect(templates.map((t) => t.id).toSet(), hasLength(templates.length));
    expect(
      routines.map((r) => r.title('en')).toSet(),
      hasLength(routines.length),
    );
    expect(
      plans.map(
        (p) => (p.payload.data['days'] as List).whereType<Map>().length,
      ),
      [5, 2, 3, 3, 4, 5, 6],
    );
    for (final template in templates) {
      for (final language in ['de', 'fr', 'ja']) {
        expect(template.title(language), template.title('en'));
        expect(template.description(language), template.description('en'));
      }
      if (template.type == 'plan') {
        for (final day
            in (template.payload.data['days'] as List).whereType<Map>()) {
          expect((day['titles'] as Map).keys, ['en']);
          expect((day['descriptions'] as Map).keys, ['en']);
        }
      }
    }
    final ids = <String>{};
    for (final plan in plans) {
      for (final day in (plan.payload.data['days'] as List).whereType<Map>()) {
        for (final exercise in (day['d'] as Map)['exercises'] as List) {
          final id = (exercise as Map)['uuid'] as String;
          ids.add(id);
          final found = catalog.select(
            'SELECT status FROM exercises WHERE id = ?',
            [id],
          );
          expect(found, hasLength(1), reason: 'Missing exercise $id');
          expect(
            found.single['status'],
            'active',
            reason: 'Inactive exercise $id',
          );
        }
      }
    }
    for (final routine in routines) {
      for (final raw in routine.payload.data['exercises'] as List) {
        final row = raw as Map;
        final id = row['uuid'] as String;
        ids.add(id);
        final found = catalog.select(
          'SELECT status, primary_equipment FROM exercises WHERE id = ?',
          [id],
        );
        expect(found, hasLength(1), reason: 'Missing exercise $id');
        expect(
          found.single['status'],
          'active',
          reason: 'Inactive exercise $id',
        );
        expect(row['pause'], greaterThanOrEqualTo(90));
        final sets = (row['sets'] as List).cast<Map>();
        final warmups = sets.where((s) => s['type'] == 'warmup').toList();
        final normalSets = sets.where((s) => s['type'] == 'normal').toList();
        expect(warmups.length, inInclusiveRange(0, 2));
        expect(normalSets.length, inInclusiveRange(2, 3));
        for (final set in normalSets) {
          expect(set['reps'], matches(RegExp(r'^\d+-\d+$')));
          expect(set['rir'], inInclusiveRange(1, 2));
        }
      }
    }

    final dumbbellPlan = plans.singleWhere(
      (p) => p.id == 'train-libre.dumbbell-home-3',
    );
    for (final day
        in (dumbbellPlan.payload.data['days'] as List).whereType<Map>()) {
      final exercises = (day['d'] as Map)['exercises'] as List;
      for (final raw in exercises) {
        final id = (raw as Map)['uuid'] as String;
        final row = catalog.select(
          'SELECT primary_equipment FROM exercises WHERE id = ?',
          [id],
        );
        expect(
          row.single['primary_equipment'],
          'dumbbell',
          reason: 'Non-dumbbell exercise $id in dumbbell-home-3',
        );
      }
    }

    for (final id in ids) {
      await db
          .into(db.exercises)
          .insert(
            ExercisesCompanion(
              id: drift.Value(id),
              status: const drift.Value('active'),
            ),
          );
      await db
          .into(db.exerciseTranslations)
          .insert(
            ExerciseTranslationsCompanion(
              exerciseId: drift.Value(id),
              languageCode: const drift.Value('en'),
              name: drift.Value('Exercise $id'),
            ),
          );
    }
    const repository = CuratedLibraryRepository();
    for (final template in templates) {
      expect(
        await repository.importTemplate(template, languageCode: 'de'),
        isNotEmpty,
        reason: template.id,
      );
    }
    final importedPlans = await db.select(db.trainingPlans).get();
    expect(
      importedPlans.map((p) => p.name),
      containsAll(plans.map((p) => p.title('en'))),
    );
    final importedRoutines = await db.select(db.routines).get();
    expect(
      importedRoutines.map((r) => r.name),
      containsAll(routines.map((r) => r.title('en'))),
    );
    final rows = await db.select(db.routineExercises).get();
    expect(rows.any((r) => r.pauseSeconds != null), isTrue);
    expect(rows.any((r) => r.notes?.contains('warm-up') ?? false), isTrue);
    final sets = await db.select(db.routineSetTemplates).get();
    expect(sets.any((s) => s.setType == 'warmup'), isTrue);
    expect(sets.any((s) => s.targetRpe == 8.5), isTrue);
    for (final exercise in rows) {
      for (final set in sets.where((s) => s.routineExerciseId == exercise.id)) {
        if (exercise.exerciseId == '475') {
          expect(set.targetWeight, anyOf(isNull, 0.0));
        } else {
          expect(set.targetWeight, isNull, reason: exercise.exerciseId);
        }
      }
    }
    final pullUpIds = rows
        .where((row) => row.exerciseId == '475')
        .map((row) => row.id)
        .toSet();
    expect(
      sets.where((set) => pullUpIds.contains(set.routineExerciseId) &&
          set.targetWeight == 0.0),
      hasLength(7),
    );
    final rowingExercises = rows.where((row) => row.exerciseId == '1093');
    expect(rowingExercises, hasLength(3));
    for (final exercise in rowingExercises) {
      final rowingSets = sets.where((set) => set.routineExerciseId == exercise.id);
      expect(rowingSets, hasLength(1));
      expect(rowingSets.single.targetReps, '05:00');
      expect(rowingSets.single.targetRir, 5);
    }
    expect(
      sets.any(
        (s) =>
            s.setType == 'normal' &&
            s.targetRepMin == 8 &&
            s.targetRepMax == 12 &&
            s.targetRir == 2,
      ),
      isTrue,
    );
    expect(
      sets.any(
        (s) =>
            s.setType == 'normal' &&
            s.targetRepMin == 10 &&
            s.targetRepMax == 12 &&
            s.targetRir == 1,
      ),
      isTrue,
    );
  });
}
