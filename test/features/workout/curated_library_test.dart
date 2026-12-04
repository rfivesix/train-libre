import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:train_libre/data/database_helper.dart';
import 'package:train_libre/data/drift_database.dart';
import 'package:train_libre/features/workout/data/curated_library.dart';
import 'package:train_libre/features/sharing/share_link_codec.dart';

final _routineA = ShareLinkPayload('routine', 'Test routine A', {
  'exercises': [
    for (final id in ['1551', '1312'])
      {
        'uuid': id,
        'name': 'Exercise $id',
        'pause': 90,
        'sets': [
          {'type': 'normal', 'reps': '8-12'},
        ],
      },
  ],
});
final _routineB = ShareLinkPayload('routine', 'Test routine B', {
  'exercises': [
    for (final id in ['475', '81'])
      {
        'uuid': id,
        'name': 'Exercise $id',
        'pause': 90,
        'sets': [
          {'type': 'normal', 'reps': '8-12'},
        ],
      },
  ],
});
final _plan = CuratedTemplate(
  id: 'test.plan',
  version: 1,
  authorId: 'test',
  author: 'test',
  type: 'plan',
  titles: const {'en': 'Test plan', 'de': 'Testplan'},
  descriptions: const {'en': '', 'de': ''},
  payload: ShareLinkPayload('plan', 'Test plan', {
    'kind': 'week',
    'days': [
      {
        ..._routineA.toJson(),
        'titles': {'en': 'Test routine A', 'de': 'Testroutine A'},
      },
      null,
      {
        ..._routineB.toJson(),
        'titles': {'en': 'Test routine B', 'de': 'Testroutine B'},
      },
      null,
      null,
      null,
      null,
    ],
  }),
);
final _routine = CuratedTemplate(
  id: 'test.routine',
  version: 1,
  authorId: 'test',
  author: 'test',
  type: 'routine',
  titles: const {'en': 'Test routine A'},
  descriptions: const {'en': ''},
  payload: _routineA,
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase database;
  const repository = CuratedLibraryRepository();

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    DatabaseHelper.setDriftDb(database);
    for (final id in ['1551', '1312', '475', '81']) {
      await database
          .into(database.exercises)
          .insert(
            ExercisesCompanion(
              id: drift.Value(id),
              source: const drift.Value('base'),
              status: const drift.Value('active'),
            ),
          );
      await database
          .into(database.exerciseTranslations)
          .insert(
            ExerciseTranslationsCompanion(
              exerciseId: drift.Value(id),
              languageCode: const drift.Value('en'),
              name: drift.Value('Exercise $id'),
            ),
          );
    }
  });

  tearDown(() async => database.close());

  test(
    'plan import creates two routines, keeps inactive, and is idempotent',
    () async {
      final template = _plan;
      final planId = await repository.importTemplate(
        template,
        languageCode: 'de',
      );
      expect(await repository.importTemplate(template), planId);
      expect(await repository.findImported(template), planId);
      final plans = await database.select(database.trainingPlans).get();
      expect(plans, hasLength(1));
      expect(plans.single.name, 'Testplan');
      expect(plans.single.isActive, isFalse);
      final routines = await database.select(database.routines).get();
      expect(routines, hasLength(2));
      expect(
        routines.map((routine) => routine.name),
        containsAll(['Testroutine A', 'Testroutine B']),
      );
      expect(
        await database.select(database.routineExercises).get(),
        hasLength(4),
      );
      expect(
        await database.select(database.curatedTemplateImports).get(),
        hasLength(1),
      );

      final secondId = await repository.importTemplate(
        template,
        createAnotherCopy: true,
      );
      expect(secondId, isNot(planId));
      expect(await database.select(database.trainingPlans).get(), hasLength(2));
    },
  );

  test('missing exercise aborts the entire import', () async {
    await (database.delete(
      database.exercises,
    )..where((row) => row.id.equals('81'))).go();
    await expectLater(repository.importTemplate(_plan), throwsFormatException);
    expect(await database.select(database.trainingPlans).get(), isEmpty);
    expect(await database.select(database.routines).get(), isEmpty);
    expect(
      await database.select(database.curatedTemplateImports).get(),
      isEmpty,
    );
  });

  test('a new edition creates a separate copy and preserves edits', () async {
    final first = _routine;
    final firstId = await repository.importTemplate(first);
    await (database.update(database.routines)
          ..where((row) => row.id.equals(firstId)))
        .write(const RoutinesCompanion(name: drift.Value('My changes')));
    final second = CuratedTemplate(
      id: first.id,
      version: 2,
      authorId: first.authorId,
      author: first.author,
      type: first.type,
      titles: first.titles,
      descriptions: first.descriptions,
      payload: first.payload,
    );
    expect(await repository.findImported(second), isNull);
    expect(await repository.findPreviousImported(second), 1);
    final secondId = await repository.importTemplate(second);
    expect(secondId, isNot(firstId));
    final original = await (database.select(
      database.routines,
    )..where((row) => row.id.equals(firstId))).getSingle();
    expect(original.name, 'My changes');
    expect(await repository.findImported(second), secondId);
  });

  test(
    'merged exercises resolve through aliases without changing the source',
    () async {
      await (database.update(database.exercises)
            ..where((row) => row.id.equals('1551')))
          .write(const ExercisesCompanion(status: drift.Value('merged')));
      await database
          .into(database.exerciseAliases)
          .insert(
            ExerciseAliasesCompanion.insert(
              oldId: '1551',
              newId: 'old-middle',
              reason: drift.Value('merged'),
            ),
          );
      await database
          .into(database.exerciseAliases)
          .insert(
            ExerciseAliasesCompanion.insert(
              oldId: 'old-middle',
              newId: '475',
              reason: drift.Value('renamed_id'),
            ),
          );
      final template = _plan;
      await repository.importTemplate(template);
      final exercises = await database.select(database.routineExercises).get();
      expect(exercises.where((row) => row.exerciseId == '475'), hasLength(2));
      expect(
        (((template.payload.data['days'] as List).first['d']['exercises']
                as List)
            .first)['uuid'],
        '1551',
      );
    },
  );

  test('ambiguous split aliases stop the import', () async {
    await (database.update(database.exercises)
          ..where((row) => row.id.equals('1551')))
        .write(const ExercisesCompanion(status: drift.Value('merged')));
    await database
        .into(database.exerciseAliases)
        .insert(
          ExerciseAliasesCompanion.insert(
            oldId: '1551',
            newId: '475',
            reason: drift.Value('split'),
          ),
        );
    await expectLater(
      repository.importTemplate(_routine),
      throwsFormatException,
    );
    expect(await database.select(database.routines).get(), isEmpty);
  });

  test('cyclic aliases leave no imported plan or routines', () async {
    await (database.update(database.exercises)
          ..where((row) => row.id.equals('1551')))
        .write(const ExercisesCompanion(status: drift.Value('merged')));
    await database
        .into(database.exerciseAliases)
        .insert(
          ExerciseAliasesCompanion.insert(
            oldId: '1551',
            newId: 'old',
            reason: const drift.Value('merged'),
          ),
        );
    await database
        .into(database.exerciseAliases)
        .insert(
          ExerciseAliasesCompanion.insert(
            oldId: 'old',
            newId: '1551',
            reason: const drift.Value('merged'),
          ),
        );
    await expectLater(repository.importTemplate(_plan), throwsFormatException);
    expect(await database.select(database.trainingPlans).get(), isEmpty);
    expect(await database.select(database.routines).get(), isEmpty);
  });
}
