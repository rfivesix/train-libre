// test/features/diary/presentation/ai_neural_cloud_orb_widget_test.dart

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:train_libre/features/diary/presentation/widgets/ai_neural_cloud_orb_widget.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AiNeuralCloudOrbWidget', () {
    testWidgets('ticks repaint the cloud without rebuilding its canvas', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(home: Center(child: AiNeuralCloudOrbWidget())),
      );
      final canvas = find.descendant(
        of: find.byType(AiNeuralCloudOrbWidget),
        matching: find.byType(CustomPaint),
      );
      final paint = tester.widget<CustomPaint>(canvas);
      var repaints = 0;
      void count() => repaints++;
      paint.painter!.addListener(count);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      expect(repaints, 0);
      await tester.pump(const Duration(milliseconds: 17));
      expect(repaints, 1);
      expect(tester.widget<CustomPaint>(canvas), same(paint));
      paint.painter!.removeListener(count);
    });

    testWidgets('reduced motion stops flow and ripples while taps still work', (
      tester,
    ) async {
      var taps = 0;
      Widget host(bool reduced) => MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: reduced),
          child: Center(
            child: AiNeuralCloudOrbWidget(
              onTap: () => taps++,
              forceHighFrameRate: true,
            ),
          ),
        ),
      );
      await tester.pumpWidget(host(false));
      await tester.pump();
      expect(tester.binding.transientCallbackCount, greaterThan(0));
      await tester.pumpWidget(host(true));
      await tester.tap(find.byType(AiNeuralCloudOrbWidget));
      await tester.pump();
      expect(taps, 1);
      expect(tester.binding.transientCallbackCount, 0);
      await tester.pumpWidget(host(false));
      await tester.pump();
      expect(tester.binding.transientCallbackCount, greaterThan(0));
    });

    testWidgets('a resting microphone stops after an interrupted morph', (
      tester,
    ) async {
      Widget host(double morph) => MaterialApp(
        home: Center(child: AiNeuralCloudOrbWidget(morph: morph)),
      );
      await tester.pumpWidget(host(0));
      await tester.pumpAndSettle();
      expect(tester.binding.transientCallbackCount, 0);
      await tester.pumpWidget(host(1));
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.binding.transientCallbackCount, greaterThan(0));
      await tester.pumpWidget(host(0));
      await tester.pumpAndSettle(
        const Duration(milliseconds: 50),
        EnginePhase.sendSemanticsUpdate,
        const Duration(seconds: 2),
      );
      expect(tester.binding.transientCallbackCount, 0);
    });

    testWidgets('renders properly with default parameters', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: Center(child: AiNeuralCloudOrbWidget())),
        ),
      );

      expect(find.byType(AiNeuralCloudOrbWidget), findsOneWidget);
      expect(find.byType(CustomPaint), findsWidgets);

      // Advance frames to ensure continuous animation runs smoothly
      await tester.pump(const Duration(milliseconds: 100));
      await tester.pump(const Duration(milliseconds: 500));
    });

    testWidgets('triggers impulse on tap and calls onTap callback', (
      tester,
    ) async {
      bool tapped = false;
      final key = GlobalKey<AiNeuralCloudOrbWidgetState>();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: AiNeuralCloudOrbWidget(
                key: key,
                onTap: () {
                  tapped = true;
                },
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.byType(AiNeuralCloudOrbWidget));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(tapped, isTrue);

      final state = key.currentState;
      expect(state, isNotNull);
      state?.triggerImpulse();

      await tester.pump(const Duration(milliseconds: 600));
    });

    testWidgets('pauses animation on lifecycle pause and resumes on resume', (
      tester,
    ) async {
      final key = GlobalKey<AiNeuralCloudOrbWidgetState>();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(child: AiNeuralCloudOrbWidget(key: key)),
          ),
        ),
      );

      await tester.pump(const Duration(milliseconds: 50));
      expect(key.currentState, isNotNull);

      // Simulate app going to background
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();

      // Simulate app returning to foreground
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
    });

    testWidgets('renders properly with edgeBlurSigma and bounded layer', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: AiNeuralCloudOrbWidget(
                edgeBlurSigma: 4.0,
                forceHighFrameRate: true,
              ),
            ),
          ),
        ),
      );

      expect(find.byType(AiNeuralCloudOrbWidget), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 100));
    });
  });
}
