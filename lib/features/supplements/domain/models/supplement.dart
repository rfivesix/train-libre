// lib/models/supplement.dart

import 'package:flutter/widgets.dart';

import 'supplement_schedule.dart';

import '../../../../generated/app_localizations.dart';

/// Represents a supplement that can be tracked by the user.
///
/// Contains basic information about the supplement, such as its name,
/// default dose, and unit of measurement.
class Supplement {
  /// Unique identifier for the supplement.
  final int? id;

  /// An optional unique code for the supplement (e.g., for barcode scanning).
  final String? code; // New, optional

  /// The name of the supplement (e.g., "Creatine Monohydrate").
  final String name;

  /// The default dose amount for this supplement.
  final double defaultDose;

  /// The unit of measurement for the dose (e.g., "g", "mg", "pill").
  final String unit;

  /// An optional daily goal for the amount of supplement to consume.
  final double? dailyGoal;

  /// An optional daily limit for the amount of supplement to consume.
  final double? dailyLimit;

  /// Optional notes or information about the supplement.
  final String? notes;

  /// Whether the supplement is a built-in default or created by the user.
  final bool isBuiltin;

  /// Whether the supplement is currently actively tracked by the user.
  final bool isTracked;

  /// Whether this supplement is shown in the personal overview.
  final bool isInOverview;

  final SupplementSchedule schedule;

  /// Canonical code of the built-in caffeine row.
  ///
  /// Everything that has to recognise caffeine — the fluid and food logging
  /// paths, the daily summary, the hub — must go through [isCaffeine] rather
  /// than comparing names, or it breaks the moment the row carries a
  /// localized name.
  static const String caffeineCode = 'caffeine';

  /// Canonical code of the built-in creatine row.
  static const String creatineCode = 'creatine_monohydrate';

  /// Names the caffeine row can carry: the shipped translations of
  /// `supplement_caffeine`, plus the spellings a user is likely to type.
  ///
  /// Only consulted for rows without a code. Rows seeded before the `code`
  /// column existed have none, and their name is whatever locale the user
  /// was in at the time.
  static const Set<String> _caffeineNames = {
    'caffeine',
    'koffein',
    'caféine',
    'cafeine',
    'caffeina',
    'カフェイン',
  };

  /// Names the creatine row can carry. See [_caffeineNames].
  static const Set<String> _creatineNames = {
    'creatine',
    'creatine monohydrate',
    'kreatin',
    'kreatin monohydrat',
    'créatine monohydrate',
    'creatine monohydrat',
    'creatina monoidrato',
    'クレアチン一水和物',
  };

  /// Whether this row is the built-in caffeine supplement.
  ///
  /// A row that carries an explicit, different code is never caffeine — only
  /// a code-less row falls back to its name.
  bool get isCaffeine => matchesCaffeine(code: code, name: name);

  /// Whether this row is the built-in creatine supplement. See [isCaffeine].
  bool get isCreatine => matchesCreatine(code: code, name: name);

  /// [isCaffeine] for callers that hold raw columns rather than a [Supplement],
  /// such as the seeding path in the local data source.
  static bool matchesCaffeine({String? code, required String name}) {
    if (code != null && code.isNotEmpty) return code == caffeineCode;
    return _caffeineNames.contains(name.trim().toLowerCase());
  }

  /// [isCreatine] for callers that hold raw columns. See [matchesCaffeine].
  static bool matchesCreatine({String? code, required String name}) {
    if (code != null && code.isNotEmpty) {
      return code == creatineCode || code == 'creatine';
    }
    return _creatineNames.contains(name.trim().toLowerCase());
  }

  /// Creates a new [Supplement] instance.
  Supplement({
    this.id,
    this.code,
    required this.name,
    required this.defaultDose,
    required this.unit,
    this.dailyGoal,
    this.dailyLimit,
    this.notes,
    this.isBuiltin = false,
    this.isTracked = true,
    this.isInOverview = true,
    this.schedule = const SupplementSchedule(),
  });

  Supplement withOverview(bool visible) => Supplement(
    id: id,
    code: code,
    name: name,
    defaultDose: defaultDose,
    unit: unit,
    dailyGoal: dailyGoal,
    dailyLimit: dailyLimit,
    notes: notes,
    isBuiltin: isBuiltin,
    isTracked: isTracked,
    isInOverview: visible,
    schedule: schedule,
  );

  /// Applies the plan to the selected diary date without hiding logged doses.
  Supplement forDate(DateTime date) => Supplement(
    id: id,
    code: code,
    name: name,
    defaultDose: defaultDose,
    unit: unit,
    dailyGoal: dailyGoal,
    dailyLimit: dailyLimit,
    notes: notes,
    isBuiltin: isBuiltin,
    isTracked: isTracked && (isCaffeine || schedule.isDue(date)),
    isInOverview: isInOverview,
    schedule: schedule,
  );

  /// Returns the name of the supplement localized to the user's language.
  String getLocalizedName(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (l10n == null) return name;

    final normalizedKey = (code ?? name).toLowerCase().trim();
    switch (normalizedKey) {
      case 'caffeine':
      case 'koffein':
        return l10n.supplement_caffeine;
      case 'creatine':
      case 'creatine_monohydrate':
      case 'kreatin':
      case 'kreatin monohydrat':
        return l10n.supplement_creatine_monohydrate;
      default:
        return name;
    }
  }

  /// Creates a [Supplement] instance from a Map, typically from a database row.
  factory Supplement.fromMap(Map<String, dynamic> map) {
    final rawTracked = map['is_tracked'];
    final isTracked = rawTracked is bool
        ? rawTracked
        : (rawTracked is num ? rawTracked.toInt() == 1 : true);

    return Supplement(
      id: map['id'] as int?,
      code: map['code'] as String?, // New
      name: map['name'] as String,
      defaultDose: (map['default_dose'] as num).toDouble(),
      unit: map['unit'] as String,
      dailyGoal: (map['daily_goal'] as num?)?.toDouble(),
      dailyLimit: (map['daily_limit'] as num?)?.toDouble(),
      notes: map['notes'] as String?,
      isBuiltin: (map['is_builtin'] as int? ?? 0) == 1,
      isTracked: isTracked,
      schedule: SupplementSchedule.fromJsonString(map['schedule'] as String?),
      isInOverview:
          map['is_in_overview'] == null ||
          map['is_in_overview'] == true ||
          map['is_in_overview'] == 1,
    );
  }

  /// Converts the [Supplement] instance to a Map for database storage.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'code': code, // New
      'name': name,
      'default_dose': defaultDose,
      'unit': unit,
      'daily_goal': dailyGoal,
      'daily_limit': dailyLimit,
      'notes': notes,
      'is_builtin': isBuiltin ? 1 : 0,
      'is_tracked': isTracked ? 1 : 0,
      'is_in_overview': isInOverview ? 1 : 0,
      'schedule': schedule.toJsonString(),
    };
  }
}
