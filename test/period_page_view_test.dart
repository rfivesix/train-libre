import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:train_libre/features/statistics/domain/timeframe_block.dart';
import 'package:train_libre/features/statistics/domain/calendar_period_sequence.dart';
import 'package:train_libre/widgets/common/period_page_view.dart';

void main() {
  for (final block in [
    TimeframeBlock.day,
    TimeframeBlock.week,
    TimeframeBlock.month,
  ]) {
    testWidgets('pages between adjacent ${block.name} periods', (tester) async {
      final today = DateTime.now();
      final anchor = DateTime(today.year, today.month - 2, 15);
      await tester.pumpWidget(
        MaterialApp(
          home: PeriodPageView(
            initialDate: anchor,
            initialBlock: block,
            builder: (_, date, _, _, _) =>
                Center(child: Text('${date.year}-${date.month}-${date.day}')),
          ),
        ),
      );
      String label(DateTime date) => '${date.year}-${date.month}-${date.day}';
      final previous = switch (block) {
        TimeframeBlock.day => DateTime(
          anchor.year,
          anchor.month,
          anchor.day - 1,
        ),
        TimeframeBlock.week => DateTime(
          anchor.year,
          anchor.month,
          anchor.day - 7,
        ),
        _ => DateTime(anchor.year, anchor.month - 1, 1),
      };
      await tester.timedDrag(
        find.byType(PageView),
        const Offset(600, 0),
        const Duration(milliseconds: 600),
      );
      await tester.pumpAndSettle();
      expect(find.text(label(previous)), findsOneWidget);
      await tester.timedDrag(
        find.byType(PageView),
        const Offset(-600, 0),
        const Duration(milliseconds: 600),
      );
      await tester.pumpAndSettle();
      expect(
        find.text(
          label(
            block == TimeframeBlock.month
                ? DateTime(anchor.year, anchor.month, 1)
                : anchor,
          ),
        ),
        findsOneWidget,
      );
    });
  }
  testWidgets(
    'keeps the scroll position across periods with different heights',
    (tester) async {
      final anchor = DateTime(2026, 1, 15);
      await tester.pumpWidget(
        MaterialApp(
          home: PeriodPageView(
            initialDate: anchor,
            initialBlock: TimeframeBlock.day,
            builder: (_, date, _, _, _) => Builder(
              builder: (context) => ListView(
                key: ValueKey(date.day),
                controller: PeriodScrollController.maybeOf(context),
                children: [SizedBox(height: date.day == 14 ? 800 : 2400)],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.timedDrag(
        find.byKey(const ValueKey(15)),
        const Offset(0, -450),
        const Duration(milliseconds: 600),
      );
      await tester.pumpAndSettle();
      final originalOffset = tester
          .widget<ListView>(find.byKey(const ValueKey(15)))
          .controller!
          .offset;
      expect(originalOffset, greaterThan(300));
      await tester.timedDrag(
        find.byType(PageView),
        const Offset(600, 0),
        const Duration(milliseconds: 600),
      );
      await tester.pumpAndSettle();
      final shortPosition = tester
          .widget<ListView>(find.byKey(const ValueKey(14)))
          .controller!
          .position;
      expect(shortPosition.pixels, closeTo(shortPosition.maxScrollExtent, 0.1));
      await tester.timedDrag(
        find.byType(PageView),
        const Offset(-600, 0),
        const Duration(milliseconds: 600),
      );
      await tester.pumpAndSettle();
      final restored = tester
          .widget<ListView>(find.byKey(const ValueKey(15)))
          .controller!
          .offset;
      expect(restored, closeTo(originalOffset, 0.1));
    },
  );

  testWidgets('pages from the rolling window to adjacent calendar periods', (
    tester,
  ) async {
    final now = DateTime.now();
    final sequence = CalendarPeriodSequence(
      block: TimeframeBlock.month,
      now: now,
    );
    var selection = CalendarPeriodSelection(anchor: now, isRolling: true);
    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, update) => CalendarPeriodPageView(
            block: TimeframeBlock.month,
            selection: selection,
            onChanged: (value) => update(() => selection = value),
            builder: (_, period) => Center(
              child: Text(
                period.isRolling
                    ? 'rolling'
                    : '${period.anchor.year}-${period.anchor.month}',
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('rolling'), findsOneWidget);
    await tester.timedDrag(
      find.byType(PageView),
      const Offset(600, 0),
      const Duration(milliseconds: 600),
    );
    await tester.pumpAndSettle();
    expect(selection.isRolling, false);
    expect(
      sequence.indexOf(selection),
      CalendarPeriodSequence.currentIndex - 2,
    );
    await tester.timedDrag(
      find.byType(PageView),
      const Offset(-600, 0),
      const Duration(milliseconds: 600),
    );
    await tester.pumpAndSettle();
    expect(selection.isRolling, true);
    await tester.timedDrag(
      find.byType(PageView),
      const Offset(-600, 0),
      const Duration(milliseconds: 600),
    );
    await tester.pumpAndSettle();
    expect(selection.isRolling, false);
    expect(sequence.indexOf(selection), CalendarPeriodSequence.currentIndex);
  });

  testWidgets('does not swipe in the maximum range', (tester) async {
    var changes = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: CalendarPeriodPageView(
          block: TimeframeBlock.maxBlock,
          selection: CalendarPeriodSelection(
            anchor: DateTime.now(),
            isRolling: false,
          ),
          onChanged: (_) => changes++,
          builder: (_, _) => const Center(child: Text('all data')),
        ),
      ),
    );
    await tester.timedDrag(
      find.byType(PageView),
      const Offset(600, 0),
      const Duration(milliseconds: 600),
    );
    await tester.pumpAndSettle();
    expect(changes, 0);
    expect(find.text('all data'), findsOneWidget);
  });

  testWidgets('does not page into the future', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: PeriodPageView(
          initialDate: DateTime.now(),
          initialBlock: TimeframeBlock.day,
          builder: (_, date, _, _, _) => Center(child: Text('${date.day}')),
        ),
      ),
    );
    final before = tester.widget<Text>(find.byType(Text)).data;
    await tester.timedDrag(
      find.byType(PageView),
      const Offset(-600, 0),
      const Duration(milliseconds: 600),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<Text>(find.byType(Text)).data, before);
  });
}
