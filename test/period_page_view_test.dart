import 'dart:async';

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

  testWidgets(
    'keeps the previous page until a distant selected period is ready',
    (tester) async {
      final now = DateTime.now();
      final sequence = CalendarPeriodSequence(
        block: TimeframeBlock.month,
        now: now,
      );
      var selection = CalendarPeriodSelection(anchor: now, isRolling: true);
      final target = sequence.at(9995);
      final loading = Completer<void>();
      await tester.pumpWidget(
        MaterialApp(
          home: StatefulBuilder(
            builder: (context, update) => Scaffold(
              appBar: AppBar(
                actions: [
                  TextButton(
                    onPressed: () => update(() => selection = target),
                    child: const Text('pick'),
                  ),
                ],
              ),
              body: CalendarPeriodPageView(
                block: TimeframeBlock.month,
                selection: selection,
                onChanged: (value) => update(() => selection = value),
                builder: (_, period) => Builder(
                  builder: (context) {
                    final index = sequence.indexOf(period);
                    return FutureBuilder<void>(
                      future: index == 9995 ? loading.future : Future.value(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.done) {
                          PeriodPageReady.report(context);
                        }
                        return Center(
                          child: Text(
                            snapshot.connectionState == ConnectionState.done
                                ? 'page $index'
                                : 'loading $index',
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('page 9999'), findsOneWidget);
      await tester.tap(find.text('pick'));
      await tester.pump();
      await tester.pump();
      expect(find.text('page 9999'), findsOneWidget);
      expect(find.text('loading 9995'), findsNothing);
      loading.complete();
      await tester.pump();
      await tester.pumpAndSettle();
      expect(find.text('page 9995'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('keeps the previous day visible while a distant day loads', (
    tester,
  ) async {
    final anchor = DateTime(2026, 1, 15);
    final loading = Completer<void>();
    await tester.pumpWidget(
      MaterialApp(
        home: PeriodPageView(
          initialDate: anchor,
          initialBlock: TimeframeBlock.day,
          shellBuilder: (_, date, block, select, pages) => Scaffold(
            appBar: AppBar(
              actions: [
                TextButton(
                  onPressed: () => select(DateTime(2026, 1, 5), block),
                  child: const Text('pick day'),
                ),
              ],
            ),
            body: pages,
          ),
          builder: (_, date, _, _, _) => Builder(
            builder: (context) => FutureBuilder<void>(
              future: date.day == 5 ? loading.future : Future.value(),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.done) {
                  PeriodPageReady.report(context);
                }
                return Center(
                  child: Text(
                    snapshot.connectionState == ConnectionState.done
                        ? 'day ${date.day}'
                        : 'loading day',
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('pick day'));
    await tester.pump();
    await tester.pump();
    expect(find.text('day 15'), findsOneWidget);
    expect(find.text('loading day'), findsNothing);
    loading.complete();
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.text('day 5'), findsOneWidget);
    expect(tester.takeException(), isNull);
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
  testWidgets('keeps the previous timeframe visible until the new one loads', (
    tester,
  ) async {
    var block = TimeframeBlock.month;
    final loading = Completer<void>();
    final ready = Future<void>.value();
    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, update) {
            final pageBlock = block;
            return Scaffold(
              appBar: AppBar(
                actions: [
                  TextButton(
                    onPressed: () => update(() => block = TimeframeBlock.week),
                    child: const Text('week'),
                  ),
                ],
              ),
              body: CalendarPeriodPageView(
                waitForPageReady: true,
                block: block,
                selection: CalendarPeriodSelection(
                  anchor: DateTime.now(),
                  isRolling: true,
                ),
                onChanged: (_) {},
                builder: (_, selection) => Builder(
                  builder: (context) => FutureBuilder<void>(
                    future: pageBlock == TimeframeBlock.week
                        ? loading.future
                        : ready,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.done) {
                        PeriodPageReady.report(context);
                      }
                      return Center(
                        child: Text(
                          snapshot.connectionState == ConnectionState.done
                              ? 'ready $pageBlock'
                              : 'loading $pageBlock',
                        ),
                      );
                    },
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('ready TimeframeBlock.month'), findsOneWidget);
    await tester.tap(find.text('week'));
    await tester.pump();
    await tester.pump();
    expect(find.text('ready TimeframeBlock.month'), findsOneWidget);
    expect(find.text('loading TimeframeBlock.week'), findsNothing);
    loading.complete();
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.text('ready TimeframeBlock.week'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('returns to the loaded period when swiping to a loading page', (
    tester,
  ) async {
    final now = DateTime.now();
    final sequence = CalendarPeriodSequence(
      block: TimeframeBlock.month,
      now: now,
    );
    var selection = CalendarPeriodSelection(anchor: now, isRolling: true);
    final loading = Completer<void>();
    final ready = Future<void>.value();
    await tester.pumpWidget(
      MaterialApp(
        home: StatefulBuilder(
          builder: (context, update) => Scaffold(
            body: CalendarPeriodPageView(
              waitForPageReady: true,
              block: TimeframeBlock.month,
              selection: selection,
              onChanged: (value) => update(() => selection = value),
              builder: (_, period) => Builder(
                builder: (context) {
                  final index = sequence.indexOf(period);
                  return FutureBuilder<void>(
                    future: index == 9998 ? loading.future : ready,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.done) {
                        PeriodPageReady.report(context);
                      }
                      return Center(
                        child: Text(
                          snapshot.connectionState == ConnectionState.done
                              ? 'page $index'
                              : 'loading $index',
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.byType(PageView), const Offset(600, 0));
    await tester.pumpAndSettle();
    expect(find.text('page 9999'), findsOneWidget);
    expect(find.text('loading 9998'), findsNothing);
    loading.complete();
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.text('page 9998'), findsOneWidget);
  });
  testWidgets('keeps the previous scope visible when a day or month loads', (
    tester,
  ) async {
    final pending = Completer<void>();
    final ready = Future<void>.value();
    await tester.pumpWidget(
      MaterialApp(
        home: PeriodPageView(
          waitForPageReady: true,
          initialDate: DateTime(2026, 3, 5),
          initialBlock: TimeframeBlock.day,
          shellBuilder: (context, date, block, select, pages) => Scaffold(
            appBar: AppBar(
              actions: [
                TextButton(
                  onPressed: () => select(date, TimeframeBlock.month),
                  child: const Text('month'),
                ),
              ],
            ),
            body: pages,
          ),
          builder: (_, date, block, current, select) => Builder(
            builder: (context) => FutureBuilder<void>(
              future: block == TimeframeBlock.month ? pending.future : ready,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.done) {
                  PeriodPageReady.report(context);
                }
                return Center(
                  child: Text(
                    snapshot.connectionState == ConnectionState.done
                        ? 'ready $block'
                        : 'loading $block',
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('month'));
    await tester.pump();
    await tester.pump();
    expect(find.text('ready TimeframeBlock.day'), findsOneWidget);
    expect(find.text('loading TimeframeBlock.month'), findsNothing);
    pending.complete();
    await tester.pump();
    await tester.pumpAndSettle();
    expect(find.text('ready TimeframeBlock.month'), findsOneWidget);
  });
}
