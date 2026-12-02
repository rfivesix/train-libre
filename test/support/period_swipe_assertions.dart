import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:train_libre/widgets/common/global_app_bar.dart';
import 'package:train_libre/widgets/common/time_range_filter.dart';

Future<void> expectStationaryPeriodNavigation(WidgetTester tester) async {
  final bar = find.byType(GlobalAppBar);
  expect(bar, findsOneWidget);
  final position = tester.getTopLeft(bar);
  final initialLabel = tester
      .widget<TimeRangeFilter>(find.byType(TimeRangeFilter))
      .displayDate;
  final page = tester.widget<PageView>(find.byType(PageView));
  final initialPage = page.controller!.page!;
  final gesture = await tester.startGesture(
    tester.getTopLeft(find.byType(PageView)) + const Offset(8, 200),
  );
  await gesture.moveBy(const Offset(40, 0));
  await tester.pump();
  await gesture.moveBy(const Offset(120, 0));
  await tester.pump();
  expect(tester.getTopLeft(bar), position);
  expect(page.controller!.page!, lessThan(initialPage));
  await gesture.moveBy(const Offset(400, 0));
  await tester.pump();
  await gesture.up();
  await tester.pumpAndSettle();
  expect(find.byType(GlobalAppBar), findsOneWidget);
  expect(tester.getTopLeft(bar), position);
  expect(page.controller!.page, initialPage - 1);
  final previousLabel = tester
      .widget<TimeRangeFilter>(find.byType(TimeRangeFilter))
      .displayDate;
  expect(previousLabel, isNot(initialLabel));
  await tester.tap(find.byKey(const Key('time-range-prev')));
  await tester.pumpAndSettle();
  expect(
    tester.widget<TimeRangeFilter>(find.byType(TimeRangeFilter)).displayDate,
    isNot(previousLabel),
  );
}
