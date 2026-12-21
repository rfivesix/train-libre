import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/drift_database.dart';
import '../../../generated/app_localizations.dart';

/// Gives each rating category a recognizable accent in both app themes.
Color wellbeingKindColor(ThemeData theme, String kind) {
  final dark = theme.brightness == Brightness.dark;
  return switch (kind) {
    'sleep' => dark ? const Color(0xff82b9ff) : const Color(0xff2266c3),
    'hunger' => dark ? const Color(0xffffb77f) : const Color(0xffb65316),
    'satiety' => dark ? const Color(0xffd4b9ff) : const Color(0xff7844b9),
    _ => theme.colorScheme.primary,
  };
}

IconData wellbeingKindIcon(String kind) => switch (kind) {
  'complaint' => LucideIcons.activity,
  'bowel' => LucideIcons.clipboard_list,
  'hunger' => LucideIcons.utensils,
  'satiety' => LucideIcons.circle_check,
  'energy' => LucideIcons.zap,
  'sleep' => LucideIcons.moon,
  _ => LucideIcons.heart_pulse,
};

String wellbeingKindLabel(AppLocalizations l10n, String kind) => switch (kind) {
  'complaint' => l10n.wbComplaint,
  'bowel' => l10n.wbBowel,
  'hunger' => l10n.wbHunger,
  'satiety' => l10n.wbFullness,
  'energy' => l10n.wbEnergy,
  'sleep' => l10n.wbSleep,
  _ => kind,
};

String wellbeingSymptomLabel(AppLocalizations l10n, String symptom) =>
    switch (symptom) {
      'bloating' => l10n.wbBloating,
      'abdominalPain' => l10n.wbAbdominalPain,
      'discomfort' => l10n.wbDiscomfort,
      'nausea' => l10n.wbNausea,
      'heartburn' => l10n.wbHeartburn,
      'diarrhea' => l10n.wbDiarrhea,
      'constipation' => l10n.wbConstipation,
      'headache' => l10n.wbHeadache,
      _ => symptom,
    };

String wellbeingPartLabel(AppLocalizations l10n, String part) => switch (part) {
  'morning' => l10n.wbMorning,
  'noon' => l10n.wbNoon,
  'afternoon' => l10n.wbAfternoon,
  'evening' => l10n.wbEvening,
  'night' => l10n.wbNight,
  _ => part,
};

/// Shared severity colors for the editor and ongoing complaints.
Color wellbeingSeverityColor(int? value) => switch (value) {
  1 => const Color(0xff25c75b),
  2 => const Color(0xffff9100),
  3 => const Color(0xffed2323),
  _ => const Color(0xff888888),
};

String wellbeingSeverityLabel(AppLocalizations l10n, int? value) =>
    switch (value) {
      1 => l10n.wbMild,
      2 => l10n.wbModerate,
      3 => l10n.wbSevere,
      _ => l10n.wbUnknown,
    };

String wellbeingValueLabel(AppLocalizations l10n, String kind, int? value) {
  if (value == null) return l10n.wbUnknown;
  if (kind == 'bowel') {
    return switch (value) {
      1 => l10n.wbHard,
      2 => l10n.wbFormed,
      3 => l10n.wbSoft,
      4 => l10n.wbLiquid,
      _ => l10n.wbUnknown,
    };
  }
  if (kind == 'sleep') {
    return switch (value) {
      1 => l10n.wbNotRested,
      2 => l10n.wbSlightlyRested,
      3 => l10n.wbPartlyRested,
      4 => l10n.wbWellRested,
      5 => l10n.wbVeryRested,
      _ => l10n.wbUnknown,
    };
  }
  return switch (value) {
    1 => kind == 'hunger' ? l10n.wbNoHunger : l10n.wbVeryLow,
    2 => l10n.wbLittle,
    3 => l10n.wbModerate,
    4 => l10n.wbHigh,
    5 => l10n.wbVeryHigh,
    _ => l10n.wbUnknown,
  };
}

String wellbeingEntryLabel(AppLocalizations l10n, WellbeingEntry entry) =>
    entry.kind == 'complaint' && entry.symptom != null
    ? wellbeingSymptomLabel(l10n, entry.symptom!)
    : wellbeingKindLabel(l10n, entry.kind);

String wellbeingTimeLabel(BuildContext context, WellbeingEntry entry) {
  final l10n = AppLocalizations.of(context)!;
  if (entry.timePrecision == 'day') return l10n.wbDateOnly;
  if (entry.timePrecision == 'part') {
    return wellbeingPartLabel(l10n, entry.dayPart ?? '');
  }
  final time = DateFormat.Hm(Localizations.localeOf(context).toString())
      .format(entry.occurredAt.toLocal());
  return entry.timePrecision == 'approx' ? '${l10n.wbApproximate} $time' : time;
}

/// Representative hours preserve an end's day-part without changing the schema.
int wellbeingPartHour(String part) => switch (part) {
  'morning' => 8,
  'noon' => 12,
  'afternoon' => 15,
  'evening' => 19,
  _ => 23,
};

String wellbeingPartForTime(DateTime time) {
  final hour = time.hour;
  if (hour >= 5 && hour < 11) return 'morning';
  if (hour >= 11 && hour < 14) return 'noon';
  if (hour >= 14 && hour < 18) return 'afternoon';
  if (hour >= 18 && hour < 22) return 'evening';
  return 'night';
}

/// True only if every possible end instant precedes every possible start.
/// Night spans midnight, so it conservatively covers the whole named day.
bool wellbeingEndDefinitelyBeforeStart({
  required DateTime start,
  required String startPrecision,
  required String? startPart,
  required DateTime end,
  required String? endPrecision,
}) {
  (DateTime, DateTime) bounds(DateTime value, String? precision, String? part) {
    if (precision != 'day' && precision != 'part') return (value, value);
    final day = DateTime(value.year, value.month, value.day);
    final nextDay = DateTime(value.year, value.month, value.day + 1);
    if (precision == 'day' || part == 'night' || part == null) {
      return (day, nextDay);
    }
    final hours = switch (part) {
      'morning' => (5, 11),
      'noon' => (11, 14),
      'afternoon' => (14, 18),
      'evening' => (18, 22),
      _ => (0, 24),
    };
    return (
      DateTime(day.year, day.month, day.day, hours.$1),
      DateTime(day.year, day.month, day.day, hours.$2),
    );
  }

  final startBounds = bounds(start, startPrecision, startPart);
  final endBounds = bounds(
    end,
    endPrecision,
    endPrecision == 'part' ? wellbeingPartForTime(end) : null,
  );
  final upperBoundIsExclusive = endPrecision == 'day' || endPrecision == 'part';
  return endBounds.$2.isBefore(startBounds.$1) ||
      (upperBoundIsExclusive && endBounds.$2.isAtSameMomentAs(startBounds.$1));
}
