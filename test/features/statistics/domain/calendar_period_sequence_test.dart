import 'package:flutter_test/flutter_test.dart';
import 'package:train_libre/features/statistics/domain/calendar_period_sequence.dart';
import 'package:train_libre/features/statistics/domain/timeframe_block.dart';

void main() {
  test('places only the current rolling window between calendar periods', () {
    final sequence = CalendarPeriodSequence(
      block: TimeframeBlock.month,
      now: DateTime(2026, 12, 2),
    );
    final previous = sequence.at(9998);
    final rolling = sequence.at(9999);
    final current = sequence.at(10000);
    expect(previous.anchor, DateTime(2026, 11));
    expect(previous.isRolling, false);
    expect(rolling.isRolling, true);
    expect(current.anchor, DateTime(2026, 12));
    expect(current.isRolling, false);
    expect(sequence.indexOf(previous), 9998);
    expect(sequence.indexOf(rolling), 9999);
    expect(sequence.indexOf(current), 10000);
  });
  for (final block in [
    TimeframeBlock.week,
    TimeframeBlock.month,
    TimeframeBlock.threeMonths,
    TimeframeBlock.sixMonths,
    TimeframeBlock.year,
  ]) {
    test(
      'round trips historical ${block.name} periods across year boundaries',
      () {
        final sequence = CalendarPeriodSequence(
          block: block,
          now: DateTime(2026, 1, 3),
        );
        for (final index in [9996, 9997, 9998, 9999, 10000]) {
          expect(sequence.indexOf(sequence.at(index)), index);
        }
      },
    );
  }
  test('day periods have no rolling page', () {
    final sequence = CalendarPeriodSequence(
      block: TimeframeBlock.day,
      now: DateTime(2026, 12, 2),
    );
    expect(sequence.at(9999).anchor, DateTime(2026, 12, 1));
    expect(sequence.at(9999).isRolling, false);
  });
}
