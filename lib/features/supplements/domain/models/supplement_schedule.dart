import 'dart:convert';

/// A recurring plan evaluated using local calendar dates, not elapsed hours.
class SupplementSchedule {
  final String kind;

  /// Monday is bit 0; Sunday is bit 6.
  final int weekdays;
  final int intervalDays;
  final DateTime? startDate;

  const SupplementSchedule({
    this.kind = 'daily',
    this.weekdays = 0,
    this.intervalDays = 1,
    this.startDate,
  });

  bool isDue(DateTime date) {
    final day = DateTime.utc(date.year, date.month, date.day);
    final start = startDate == null
        ? null
        : DateTime.utc(startDate!.year, startDate!.month, startDate!.day);
    if (start != null && day.isBefore(start)) return false;
    switch (kind) {
      case 'weekdays':
        return (weekdays & (1 << (day.weekday - 1))) != 0;
      case 'interval':
        return start != null &&
            intervalDays > 0 &&
            day.difference(start).inDays % intervalDays == 0;
      case 'as_needed':
        return false;
      case 'daily':
        return true;
      default:
        return false;
    }
  }

  String toJsonString() => jsonEncode({
    'kind': kind,
    'weekdays': weekdays,
    'intervalDays': intervalDays,
    'startDate': startDate == null
        ? null
        : '${startDate!.year.toString().padLeft(4, '0')}-${startDate!.month.toString().padLeft(2, '0')}-${startDate!.day.toString().padLeft(2, '0')}',
  });

  static SupplementSchedule fromJsonString(String? value) {
    if (value == null || value.isEmpty) return const SupplementSchedule();
    try {
      final map = jsonDecode(value) as Map<String, dynamic>;
      return SupplementSchedule(
        kind: map['kind'] as String? ?? 'daily',
        weekdays: (map['weekdays'] as num?)?.toInt() ?? 0,
        intervalDays: (map['intervalDays'] as num?)?.toInt() ?? 1,
        startDate: DateTime.tryParse(map['startDate'] as String? ?? ''),
      );
    } catch (_) {
      return const SupplementSchedule(kind: 'as_needed');
    }
  }
}
