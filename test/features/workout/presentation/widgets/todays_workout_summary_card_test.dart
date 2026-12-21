import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:train_libre/features/workout/presentation/widgets/todays_workout_summary_card.dart';
import 'package:train_libre/generated/app_localizations.dart';
import 'package:train_libre/services/unit_service.dart';
import 'package:train_libre/util/design_constants.dart';
import 'package:train_libre/widgets/common/summary_card.dart';

void main() {
  setUp(
    () => SharedPreferences.setMockInitialValues({'unit_system': 'metric'}),
  );

  Future<void> showCard(WidgetTester tester, List<String?> names) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => UnitService(),
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: TodaysWorkoutSummaryCard(
              duration: const Duration(minutes: 30),
              volume: 1000,
              sets: 10,
              workoutCount: names.length,
              workoutNames: names,
              onTap: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pump();
  }

  testWidgets(
    'one workout shows its name and statistics with standard spacing',
    (tester) async {
      await showCard(tester, ['Push']);
      expect(find.text('Push'), findsOneWidget);
      expect(find.textContaining('1000 kg'), findsOneWidget);
      final card = tester.widget<SummaryCard>(find.byType(SummaryCard));
      expect(
        card.margin,
        const EdgeInsets.symmetric(vertical: DesignConstants.spacingXS),
      );
      final padding = tester.widget<Padding>(
        find
            .ancestor(of: find.text('Push'), matching: find.byType(Padding))
            .first,
      );
      expect(padding.padding, const EdgeInsets.all(DesignConstants.spacingM));
    },
  );

  testWidgets(
    'multiple workouts show the names instead of combined statistics',
    (tester) async {
      await showCard(tester, ['Push', 'Legs']);
      expect(find.text('Workouts'), findsOneWidget);
      expect(find.text('Push, Legs'), findsOneWidget);
      expect(find.textContaining('1000 kg'), findsNothing);
    },
  );

  testWidgets('unnamed workouts use the localized free workout title', (
    tester,
  ) async {
    await showCard(tester, [null]);
    expect(find.text('Free Workout'), findsOneWidget);
  });
}
