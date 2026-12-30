import 'dart:async';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:train_libre/data/drift_database.dart';
import 'package:train_libre/features/body_model_3d/data/exercise_record_load.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    '3D record follows completed sets, edits and deletions by exercise ID',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      for (final id in ['press', 'squat']) {
        await db
            .into(db.exercises)
            .insert(ExercisesCompanion.insert(id: Value(id)));
      }
      for (final status in ['completed', 'ongoing']) {
        await db
            .into(db.workoutLogs)
            .insert(
              WorkoutLogsCompanion.insert(
                id: Value(status),
                status: Value(status),
                startTime: DateTime(2020),
              ),
            );
      }
      Future<int> log(
        double kg, {
        String exercise = 'press',
        String status = 'completed',
        bool done = true,
        String type = 'normal',
        int reps = 4,
      }) => db
          .into(db.setLogs)
          .insert(
            SetLogsCompanion.insert(
              workoutLogId: status,
              exerciseId: Value(exercise),
              weight: Value(kg),
              reps: Value(reps),
              isCompleted: Value(done),
              setType: Value(type),
            ),
          );
      final records = ExerciseRecordLoad(db);
      await log(180, exercise: 'squat');
      await log(200, status: 'ongoing');
      await log(150, done: false);
      await log(140, type: 'warmup');
      await log(130, reps: 0);
      expect(await records.watch('squat').first, 180);
      final values = StreamIterator(records.watch('press'));
      addTearDown(values.cancel);
      Future<void> check(double? kg) async {
        expect(await values.moveNext(), isTrue);
        expect(values.current, kg);
      }

      await check(null);
      await log(80);
      await check(80);
      final best = await log(100);
      await check(100);
      await (db.update(db.setLogs)..where((s) => s.localId.equals(best))).write(
        const SetLogsCompanion(weight: Value(92.5)),
      );
      await check(92.5);
      await (db.update(db.setLogs)..where((s) => s.localId.equals(best))).write(
        SetLogsCompanion(deletedAt: Value(DateTime.now())),
      );
      await check(80);
      await (db.update(db.workoutLogs)..where((w) => w.id.equals('completed')))
          .write(WorkoutLogsCompanion(deletedAt: Value(DateTime.now())));
      await check(null);
    },
  );
}
