import 'timeframe_block.dart';

/// The current calendar period, a single current rolling window, and history.
class CalendarPeriodSelection {
  const CalendarPeriodSelection({
    required this.anchor,
    required this.isRolling,
  });
  final DateTime anchor;
  final bool isRolling;
}

class CalendarPeriodSequence {
  const CalendarPeriodSequence({required this.block, required this.now});
  final TimeframeBlock block;
  final DateTime now;
  static const int currentIndex = 10000;

  bool get supportsRolling =>
      block != TimeframeBlock.day && block != TimeframeBlock.maxBlock;

  CalendarPeriodSelection at(int index) {
    if (supportsRolling && index == currentIndex - 1) {
      return CalendarPeriodSelection(anchor: now, isRolling: true);
    }
    final offset =
        index -
        currentIndex +
        (supportsRolling && index < currentIndex ? 1 : 0);
    return CalendarPeriodSelection(
      anchor: block.shift(now, offset),
      isRolling: false,
    );
  }

  int indexOf(CalendarPeriodSelection selection) {
    if (selection.isRolling && supportsRolling) return currentIndex - 1;
    final start = block.getBounds(selection.anchor, DateTime(2020)).start;
    final today = block.getBounds(now, DateTime(2020)).start;
    final days = DateTime.utc(
      start.year,
      start.month,
      start.day,
    ).difference(DateTime.utc(today.year, today.month, today.day)).inDays;
    final months = (start.year - today.year) * 12 + start.month - today.month;
    final offset = switch (block) {
      TimeframeBlock.day => days,
      TimeframeBlock.week => days ~/ 7,
      TimeframeBlock.month => months,
      TimeframeBlock.threeMonths => months ~/ 3,
      TimeframeBlock.sixMonths => months ~/ 6,
      TimeframeBlock.year => start.year - today.year,
      TimeframeBlock.maxBlock => 0,
    };
    return currentIndex + offset - (supportsRolling && offset < 0 ? 1 : 0);
  }
}
