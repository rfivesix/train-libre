import 'package:train_libre/l10n/app_localization_delegates.dart';
// test/features/diary/presentation/meal_analysis_screen_test.dart

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:train_libre/features/diary/presentation/meal_analysis_screen.dart';
import 'package:train_libre/features/diary/presentation/widgets/ai_neural_cloud_orb_widget.dart';
import 'package:train_libre/generated/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('MealAnalysisScreen', () {
    testWidgets(
      'button lands at the measured orb and fast results cannot reopen it',
      (tester) async {
        final navigator = GlobalKey<NavigatorState>();
        final controller = MealAnalysisController();
        addTearDown(controller.dispose);
        await tester.pumpWidget(
          MaterialApp(
            navigatorKey: navigator,
            locale: const Locale('en'),
            localizationsDelegates: appLocalizationDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(),
          ),
        );
        navigator.currentState!.push(
          MealAnalysisScreen.route(
            controller: controller,
            sourceLabel: 'Analyze photo',
            activeModelName: 'Demo',
            sourceRect: const Rect.fromLTWH(20, 480, 300, 46),
          ),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 16));
        expect(find.text('Analyze photo'), findsOneWidget);
        await tester.pump(const Duration(milliseconds: 454));
        final target = controller.orbBounds!;
        final flying = find.byWidgetPredicate(
          (w) =>
              w is Positioned &&
              w.width != null &&
              w.height != null &&
              w.width! > 100 &&
              w.width! < 170,
        );
        expect(tester.getCenter(flying).dx, closeTo(target.center.dx, 1));
        expect(tester.getCenter(flying).dy, closeTo(target.center.dy, 1));
        await tester.pump(const Duration(milliseconds: 20));
        expect(
          tester.getCenter(find.byType(AiNeuralCloudOrbWidget)),
          target.center,
        );
        final completion = controller.contractToCircle();
        await tester.pump(const Duration(milliseconds: 700));
        await completion;
        expect(controller.isCloudMorphed.value, isFalse);
        navigator.currentState!.pop();
        await tester.pumpAndSettle();
      },
    );

    testWidgets('renders all visual elements and transitions through phases', (
      tester,
    ) async {
      final controller = MealAnalysisController();
      bool cancelled = false;

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('de'),
          localizationsDelegates: appLocalizationDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MealAnalysisScreen(
            controller: controller,
            onCancel: () {
              cancelled = true;
            },
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // 1. Initial State: Preparing
      expect(find.byType(AiNeuralCloudOrbWidget), findsOneWidget);
      expect(find.text('Aufnahme wird vorbereitet'), findsOneWidget);
      expect(find.text('Abbrechen'), findsOneWidget);

      // 2. Transition to Analyzing
      controller.value = MealAnalysisPhase.analyzing;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Mahlzeit wird analysiert'), findsOneWidget);

      // 3. Transition to Matching
      controller.value = MealAnalysisPhase.matching;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Zutaten werden abgeglichen'), findsOneWidget);

      // 4. Transition to Failed
      controller.value = MealAnalysisPhase.failed;
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      expect(find.text('Das hat nicht geklappt'), findsOneWidget);

      // 5. Test Cancel
      await tester.tap(find.text('Abbrechen'));
      await tester.pump();
      expect(cancelled, isTrue);

      controller.dispose();
    });

    testWidgets('renders active model badge when provided', (tester) async {
      final controller = MealAnalysisController();

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('de'),
          localizationsDelegates: appLocalizationDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: MealAnalysisScreen(
            controller: controller,
            activeModelName: 'Qwen-3-VL (4B) (Lokal)',
          ),
        ),
      );

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.text('Qwen-3-VL (4B) (Lokal)'), findsOneWidget);
      controller.dispose();
    });
  });
}
