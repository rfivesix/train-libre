import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:train_libre/features/ai_assistant/presentation/widgets/cloud_overlay/cloud_loading_animation_controller.dart';

void main() {
  CloudLoadingAnimationController cloud(WidgetTester tester) =>
      CloudLoadingAnimationController(
        animation: AnimationController(
          vsync: tester,
          duration: const Duration(milliseconds: 400),
        ),
      );

  testWidgets('a replacement settles the previous show and pending hide', (
    tester,
  ) async {
    final controller = cloud(tester);
    addTearDown(controller.dispose);
    var completed = 0;
    controller.show().then((_) => completed++);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 90));
    controller.hide().then((_) => completed++);
    controller.show();
    await tester.pumpAndSettle();
    expect(completed, 2);
    expect(controller.isVisible, isTrue);
    expect(controller.animation.value, 1);
  });

  testWidgets(
    'reset settles an interrupted reverse without hiding the next cloud',
    (tester) async {
      final controller = cloud(tester);
      addTearDown(controller.dispose);
      controller.show();
      await tester.pumpAndSettle();
      var finished = false;
      controller.hide(waitForEnter: false).then((_) => finished = true);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(controller.animation.value, inExclusiveRange(0, 1));
      controller.reset();
      controller.show();
      await tester.pumpAndSettle();
      expect(finished, isTrue);
      expect(controller.isVisible, isTrue);
      expect(controller.animation.value, 1);
    },
  );

  testWidgets('disposing during entry resolves waiting callers', (
    tester,
  ) async {
    final controller = cloud(tester);
    controller.show();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    var finished = false;
    controller.hide().then((_) => finished = true);
    controller.dispose();
    await tester.pump();
    expect(finished, isTrue);
    expect(controller.isVisible, isFalse);
  });
}
