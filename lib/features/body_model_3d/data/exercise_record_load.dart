import 'package:drift/drift.dart';

import '../../../data/drift_database.dart';

/// Actual external kilograms only. Body mass and estimated 1RM do not
/// belong on the equipment. The record is never written to user settings.
class ExerciseRecordLoad {
  const ExerciseRecordLoad(this.db);
  final AppDatabase db;

  Stream<double?> watch(String exerciseId) {
    final sets = db.setLogs;
    final workouts = db.workoutLogs;
    final maximum = sets.weight.max();
    final query = db.selectOnly(sets)
      ..addColumns([maximum])
      ..join([
        innerJoin(
          workouts,
          workouts.id.equalsExp(sets.workoutLogId),
          useColumns: false,
        ),
      ])
      ..where(
        sets.exerciseId.equals(exerciseId) &
            sets.deletedAt.isNull() &
            workouts.deletedAt.isNull() &
            workouts.status.equals('completed') &
            sets.isCompleted.equals(true) &
            sets.setType.equals('warmup').not() &
            sets.weight.isBiggerThanValue(0) &
            (sets.reps.isBiggerThanValue(0) |
                sets.durationSeconds.isBiggerThanValue(0)),
      );
    return query.watchSingle().map((row) => row.read(maximum)).distinct();
  }
}
