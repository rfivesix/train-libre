import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:train_libre/features/app/presentation/widgets/speed_dial_menu_overlay.dart';

class _CountingController extends AnimationController {
  _CountingController({required super.vsync});

  int statusListeners = 0;

  @override
  void addStatusListener(AnimationStatusListener listener) {
    statusListeners++;
    super.addStatusListener(listener);
  }

  @override
  void removeStatusListener(AnimationStatusListener listener) {
    statusListeners--;
    super.removeStatusListener(listener);
  }
}

void main() {
  testWidgets('reopening and reversing keeps controls and listeners stable', (
    tester,
  ) async {
    final animation = _CountingController(vsync: tester);
    addTearDown(animation.dispose);
    final anchor = GlobalKey();
    var closes = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SpeedDialMenuOverlay(
            animation: animation,
            aiChatActionKey: anchor,
            actions: const [
              {'label': 'Chat', 'action': 'ai_chat'},
              {
                'label': 'Water',
                'action': 'water',
                'icon': LucideIcons.glass_water,
              },
            ],
            onClose: () => closes++,
            onActionTap: (_) {},
          ),
        ),
      ),
    );
    final water = find.byIcon(LucideIcons.glass_water);
    expect(water, findsNothing);
    final idleListeners = animation.statusListeners;
    for (var cycle = 0; cycle < 3; cycle++) {
      animation.value = 0.1;
      await tester.pump();
      final icon = tester.widget<Icon>(water);
      final activeListeners = animation.statusListeners;
      for (final value in [0.2, 0.45, 0.25, 0.75, 1.0]) {
        animation.value = value;
        await tester.pump();
        expect(tester.widget<Icon>(water), same(icon));
        expect(animation.statusListeners, activeListeners);
      }
      expect(find.byKey(anchor), findsOneWidget);
      await tester.tap(find.byIcon(LucideIcons.plus));
      expect(closes, cycle + 1);
      animation.value = 0;
      await tester.pump();
      expect(water, findsNothing);
      expect(animation.statusListeners, idleListeners);
    }
  });

  testWidgets('all quick actions remain reachable on a short screen', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    String? selected;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SpeedDialMenuOverlay(
            animation: const AlwaysStoppedAnimation(1),
            actions: [
              for (var i = 0; i < 8; i++)
                {
                  'icon': LucideIcons.heart_pulse,
                  'label': i == 0 ? 'Befinden eintragen' : 'Action $i',
                  'action': i == 0 ? 'log_wellbeing' : '$i',
                },
            ],
            onClose: () {},
            onActionTap: (value) => selected = value,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final scroll = find.byType(SingleChildScrollView);
    expect(scroll, findsOneWidget);
    await tester.drag(scroll, const Offset(0, 600));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(LucideIcons.heart_pulse).first);
    expect(selected, 'log_wellbeing');
    expect(tester.takeException(), isNull);
  });
}
