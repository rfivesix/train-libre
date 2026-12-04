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
    expect(plans, hasLength(3));
    expect(routines, hasLength(13));
    expect(
      plans.map(
        (p) => (p.payload.data['days'] as List).whereType<Map>().length,
      ),
      [3, 4, 6],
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
    for (final routine in routines) {
      for (final raw in routine.payload.data['exercises'] as List) {
        final row = raw as Map;
        final id = row['uuid'] as String;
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
        expect(row['pause'], greaterThanOrEqualTo(90));
        final sets = (row['sets'] as List).cast<Map>();
        expect(sets.where((s) => s['type'] == 'normal'), isNotEmpty);
        for (final set in sets.where((s) => s['type'] == 'normal')) {
          expect(set['reps'], matches(RegExp(r'^\d+-\d+$')));
          expect(set['rir'], 2);
        }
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
    expect(rows.where((r) => r.pauseSeconds != null), hasLength(rows.length));
    expect(rows.any((r) => r.notes?.contains('warm-up sets') ?? false), isTrue);
    final sets = await db.select(db.routineSetTemplates).get();
    expect(sets.any((s) => s.setType == 'warmup'), isTrue);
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
  });
}
