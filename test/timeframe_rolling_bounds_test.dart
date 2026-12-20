import 'package:train_libre/features/statistics/domain/calendar_period_sequence.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:train_libre/features/statistics/domain/timeframe_block.dart';

void main() {
  test(
    'Calendar navigation keeps the previous date across the DST transition',
    () {
      final now = DateTime(2026, 3, 30, 0, 15);
      final seq = CalendarPeriodSequence(block: TimeframeBlock.day, now: now);
      final prev = seq.at(CalendarPeriodSequence.currentIndex - 1);
      expect(prev.anchor, DateTime(2026, 3, 29));
      expect(seq.indexOf(prev), CalendarPeriodSequence.currentIndex - 1);
    },
  );

  test(
    'rolling periods include exactly the stated number of calendar days',
    () {
      for (final block in [TimeframeBlock.week, TimeframeBlock.month]) {
        final bounds = block.getRollingBounds();
        final start = DateTime.utc(
          bounds.start.year,
          bounds.start.month,
          bounds.start.day,
        );
        final end = DateTime.utc(
          bounds.end.year,
          bounds.end.month,
          bounds.end.day,
        );
        expect(end.difference(start).inDays + 1, block.rollingDurationDays);
      }
    },
  );
}
