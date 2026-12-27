import '../../workout/domain/classification/exercise_log_mask.dart';

enum DotsCategory { male, female }

// DOTS coefficients, IPF Models Evaluation I (2020), p. 14.
// Use the OpenPowerlifting bodyweight bounds, always in kilograms.
double dotsScore(double total, double weight, DotsCategory category) {
  final male = category == DotsCategory.male;
  final x = weight.clamp(40.0, male ? 210.0 : 150.0);
  final divisor = male
      ? (((-.000001093 * x + .0007391293) * x - .1918759221) * x + 24.0900756) *
                x -
            307.75076
      : (((-.0000010706 * x + .0005158568) * x - .1126655495) * x +
                    13.6175032) *
                x -
            57.96288;
  return total * 500 / divisor;
}

const bigThreeIds = ['615', '73', '184'];

typedef LiftSet = ({DateTime date, int slot, double kg, int reps});
typedef LiftBest = ({LiftSet set, double kg});
typedef WeighIn = ({DateTime date, double kg});

class StrengthPoint {
  final DateTime date;
  final List<LiftBest?> lifts;
  final WeighIn? weight;
  final DotsCategory? category;

  /// Only training days contribute to individual exercise charts. A carried
  /// record or a weigh-in must never create a new exercise observation.
  final List<double?> dailyKg;
  const StrengthPoint(
    this.date,
    this.lifts,
    this.weight,
    this.category, {
    this.dailyKg = const [null, null, null],
  });

  double? get total => lifts.contains(null)
      ? null
      : lifts.fold<double>(0, (sum, lift) => sum + lift!.kg);
  double? get score => total == null || weight == null || category == null
      ? null
      : dotsScore(total!, weight!.kg, category!);
}

/// Running training bests. A day can change the total or the bodyweight
/// coefficient. Never apply a later weigh-in to an earlier day.
List<StrengthPoint> strengthHistory({
  required Iterable<LiftSet> sets,
  required Iterable<WeighIn> weights,
  required DotsCategory? category,
  required bool estimated,
  required Set<int> perHand,
}) {
  DateTime day(DateTime t) => DateTime(t.year, t.month, t.day);
  final days = <DateTime, List<LiftSet>>{};
  final measured = <DateTime, WeighIn>{};
  for (final w in weights) {
    if (!w.kg.isFinite || w.kg <= 0) continue;
    final d = day(w.date);
    if (measured[d] == null || w.date.isAfter(measured[d]!.date)) {
      measured[d] = w;
    }
    days.putIfAbsent(d, () => []);
  }
  for (final s in sets) {
    if (s.kg.isFinite && s.kg > 0 && s.reps > 0) {
      (days[day(s.date)] ??= []).add(s);
    }
  }
  final best = List<LiftBest?>.filled(3, null);
  WeighIn? weight;
  final result = <StrengthPoint>[];
  for (final d in days.keys.toList()..sort()) {
    weight = measured[d] ?? weight;
    final dailyKg = List<double?>.filled(3, null);
    for (final s in days[d]!) {
      final load = s.kg * (perHand.contains(s.slot) ? 2 : 1);
      final value = estimated
          ? ExerciseLogMask.weightAndReps.estimatedOneRepMax(
              loggedWeightKg: load,
              reps: s.reps,
              bodyweightKg: null,
            )
          : load;
      if (value == null || value <= (dailyKg[s.slot] ?? 0)) continue;
      dailyKg[s.slot] = value;
      if (value > (best[s.slot]?.kg ?? 0)) {
        best[s.slot] = (set: s, kg: value);
      }
    }
    result.add(
      StrengthPoint(
        d,
        List.unmodifiable(best),
        weight,
        category,
        dailyKg: List.unmodifiable(dailyKg),
      ),
    );
  }
  return result;
}
