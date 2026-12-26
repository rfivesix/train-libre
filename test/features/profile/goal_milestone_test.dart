import 'package:flutter/services.dart' show MethodChannel;
import 'package:train_libre/features/profile/presentation/widgets/goal_result_card.dart';
import 'package:train_libre/util/design_constants.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:train_libre/features/profile/data/profile_repository.dart';
import 'package:train_libre/features/profile/domain/repositories/profile_repository.dart';
import 'package:train_libre/features/profile/presentation/widgets/goal_pixel_wave.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:train_libre/data/database_helper.dart';
import 'package:train_libre/data/drift_database.dart';
import 'package:train_libre/features/diary/presentation/nutrition_hub_screen.dart';
import 'package:train_libre/features/profile/data/goal_repository_impl.dart';
import 'package:train_libre/features/profile/data/sources/profile_local_data_source.dart';
import 'package:train_libre/features/profile/domain/models/goal_milestone.dart';
import 'package:train_libre/features/profile/domain/models/goal_model.dart';
import 'package:train_libre/features/profile/presentation/goal_result_screen.dart';
import 'package:train_libre/generated/app_localizations.dart';
import 'package:train_libre/l10n/app_localization_delegates.dart';
import 'package:train_libre/services/unit_service.dart';

void main() {
  test(
    'Advancing the wave introduces cells without binary brightness jumps',
    () {
      final field = GoalPixelScatter(seed: 42);
      for (var col = 0; col < 45; col++) {
        var previous = field.sample(col, 10, 1.2, .1);
        for (var i = 101; i <= 900; i++) {
          final next = field.sample(col, 10, 1.2, i / 1000);
          expect(next - previous, inInclusiveRange(0.0, .02));
          previous = next;
        }
      }
    },
  );

  test('Outer cells get new chances at equal row density across runs', () {
    final field = GoalPixelScatter(seed: 1);
    final other = GoalPixelScatter(seed: 2);
    for (var col = -3; col < 45; col++) {
      double total = 0;
      for (var i = 0; i < 2000; i++) {
        total += field.sample(col, -8, i / .64, .05);
      }
      expect(total / 2000, closeTo(.05, .025));
    }
    List<double> samples(GoalPixelScatter f) =>
        List.generate(48, (i) => f.sample(i, 12, 3, .1));
    expect(samples(field), samples(field));
    expect(samples(field), isNot(samples(other)));
  });

  TestWidgetsFlutterBinding.ensureInitialized();
  late AppDatabase db;
  late GoalRepositoryImpl repo;
  final start = DateTime(2024, 1, 1);
  final end = DateTime(2024, 2, 1);
  setUp(() {
    SharedPreferences.setMockInitialValues({'unit_system': 'metric'});
    db = AppDatabase(NativeDatabase.memory());
    repo = GoalRepositoryImpl(database: db);
  });
  tearDown(() => db.close());
  Future<Goal> create(GoalPreset preset, double target, {DateTime? deadline}) =>
      repo.createGoal(
        preset: preset,
        title: 'Test',
        startDate: start,
        baselineValueKg: 80,
        targetValue: target,
        targetDate: deadline,
      );
  Future<void> log(double value, int day) =>
      ProfileLocalDataSource(db)
          .saveWeightKg(value, date: start.add(Duration(days: day)));
  test(
    'Crossings are durable, highest only and not replayed after regression',
    () async {
      final goal = await create(GoalPreset.loseWeight, 72);
      await log(78, 2);
      final first = await repo.pendingMilestone(goal.id);
      expect(first?.percent, 25);
      expect((await repo.pendingMilestone(goal.id))?.id, first!.id);
      await repo.acknowledgeMilestone(first.id);
      await log(74, 5);
      final third = await repo.pendingMilestone(goal.id);
      expect(third?.percent, 75);
      await repo.acknowledgeMilestone(third!.id);
      await log(76, 6);
      expect(await repo.pendingMilestone(goal.id), isNull);
      await log(71.8, 7);
      final last = await repo.pendingMilestone(goal.id);
      expect(last?.complete, isTrue);
      await repo.acknowledgeMilestone(last!.id);
      await log(72.5, 8);
      await log(72, 9);
      expect(await repo.pendingMilestone(goal.id), isNull);
      final history = (await repo.getGoalEvents(goal.id))
          .map(GoalMilestone.decode)
          .whereType<GoalMilestone>();
      expect(history.map((m) => m.percent), unorderedEquals([25, 75, 100]));
      expect(history.singleWhere((m) => m.complete).weight, 71.8);
    },
  );
  test('Maintenance stays open indefinitely, dated maintenance needs an in-band weigh-in at or after deadline', () async {
    final open = await create(GoalPreset.maintainWeight, 80);
    await log(80, 35);
    expect(await repo.pendingMilestone(open.id), isNull);
    final dated = await create(
      GoalPreset.maintainWeight,
      80,
      deadline: end.add(const Duration(days: 7)),
    );
    expect(await repo.pendingMilestone(dated.id), isNull);
    await log(81.2, 38);
    expect(await repo.pendingMilestone(dated.id), isNull);
    await log(81, 39);
    expect((await repo.pendingMilestone(dated.id))?.complete, isTrue);
  });
  test('An elapsed date alone never completes a gain goal', () async {
    final goal = await create(GoalPreset.gainWeight, 84, deadline: end);
    await log(82, 40);
    expect((await repo.pendingMilestone(goal.id))?.percent, 50);
    await log(84, 41);
    expect((await repo.pendingMilestone(goal.id))?.complete, isTrue);
    await repo.retireGoal(goal.id);
    final retired = (await repo.getGoalById(goal.id))!;
    await log(87, 45);
    expect(
      (await repo.getGoalProgress(
        retired.copyWith(retiredAt: start.add(const Duration(days: 42))),
      ))?.currentValue,
      84,
    );
    expect(await repo.pendingMilestone(goal.id), isNull);
  });
  Future<Goal> openHalfwayGoal(
    WidgetTester tester, {
    DateTime? deadline,
  }) async {
    DatabaseHelper.setDriftDb(db);
    await DatabaseHelper.instance.saveUserProfile(name: 'Test');
    await DatabaseHelper.instance.saveUserGoals(
      calories: 2400,
      protein: 130,
      carbs: 245,
      fat: 75,
      water: 2600,
      steps: 9000,
    );
    final goal = await create(GoalPreset.gainWeight, 84, deadline: deadline);
    await log(82, 40);
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => UnitService(),
        child: MaterialApp(
          locale: const Locale('de'),
          localizationsDelegates: appLocalizationDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: NutritionHubScreen(goalRepository: repo),
        ),
      ),
    );
    return goal;
  }

  testWidgets('Halfway stays visible until leaving the screen', (tester) async {
    final goal = await openHalfwayGoal(tester);
    final half = find.textContaining(RegExp(r'50\s*%'));
    for (int i = 0; i < 50 && half.evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 20));
    }
    await tester.pump(const Duration(seconds: 5));
    expect(half, findsOneWidget);
    final nav = Navigator.of(tester.element(half));
    nav.push(MaterialPageRoute<void>(builder: (_) => const Scaffold()));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    nav.pop();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(half, findsNothing);
    expect(await repo.pendingMilestone(goal.id), isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
    'Missed deadline opens once and can be extended after dismissal',
    (tester) async {
      final goal = await openHalfwayGoal(tester, deadline: end);
      for (
        int i = 0;
        i < 150 && find.text('Ziel verlängern').evaluate().isEmpty;
        i++
      ) {
        await tester.pump(const Duration(milliseconds: 20));
      }
      await tester.pump(const Duration(seconds: 2));
      expect(find.byType(GoalResultScreen), findsNothing);
      await tester.ensureVisible(find.text('Später'));
      await tester.tap(find.text('Später'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Ziel verlängern'), findsNothing);
      expect((await repo.getActiveGoal())!.targetDate, end);
      expect(
        (await repo.getGoalEvents(goal.id))
            .where((e) => e.eventType == 'deadline_seen'),
        hasLength(1),
      );
      await tester.tap(find.text('Zieldatum ändern'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.ensureVisible(find.text('+8 Wochen'));
      await tester.tap(find.text('+8 Wochen'));
      await tester.pump();
      await tester.ensureVisible(find.text('Ziel verlängern'));
      await tester.tap(find.text('Ziel verlängern'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      final updated = (await repo.getActiveGoal())!;
      expect(updated.id, goal.id);
      expect(updated.targetDate, DateUtils.addDaysToDate(DateTime.now(), 56));
      expect(updated.baselineValueKg, 80);
      expect(updated.targetValue, 84);
      expect(updated.desiredWeeklyRateKg, .25);
      expect(await repo.pendingMilestone(goal.id), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
  for (final reduce in [false, true]) {
    testWidgets(
      'Goal result gates navigation until reveal, reduced motion = $reduce',
      (tester) async {
        tester.view.physicalSize = const Size(390, 844);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final peaks = <int>[];
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        var cancelled = false;
        tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          const MethodChannel('vibration'),
          (call) async {
            if (call.method == 'vibrate') {
              final levels = call.arguments['intensities'] as List;
              expect(levels.every((level) => level > 0), isTrue);
              peaks.add(levels.first as int);
            }
            if (call.method == 'cancel') cancelled = true;
            return true;
          },
        );
        final goal = await create(GoalPreset.gainWeight, 84);
        await log(82, 21);
        await log(84, 42);

        final result = (await repo.pendingMilestone(goal.id))!;
        await log(85, 49);
        await tester.pumpWidget(
          MultiProvider(
            providers: [
              Provider<IProfileRepository>.value(
                value: ProfileRepository(
                  localDataSource: ProfileLocalDataSource(db),
                ),
              ),
              ChangeNotifierProvider(create: (_) => UnitService()),
            ],
            child: MaterialApp(
              locale: const Locale('de'),
              localizationsDelegates: appLocalizationDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              builder: (context, child) => MediaQuery(
                data: MediaQuery.of(context)
                    .copyWith(disableAnimations: reduce),
                child: child!,
              ),
              home: GoalResultScreen(
                goal: goal,
                result: result,
                repository: repo,
                source: const Rect.fromLTWH(16, 120, 358, 90),
              ),
            ),
          ),
        );
        final route = ModalRoute.of(
          tester.element(find.byType(GoalResultScreen)),
        )!;
        if (!reduce) {
          expect(route.popDisposition, RoutePopDisposition.doNotPop);
          await tester.pump(const Duration(milliseconds: 1400));
          expect(route.popDisposition, RoutePopDisposition.doNotPop);
          await tester.pump(const Duration(milliseconds: 220));
          expect(find.textContaining('Zum Fortfahren tippen'), findsNothing);
          await tester.pump(const Duration(milliseconds: 4900));
          expect(find.textContaining('Zum Fortfahren tippen'), findsNothing);
          await tester.pump(const Duration(milliseconds: 100));
          await tester.pump(const Duration(milliseconds: 500));
          var previousPeak = 0;
          for (var i = 1; i <= 4; i++) {
            final count = peaks.length;
            for (var frame = 0; frame < 3; frame++) {
              await tester.pump(const Duration(milliseconds: 350));
            }
            expect(peaks.length, count + 3);
            expect(peaks.last, greaterThan(previousPeak));
            previousPeak = peaks.last;
            expect(route.popDisposition, RoutePopDisposition.doNotPop);
            const point = Offset(318, 683);
            if (i == 4) {
              await tester.tapAt(point);
            } else {
              await tester.tap(find.textContaining('Zum Fortfahren tippen'));
            }
            await tester.pump();
            await tester.pump(Duration(milliseconds: i == 3 ? 1900 : 540));
            if (i == 4) {
              final mask = tester.widget<GoalRevealMask>(
                find.byType(GoalRevealMask),
              );
              expect(
                find.descendant(
                  of: find.byType(GoalRevealMask),
                  matching: find.byType(ShaderMask),
                ),
                findsWidgets,
              );
              final wave = tester
                  .widgetList<CustomPaint>(find.byType(CustomPaint))
                  .map((w) => w.painter)
                  .whereType<GoalPixelWave>()
                  .singleWhere((w) => w.source != null);
              expect(mask.origin, point);
              expect(wave.revealOrigin, point);
            }
            await tester.pump(const Duration(milliseconds: 4900));
            expect(find.textContaining('Zum Fortfahren tippen'), findsNothing);
            await tester.pump(const Duration(milliseconds: 100));
            await tester.pump(const Duration(milliseconds: 250));
          }
          expect(cancelled, isTrue);
          final count = peaks.length;
          await tester.pump(const Duration(seconds: 1));
          expect(peaks, hasLength(count));
        } else {
          expect(peaks, isEmpty);
        }
        expect(route.popDisposition, isNot(RoutePopDisposition.doNotPop));
        expect(find.text('Als Bild teilen'), findsOneWidget);
        expect(find.text('Gewicht halten'), findsOneWidget);
        expect(find.text('Neues Ziel'), findsOneWidget);
        await tester.pumpAndSettle();
        expect(find.text('+4,0 kg'), findsOneWidget);
        expect(find.text('Wochen'), findsOneWidget);
        expect(find.text('Train Libre'), findsNothing);
        expect(find.text('Gewichtsänderung'), findsOneWidget);
        expect(find.text('Du hast dein Ziel erreicht'), findsNothing);
        final chart = tester.widget<LineChart>(find.byType(LineChart));
        final line = chart.data.lineBarsData.single;
        expect(line.spots, hasLength(3));
        expect(line.dotData.show, isFalse);
        expect(line.belowBarData.show, isFalse);
        final gesture = await tester.startGesture(
          tester.getCenter(find.byType(LineChart)),
        );
        await tester.pump(const Duration(milliseconds: 600));
        expect(find.text('+2,0 kg'), findsOneWidget);
        await gesture.up();
        await tester.pumpAndSettle();
        expect(find.text('+4,0 kg'), findsOneWidget);
        final card = tester.widget<GoalResultCard>(find.byType(GoalResultCard));
        await tester.pumpWidget(
          ChangeNotifierProvider(
            create: (_) => UnitService(),
            child: MaterialApp(
              locale: const Locale('de'),
              localizationsDelegates: appLocalizationDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              theme: ThemeData(
                colorScheme: const ColorScheme.dark(
                  primary: DesignConstants.brandAccentColor,
                ),
              ),
              home: Material(
                child: Center(
                  child: SizedBox(
                    width: 360,
                    height: 450,
                    child: GoalResultCard(
                      goal: goal.copyWith(
                        preset: reduce
                            ? GoalPreset.maintainWeight
                            : GoalPreset.recomposition,
                      ),
                      result: result,
                      points: card.points,
                      export: true,
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Train Libre'), findsOneWidget);
        expect(find.text('Gewichtsänderung'), findsNothing);
        expect(find.text('Gewicht'), findsOneWidget);
        expect(find.text('+4,0 kg'), findsNothing);
        final data = tester.widget<LineChart>(find.byType(LineChart)).data;
        expect(data.titlesData.show, isFalse);
        expect(
          data.lineBarsData.single.color,
          DesignConstants.brandAccentColor,
        );
        expect(tester.takeException(), isNull);
      },
    );
  }
}
