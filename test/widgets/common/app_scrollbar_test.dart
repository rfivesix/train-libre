import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:train_libre/widgets/common/app_scrollbar.dart';

void main() {
  testWidgets('scroll indicator appears on scroll and fades away', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(platform: TargetPlatform.android),
        home: Scaffold(
          body: AppScrollbar(
            builder: (context, controller) => ListView.builder(
              controller: controller,
              itemCount: 100,
              itemBuilder: (context, index) =>
                  SizedBox(height: 50, child: Text('Item $index')),
            ),
          ),
        ),
      ),
    );
    final paint = tester.widget<CustomPaint>(
      find
          .descendant(
            of: find.byType(CupertinoScrollbar),
            matching: find.byWidgetPredicate(
              (widget) =>
                  widget is CustomPaint &&
                  widget.foregroundPainter is ScrollbarPainter,
            ),
          )
          .first,
    );
    final painter = paint.foregroundPainter! as ScrollbarPainter;
    double opacity() => painter.fadeoutOpacityAnimation.value;

    expect(opacity(), 0);
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(opacity(), greaterThan(0));
    await tester.pump(const Duration(milliseconds: 1200));
    await tester.pump(const Duration(milliseconds: 125));
    expect(opacity(), allOf(greaterThan(0), lessThan(1)));
    await tester.pump(const Duration(milliseconds: 250));
    expect(opacity(), 0);
  });

  testWidgets('uses a supplied scroll controller', (tester) async {
    final controller = ScrollController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppScrollbar(
            controller: controller,
            builder: (context, scrollController) => ListView.builder(
              controller: scrollController,
              itemCount: 100,
              itemBuilder: (context, index) =>
                  SizedBox(height: 50, child: Text('$index')),
            ),
          ),
        ),
      ),
    );
    await tester.drag(find.byType(ListView), const Offset(0, -300));
    expect(controller.offset, greaterThan(0));
    await tester.pumpWidget(const SizedBox.shrink());
  });
}
