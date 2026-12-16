import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:train_libre/features/diary/presentation/ai_meal_review_reveal_route.dart';
import 'package:train_libre/features/diary/presentation/widgets/meal_photo_widget.dart';

void main() {
  for (final duration in [Duration.zero, const Duration(milliseconds: 500)]) {
    testWidgets('reveal completes once even when entry lasts $duration', (
      tester,
    ) async {
      final navigator = GlobalKey<NavigatorState>();
      var completed = 0;
      await tester.pumpWidget(
        MaterialApp(navigatorKey: navigator, home: const Scaffold()),
      );
      navigator.currentState!.pushReplacement(
        AiMealReviewRevealRoute<void>(
          builder: (_) => const Scaffold(body: Text('Review')),
          duration: duration,
          onEnterComplete: () => completed++,
        ),
      );
      await tester.pump();
      if (duration > Duration.zero) {
        expect(completed, 0);
      }
      await tester.pumpAndSettle();
      expect(find.text('Review'), findsOneWidget);
      expect(completed, 1);
      navigator.currentState!.push(
        MaterialPageRoute<void>(builder: (_) => const Scaffold()),
      );
      await tester.pumpAndSettle();
      navigator.currentState!.pop();
      await tester.pumpAndSettle();
      expect(completed, 1);
    });
  }

  testWidgets(
    'MealPhotoWidget fades without ShaderMask and updates smoothly on scroll',
    (tester) async {
      final scrollOffset = ValueNotifier<double>(0);
      addTearDown(scrollOffset.dispose);

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: MealPhotoWidget(
              height: 240,
              fadeBottom: true,
              scrollOffset: scrollOffset,
            ),
          ),
        ),
      );

      expect(find.byType(ShaderMask), findsNothing);
      scrollOffset.value = 120;
      await tester.pump();
      expect(find.byType(ShaderMask), findsNothing);
      expect(find.byType(DecoratedBox), findsWidgets);
    },
  );

  testWidgets(
    'AiMealReviewRevealRoute builds cleanly across transition frames',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => TextButton(
              onPressed: () => Navigator.of(context).push(
                AiMealReviewRevealRoute<void>(
                  builder: (_) => const Scaffold(body: Text('Review')),
                ),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(find.text('Review'), findsOneWidget);
      await tester.pumpAndSettle();
      expect(find.text('Review'), findsOneWidget);
    },
  );
}
