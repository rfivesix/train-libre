import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:train_libre/widgets/common/glass_progress_bar.dart';

void main() {
  testWidgets('goal effects pause for reduced motion and inactive tabs', (
    tester,
  ) async {
    Widget card({bool reduced = false, bool active = true}) => MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reduced),
        child: TickerMode(
          enabled: active,
          child: const GlassProgressBar.card(
            progress: .86,
            color: Color(0x30DDFF00),
            child: SizedBox(height: 96),
          ),
        ),
      ),
    );

    await tester.pumpWidget(card());
    await tester.pump(const Duration(seconds: 1));
    expect(tester.binding.hasScheduledFrame, isTrue);
    await tester.pumpWidget(card(reduced: true));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.binding.hasScheduledFrame, isFalse);
    await tester.pumpWidget(card());
    await tester.pump();
    expect(tester.binding.hasScheduledFrame, isTrue);
    await tester.pumpWidget(card(active: false));
    await tester.pump(const Duration(seconds: 1));
    expect(tester.binding.hasScheduledFrame, isFalse);
  });

  // Regression guard: NutritionSummaryWidget lays these bars out inside an
  // IntrinsicHeight. Anything in GlassProgressBar's build that does not support
  // intrinsic dimensions (a LayoutBuilder at the root, for example) makes the
  // intrinsic height resolve to 0 and silently collapses the whole grid.
  testWidgets('keeps its height inside an IntrinsicHeight row', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Column(
                    children: const [
                      Expanded(
                        child: GlassProgressBar(
                          label: 'Calories',
                          unit: 'kcal',
                          value: 2734,
                          target: 2986,
                          color: Colors.orange,
                        ),
                      ),
                      SizedBox(height: 8),
                      Expanded(
                        child: GlassProgressBar(
                          label: 'Water',
                          unit: 'ml',
                          value: 4900,
                          target: 4500,
                          color: Colors.blue,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );

    final size = tester.getSize(find.byType(GlassProgressBar).first);
    expect(size.height, greaterThan(0));
    expect(size.width, greaterThan(0));
  });

  testWidgets('renders numbers without post-comma decimals by default', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: GlassProgressBar(
            label: 'Calories',
            unit: 'kcal',
            value: 2734.4,
            target: 2986.0,
            color: Colors.orange,
          ),
        ),
      ),
    );
    // Let tween animations finish
    await tester.pumpAndSettle();

    // Dual-layer clipping renders unfilled and filled layers
    expect(find.text('2734 / 2986 kcal'), findsNWidgets(2));
    expect(find.textContaining('.'), findsNothing);
  });

  testWidgets(
    'does not overflow inside an IntrinsicHeight row with Dynamic Type XXL',
    (tester) async {
      tester.view.physicalSize = const Size(375, 667);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() => tester.view.resetPhysicalSize());

      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: const MediaQueryData(
              size: Size(375, 667),
              textScaler: TextScaler.linear(2.0),
            ),
            child: Scaffold(
              body: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: Column(
                        children: const [
                          Expanded(
                            child: GlassProgressBar(
                              label: 'Calories',
                              unit: 'kcal',
                              value: 2734,
                              target: 2986,
                              color: Colors.orange,
                            ),
                          ),
                          SizedBox(height: 8),
                          Expanded(
                            child: GlassProgressBar(
                              label: 'Water',
                              unit: 'ml',
                              value: 4900,
                              target: 4500,
                              color: Colors.blue,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      final size = tester.getSize(find.byType(GlassProgressBar).first);
      expect(size.height, greaterThan(0));
    },
  );
}
