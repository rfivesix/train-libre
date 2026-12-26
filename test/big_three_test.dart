import 'package:drift/native.dart';
import 'package:flutter/rendering.dart' show RenderRepaintBoundary;
import 'package:flutter/services.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:train_libre/data/database_helper.dart';
import 'package:train_libre/data/drift_database.dart' as db;
import 'package:train_libre/features/analytics/presentation/big_three_screen.dart';
import 'package:train_libre/features/analytics/presentation/statistics_hub_preferences.dart';
import 'package:train_libre/features/exercise_catalog/domain/models/exercise.dart';
import 'package:train_libre/features/statistics/data/big_three_repository.dart';
import 'package:train_libre/features/statistics/domain/big_three.dart';
import 'package:train_libre/generated/app_localizations.dart';
import 'package:train_libre/l10n/app_localization_delegates.dart';
import 'package:train_libre/services/unit_service.dart';
import 'package:train_libre/widgets/common/summary_card.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(
    () => SharedPreferences.setMockInitialValues({'unit_system': 'metric'}),
  );
  test('Strength is optional and keeps the existing pin identifier', () async {
    const strength = StatisticsHubCardId.bigThree;
    expect(StatisticsHubCardId.values, contains(strength));
    expect(
      await StatisticsHubPreferences.loadPinnedCards(),
      isNot(contains(strength)),
    );
    SharedPreferences.setMockInitialValues({
      'statistics_hub_pinned_cards_v2': ['bigThree', 'steps'],
    });
    expect(await StatisticsHubPreferences.loadPinnedCards(), [
      strength,
      StatisticsHubCardId.steps,
    ]);
  });

  test('DOTS in kg and bodyweight coefficient limits', () {
    expect(dotsScore(500, 80, DotsCategory.male), closeTo(344.773227, .00001));
    expect(
      dotsScore(500, 60, DotsCategory.female),
      closeTo(554.272812, .00001),
    );
    for (final c in DotsCategory.values) {
      expect(dotsScore(500, 35, c), dotsScore(500, 40, c));
      expect(
        dotsScore(500, 250, c),
        dotsScore(500, c == DotsCategory.male ? 210 : 150, c),
      );
    }
  });

  final day = DateTime(2026, 1, 1);
  final later = DateTime(2026, 1, 3);
  final sets = <LiftSet>[
    (date: day, slot: 0, kg: 140, reps: 5),
    (date: day, slot: 1, kg: 100, reps: 5),
    (date: day, slot: 2, kg: 180, reps: 5),
    (date: later, slot: 1, kg: 110, reps: 1),
    (date: later, slot: 0, kg: 150, reps: 13),
  ];
  final weights = <WeighIn>[
    (date: DateTime(2026, 1, 2), kg: 80),
    (date: later, kg: 81),
  ];
  test(
    'period carries earlier records and excludes later lifts and weigh-ins',
    () {
      final all = BigThreeData(
        bigThreeIds,
        [null, null, null],
        sets,
        weights,
        DotsCategory.male,
        {},
        false,
      );
      final second = DateTime(2026, 1, 2);
      final early = all.period(day, second);
      expect(early.latest.total, 420);
      expect(early.scored.single.score, dotsScore(420, 80, DotsCategory.male));
      final after = all.period(DateTime(2026, 2), DateTime(2026, 3));
      expect(after.history.single.date, DateTime(2026, 2));
      expect(after.latest.lifts[1]!.set.date, later);
      expect(after.latest.weight!.date, later);
      expect(after.latest.total, 440);
      expect(all.history.length, 3);
    },
  );

  test('individual lifts show daily peaks including lower loads, without carry or weigh-ins', () {
    for (final estimated in [false, true]) {
      final data = BigThreeData(
        bigThreeIds,
        [null, null, null],
        [
          (date: day, slot: 0, kg: 60, reps: 5),
          (date: later, slot: 0, kg: 40, reps: 5),
          (date: later, slot: 0, kg: 35, reps: 1),
          (date: later, slot: 1, kg: 90, reps: 1),
        ],
        weights,
        DotsCategory.male,
        {0},
        estimated,
      );
      expect(
        data.history.map((p) => p.dailyKg[0]),
        estimated ? [135, null, 90] : [120, null, 80],
      );
      expect(data.latest.lifts[0]!.kg, estimated ? 135 : 120);
      expect(
        data.period(DateTime(2026, 2), DateTime(2026, 3)).latest.dailyKg[0],
        isNull,
      );
    }
  });

  test('uses best set per lift across dates and never backfills weight', () {
    final actual = strengthHistory(
      sets: sets.reversed,
      weights: weights,
      category: DotsCategory.male,
      estimated: false,
      perHand: {},
    );
    expect(actual.first.score, isNull);
    expect(actual[1].total, 420);
    expect(actual.last.total, 440);
    expect(actual.last.score, dotsScore(440, 81, DotsCategory.male));
    final estimated = strengthHistory(
      sets: sets,
      weights: weights,
      category: DotsCategory.male,
      estimated: true,
      perHand: {},
    );
    expect(estimated.last.total, 472.5);
    expect(estimated.last.lifts[1]!.set.reps, 5);
    expect(estimated.last.lifts[0]!.set.date, day);
  });

  test(
    'SQLite filters invalid sets, persists replacements and rebuilds history',
    () async {
      final database = db.AppDatabase(NativeDatabase.memory());
      addTearDown(database.close);
      final repo = BigThreeRepository(DatabaseHelper.forTesting(database));
      Future<void> sql(String s) => database.customStatement(s);
      await sql(
        "INSERT INTO workout_logs (id,start_time,end_time,status) VALUES ('w',100,200,'completed'),('live',100,NULL,'ongoing')",
      );
      await sql(
        "INSERT INTO measurements(id,type,value,unit,date) VALUES ('a','weight',80,'kg',50)",
      );
      await sql(
        "INSERT INTO exercises(id,primary_equipment,laterality,movement_pattern) VALUES ('615','barbell','bilateral','squat'),('73','barbell','bilateral','horizontal_push'),('184','barbell','bilateral','hinge'),('db','dumbbell','bilateral','horizontal_push')",
      );
      await sql(
        """INSERT INTO set_logs(id,workout_log_id,exercise_id,weight,reps,is_completed,set_type,deleted_at) VALUES
    ('a','w','615',140,5,1,'normal',NULL),('b','w','73',100,5,1,'normal',NULL),('c','w','184',180,5,1,'normal',NULL),
    ('d','w','db',40,5,1,'normal',NULL),('e','w','73',222,5,1,'warmup',NULL),
    ('f','live','73',333,5,1,'normal',NULL),('g','w','73',444,5,0,'normal',NULL),('h','w','73',555,5,1,'normal',100)""",
      );
      final data = await repo.load();
      expect(data.latest.total, 420);
      expect(data.latest.score, isNull);
      expect(data.period(DateTime(1960), DateTime(1961)).latest.total, isNull);
      await (await SharedPreferences.getInstance()).setString(
        'big_three_formula',
        'male',
      );
      await repo.helper.saveUserProfile(gender: 'female');
      await repo.saveIds(['615', 'db', '184']);
      final changed = await repo.load();
      expect(changed.custom, isTrue);
      expect(changed.latest.total, 400);
      expect(changed.latest.score, dotsScore(400, 80, DotsCategory.female));
      await repo.savePair('db', false);
      await repo.saveMode(true);
      expect((await repo.load()).latest.total, 405);
      await expectLater(
        repo.saveIds(['615', '615', '184']),
        throwsArgumentError,
      );
      await repo.saveIds(bigThreeIds);
      expect((await repo.load()).latest.total, 472.5);
    },
  );

  test(
    'partial totals and body weight changes are reflected only when known',
    () {
      final history = strengthHistory(
        sets: [sets.first, sets[1], (date: later, slot: 2, kg: 180, reps: 5)],
        weights: [...weights, (date: DateTime(2026, 1, 4), kg: 79)],
        category: DotsCategory.male,
        estimated: false,
        perHand: {},
      );
      expect(history[1].total, isNull);
      expect(history[1].score, isNull);
      expect(history[2].score, dotsScore(420, 81, DotsCategory.male));
      expect(history.last.score, dotsScore(420, 79, DotsCategory.male));
    },
  );

  testWidgets('detail and story fit a small phone, weight is opt-in', (
    tester,
  ) async {
    await tester.runAsync(() async {
      final loader = FontLoader('Inter')
        ..addFont(rootBundle.load('assets/fonts/Inter-Regular.ttf'))
        ..addFont(rootBundle.load('assets/fonts/Inter-ExtraBold.ttf'));
      await loader.load();
    });
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final data = BigThreeData(
      ['615', 'custom', '184'],
      [
        null,
        const Exercise(
          uuid: 'custom',
          texts: {
            'de': ExerciseText(
              name: 'Kurzhantelbankdrücken auf der flachen Hantelbank',
            ),
          },
          categoryName: 'Strength',
          primaryMuscles: [],
          secondaryMuscles: [],
        ),
        null,
      ],
      sets,
      weights,
      DotsCategory.male,
      {},
      false,
    );
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => UnitService(),
        child: MaterialApp(
          theme: ThemeData.dark().copyWith(
            textTheme: ThemeData.dark().textTheme.apply(fontFamily: 'Inter'),
          ),
          localizationsDelegates: appLocalizationDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('de'),
          home: BigThreeScreen(initial: data, repository: BigThreeRepository()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('440 kg'), findsOneWidget);
    await tester.tap(find.byIcon(LucideIcons.share).first);
    await tester.pumpAndSettle();
    final story = find.byType(BigThreeStory);
    final boundary = tester.renderObject<RenderRepaintBoundary>(
      find.ancestor(of: story, matching: find.byType(RepaintBoundary)).first,
    );
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 3);
      expect(image.width, 1080);
      expect(image.height, 1920);
      image.dispose();
    });
    expect(tester.getSize(story), const Size(360, 640));
    expect(
      find.descendant(of: story, matching: find.textContaining('81 kg')),
      findsNothing,
    );
    await tester.tap(find.byType(Switch).hitTestable().last);
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: story, matching: find.textContaining('81 kg')),
      findsOneWidget,
    );
  });

  testWidgets('open the hub card, change mode, return with the new total', (
    tester,
  ) async {
    final database = db.AppDatabase(NativeDatabase.memory());
    DatabaseHelper.setDriftDb(database);
    addTearDown(DatabaseHelper.closeAndResetDriftDb);
    await database.customStatement(
      "INSERT INTO workout_logs (id,start_time,end_time,status) VALUES ('w',100,200,'completed')",
    );
    await database.customStatement(
      "INSERT INTO measurements(id,type,value,unit,date) VALUES ('a','weight',80,'kg',50)",
    );
    await database.customStatement(
      "INSERT INTO exercises(id) VALUES ('615'),('73'),('184')",
    );
    await database.customStatement(
      "INSERT INTO set_logs(id,workout_log_id,exercise_id,weight,reps,is_completed) VALUES ('a','w','615',140,5,1),('b','w','73',100,5,1),('c','w','184',180,5,1)",
    );
    await DatabaseHelper.instance.saveUserProfile(gender: 'male');
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => UnitService(),
        child: MaterialApp(
          localizationsDelegates: appLocalizationDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('de'),
          home: const Scaffold(
            body: Center(
              child: SizedBox(width: 330, child: BigThreeCard(refreshToken: 0)),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('420 kg'), findsOneWidget);
    await tester.tap(find.text('Stärke'));
    await tester.pumpAndSettle();
    await tester.tapAt(tester.getCenter(find.text('Tatsächlich')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Geschätzt · e1RM'));
    await tester.pumpAndSettle();
    expect(find.text('472,5 kg'), findsOneWidget);
    final menu = find.byIcon(LucideIcons.ellipsis);
    await tester.drag(find.byType(ListView).first, const Offset(0, -520));
    await tester.pumpAndSettle();
    await tester.tap(menu);
    await tester.pumpAndSettle();
    expect(find.text('DOTS · Männlich'), findsNothing);
    expect(find.text('DOTS · Weiblich'), findsNothing);
    await tester.tap(find.text('Bearbeiten'));
    await tester.pumpAndSettle();
    expect(find.byIcon(LucideIcons.arrow_left_right), findsNWidgets(3));
    expect(
      find.ancestor(
        of: find.byIcon(LucideIcons.arrow_left_right),
        matching: find.byType(SummaryCard),
      ),
      findsNWidgets(3),
    );
    await tester.tap(find.text('Fertig'));
    await tester.pumpAndSettle();
    expect(find.byIcon(LucideIcons.arrow_left_right), findsNothing);
    Navigator.of(tester.element(find.byType(BigThreeScreen))).pop();
    await tester.pumpAndSettle();
    expect(find.byType(BigThreeScreen), findsNothing);
    expect(find.text('472,5 kg'), findsOneWidget);
  });
}
