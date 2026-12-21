import 'dart:async';

import 'package:train_libre/widgets/common/value_summary_card.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:train_libre/generated/app_localizations.dart';
import 'package:train_libre/features/sleep/data/sleep_day_repository.dart';
import 'package:train_libre/features/sleep/data/repository/sleep_query_repository.dart';
import 'package:train_libre/features/sleep/domain/sleep_domain.dart';
import 'package:train_libre/features/sleep/presentation/day/sleep_day_overview_page.dart';
import 'package:train_libre/features/sleep/presentation/day/sleep_day_view_model.dart';
import 'package:train_libre/features/sleep/presentation/month/sleep_month_overview_page.dart';
import 'package:train_libre/features/sleep/presentation/sleep_navigation.dart';
import 'package:train_libre/features/sleep/presentation/week/sleep_week_overview_page.dart';
import 'package:train_libre/features/sleep/platform/permissions/sleep_permission_models.dart';
import 'package:train_libre/features/sleep/platform/sleep_sync_service.dart';
import 'package:train_libre/util/cancellation_token.dart';
import 'package:train_libre/util/design_constants.dart';
import 'package:train_libre/widgets/common/global_app_bar.dart';
import 'package:train_libre/features/sleep/presentation/widgets/sleep_score_card.dart';
import 'package:train_libre/features/profile/presentation/widgets/measurement_chart_widget.dart';
import 'package:intl/intl.dart';
import 'package:train_libre/features/sleep/presentation/widgets/sleep_dashboard_details.dart';
import 'package:train_libre/features/sleep/presentation/widgets/sleep_score_breakdown_card.dart';
import 'package:train_libre/features/sleep/domain/scoring/sleep_scoring_engine.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import '../../../support/period_swipe_assertions.dart';

import 'package:shared_preferences/shared_preferences.dart';

class _FakeSleepDayRepository implements SleepDayDataRepository {
  _FakeSleepDayRepository(this.data);

  final SleepDayOverviewData? data;
  int fetchCount = 0;

  @override
  Future<SleepDayOverviewData?> fetchOverview(DateTime day) async {
    fetchCount += 1;
    return data;
  }

  @override
  Stream<SleepDayOverviewData?> watchOverview(DateTime day) async* {
    yield await fetchOverview(day);
  }

  @override
  Future<void> dispose() async {}
}

class _FakeSleepImportService implements SleepImportService {
  _FakeSleepImportService(this.result);

  final SleepSyncResult result;
  int calls = 0;

  @override
  Future<SleepSyncResult> importRecent({
    int lookbackDays = 30,
    bool forceFullSync = false,
    CancellationToken? token,
    void Function(int index, int total)? onProgress,
  }) async {
    calls += 1;
    return result;
  }

  @override
  Future<SleepSyncResult?> importRecentIfDue({
    int lookbackDays = 30,
    Duration minInterval = const Duration(hours: 6),
    bool force = false,
  }) async {
    return null;
  }

  @override
  Future<void> dispose() async {}
}

class _FakeSleepQueryRepository implements SleepQueryRepository {
  _FakeSleepQueryRepository(this.items);

  final List<NightlySleepAnalysis> items;

  @override
  Future<List<NightlySleepAnalysis>> getAnalysesInRange({
    required DateTime fromInclusive,
    required DateTime toInclusive,
  }) async {
    return items
        .where(
          (item) =>
              !item.nightDate.isBefore(fromInclusive) &&
              !item.nightDate.isAfter(toInclusive),
        )
        .toList(growable: false);
  }

  @override
  Future<NightlySleepAnalysis?> getNightlyAnalysisByDate(DateTime day) async {
    for (final item in items) {
      if (item.nightDate.year == day.year &&
          item.nightDate.month == day.month &&
          item.nightDate.day == day.day) {
        return item;
      }
    }
    return null;
  }
}

String _dayLabel(DateTime day, {String localeCode = 'en'}) {
  return DateFormat.yMMMd(localeCode).format(day);
}

String _weekLabel(DateTime day, {String localeCode = 'en'}) {
  final normalized = DateTime(day.year, day.month, day.day);
  final start = normalized.subtract(
    Duration(days: normalized.weekday - DateTime.monday),
  );
  final end = start.add(const Duration(days: 6));
  return '${DateFormat.MMMd(localeCode).format(start)} - ${DateFormat.MMMd(localeCode).format(end)}';
}

String _monthLabel(DateTime day, {String localeCode = 'en'}) {
  return DateFormat.yMMMM(localeCode).format(DateTime(day.year, day.month, 1));
}

Future<void> _pumpRouteTransition(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 350));
}

Future<void> _tapMetricTile(WidgetTester tester, String title) async {
  final titleFinder = find.text(title);
  await tester.scrollUntilVisible(
    titleFinder,
    240,
    scrollable: find.byType(Scrollable).first,
  );
  await tester.ensureVisible(titleFinder);
  await tester.tap(titleFinder);
  await _pumpRouteTransition(tester);
}

Widget _testApp({
  RouteFactory? onGenerateRoute,
  Widget? home,
  String? initialRoute,
}) {
  return MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    onGenerateRoute: onGenerateRoute,
    home: home,
    initialRoute: initialRoute,
  );
}

SleepDayOverviewData _sampleOverview() {
  final session = SleepSession(
    id: 'session-1',
    startAtUtc: DateTime.utc(2026, 3, 30, 22, 0),
    endAtUtc: DateTime.utc(2026, 3, 31, 6, 0),
    sessionType: SleepSessionType.mainSleep,
    sourcePlatform: 'healthkit',
  );
  return SleepDayOverviewData(
    analysis: NightlySleepAnalysis(
      id: 'analysis-1',
      sessionId: session.id,
      nightDate: DateTime.utc(2026, 3, 31),
      analysisVersion: 'a1',
      normalizationVersion: 'n1',
      analyzedAtUtc: DateTime.utc(2026, 3, 31, 7, 0),
      score: 82,
      sleepQuality: SleepQualityBucket.good,
    ),
    session: session,
    timelineSegments: [
      SleepStageSegment(
        id: 'seg-1',
        sessionId: session.id,
        stage: CanonicalSleepStage.light,
        startAtUtc: DateTime.utc(2026, 3, 30, 22, 0),
        endAtUtc: DateTime.utc(2026, 3, 30, 23, 0),
        sourcePlatform: 'healthkit',
      ),
      SleepStageSegment(
        id: 'seg-2',
        sessionId: session.id,
        stage: CanonicalSleepStage.deep,
        startAtUtc: DateTime.utc(2026, 3, 30, 23, 0),
        endAtUtc: DateTime.utc(2026, 3, 31, 0, 0),
        sourcePlatform: 'healthkit',
      ),
    ],
    totalSleepMinutes: 420,
    sleepHrAvg: 53,
    baselineSleepHr: 55,
    deltaSleepHr: -2,
    interruptionsCount: 1,
    interruptionsWakeDuration: const Duration(minutes: 10),
    deepDuration: const Duration(minutes: 90),
    lightDuration: const Duration(minutes: 210),
    remDuration: const Duration(minutes: 120),
    regularityNights: [
      SleepRegularityNight(
        nightDate: DateTime.utc(2026, 3, 25),
        bedtimeMinutes: 22 * 60 + 45,
        wakeMinutes: 6 * 60 + 30,
      ),
    ],
    heartRateSamples: [
      HeartRateSample(
        id: 'hr-1',
        sessionId: session.id,
        sampledAtUtc: DateTime.utc(2026, 3, 30, 22, 30),
        bpm: 56,
        sourcePlatform: 'healthkit',
      ),
      HeartRateSample(
        id: 'hr-2',
        sessionId: session.id,
        sampledAtUtc: DateTime.utc(2026, 3, 30, 23, 45),
        bpm: 53,
        sourcePlatform: 'healthkit',
      ),
      HeartRateSample(
        id: 'hr-3',
        sessionId: session.id,
        sampledAtUtc: DateTime.utc(2026, 3, 31, 1, 15),
        bpm: 52,
        sourcePlatform: 'healthkit',
      ),
      HeartRateSample(
        id: 'hr-4',
        sessionId: session.id,
        sampledAtUtc: DateTime.utc(2026, 3, 31, 3, 0),
        bpm: 54,
        sourcePlatform: 'healthkit',
      ),
    ],
    stageDataConfidence: SleepStageConfidence.high,
  );
}

SleepDayOverviewData _baselineMissingOverview() {
  final base = _sampleOverview();
  return SleepDayOverviewData(
    analysis: base.analysis,
    session: base.session,
    timelineSegments: base.timelineSegments,
    stageDataConfidence: base.stageDataConfidence,
    totalSleepMinutes: base.totalSleepMinutes,
    sleepHrAvg: base.sleepHrAvg,
    baselineSleepHr: null,
    deltaSleepHr: null,
    interruptionsCount: base.interruptionsCount,
    interruptionsWakeDuration: base.interruptionsWakeDuration,
    deepDuration: base.deepDuration,
    lightDuration: base.lightDuration,
    remDuration: base.remDuration,
    regularityNights: base.regularityNights,
    heartRateSamples: base.heartRateSamples,
  );
}

SleepDayOverviewData _lowConfidenceDepthOverview() {
  final base = _sampleOverview();
  return SleepDayOverviewData(
    analysis: base.analysis,
    session: base.session,
    timelineSegments: base.timelineSegments,
    stageDataConfidence: SleepStageConfidence.low,
    totalSleepMinutes: base.totalSleepMinutes,
    sleepHrAvg: base.sleepHrAvg,
    baselineSleepHr: base.baselineSleepHr,
    deltaSleepHr: base.deltaSleepHr,
    interruptionsCount: base.interruptionsCount,
    interruptionsWakeDuration: base.interruptionsWakeDuration,
    deepDuration: base.deepDuration,
    lightDuration: base.lightDuration,
    remDuration: base.remDuration,
    regularityNights: base.regularityNights,
  );
}

void main() {
  testWidgets('sleep score ring interpolates updated scores', (tester) async {
    final base = _sampleOverview();
    SleepDayOverviewData overview(double score) => SleepDayOverviewData(
      analysis: NightlySleepAnalysis(
        id: 'animated',
        sessionId: base.session.id,
        nightDate: DateTime(2026, 3, 31),
        analysisVersion: '1',
        normalizationVersion: '1',
        analyzedAtUtc: DateTime.utc(2026, 3, 31),
        score: score,
        sleepQuality: SleepQualityBucket.good,
      ),
      session: base.session,
      timelineSegments: base.timelineSegments,
      stageDataConfidence: base.stageDataConfidence,
      totalSleepMinutes: base.totalSleepMinutes,
      sleepHrAvg: base.sleepHrAvg,
    );
    Widget card(double score) => _testApp(
      home: Scaffold(body: SleepScoreCard(overview: overview(score))),
    );
    await tester.pumpWidget(card(40));
    expect(find.text('40'), findsOneWidget);
    await tester.pumpWidget(card(80));
    await tester.pump(const Duration(milliseconds: 150));
    expect(find.text('60'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.text('80'), findsOneWidget);
  });

  testWidgets('keeps navigation fixed while swiping', (tester) async {
    final model = SleepDayViewModel(
      repository: _FakeSleepDayRepository(_sampleOverview()),
      selectedDay: DateTime(2026, 3, 15),
    );
    await tester.pumpWidget(
      _testApp(home: SleepDayOverviewPage(viewModel: model)),
    );
    await tester.pumpAndSettle();
    await expectStationaryPeriodNavigation(tester);
  });

  testWidgets('night heart chart reveals the selected measurement', (
    tester,
  ) async {
    final model = SleepDayViewModel(
      repository: _FakeSleepDayRepository(_sampleOverview()),
    );
    await tester.pumpWidget(
      _testApp(home: SleepDayOverviewPage(viewModel: model)),
    );
    await tester.pumpAndSettle();
    final chart = find.byKey(const ValueKey('sleep-heart-chart-bpm'));
    await tester.ensureVisible(chart);
    await tester.pumpAndSettle();
    final average = find.descendant(of: chart, matching: find.text('54 bpm'));
    expect(average, findsOneWidget);
    expect(find.text('Min: 52 bpm · Avg: 54 bpm'), findsOneWidget);
    final rect = tester.getRect(chart);
    final gesture = await tester.startGesture(
      Offset(rect.left + 8, rect.center.dy),
    );
    await tester.pump();
    expect(find.text('56 bpm'), findsOneWidget);
    await gesture.up();
    await tester.pump();
    expect(average, findsOneWidget);
  });

  setUp(() {
    PackageInfo.setMockInitialValues(
      appName: 'Train Libre',
      packageName: 'com.rfivesix.trainlibre',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: '',
    );
    SharedPreferences.setMockInitialValues(<String, Object>{});
    Intl.defaultLocale = 'en';
  });

  testWidgets('navigates from day tiles to detail routes', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final overview = _sampleOverview();
    final model = SleepDayViewModel(
      repository: _FakeSleepDayRepository(overview),
    );

    await tester.pumpWidget(
      _testApp(
        onGenerateRoute: SleepNavigation.onGenerateRoute,
        home: SleepDayOverviewPage(viewModel: model),
      ),
    );
    await tester.pumpAndSettle();

    final cards = tester.widgetList<ValueSummaryCard>(
      find.byType(ValueSummaryCard),
    );
    expect(cards.map((card) => card.label), ['Interruptions']);
    await _tapMetricTile(tester, 'Interruptions');
    expect(find.text('Interruptions'), findsWidgets);
  });

  testWidgets('sleep state placeholder routes render without crashing', (
    tester,
  ) async {
    await tester.pumpWidget(
      _testApp(
        onGenerateRoute: SleepNavigation.onGenerateRoute,
        initialRoute: SleepRouteNames.connectHealthData,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Connect health data'), findsOneWidget);
  });

  testWidgets('week and month screens render sparse data safely', (
    tester,
  ) async {
    final repo = _FakeSleepQueryRepository([
      NightlySleepAnalysis(
        id: 'a1',
        sessionId: 's1',
        nightDate: DateTime(2026, 3, 31),
        analysisVersion: 'v1',
        normalizationVersion: 'n1',
        analyzedAtUtc: DateTime.utc(2026, 3, 31, 8),
        score: 78,
        totalSleepMinutes: 430,
        sleepQuality: SleepQualityBucket.average,
      ),
    ]);
    await tester.pumpWidget(
      _testApp(
        onGenerateRoute: SleepNavigation.onGenerateRoute,
        home: SleepWeekOverviewPage(
          anchorDay: DateTime(2026, 3, 31),
          repository: repo,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.pumpAndSettle();
    expect(find.text('Sleep window'), findsOneWidget);

    await tester.pumpWidget(
      _testApp(
        onGenerateRoute: SleepNavigation.onGenerateRoute,
        home: SleepMonthOverviewPage(
          anchorDay: DateTime(2026, 3, 31),
          repository: repo,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Daily score states'), findsOneWidget);
  });

  testWidgets('week window axis adapts to earliest sleep and latest wake', (
    tester,
  ) async {
    final startUtc = DateTime.utc(2026, 3, 30, 20, 0);
    final endUtc = DateTime.utc(2026, 3, 31, 12, 0);
    final startLocal = startUtc.toLocal();
    final endLocal = endUtc.toLocal();
    final startFloor = (startLocal.hour * 60 + startLocal.minute) ~/ 60 * 60;
    final startBoundary = (startLocal.minute == 0
        ? startFloor - 60
        : startFloor);
    final endCeil = ((endLocal.hour * 60 + endLocal.minute + 59) ~/ 60) * 60;
    final endBoundary = (endLocal.minute == 0 ? endCeil + 60 : endCeil);
    String formatHourLabel(int minute) {
      var hours = (minute ~/ 60) % 24;
      if (hours < 0) hours += 24;
      return '$hours:00';
    }

    final repo = _FakeSleepQueryRepository([
      NightlySleepAnalysis(
        id: 'w1',
        sessionId: 's1',
        nightDate: DateTime(2026, 3, 31),
        analysisVersion: 'v1',
        normalizationVersion: 'n1',
        analyzedAtUtc: DateTime.utc(2026, 3, 31, 8),
        score: 80,
        totalSleepMinutes: 420,
        sessionStartAtUtc: startUtc,
        sessionEndAtUtc: endUtc,
        sleepQuality: SleepQualityBucket.good,
      ),
    ]);

    await tester.pumpWidget(
      _testApp(
        onGenerateRoute: SleepNavigation.onGenerateRoute,
        home: SleepWeekOverviewPage(
          anchorDay: DateTime(2026, 3, 31),
          repository: repo,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(formatHourLabel(startBoundary)), findsOneWidget);
    expect(find.text(formatHourLabel(endBoundary)), findsOneWidget);
  });

  testWidgets('day scope switch opens week and month screens', (tester) async {
    final overview = _sampleOverview();
    final model = SleepDayViewModel(
      repository: _FakeSleepDayRepository(overview),
      selectedDay: DateTime(2026, 3, 31),
    );
    final repo = _FakeSleepQueryRepository(const <NightlySleepAnalysis>[]);

    await tester.pumpWidget(
      Provider<SleepQueryRepository>.value(
        value: repo,
        child: _testApp(
          onGenerateRoute: SleepNavigation.onGenerateRoute,
          home: SleepDayOverviewPage(viewModel: model),
        ),
      ),
    );
    await _pumpRouteTransition(tester);

    await tester.tap(find.text('Week'));
    await _pumpRouteTransition(tester);
    await tester.pump();
    await tester.pump();
    expect(find.text('Sleep window'), findsOneWidget);

    await tester.tap(find.text('Month'));
    await _pumpRouteTransition(tester);
    await tester.pump();
    await tester.pump();
    expect(find.text('Daily score states'), findsOneWidget);
  });

  testWidgets('renders empty state without crash', (tester) async {
    final model = SleepDayViewModel(
      repository: _FakeSleepDayRepository(null),
      syncService: _FakeSleepImportService(
        const SleepSyncResult(
          success: false,
          permissionState: SleepPermissionState.denied,
          importedSessions: 0,
        ),
      ),
    );
    await tester.pumpWidget(
      _testApp(
        onGenerateRoute: SleepNavigation.onGenerateRoute,
        home: SleepDayOverviewPage(viewModel: model),
      ),
    );
    await _pumpRouteTransition(tester);
    expect(find.text('No data available for this period'), findsOneWidget);
  });

  testWidgets('goal comparison includes only recorded nights', (tester) async {
    final overview = _sampleOverview();
    final analysis = NightlySleepAnalysis(
      id: 'night',
      sessionId: 'session',
      nightDate: DateTime(2026, 3, 31),
      analysisVersion: 'v4',
      normalizationVersion: '1',
      analyzedAtUtc: DateTime.utc(2026, 3, 31),
      totalSleepMinutes: 420,
    );
    await tester.pumpWidget(
      _testApp(
        home: Scaffold(
          body: SleepGoalCard(
            overview: overview,
            repository: _FakeSleepQueryRepository([analysis]),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Last 1 days'), findsOneWidget);
    expect(find.text('−1h 0m'), findsOneWidget);
    expect(find.textContaining('88%'), findsOneWidget);
  });

  testWidgets('missing score components stay unavailable', (tester) async {
    const result = SleepScoringResult(
      score: 75,
      state: SleepScoreState.average,
      completeness: .45,
      durationScore: 75,
      regularityValidDays: 0,
      regularityUsed: false,
      regularityStable: false,
    );
    await tester.pumpWidget(
      _testApp(
        home: const Scaffold(
          body: SleepScoreBreakdownCard(scoringResult: result),
        ),
      ),
    );
    expect(find.text('75 / 100'), findsOneWidget);
    expect(find.text('Unavailable'), findsNWidgets(4));
    expect(find.text('0 / 100'), findsNothing);
  });

  testWidgets('heart-rate detail shows neutral baseline-missing state', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final model = SleepDayViewModel(
      repository: _FakeSleepDayRepository(_baselineMissingOverview()),
    );
    await tester.pumpWidget(
      _testApp(
        onGenerateRoute: SleepNavigation.onGenerateRoute,
        home: SleepDayOverviewPage(viewModel: model),
      ),
    );
    await tester.pumpAndSettle();

    unawaited(
      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .pushNamed(
            SleepRouteNames.heartRateDetail,
            arguments: _baselineMissingOverview(),
          ),
    );
    await _pumpRouteTransition(tester);
    expect(find.text('Baseline not established'), findsOneWidget);
    expect(find.byType(MeasurementChartWidget), findsWidgets);
  });

  testWidgets('heart-rate detail shows fallback when samples are missing', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(800, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final base = _sampleOverview();
    final noSamples = SleepDayOverviewData(
      analysis: base.analysis,
      session: base.session,
      timelineSegments: base.timelineSegments,
      stageDataConfidence: base.stageDataConfidence,
      totalSleepMinutes: base.totalSleepMinutes,
      sleepHrAvg: base.sleepHrAvg,
      baselineSleepHr: base.baselineSleepHr,
      deltaSleepHr: base.deltaSleepHr,
      interruptionsCount: base.interruptionsCount,
      interruptionsWakeDuration: base.interruptionsWakeDuration,
      deepDuration: base.deepDuration,
      lightDuration: base.lightDuration,
      remDuration: base.remDuration,
      regularityNights: base.regularityNights,
      heartRateSamples: const [],
    );
    final model = SleepDayViewModel(
      repository: _FakeSleepDayRepository(noSamples),
    );

    await tester.pumpWidget(
      _testApp(
        onGenerateRoute: SleepNavigation.onGenerateRoute,
        home: SleepDayOverviewPage(viewModel: model),
      ),
    );
    await tester.pumpAndSettle();

    unawaited(
      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .pushNamed(SleepRouteNames.heartRateDetail, arguments: noSamples),
    );
    await _pumpRouteTransition(tester);
    expect(
      find.text(
        'No heart-rate samples were stored for this night. Trend chart is unavailable.',
      ),
      findsOneWidget,
    );
    expect(find.byType(MeasurementChartWidget), findsNothing);
  });

  testWidgets('depth detail shows low-confidence fallback', (tester) async {
    await tester.binding.setSurfaceSize(const Size(800, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final model = SleepDayViewModel(
      repository: _FakeSleepDayRepository(_lowConfidenceDepthOverview()),
    );
    await tester.pumpWidget(
      _testApp(
        onGenerateRoute: SleepNavigation.onGenerateRoute,
        home: SleepDayOverviewPage(viewModel: model),
      ),
    );
    await tester.pumpAndSettle();

    unawaited(
      tester
          .state<NavigatorState>(find.byType(Navigator).first)
          .pushNamed(
            SleepRouteNames.depthDetail,
            arguments: _lowConfidenceDepthOverview(),
          ),
    );
    await _pumpRouteTransition(tester);
    expect(
      find.text('Stage confidence is too low for a reliable depth breakdown.'),
      findsOneWidget,
    );
  });

  testWidgets('period navigation shifts day and reloads', (tester) async {
    final repository = _FakeSleepDayRepository(_sampleOverview());
    final model = SleepDayViewModel(
      repository: repository,
      selectedDay: DateTime(2026, 3, 31),
    );

    await tester.pumpWidget(
      _testApp(
        onGenerateRoute: SleepNavigation.onGenerateRoute,
        home: SleepDayOverviewPage(viewModel: model),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text(_dayLabel(DateTime(2026, 3, 31))), findsOneWidget);
    final initialFetches = repository.fetchCount;

    await tester.tap(find.byKey(const Key('time-range-prev')));
    await tester.pumpAndSettle();
    expect(find.text(_dayLabel(DateTime(2026, 3, 30))), findsOneWidget);
    expect(repository.fetchCount, greaterThan(initialFetches));
  });

  testWidgets('period navigation shifts week labels', (tester) async {
    final repository = _FakeSleepDayRepository(_sampleOverview());
    final model = SleepDayViewModel(
      repository: repository,
      selectedDay: DateTime(2026, 3, 31),
    );
    final queryRepo = _FakeSleepQueryRepository([
      NightlySleepAnalysis(
        id: 'week-1',
        sessionId: 's1',
        nightDate: DateTime(2026, 3, 31),
        analysisVersion: 'v1',
        normalizationVersion: 'n1',
        analyzedAtUtc: DateTime.utc(2026, 3, 31, 8),
        score: 78,
        totalSleepMinutes: 430,
        sleepQuality: SleepQualityBucket.average,
      ),
    ]);

    await tester.pumpWidget(
      Provider<SleepQueryRepository>.value(
        value: queryRepo,
        child: _testApp(
          onGenerateRoute: SleepNavigation.onGenerateRoute,
          home: SleepDayOverviewPage(viewModel: model),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Week'));
    await _pumpRouteTransition(tester);

    expect(find.text(_weekLabel(DateTime(2026, 3, 31))), findsOneWidget);

    await tester.tap(find.byKey(const Key('time-range-prev')));
    await _pumpRouteTransition(tester);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text(_weekLabel(DateTime(2026, 3, 24))), findsOneWidget);
  });

  testWidgets('period navigation shifts month labels', (tester) async {
    final repository = _FakeSleepDayRepository(_sampleOverview());
    final model = SleepDayViewModel(
      repository: repository,
      selectedDay: DateTime(2026, 3, 31),
    );
    final queryRepo = _FakeSleepQueryRepository([
      NightlySleepAnalysis(
        id: 'month-1',
        sessionId: 's1',
        nightDate: DateTime(2026, 3, 31),
        analysisVersion: 'v1',
        normalizationVersion: 'n1',
        analyzedAtUtc: DateTime.utc(2026, 3, 31, 8),
        score: 78,
        totalSleepMinutes: 430,
        sleepQuality: SleepQualityBucket.average,
      ),
    ]);

    await tester.pumpWidget(
      Provider<SleepQueryRepository>.value(
        value: queryRepo,
        child: _testApp(
          onGenerateRoute: SleepNavigation.onGenerateRoute,
          home: SleepDayOverviewPage(viewModel: model),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Month'));
    await _pumpRouteTransition(tester);

    expect(find.text(_monthLabel(DateTime(2026, 3, 31))), findsOneWidget);

    await tester.tap(find.byKey(const Key('time-range-prev')));
    await _pumpRouteTransition(tester);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text(_monthLabel(DateTime(2026, 2, 28))), findsOneWidget);
  });

  testWidgets('import now action triggers import orchestration', (
    tester,
  ) async {
    final import = _FakeSleepImportService(
      const SleepSyncResult(
        success: true,
        permissionState: SleepPermissionState.ready,
        importedSessions: 1,
      ),
    );
    final model = SleepDayViewModel(
      repository: _FakeSleepDayRepository(null),
      syncService: import,
    );
    await tester.pumpWidget(
      _testApp(
        onGenerateRoute: SleepNavigation.onGenerateRoute,
        home: SleepDayOverviewPage(viewModel: model),
      ),
    );
    await _pumpRouteTransition(tester);

    await model.importNow();
    await _pumpRouteTransition(tester);
    expect(import.calls, 1);
  });

  testWidgets('successful import refreshes day view model data', (
    tester,
  ) async {
    final repo = _FakeSleepDayRepository(_sampleOverview());
    final import = _FakeSleepImportService(
      const SleepSyncResult(
        success: true,
        permissionState: SleepPermissionState.ready,
        importedSessions: 1,
      ),
    );
    final model = SleepDayViewModel(repository: repo, syncService: import);
    await tester.pumpWidget(
      _testApp(
        onGenerateRoute: SleepNavigation.onGenerateRoute,
        home: SleepDayOverviewPage(viewModel: model),
      ),
    );
    await tester.pumpAndSettle();
    final initialFetches = repo.fetchCount;

    await model.importNow();
    await tester.pumpAndSettle();
    expect(repo.fetchCount, greaterThan(initialFetches));
  });

  testWidgets('day timeline axis renders readable timestamp ticks', (
    tester,
  ) async {
    final model = SleepDayViewModel(
      repository: _FakeSleepDayRepository(_sampleOverview()),
      selectedDay: DateTime(2026, 3, 31),
    );
    await tester.pumpWidget(
      _testApp(
        onGenerateRoute: SleepNavigation.onGenerateRoute,
        home: SleepDayOverviewPage(viewModel: model),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('sleep-timeline-axis')), findsOneWidget);
    final tickFinder = find.byWidgetPredicate(
      (widget) =>
          widget is Text &&
          widget.key is ValueKey<String> &&
          (widget.key! as ValueKey<String>).value.startsWith(
            'sleep-timeline-tick-',
          ),
    );
    expect(tickFinder, findsNWidgets(2));
  });

  testWidgets('day timeline axis tick color adapts for light and dark mode', (
    tester,
  ) async {
    final model = SleepDayViewModel(
      repository: _FakeSleepDayRepository(_sampleOverview()),
      selectedDay: DateTime(2026, 3, 31),
    );
    Future<void> pumpWithMode(ThemeMode mode) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData.light(),
          darkTheme: ThemeData.dark(),
          themeMode: mode,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: SleepDayOverviewPage(viewModel: model),
        ),
      );
      await tester.pumpAndSettle();
    }

    final tickFinder = find.byWidgetPredicate(
      (widget) =>
          widget is Text &&
          widget.key is ValueKey<String> &&
          (widget.key! as ValueKey<String>).value.startsWith(
            'sleep-timeline-tick-',
          ),
    );

    await pumpWithMode(ThemeMode.light);
    final lightTheme = ThemeData.light();
    final lightTick = tester.widget<Text>(tickFinder.first);
    expect(lightTick.style?.color, lightTheme.colorScheme.onSurfaceVariant);

    await pumpWithMode(ThemeMode.dark);
    final darkTheme = ThemeData.dark();
    final darkTick = tester.widget<Text>(tickFinder.first);
    expect(darkTick.style?.color, darkTheme.colorScheme.onSurfaceVariant);
  });

  testWidgets('sleep content starts below the full app bar and system inset', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetDevicePixelRatio);
    tester.view.padding = const FakeViewPadding(top: 47);
    tester.view.viewPadding = const FakeViewPadding(top: 47);
    addTearDown(tester.view.resetPadding);
    addTearDown(tester.view.resetViewPadding);
    final model = SleepDayViewModel(
      repository: _FakeSleepDayRepository(_sampleOverview()),
    );
    await tester.pumpWidget(
      _testApp(home: SleepDayOverviewPage(viewModel: model)),
    );
    await tester.pumpAndSettle();

    final appBar = tester.getRect(find.byType(GlobalAppBar));
    final score = tester.getRect(find.byType(SleepScoreCard));
    final expectedGap =
        DesignConstants.cardPadding.top + 16 + DesignConstants.spacingS;
    expect(appBar.height, kToolbarHeight + 56 + 47);
    expect(score.top - appBar.bottom, closeTo(expectedGap, 0.1));
  });
}
