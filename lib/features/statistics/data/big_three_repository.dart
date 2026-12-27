import 'package:drift/drift.dart' as drift;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../data/database_helper.dart';
import '../../exercise_catalog/domain/models/exercise.dart';
import '../../workout/data/sources/workout_local_data_source.dart';
import '../../workout/domain/classification/exercise_log_mask.dart';
import '../domain/big_three.dart';

class BigThreeData {
  final List<String> ids;
  final List<Exercise?> exercises;
  final List<LiftSet> sets;
  final List<WeighIn> weights;
  final DotsCategory? category;
  final Set<int> perHand;
  final bool estimated;
  BigThreeData(
    this.ids,
    this.exercises,
    this.sets,
    this.weights,
    this.category,
    this.perHand,
    this.estimated,
  );

  bool get custom =>
      perHand.isNotEmpty || ids.indexed.any((e) => e.$2 != bigThreeIds[e.$1]);
  // Keep the running bests at the start without importing later records.
  BigThreeData period(DateTime start, DateTime end) {
    final visible = <StrengthPoint>[];
    StrengthPoint? previous;
    for (final point in history) {
      if (point.date.isAfter(end)) break;
      if (point.date.isBefore(start)) {
        previous = point;
      } else {
        visible.add(point);
      }
    }
    if (previous != null &&
        (visible.isEmpty || visible.first.date.isAfter(start))) {
      visible.insert(
        0,
        StrengthPoint(start, previous.lifts, previous.weight, category),
      );
    }
    return BigThreeData(
      ids,
      exercises,
      sets,
      weights,
      category,
      perHand,
      estimated,
    ).._history = visible;
  }

  List<StrengthPoint>? _history;
  List<StrengthPoint> get history => _history ??= strengthHistory(
    sets: sets,
    weights: weights,
    category: category,
    estimated: estimated,
    perHand: perHand,
  );
  late final scored = history.where((p) => p.score != null).toList();
  StrengthPoint get latest =>
      history.lastOrNull ??
      StrengthPoint(DateTime.now(), const [null, null, null], null, category);
  String get label =>
      [if (estimated) 'e1RM', if (custom) 'Custom', 'DOTS'].join(' ');
}

class BigThreeRepository {
  final DatabaseHelper helper;
  BigThreeRepository([DatabaseHelper? db])
    : helper = db ?? DatabaseHelper.instance;
  static const _ids = 'big_three_exercises_v1';
  static const _mode = 'big_three_estimated';
  static String _doubleKey(String id) => 'big_three_pair_$id';

  static bool supported(Exercise exercise) {
    final mask = ExerciseLogMask.forExercise(exercise);
    return exercise.uuid != null &&
        mask.primary == LogField.weight &&
        mask.logsReps;
  }

  Future<void> saveMode(bool value) async =>
      (await SharedPreferences.getInstance()).setBool(_mode, value);
  Future<void> savePair(String id, bool value) async =>
      (await SharedPreferences.getInstance()).setBool(_doubleKey(id), value);
  Future<void> saveIds(List<String> ids) async {
    if (ids.length != 3 || ids.toSet().length != 3) {
      throw ArgumentError.value(ids);
    }
    await (await SharedPreferences.getInstance()).setStringList(_ids, ids);
  }

  static const _completed = """
    FROM set_logs s JOIN workout_logs w ON s.workout_log_id=w.id
    WHERE s.deleted_at IS NULL AND w.deleted_at IS NULL
      AND s.is_completed=1 AND w.end_time IS NOT NULL
      AND lower(trim(s.set_type)) != 'warmup' AND s.weight>0 AND s.reps>0
  """;

  Future<BigThreeData> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(_ids);
    final ids = saved != null && saved.length == 3 && saved.toSet().length == 3
        ? saved
        : bigThreeIds;
    final exercises = await Future.wait(
      ids.map(helper.workoutLocalDataSource.getExerciseByUuid),
    );
    final category = switch ((await helper.getUserProfile())?.gender) {
      'male' => DotsCategory.male,
      'female' => DotsCategory.female,
      _ => null,
    };
    final pairs = <int>{};
    final slots = <String, int>{};
    for (final (i, id) in ids.indexed) {
      final exercise = exercises[i];
      slots[id] = i;
      if (exercise != null) {
        slots[exercise.uuid!] = i;
        if (exercise.replacesExerciseId != null) {
          slots[exercise.replacesExerciseId!] = i;
        }
      }
      if (!bigThreeIds.contains(id) &&
          (prefs.getBool(_doubleKey(id)) ??
              (exercise?.primaryEquipment == 'dumbbell' &&
                  exercise?.laterality == 'bilateral'))) {
        pairs.add(i);
      }
    }
    final db = helper.dbInstance;
    final now = DateTime.now();
    final rows = await db
        .customSelect(
          """
      SELECT w.start_time,s.exercise_id,s.weight,s.reps $_completed
      AND s.exercise_id IN (${List.filled(slots.length, '?').join(',')})
      AND w.start_time<=? ORDER BY w.start_time, s.log_order
    """,
          variables: [
            ...slots.keys.map(drift.Variable.new),
            drift.Variable(now.millisecondsSinceEpoch ~/ 1000),
          ],
        )
        .get();
    final weights =
        await (db.select(db.measurements)..where(
              (m) =>
                  m.type.equals('weight') &
                  m.deletedAt.isNull() &
                  m.date.isSmallerOrEqualValue(now),
            ))
            .get();
    return BigThreeData(
      ids,
      exercises,
      [
        for (final row in rows)
          (
            date: DateTime.fromMillisecondsSinceEpoch(
              row.read<int>('start_time') * 1000,
            ),
            slot: slots[row.read<String>('exercise_id')]!,
            kg: row.read<double>('weight'),
            reps: row.read<int>('reps'),
          ),
      ],
      [for (final w in weights) (date: w.date, kg: w.value)],
      category,
      pairs,
      prefs.getBool(_mode) ?? false,
    );
  }
}
