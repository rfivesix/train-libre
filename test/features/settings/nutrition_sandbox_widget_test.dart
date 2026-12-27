import 'package:intl/intl.dart';
import 'package:train_libre/widgets/common/card_morph_route.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:train_libre/features/settings/presentation/developer_lab/nutrition_developer_lab_view.dart';
import 'package:train_libre/features/profile/presentation/goal_result_screen.dart';
import 'package:train_libre/features/profile/presentation/goal_deadline_screen.dart';
import 'package:train_libre/features/profile/presentation/widgets/goal_milestone_badge.dart';
import 'package:train_libre/features/settings/presentation/developer_lab/canonical_scenarios.dart';
import 'package:train_libre/features/settings/presentation/developer_lab/nutrition_sandbox_state.dart';
import 'package:train_libre/features/settings/presentation/developer_lab/nutrition_sandbox_widget.dart';
import 'package:train_libre/generated/app_localizations.dart';
import 'package:train_libre/services/unit_service.dart';

void main() {
  testWidgets('Lab replays all milestones and keeps goal actions read-only', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => UnitService(),
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: NutritionDeveloperLabView()),
        ),
      ),
    );
    await tester.tap(find.text('Milestones'));
    await tester.pump();
    for (final percent in [25, 50, 75, 75]) {
      await tester.tap(find.text('$percent %').first);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));
      expect(
        tester
            .widget<GoalMilestoneBadge>(find.byType(GoalMilestoneBadge))
            .percent,
        percent,
      );
    }
    await tester.tap(find.byType(GoalMilestoneBadge));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(GoalMilestoneBadge), findsNothing);
    await tester.tap(find.text('Zieldatum verpasst'));
    await tester.pump();
    expect(find.byType(GoalMilestoneBadge), findsNothing);
    expect(find.byType(GoalResultScreen), findsNothing);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(GoalDeadlineScreen), findsNothing);
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    final deadline = tester.widget<GoalDeadlineScreen>(
      find.byType(GoalDeadlineScreen),
    );
    expect(deadline.progress.currentValue, 79.75);
    expect(deadline.repository, isNull);
    expect(
      ModalRoute.of(tester.element(find.byType(GoalDeadlineScreen))),
      isA<CardMorphRoute<bool>>(),
    );
    expect(deadline.observedRate, -.45);
    expect(
      find.text(
        DateFormat.yMMMd('en')
            .format(DateUtils.addDaysToDate(DateTime.now(), 28)),
      ),
      findsOneWidget,
    );
    expect(find.textContaining('-0.44'), findsWidgets);
    await tester.tap(find.text('+8 Weeks'));
    await tester.pump();
    expect(find.textContaining('-0.22'), findsOneWidget);
    expect(find.text('Extend goal'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    for (final label in [
      '100 % · Ziel erreicht',
      '100 % · Ziel erreicht',
      'Zieldatum erreicht',
    ]) {
      if (label == 'Zieldatum erreicht') {
        await tester.tap(find.text('Halten'));
        await tester.pump();
        expect(find.text('25 %'), findsNothing);
      }
      await tester.tap(find.text(label));
      for (int i = 0; i < 6; i++) {
        await tester.pump(const Duration(milliseconds: 60));
      }
      expect(find.byType(GoalResultScreen), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
      for (var i = 1; i <= 4; i++) {
        await tester.tapAt(const Offset(160, 240));
        await tester.pump();
        await tester.pump(const Duration(seconds: 3));
      }
      await tester.tap(find.text('New goal'));
      await tester.pump();
      expect(
        find.text('Sandbox preview: no changes were saved.'),
        findsOneWidget,
      );
      await tester.binding.handlePopRoute();
      await tester.pump();
      await tester.pump(const Duration(seconds: 5));
    }
  });

  testWidgets('screen preview follows sandbox changes and stays read-only', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(900, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final sandbox = NutritionSandboxState();
    final unitService = UnitService();
    await tester.pumpWidget(
      ChangeNotifierProvider<UnitService>.value(
        value: unitService,
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: NutritionSandboxWidget(
                state: sandbox,
                showControls: false,
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Review-Screen'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Review-Screen öffnen'));
    await tester.pumpAndSettle();

    final plateau = CanonicalNutritionScenarios.all.firstWhere(
      (scenario) => scenario.id == 'behind_plateau',
    );
    plateau.applyToSandbox(sandbox);
    await tester.pumpAndSettle();

    expect(find.text('Behind plan'), findsWidgets);
    expect(find.text('2,100 kcal'), findsOneWidget);
    expect(find.text('1,950 kcal'), findsOneWidget);
    expect(find.text('-150 kcal/day'), findsOneWidget);
    expect(find.text('Apply targets'), findsOneWidget);

    await tester.tap(find.text('Apply targets'));
    await tester.pumpAndSettle();
    expect(
      find.text('Sandbox preview: no changes were saved.'),
      findsOneWidget,
    );
    expect(sandbox.currentCalories, 2100);

    await tester.tap(find.text('Adjust weekly rate'));
    await tester.pumpAndSettle();
    expect(
      find.text('Sandbox preview: no changes were saved.'),
      findsOneWidget,
    );
    expect(sandbox.currentCalories, 2100);

    await tester.tap(find.text('Change target date'));
    await tester.pumpAndSettle();
    expect(
      find.text('Sandbox preview: no changes were saved.'),
      findsOneWidget,
    );
    expect(sandbox.currentCalories, 2100);
  });
}
