import 'package:flutter_test/flutter_test.dart';
import 'package:train_libre/features/supplements/domain/models/supplement_schedule.dart';

void main() {
  test(
    'interval uses calendar days across daylight saving and year boundaries',
    () {
      final plan = SupplementSchedule(
        kind: 'interval',
        intervalDays: 2,
        startDate: DateTime(2026, 3, 28),
      );
      expect(plan.isDue(DateTime(2026, 3, 29)), isFalse);
      expect(plan.isDue(DateTime(2026, 3, 30)), isTrue);
      expect(
        SupplementSchedule(
          kind: 'interval',
          intervalDays: 2,
          startDate: DateTime(2026, 12, 31),
        ).isDue(DateTime(2027, 1, 2)),
        isTrue,
      );
    },
  );
  test('weekdays, start date, as-needed and round trip', () {
    final plan = SupplementSchedule(
      kind: 'weekdays',
      weekdays: 5,
      startDate: DateTime(2026, 12, 7),
    );
    final restored = SupplementSchedule.fromJsonString(plan.toJsonString());
    expect(restored.isDue(DateTime(2026, 12, 7)), isTrue);
    expect(restored.isDue(DateTime(2026, 12, 8)), isFalse);
    expect(restored.isDue(DateTime(2026, 12, 9)), isTrue);
    expect(restored.isDue(DateTime(2026, 11, 30)), isFalse);
    expect(
      const SupplementSchedule(kind: 'as_needed').isDue(DateTime.now()),
      isFalse,
    );
    expect(
      SupplementSchedule.fromJsonString(null).isDue(DateTime.now()),
      isTrue,
    );
  });
}
