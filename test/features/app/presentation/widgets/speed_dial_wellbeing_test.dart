import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:train_libre/features/app/presentation/widgets/speed_dial_menu_overlay.dart';

void main() {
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
