import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:train_libre/features/diary/presentation/ai_meal_review_reveal_route.dart';
import 'package:train_libre/features/diary/presentation/widgets/meal_photo_widget.dart';

void main() {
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
