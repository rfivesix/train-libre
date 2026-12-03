import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:train_libre/features/diary/presentation/diary_view_model.dart';
import 'package:train_libre/features/diary/presentation/widgets/pulse_summary_card.dart';
import 'package:train_libre/features/diary/presentation/widgets/sleep_summary_card.dart';
import 'package:train_libre/features/pulse/domain/pulse_models.dart';
import 'package:train_libre/features/pulse/presentation/pulse_analysis_screen.dart';
import 'package:train_libre/features/sleep/data/sleep_day_repository.dart';
import 'package:train_libre/features/sleep/domain/sleep_domain.dart';
import 'package:train_libre/features/sleep/presentation/day/sleep_day_overview_page.dart';
import 'package:train_libre/features/sleep/presentation/sleep_navigation.dart';
import 'package:train_libre/features/sleep/presentation/widgets/sleep_period_scope_layout.dart';
import 'package:train_libre/generated/app_localizations.dart';
import 'package:train_libre/util/design_constants.dart';
import 'package:train_libre/widgets/common/card_morph_route.dart';
import 'package:train_libre/widgets/common/summary_card.dart';

class _DiaryStub extends ChangeNotifier implements DiaryViewModel {
  bool loading = false;
  bool hasDiaryData = false;
  SleepDayOverviewData? sleep;
  SleepDayOverviewData? previousSleep;
  PulseAnalysisSummary? pulse;
  PulseAnalysisSummary? previousPulse;
  void updateLoading(bool value) {
    loading = value;
    notifyListeners();
  }

  @override
  DateTime get selectedDate => DateTime(2026, 10, 3);
  @override
  bool get isSleepWidgetLoading => loading;
  @override
  bool get isPulseWidgetLoading => loading;
  @override
  bool get hasDataForSelectedDate => hasDiaryData;
  @override
  bool get isSelectedDateToday => false;
  @override
  SleepDayOverviewData? get sleepOverview => sleep;
  @override
  SleepDayOverviewData? get previousSleepOverview => previousSleep;
  @override
  PulseAnalysisSummary? get pulseSummary => pulse;
  @override
  PulseAnalysisSummary? get previousPulseSummary => previousPulse;
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Observer extends NavigatorObserver {
  Route<dynamic>? route;
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    this.route = route;
  }
}

void main() {
  for (final sleep in [true, false]) {
    testWidgets('${sleep ? 'sleep' : 'pulse'} keeps its space during a day change',
        (tester) async {
      final session = SleepSession(
        id: 'session',
        startAtUtc: DateTime.utc(2026, 10, 2, 22),
        endAtUtc: DateTime.utc(2026, 10, 3, 6),
        sessionType: SleepSessionType.mainSleep,
        sourcePlatform: 'test',
      );
      final sleepData = SleepDayOverviewData(
        analysis: NightlySleepAnalysis(
          id: 'analysis', sessionId: session.id,
          nightDate: DateTime.utc(2026, 10, 3), analysisVersion: '1',
          normalizationVersion: '1', analyzedAtUtc: DateTime.utc(2026, 10, 3),
        ),
        session: session, timelineSegments: const [],
        stageDataConfidence: SleepStageConfidence.high,
        totalSleepMinutes: 480, sleepHrAvg: null,
      );
      final pulseData = PulseAnalysisSummary(
        window: PulseAnalysisWindow(
          startUtc: DateTime.utc(2026, 10, 3),
          endUtc: DateTime.utc(2026, 10, 4),
        ),
        samples: const [], chartSamples: const [], sampleCount: 1,
        quality: PulseDataQuality.ready, noDataReason: PulseNoDataReason.none,
        restingBpm: 55,
      );
      final vm = _DiaryStub()
        ..hasDiaryData = true
        ..sleep = sleepData
        ..pulse = pulseData;
      addTearDown(vm.dispose);
      await tester.pumpWidget(ChangeNotifierProvider<DiaryViewModel>.value(
        value: vm,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: Column(children: [
            sleep ? const SleepSummaryCard(showEmptySkeleton: false)
                : const PulseSummaryCard(showEmptySkeleton: false),
            const Text('below'),
          ])),
        ),
      ));
      final initialY = tester.getTopLeft(find.text('below')).dy;
      expect(initialY, greaterThan(0));
      vm.previousSleep = vm.sleep;
      vm.previousPulse = vm.pulse;
      vm.sleep = null;
      vm.pulse = null;
      vm.updateLoading(true);
      await tester.pump();
      expect(tester.getTopLeft(find.text('below')).dy, initialY);
      expect(tester.widget<Visibility>(find.byType(Visibility)).visible, isFalse);
      vm.sleep = sleepData;
      vm.pulse = pulseData;
      vm.updateLoading(false);
      await tester.pump();
      expect(tester.getTopLeft(find.text('below')).dy, initialY);
      expect(find.byType(SummaryCard), findsOneWidget);
      vm.sleep = null;
      vm.pulse = null;
      vm.updateLoading(false);
      await tester.pump();
      expect(tester.getTopLeft(find.text('below')).dy, 0);
    });
  }
  for (final sleep in [true, false]) {
    testWidgets(
        '${sleep ? 'sleep' : 'pulse'} does not flash while loading an empty day',
        (tester) async {
      final vm = _DiaryStub()..hasDiaryData = true;
      addTearDown(vm.dispose);
      await tester.pumpWidget(ChangeNotifierProvider<DiaryViewModel>.value(
        value: vm,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
              body:
                  sleep ? const SleepSummaryCard() : const PulseSummaryCard()),
        ),
      ));
      expect(find.byType(SummaryCard), findsNothing);
      vm.updateLoading(true);
      await tester.pump();
      expect(find.byType(SummaryCard), findsNothing);
      vm.updateLoading(false);
      await tester.pump();
      expect(find.byType(SummaryCard), findsNothing);
    });
  }

  for (final sleep in [true, false]) {
    testWidgets(
        '${sleep ? 'sleep' : 'pulse'} card uses training spacing and a dated morph route',
        (tester) async {
      final vm = _DiaryStub();
      final observer = _Observer();
      addTearDown(vm.dispose);
      await tester.pumpWidget(ChangeNotifierProvider<DiaryViewModel>.value(
        value: vm,
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          navigatorObservers: [observer],
          home: Scaffold(
              body: Align(
                  alignment: Alignment.topCenter,
                  child: sleep
                      ? const SleepSummaryCard()
                      : const PulseSummaryCard())),
        ),
      ));
      await tester.pump();
      final card = tester.widget<SummaryCard>(find.byType(SummaryCard));
      expect(card.margin,
          const EdgeInsets.symmetric(vertical: DesignConstants.spacingXS));
      final title = find.text(sleep ? 'Sleep' : 'Pulse');
      expect(title, findsOneWidget);
      final ink = find
          .descendant(
              of: find.byType(SummaryCard), matching: find.byType(InkWell))
          .first;
      final padding = tester.widget<Padding>(
          find.descendant(of: ink, matching: find.byType(Padding)).first);
      expect(
          padding.padding,
          const EdgeInsets.symmetric(
              horizontal: DesignConstants.spacingM,
              vertical: DesignConstants.spacingM));
      await tester.tap(title);
      final route = observer.route! as CardMorphRoute<void>;
      expect(route.sourceContext, isNotNull);
      expect(route.sourceBuilder, isNotNull);
      final destination = route.builder(tester.element(find.byType(Scaffold)));
      if (sleep) {
        expect(route.settings.name, SleepRouteNames.day);
        expect(route.settings.arguments, vm.selectedDate);
        expect(destination, isA<SleepDayOverviewPage>());
      } else {
        final pulse = destination as PulseAnalysisScreen;
        expect(pulse.initialDate, vm.selectedDate);
        expect(pulse.initialScope, SleepPeriodScope.day);
      }
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
