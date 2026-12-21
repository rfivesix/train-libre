import 'dart:math' as math;

typedef FoodUsage = ({String barcode, DateTime time, String meal});
typedef RankedFood = ({String barcode, double score, bool companion});

/// Rank once per distinct meal, so splitting a portion doesn't reinforce it.
/// Input is newest first. The selected day supplies context, never evidence
/// for a pairing. Compare wall-clock minutes across midnight, independent of DST.
List<RankedFood> rankFoods(
  List<FoodUsage> history, {
  required DateTime target,
  required String meal,
  String? pairedWith,
}) {
  final day = DateTime(target.year, target.month, target.day);
  const windowMinutes = 4 * 60;
  int distance(DateTime time) {
    final delta = ((time.hour - target.hour) * 60 + time.minute - target.minute)
        .abs();
    return math.min(delta, 1440 - delta);
  }

  final present = <String>{?pairedWith};
  final meals = <(DateTime, String), Map<String, DateTime>>{};
  final latest = <String, DateTime>{};
  for (final entry in history) {
    final t = entry.time;
    final date = DateTime(t.year, t.month, t.day);
    latest.putIfAbsent(entry.barcode, () => t);
    if (date == day) {
      if (entry.meal == meal) present.add(entry.barcode);
      continue;
    }
    final slot = meals[(date, entry.meal)] ??= {};
    final previous = slot[entry.barcode];
    if (previous == null || distance(t) < distance(previous)) {
      slot[entry.barcode] = t;
    }
  }
  final stats = <String, _Pattern>{};
  final anchors = pairedWith == null ? present : {pairedWith};
  final anchorCounts = <String, int>{};
  for (final slot in meals.entries) {
    final matches = [
      for (final item in slot.value.entries)
        if (anchors.contains(item.key) && distance(item.value) < windowMinutes)
          item.key,
    ];
    for (final a in matches) {
      anchorCounts[a] = (anchorCounts[a] ?? 0) + 1;
    }
    for (final e in slot.value.entries) {
      final s = stats.putIfAbsent(e.key, _Pattern.new);
      s.count++;
      if (slot.key.$2 == meal) s.sameMeal++;
      if (e.value.weekday == target.weekday) s.sameDay++;
      final minutes = distance(e.value);
      if (minutes >= windowMinutes) continue;
      s.timeWeight += 1 - minutes / windowMinutes;
      if (!present.contains(e.key)) {
        for (final a in matches) {
          s.pairs[a] = (s.pairs[a] ?? 0) + 1;
        }
      }
    }
  }
  final ranked = <RankedFood>[];
  for (final e in latest.entries) {
    final s = stats[e.key];
    // A product logged only on the selected day has no learned pattern.
    final affinity = s == null
        ? 1 - distance(e.value) / windowMinutes
        : s.timeWeight / s.count;
    if (affinity <= 0) continue;
    final age = history.first.time.difference(e.value).inMinutes.abs() / 1440;
    var score = 4 / (1 + age / 7);
    var companion = false;
    if (s != null && s.count >= 2) {
      final confidence = math.min(1.0, (s.count - 1) / 4);
      score +=
          math.log(s.count) * .85 +
          confidence * (2 * s.sameMeal + 1.5 * s.sameDay) / s.count;
      var best = 0.0;
      for (final pair in s.pairs.entries) {
        final share = pair.value / anchorCounts[pair.key]!;
        if (pair.value >= 3 && share >= .5) {
          best = math.max(best, share);
          companion = true;
        }
      }
      score += best * 8;
    }
    // Scale frequency, recency and pairing together so a morning staple
    // cannot outrank habitual evening foods on frequency alone.
    score *= affinity;
    if (present.contains(e.key)) score -= 3;
    ranked.add((barcode: e.key, score: score, companion: companion));
  }
  ranked.sort((a, b) {
    final order = b.score.compareTo(a.score);
    if (order != 0) return order;
    final recent = latest[b.barcode]!.compareTo(latest[a.barcode]!);
    return recent != 0 ? recent : a.barcode.compareTo(b.barcode);
  });
  return ranked;
}

class _Pattern {
  int count = 0, sameMeal = 0, sameDay = 0;
  double timeWeight = 0;
  final pairs = <String, int>{};
}
