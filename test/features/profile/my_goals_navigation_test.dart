import 'package:train_libre/l10n/app_localization_delegates.dart';
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:train_libre/data/drift_database.dart';
import 'package:train_libre/features/analytics/domain/models/chart_data_point.dart';
import 'package:train_libre/features/profile/data/goal_repository_impl.dart';
import 'package:train_libre/features/profile/domain/models/goal_model.dart';
import 'package:train_libre/features/profile/domain/repositories/profile_repository.dart';
import 'package:train_libre/features/profile/presentation/my_goals_screen.dart';
import 'package:train_libre/features/profile/presentation/goal_detail_screen.dart';
import 'package:train_libre/features/profile/presentation/widgets/measurement_chart_widget.dart';
import 'package:train_libre/features/profile/presentation/widgets/goal_progress_hero_card.dart';
import 'package:train_libre/generated/app_localizations.dart';
import 'package:train_libre/services/unit_service.dart';
import 'package:train_libre/widgets/common/glass_fab.dart';

class _Measurements extends Fake implements IProfileRepository {
  @override
  Future<List<ChartDataPoint>> getChartDataForTypeAndRange(
    String type,
    DateTimeRange range,
  ) async {
    const values = [
      76.0,
      75.4,
      75.8,
      75.1,
      74.9,
      74.5,
      74.8,
      73.9,
      74.2,
      73.8,
      73.2,
      73.5,
      72.8,
      73.0,
      72.4,
    ];
    return [
      for (final (index, value) in values.indexed)
        ChartDataPoint(
          date: range.start.add(Duration(days: 1 + index * 4)),
          value: value,
        ),
    ];
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    for (final pair in {
      'Inter': [
        'assets/fonts/Inter-Regular.ttf',
        'assets/fonts/Inter-Bold.ttf',
      ],
      'MaterialIcons': ['fonts/MaterialIcons-Regular.otf'],
      'packages/flutter_lucide/lucide': [
        'packages/flutter_lucide/lib/fonts/lucide.ttf',
      ],
    }.entries) {
      final loader = FontLoader(pair.key);
      for (final path in pair.value) {
        loader.addFont(rootBundle.load(path));
      }
      await loader.load();
    }
  });
  testWidgets(
    'Goal overview opens the selected goal and keeps history accessible',
    (tester) async {
      SharedPreferences.setMockInitialValues({'unit_system': 'metric'});
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = GoalRepositoryImpl(database: db);
      final now = DateTime.now();
      await repo.createGoal(
        preset: GoalPreset.maintainWeight,
        title: 'Gewicht halten',
        startDate: now.subtract(const Duration(days: 100)),
        baselineValueKg: 76,
        targetValue: 76,
      );
      final goal = await repo.createGoal(
        preset: GoalPreset.loseWeight,
        title: 'Abnehmen',
        startDate: now.subtract(const Duration(days: 56)),
        baselineValueKg: 76,
        targetValue: 70,
        desiredWeeklyRateKg: -0.5,
        targetDate: now.add(const Duration(days: 28)),
      );
      await db
          .into(db.measurements)
          .insert(
            MeasurementsCompanion.insert(
              type: 'weight',
              value: 72.4,
              unit: 'kg',
              date: now,
            ),
          );
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            ChangeNotifierProvider(create: (_) => UnitService()),
            Provider<IProfileRepository>.value(value: _Measurements()),
          ],
          child: MaterialApp(
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context).copyWith(disableAnimations: true),
              child: child!,
            ),
            debugShowCheckedModeBanner: false,
            locale: const Locale('de'),
            localizationsDelegates: appLocalizationDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            theme: ThemeData(
              fontFamily: 'Inter',
              brightness: Brightness.dark,
              scaffoldBackgroundColor: Colors.black,
              colorScheme: const ColorScheme.dark(primary: Color(0xffdeff00)),
            ),
            home: MyGoalsScreen(repository: repo),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(GlassFab), findsOneWidget);
      expect(find.text('Noch 2,4 kg bis 70 kg'), findsOneWidget);
      expect(find.byType(MeasurementChartWidget), findsNothing);
      await tester.tap(find.byType(GoalProgressHeroCard));
      await tester.pumpAndSettle();
      expect(
        tester.widget<GoalDetailScreen>(find.byType(GoalDetailScreen)).goalId,
        goal.id,
      );
      expect(find.byType(MeasurementChartWidget), findsOneWidget);
      expect(find.text('Ziellinie'), findsOneWidget);
      expect(find.text('Abnehmen'), findsOneWidget);
      await tester.ensureVisible(find.text('Notizen'));
      await tester.tap(find.text('Notizen'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), 'Mein Ziel');
      await tester.tap(find.text('Speichern'));
      await tester.pumpAndSettle();
      expect(find.text('Mein Ziel'), findsOneWidget);
      expect((await repo.getGoalById(goal.id))?.reason, 'Mein Ziel');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Frühere Ziele (1)'));
      await tester.pumpAndSettle();
      expect(find.text('Gewicht halten'), findsOneWidget);
      await tester.tap(find.byType(GlassFab));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('goal_preset_loseWeight')), findsOneWidget);
      expect(find.text('Was ist dein Zielgewicht?'), findsNothing);
    },
  );
}
