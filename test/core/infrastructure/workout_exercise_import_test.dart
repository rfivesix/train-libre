@TestOn('vm')
library;

import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:drift/native.dart';
import 'package:excel_community/excel_community.dart' as xl;
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:train_libre/core/infrastructure/basis_data_manager.dart';
import 'package:train_libre/core/infrastructure/import_manager.dart';
import 'package:train_libre/data/database_helper.dart';
import 'package:train_libre/data/drift_database.dart' show AppDatabase;
import 'package:train_libre/features/sharing/share_link_codec.dart';
import 'package:train_libre/features/sharing/share_link_repository.dart';
import 'package:train_libre/features/exercise_catalog/domain/models/exercise.dart';
import 'package:train_libre/features/workout/data/sources/workout_local_data_source.dart';
import 'package:train_libre/features/workout/data/workout_exercise_matcher.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  late AppDatabase db;
  final manager = ImportManager();

  setUpAll(() async {
    sqflite.databaseFactory = databaseFactoryFfi;
    db = AppDatabase(NativeDatabase.memory());
    DatabaseHelper.setDriftDb(db);
    await BasisDataManager.instance.importExerciseCatalogFromFileForTesting(
      File('assets/db/train_libre_training.db').absolute.path,
    );
  });

  tearDownAll(DatabaseHelper.closeAndResetDriftDb);
  tearDown(() async {
    await db.delete(db.workoutExerciseLogs).go();
    await db.delete(db.setLogs).go();
    await db.delete(db.workoutLogs).go();
  });

  Future<List<WorkoutImportData>> decode(String csv) =>
      ImportManager.decodeAndGroupWorkouts(
        ImportBackgroundTaskParams(
          fileBytes: Uint8List.fromList(utf8.encode(csv)),
          extension: 'csv',
          isImperial: false,
        ),
      );

  test(
    'complete Hevy import links by ID, skips review and ignores older unknowns',
    () async {
      await manager.importWorkouts(
        await decode(
          'title,date,exercise,reps\nOld,2026-01-01 10:00,Old unknown,4\n',
        ),
      );
      final groups = await decode(
        'title,start_time,exercise_title,weight_kg,reps,exercise_notes,superset_id\n'
        'Push,"14 Okt. 2025, 07:25",Bankdrücken (Multipresse),80,6,Pause,1\n'
        'Push,"14 Okt. 2025, 07:25",Bankdrücken (Multipresse),75,8,,1\n'
        'Push,"14 Okt. 2025, 07:25",Seated Triceps Press,45,10,,1\n'
        'Push,"14 Okt. 2025, 07:25",Recumbent Bike,,,,\n',
      );
      expect(groups.single.sourceProfile, WorkoutImportProfile.hevy);
      var previews = 0;
      for (final expected in [1, 0]) {
        expect(
          await manager.importWorkouts(
            groups,
            confirmImport: (workouts, duplicates) async {
              previews++;
              expect(workouts.single.sets, hasLength(4));
              return true;
            },
            reviewExercises: (_) async => fail('unexpected review'),
          ),
          expected,
        );
      }
      expect(previews, 1);
      expect(await WorkoutLocalDataSource.instance.findUnknownExerciseNames(), [
        'Old unknown',
      ]);
      final sets = await db.select(db.setLogs).get();
      expect(sets.map((s) => s.exerciseId), [
        null,
        'x-4cbe84f7cec5',
        'x-4cbe84f7cec5',
        'x-ed179379d18c',
        '1376',
      ]);
      expect(sets[1].exerciseNameSnapshot, 'Bankdrücken (Multipresse)');
      expect(sets[1].weight, 80);
      expect(sets[1].reps, 6);
      expect(sets[1].supersetGroup, 1);
      final note = await db.select(db.workoutExerciseLogs).getSingle();
      expect(note.exerciseId, sets[1].exerciseId);
      expect(note.notes, 'Pause');
    },
  );

  test(
    'Strong and generic share curated names and exact catalog fallback',
    () async {
      for (final csv in [
        'Workout Name,Date,Exercise Name,Reps\nA,2026-01-01 10:00,Pendlay Row (Barbell),4\n',
        'title,date,exercise,reps\nB,2026-01-01 10:00, SUMO-kniebeuge (Kurzhantel) ,4\n'
            'B,2026-01-01 10:00,Liegeergometer,4\n',
      ]) {
        expect(
          await manager.importWorkouts(
            await decode(csv),
            reviewExercises: (_) async => fail('unexpected review'),
          ),
          1,
        );
      }
      final sets = await db.select(db.setLogs).get();
      expect(sets.map((s) => s.exerciseId), ['448', 'x-36de57a66d9e', '1376']);
    },
  );

  test('partial review edits only new sets, keeps IDs even if names differ', () async {
    final old = await decode(
      'title,date,exercise,reps\nOld,2026-01-01 10:00,Bench Press (Barbell),8\n',
    );
    await manager.importWorkouts(old);
    final incoming = await decode(
      'title,date,exercise,reps\nNew,2026-01-02 10:00,Bench Press (Barbell),6\n'
      'New,2026-01-02 10:00,My special lift,7\n',
    );
    var reviews = 0;
    expect(
      await manager.importWorkouts(
        [...old, ...incoming],
        reviewExercises: (matches) async {
          reviews++;
          expect(matches.unresolved, ['My special lift']);
          expect(matches.selected.values.single.uuid, '73');
          return {
            'Bench Press (Barbell)': (await WorkoutLocalDataSource.instance
                .getExerciseByUuid('75'))!,
            'My special lift': matches.selected.values.single,
          };
        },
      ),
      1,
    );
    expect(reviews, 1);
    final sets = await db.select(db.setLogs).get();
    expect(sets.map((s) => s.exerciseId), ['73', '75', '73']);
    expect(sets.last.exerciseNameSnapshot, 'My special lift');
  });

  test('collisions and incompatible tracking require review only for affected names', () async {
    final matches = await WorkoutExerciseMatcher.match(db, [
      'Press de Hombros (Mancuerna)',
      'Overhead Press (Dumbbell)',
      'High Knees',
      'Bench Press (Unknown)',
      '肩推 （哑铃）',
    ]);
    expect(matches.selected.values.single.uuid, 'x-ac4ced91614c');
    expect(matches.unresolved, hasLength(4));
    expect(matches.suggestions['High Knees']!.single.uuid, '983');
    expect(
      matches.suggestions['Press de Hombros (Mancuerna)']!.map((e) => e.uuid),
      containsAll(['567', 'x-ac4ced91614c']),
    );
    expect(await matches.resolve((_) async => null), matches.selected);
  });

  test('shared workout resolves aliases and preserves explicit IDs and unlinked sets', () async {
    const payload = ShareLinkPayload('workout', 'Push', {
      'start': '2026-02-01T10:00:00',
      'sets': [
        {
          'exercise_name': 'Bench Press (Barbell)',
          'set_type': 'normal',
          'exercise_id': '75',
        },
        {
          'exercise_name': 'Bench Press (Barbell)',
          'set_type': 'normal',
          'exercise_id': 'invalid',
        },
        {
          'exercise_name': 'High Knees',
          'set_type': 'normal',
          'reps': 20,
          'exercise_block': 2,
        },
      ],
      'exercise_notes_by_block': {'2': 'Count each side'},
    });
    var reviews = 0;
    await ShareLinkRepository(
      reviewExercises: (matches) async {
        reviews++;
        expect(matches.unresolved, ['High Knees']);
        expect(matches.selected.values.single.uuid, '73');
        return null;
      },
    ).import(payload);
    expect(reviews, 1);
    final sets = await db.select(db.setLogs).get();
    expect(sets.map((s) => s.exerciseId), ['75', '73', null]);
    expect(sets.last.reps, 20);
    expect(
      (await db.select(db.workoutExerciseLogs).getSingle()).exerciseId,
      isNull,
    );
  });

  test('routine import reuses the curated target without creating custom exercises', () async {
    const payload = ShareLinkPayload('routine', 'Pull', {
      'exercises': [
        {
          'name': 'Pendlay Row (Barbell)',
          'sets': [
            {'type': 'normal', 'reps': '8'},
          ],
        },
      ],
    });
    final routine = await const ShareLinkRepository().importRoutine(payload);
    expect(routine.exercises.single.exercise.uuid, '448');
  });

  test(
    'retired targets stay unresolved and custom replacements are respected',
    () async {
      final source = WorkoutLocalDataSource.instance;
      await db.customStatement(
        "UPDATE exercises SET status='deprecated' WHERE id='73'",
      );
      addTearDown(
        () => db.customStatement(
          "UPDATE exercises SET status='active' WHERE id='73'",
        ),
      );
      final replacement = await source.insertExercise(
        Exercise.single(
          replacesExerciseId: '448',
          name: 'My Pendlay',
          languageCode: 'en',
          categoryName: 'Strength',
          primaryMuscles: const [],
          secondaryMuscles: const [],
        ),
      );
      addTearDown(
        () => db.customStatement("DELETE FROM exercises WHERE id=?", [
          replacement.uuid,
        ]),
      );
      final matches = await WorkoutExerciseMatcher.match(db, [
        'Bench Press (Barbell)',
        'Pendlay Row (Barbell)',
      ]);
      expect(matches.unresolved, ['Bench Press (Barbell)']);
      expect(matches.selected.values.single.uuid, replacement.uuid);
    },
  );

  test(
    'XLSX uses the same lookup after preview and respects cancellation',
    () async {
      final book = xl.Excel.createExcel();
      for (final values in [
        ['title', 'date', 'exercise', 'reps'],
        ['Pull', '2026-03-01 10:00', 'Pendlay Row (Barbell)', '8'],
      ]) {
        book.appendRow(
          book.tables.keys.first,
          values.map(xl.TextCellValue.new).toList(),
        );
      }
      final groups = await ImportManager.decodeAndGroupWorkouts(
        ImportBackgroundTaskParams(
          fileBytes: Uint8List.fromList(book.encode()!),
          extension: 'xlsx',
          isImperial: false,
        ),
      );
      expect(
        await manager.importWorkouts(
          groups,
          confirmImport: (_, _) async => false,
        ),
        -2,
      );
      expect(await db.select(db.workoutLogs).get(), isEmpty);
      expect(
        await manager.importWorkouts(
          groups,
          reviewExercises: (_) async => fail('unexpected review'),
        ),
        1,
      );
      expect((await db.select(db.setLogs).getSingle()).exerciseId, '448');
    },
  );

  test(
    'a shared plan asks once across days, keeping the reviewed choices',
    () async {
      const day = ShareLinkPayload('routine', 'Pull', {
        'exercises': [
          {
            'name': 'Pendlay Row (Barbell)',
            'sets': [
              {'type': 'normal'},
            ],
          },
          {
            'name': 'Unlisted lift',
            'sets': [
              {'type': 'normal'},
            ],
          },
        ],
      });
      final plan = ShareLinkPayload('plan', 'Two sessions', {
        'kind': 'sequence',
        'days': [day.toJson(), day.toJson()],
      });
      var reviews = 0;
      final result = await ShareLinkRepository(
        reviewExercises: (matches) async {
          reviews++;
          expect(matches.unresolved, ['Unlisted lift']);
          return {
            ...matches.selected,
            'Unlisted lift': (await WorkoutLocalDataSource.instance
                .getExerciseByUuid('73'))!,
          };
        },
      ).decodePlanForEditor(plan);
      expect(reviews, 1);
      expect(result.days, hasLength(2));
      for (final session in result.days) {
        expect(session.routine!.exercises.map((e) => e.exercise.uuid), [
          '448',
          '73',
        ]);
      }
    },
  );

  // Exercise the full multilingual reference when the local review files are
  // available. The runtime lookup ships without those source catalogs.
  if (File('tool/hevy_catalog/output/hevy_exercises.json').existsSync()) {
    test('all localized names follow the reviewed mapping', () async {
      List rows(String file, String field) =>
          jsonDecode(
                File('tool/hevy_catalog/output/$file.json').readAsStringSync(),
              )[field]
              as List;

      final decisions = {
        for (final m in rows('hevy_openexercisedb_mapping', 'mappings'))
          m['hevy_id']: m,
      };
      final entries = rows('hevy_exercises', 'exercises');
      final names = [
        for (final entry in entries)
          ...(entry['names'] as Map).values.cast<String>(),
      ];
      expect(names, hasLength(452 * 17));
      final result = await WorkoutExerciseMatcher.match(db, names);
      for (final entry in entries) {
        final decision = decisions[entry['hevy_id']];
        final target = decision['openexercisedb_id'];
        for (final name in (entry['names'] as Map).values) {
          final selected = result.selected[name];
          if (selected == null) {
            expect(
              target == null || decision['csv_import_ambiguous'] == true,
              isTrue,
              reason: name,
            );
            expect(
              result.suggestions[name]?.map((e) => e.uuid),
              contains(target ?? decision['closest_openexercisedb']['id']),
              reason: name,
            );
          } else {
            expect(selected.uuid, target, reason: name);
          }
        }
      }
    });
  }
}
