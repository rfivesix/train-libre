import 'package:shared_preferences/shared_preferences.dart';

enum DiaryReminder {
  water(9 * 60),
  weight(8 * 60),
  food(20 * 60),
  protein(19 * 60);

  const DiaryReminder(this.defaultMinute);
  final int defaultMinute;
  String get enabledKey => 'notify_diary_$name';
  String get timeKey => '${enabledKey}_minute';
}

class QuietHours {
  static const enabledKey = 'notify_quiet_hours';
  static const startKey = 'notify_quiet_start';
  static const endKey = 'notify_quiet_end';

  final bool enabled;
  final int start;
  final int end;

  const QuietHours({
    this.enabled = false,
    this.start = 22 * 60,
    this.end = 7 * 60,
  });

  factory QuietHours.read(SharedPreferences prefs) => QuietHours(
    enabled: prefs.getBool(enabledKey) ?? false,
    start: _minute(prefs, startKey, 22 * 60),
    end: _minute(prefs, endKey, 7 * 60),
  );

  bool includes(int minute) {
    if (!enabled || start == end) return false;
    return start < end
        ? minute >= start && minute < end
        : minute >= start || minute < end;
  }

  bool blocks(DateTime date) => includes(date.hour * 60 + date.minute);
}

int _minute(SharedPreferences prefs, String key, int fallback) =>
    (prefs.getInt(key) ?? fallback).clamp(0, 1439);

class DiaryReminderPlan {
  static const waterEndKey = 'notify_diary_water_end';
  static const intervalKey = 'notify_diary_water_interval';
  static const intervals = [60, 90, 120, 180];

  final Map<DiaryReminder, int> times;
  final QuietHours quiet;
  final int waterEnd;
  final int interval;

  const DiaryReminderPlan({
    required this.times,
    this.quiet = const QuietHours(),
    this.waterEnd = 21 * 60,
    this.interval = 120,
  }) : assert(interval > 0);

  factory DiaryReminderPlan.read(SharedPreferences prefs) {
    final interval = prefs.getInt(intervalKey);
    return DiaryReminderPlan(
      times: {
        for (final rule in DiaryReminder.values)
          if (prefs.getBool(rule.enabledKey) ?? false)
            rule: _minute(prefs, rule.timeKey, rule.defaultMinute),
      },
      quiet: QuietHours.read(prefs),
      waterEnd: _minute(prefs, waterEndKey, 21 * 60),
      interval: intervals.contains(interval) ? interval! : 120,
    );
  }

  /// Each slot is anchored to the user's wall clock. Recalculating after a
  /// drink can remove a slot but cannot move the next reminder closer.
  List<DiaryAlarm> alarmsFor(DateTime day, DiarySnapshot data, DateTime now) {
    final alarms = <DiaryAlarm>[];
    void add(DiaryReminder kind, int minute) {
      final time = DateTime(
        day.year,
        day.month,
        day.day,
        minute ~/ 60,
        minute % 60,
      );
      if (time.isAfter(now) && !quiet.blocks(time)) {
        alarms.add(DiaryAlarm(kind, time));
      }
    }

    for (final MapEntry(key: kind, value: minute) in times.entries) {
      switch (kind) {
        case DiaryReminder.water:
          if (waterEnd <= minute ||
              data.waterGoal <= 0 ||
              data.waterMl >= data.waterGoal) {
            continue;
          }
          final span = waterEnd - minute;
          // Even short windows get one opportunity at the end.
          final first = span < interval ? waterEnd : minute + interval;
          for (int slot = first; slot <= waterEnd; slot += interval) {
            final expected = data.waterGoal * (slot - minute) / span;
            if (expected - data.waterMl >= 250) add(kind, slot);
          }
        case DiaryReminder.weight:
          if (!data.weighed) add(kind, minute);
        case DiaryReminder.food:
          if (!data.hasFood) add(kind, minute);
        case DiaryReminder.protein:
          if (data.hasFood &&
              data.protein < data.proteinGoal * .8 &&
              data.proteinGoal - data.protein >= 15) {
            add(kind, minute);
          }
      }
    }
    return alarms..sort((a, b) => a.time.compareTo(b.time));
  }
}

class DiarySnapshot {
  final bool hasFood;
  final bool weighed;
  final int waterMl;
  final int waterGoal;
  final int protein;
  final int proteinGoal;

  const DiarySnapshot({
    this.hasFood = false,
    this.weighed = false,
    this.waterMl = 0,
    this.waterGoal = 0,
    this.protein = 0,
    this.proteinGoal = 0,
  });
}

class DiaryAlarm {
  final DiaryReminder kind;
  final DateTime time;
  const DiaryAlarm(this.kind, this.time);

  // The range below 500M belongs to goal, rest and workout reminders. A
  // timezone change must yield a new ID even when the local time is unchanged.
  int get id =>
      500000000 +
      kind.index * 100000000 +
      (time.millisecondsSinceEpoch ~/ 60000) % 100000000;
}
