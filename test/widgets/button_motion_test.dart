import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:train_libre/widgets/common/app_button.dart';
import 'package:train_libre/widgets/common/empty_states/app_skeleton.dart';
import 'package:train_libre/widgets/common/empty_states/bobbing_arrow.dart';
import 'package:train_libre/widgets/common/glass_fab.dart';
import 'package:train_libre/widgets/common/glass_menu.dart';
import 'package:train_libre/widgets/common/glass_pill_button.dart';

void main() {
  testWidgets('decorative loops stop and restart with the system preference', (
    tester,
  ) async {
    Widget host(bool reduced) => MaterialApp(
      home: MediaQuery(
        data: MediaQueryData(disableAnimations: reduced),
        child: const Column(
          children: [AppSkeleton(width: 90, height: 24), BobbingArrow()],
        ),
      ),
    );
    await tester.pumpWidget(host(false));
    await tester.pump();
    expect(tester.binding.transientCallbackCount, 2);
    await tester.pumpWidget(host(true));
    await tester.pump();
    expect(tester.binding.transientCallbackCount, 0);
    await tester.pumpWidget(host(false));
    await tester.pump();
    expect(tester.binding.transientCallbackCount, 2);
  });

  for (final type in [AppButton, GlassPillButton, GlassFab]) {
    testWidgets('$type restores its scale on interruption', (tester) async {
      var taps = 0;
      void tap() => taps++;
      Widget host({bool enabled = true, bool reduced = false}) {
        final action = enabled ? tap : null;
        final button = type == AppButton
            ? AppButton.primary(label: 'Run', onPressed: action)
            : type == GlassPillButton
            ? GlassPillButton(onTap: action, child: const Text('Run'))
            : GlassFab(onPressed: tap);
        return MaterialApp(
          home: Scaffold(
            body: MediaQuery(
              data: MediaQueryData(disableAnimations: reduced),
              child: Center(child: button),
            ),
          ),
        );
      }

      final button = find.byType(type);
      double scale() => tester
          .widget<Transform>(
            find.descendant(of: button, matching: find.byType(Transform)).first,
          )
          .transform
          .entry(0, 0);
      await tester.pumpWidget(host());
      final gesture = await tester.startGesture(tester.getCenter(button));
      await tester.pump(const Duration(milliseconds: 150));
      await tester.pump(const Duration(milliseconds: 160));
      expect(scale(), lessThan(1));
      await tester.pumpWidget(host(enabled: false, reduced: type == GlassFab));
      expect(scale(), 1);
      await gesture.cancel();
      await tester.pumpWidget(host(reduced: true));
      final press = await tester.startGesture(tester.getCenter(button));
      await tester.pump(const Duration(milliseconds: 150));
      await tester.pump(const Duration(milliseconds: 160));
      expect(scale(), 1);
      await press.up();
      await tester.pump();
      expect(taps, 1);
    });
  }

  testWidgets('large glass menus stagger all items inside the timeline', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: GlassMenu(
          items: List.generate(
            8,
            (i) => GlassMenuItem(icon: Icons.add, label: '$i', onTap: () {}),
          ),
          onDismiss: () {},
        ),
      ),
    );
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 40));
      for (final fade in tester.widgetList<FadeTransition>(
        find.byType(FadeTransition),
      )) {
        expect(fade.opacity.value, inInclusiveRange(0, 1));
      }
    }
    expect(find.text('7'), findsOneWidget);
  });
}
