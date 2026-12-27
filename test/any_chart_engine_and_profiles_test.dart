import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:train_libre/features/analytics/presentation/statistics_hub_preferences.dart';
import 'package:train_libre/features/statistics/data/any_chart/any_chart_metric_catalog.dart';
import 'package:train_libre/features/statistics/domain/any_chart/any_chart_analytics_engine.dart';
import 'package:train_libre/features/statistics/domain/any_chart/any_chart_models.dart';
import 'package:train_libre/features/statistics/domain/any_chart/any_chart_profile_repository.dart';
import 'package:train_libre/features/statistics/domain/body_nutrition_analytics_models.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AnyChartAnalyticsEngine', () {
    final sleepDesc = AnyChartMetricCatalog.builtInById('sleep.score')!;
    final proteinDesc = AnyChartMetricCatalog.builtInById('nutrition.protein')!;
    final weightDesc = AnyChartMetricCatalog.builtInById('body.weight')!;
    final calDeltaDesc =
        AnyChartMetricCatalog.builtInById('nutrition.calorie_delta')!;
    final interruptionsDesc =
        AnyChartMetricCatalog.builtInById('sleep.interruptions')!;

    final range = DateTimeRange(
      start: DateTime(2026, 3, 1),
      end: DateTime(2026, 3, 14),
    );

    test('handles empty data gracefully', () {
      final result = AnyChartAnalyticsEngine.buildComparison(
        range: range,
        primaryDescriptor: sleepDesc,
        primaryRawPoints: const [],
        secondaryDescriptor: proteinDesc,
        secondaryRawPoints: const [],
      );

      expect(result.hasAnyData, isFalse);
      expect(result.hasBothData, isFalse);
      expect(result.primary.stats.count, 0);
      expect(result.primary.stats.average, isNull);
      expect(
        result.correlation?.strength,
        AnyChartCorrelationStrength.insufficient,
      );
    });

    test('handles single data point and constant series without NaN', () {
      final single = AnyChartAnalyticsEngine.buildComparison(
        range: range,
        primaryDescriptor: weightDesc,
        primaryRawPoints: [DailyValuePoint(day: DateTime(2026, 3, 5), value: 80)],
      );

      expect(single.hasAnyData, isTrue);
      expect(single.primary.stats.count, 1);
      expect(single.primary.stats.average, 80);
      expect(single.primary.stats.change, isNull);
      expect(single.secondary, isNull);

      final bounds = AnyChartAnalyticsEngine.computeAxisBounds(
        values: const [80, 80, 80],
        minVariance: 1.5,
        anchorZeroIfBars: false,
        allowNegativeValues: false,
      );
      expect(bounds.max - bounds.min, closeTo(1.5, 1e-6));

      // Bounded 0..100 metric (e.g. Sleep Score 94..100) never exceeds 100!
      final clampedSleep = AnyChartAnalyticsEngine.computeAxisBounds(
        values: const [94, 98, 100],
        minVariance: 10.0,
        anchorZeroIfBars: false,
        allowNegativeValues: false,
        minBound: 0.0,
        maxBound: 100.0,
      );
      expect(clampedSleep.max, lessThanOrEqualTo(100.0));
      expect(clampedSleep.min, closeTo(90.0, 1e-6));
    });

    test('excludes incomplete nutrition days but preserves non-nutrition days', () {
      final incompleteDay = DateTime(2026, 3, 3);
      final result = AnyChartAnalyticsEngine.buildComparison(
        range: range,
        primaryDescriptor: proteinDesc,
        primaryRawPoints: [
          DailyValuePoint(day: DateTime(2026, 3, 1), value: 160),
          DailyValuePoint(day: DateTime(2026, 3, 2), value: 170),
          DailyValuePoint(day: incompleteDay, value: 45),
          DailyValuePoint(day: DateTime(2026, 3, 4), value: 180),
        ],
        primaryIncompleteDays: {incompleteDay},
        secondaryDescriptor: weightDesc,
        secondaryRawPoints: [
          DailyValuePoint(day: incompleteDay, value: 78.2),
        ],
        secondaryIncompleteDays: {incompleteDay},
      );

      expect(result.primary.rawPoints.length, 3);
      expect(result.primary.excludedIncompleteDays, {incompleteDay});
      expect(result.primary.stats.average, closeTo(170.0, 1e-6));
      // Weight does NOT exclude incomplete nutrition days.
      expect(result.secondary!.rawPoints.length, 1);
      expect(result.secondary!.excludedIncompleteDays, isEmpty);
    });

    test('preserves negative values for calorie delta and zero for interruptions', () {
      final result = AnyChartAnalyticsEngine.buildComparison(
        range: range,
        primaryDescriptor: calDeltaDesc,
        primaryRawPoints: [
          DailyValuePoint(day: DateTime(2026, 3, 1), value: -350),
          DailyValuePoint(day: DateTime(2026, 3, 2), value: 0),
          DailyValuePoint(day: DateTime(2026, 3, 3), value: 250),
          DailyValuePoint(day: DateTime(2026, 3, 4), value: double.nan),
        ],
        secondaryDescriptor: interruptionsDesc,
        secondaryRawPoints: [
          DailyValuePoint(day: DateTime(2026, 3, 1), value: 0),
          DailyValuePoint(day: DateTime(2026, 3, 2), value: 2),
        ],
      );

      expect(result.primary.rawPoints.length, 3);
      expect(result.primary.rawPoints.first.value, -350);
      expect(result.secondary!.rawPoints.length, 2);
      expect(result.secondary!.rawPoints.first.value, 0);
    });

    test('computes strong positive & negative correlation and split insights', () {
      final primaryPoints = <DailyValuePoint>[];
      final positiveSecondary = <DailyValuePoint>[];
      final negativeSecondary = <DailyValuePoint>[];

      for (var i = 0; i < 12; i++) {
        final day = DateTime(2026, 3, 1 + i);
        final x = 60.0 + i * 3.0;
        primaryPoints.add(DailyValuePoint(day: day, value: x));
        positiveSecondary.add(DailyValuePoint(day: day, value: 100.0 + i * 10));
        negativeSecondary.add(DailyValuePoint(day: day, value: 220.0 - i * 10));
      }

      final pos = AnyChartAnalyticsEngine.buildComparison(
        range: range,
        primaryDescriptor: sleepDesc,
        primaryRawPoints: primaryPoints,
        secondaryDescriptor: proteinDesc,
        secondaryRawPoints: positiveSecondary,
      );
      final smoothed = AnyChartAnalyticsEngine.buildComparison(
        range: range,
        primaryDescriptor: sleepDesc,
        primaryRawPoints: primaryPoints,
        secondaryDescriptor: proteinDesc,
        secondaryRawPoints: positiveSecondary,
        smoothingEnabled: true,
      );
      expect(smoothed.correlation, isNull);
      expect(pos.correlation!.overlapDays, 12);
      expect(pos.correlation!.pearsonR!, closeTo(1.0, 1e-6));
      expect(
        pos.correlation!.strength,
        AnyChartCorrelationStrength.strongPositive,
      );
      expect(pos.correlation!.hasSplitInsight, isTrue);
      expect(
        pos.correlation!.secondaryAvgWhenPrimaryHigh!,
        greaterThan(pos.correlation!.secondaryAvgWhenPrimaryLow!),
      );

      final neg = AnyChartAnalyticsEngine.buildComparison(
        range: range,
        primaryDescriptor: sleepDesc,
        primaryRawPoints: primaryPoints,
        secondaryDescriptor: proteinDesc,
        secondaryRawPoints: negativeSecondary,
      );
      expect(neg.correlation!.pearsonR!, closeTo(-1.0, 1e-6));
      expect(
        neg.correlation!.strength,
        AnyChartCorrelationStrength.strongNegative,
      );
    });

    test('supports +1 day lag pairing including range boundary', () {
      // Primary spikes on odd days, Secondary spikes on even days (day + 1).
      final primaryPoints = <DailyValuePoint>[];
      final secondaryPoints = <DailyValuePoint>[];
      for (var i = 0; i < 14; i++) {
        final day = DateTime(2026, 3, 1 + i);
        final val = i.isEven ? 100.0 : 200.0;
        primaryPoints.add(DailyValuePoint(day: day, value: val));
        // Secondary on day + 1 matches primary[day]!
        secondaryPoints.add(
          DailyValuePoint(
            day: DateTime(2026, 3, 2 + i),
            value: val * 0.5,
          ),
        );
      }

      final zeroLag = AnyChartAnalyticsEngine.buildComparison(
        range: range,
        primaryDescriptor: proteinDesc,
        primaryRawPoints: primaryPoints,
        secondaryDescriptor: sleepDesc,
        secondaryRawPoints: secondaryPoints,
        secondaryLagDays: 0,
      );
      expect(zeroLag.correlation!.pearsonR!, lessThan(-0.9));

      final plusOneLag = AnyChartAnalyticsEngine.buildComparison(
        range: range,
        primaryDescriptor: proteinDesc,
        primaryRawPoints: primaryPoints,
        secondaryDescriptor: sleepDesc,
        secondaryRawPoints: secondaryPoints,
        secondaryLagDays: 1,
      );
      // Includes March 14 primary paired with March 15 secondary!
      expect(plusOneLag.correlation!.overlapDays, 14);
      expect(plusOneLag.correlation!.pearsonR!, closeTo(1.0, 1e-6));
      // Secondary stats window shifts strictly to [Mar 2 .. Mar 15] so chart
      // points and summary stats never disagree on edge dates.
      final shiftedOnlyStart = AnyChartAnalyticsEngine.buildComparison(
        range: range,
        primaryDescriptor: proteinDesc,
        primaryRawPoints: [
          DailyValuePoint(day: DateTime(2026, 3, 1), value: 150),
        ],
        secondaryDescriptor: sleepDesc,
        secondaryRawPoints: [
          DailyValuePoint(day: DateTime(2026, 3, 1), value: 85),
        ],
        secondaryLagDays: 1,
      );
      expect(shiftedOnlyStart.secondary!.rawPoints, isEmpty);
      expect(shiftedOnlyStart.secondary!.stats.count, 0);
    });

    test('applies 7-day moving average to daily sums and EWMA to state metrics', () {
      final sumPoints = [
        DailyValuePoint(day: DateTime(2026, 3, 1), value: 100),
        DailyValuePoint(day: DateTime(2026, 3, 2), value: 200),
        DailyValuePoint(day: DateTime(2026, 3, 3), value: 300),
      ];
      final smoothedSum = AnyChartAnalyticsEngine.smoothSeries(
        sumPoints,
        kind: AnyChartMetricKind.dailySum,
      );
      expect(smoothedSum[0].value, 100);
      expect(smoothedSum[1].value, 150);
      expect(smoothedSum[2].value, 200);

      final stateSmoothed = AnyChartAnalyticsEngine.smoothSeries(
        sumPoints,
        kind: AnyChartMetricKind.state,
      );
      // EWMA alpha = 0.35: day0 = 100, day1 = 0.35*200 + 0.65*100 = 135
      expect(stateSmoothed[0].value, 100);
      expect(stateSmoothed[1].value, closeTo(135, 1e-6));
    });

    test('bar axes always include zero for signed values and ratings', () {
      for (final values in <List<double>>[
        [-50, -20],
        [10, 40],
        [-50, 50],
        [0],
      ]) {
        final bounds = AnyChartAnalyticsEngine.computeAxisBounds(
          values: values,
          minVariance: 1,
          anchorZeroIfBars: true,
          allowNegativeValues: true,
        );
        expect(bounds.min, lessThanOrEqualTo(0));
        expect(bounds.max, greaterThanOrEqualTo(0));
        expect(bounds.max, greaterThan(bounds.min));
        if (values.every((v) => v < 0)) expect(bounds.max, 0);
      }
      final rating = AnyChartAnalyticsEngine.computeAxisBounds(
        values: [1, 5],
        minVariance: 1,
        anchorZeroIfBars: true,
        allowNegativeValues: false,
        minBound: 1,
        maxBound: 5,
      );
      expect(rating, (min: 0.0, max: 5.0));
    });

    test('resolves Smart Combo styles and buckets dense bars', () {
      // State + DailySum -> Line + Bar
      expect(
        AnyChartAnalyticsEngine.resolveSeriesStyle(
          viewMode: AnyChartViewMode.auto,
          seriesStyle: AnyChartSeriesStyle.auto,
          kind: AnyChartMetricKind.state,
          isPrimary: true,
          otherKind: AnyChartMetricKind.dailySum,
        ),
        ResolvedSeriesStyle.line,
      );
      expect(
        AnyChartAnalyticsEngine.resolveSeriesStyle(
          viewMode: AnyChartViewMode.auto,
          seriesStyle: AnyChartSeriesStyle.auto,
          kind: AnyChartMetricKind.dailySum,
          isPrimary: false,
          otherKind: AnyChartMetricKind.state,
        ),
        ResolvedSeriesStyle.bar,
      );

      // DailySum + DailySum in auto -> Primary Bar, Secondary Line (readable!)
      expect(
        AnyChartAnalyticsEngine.resolveSeriesStyle(
          viewMode: AnyChartViewMode.auto,
          seriesStyle: AnyChartSeriesStyle.auto,
          kind: AnyChartMetricKind.dailySum,
          isPrimary: true,
          otherKind: AnyChartMetricKind.dailySum,
        ),
        ResolvedSeriesStyle.bar,
      );
      expect(
        AnyChartAnalyticsEngine.resolveSeriesStyle(
          viewMode: AnyChartViewMode.auto,
          seriesStyle: AnyChartSeriesStyle.auto,
          kind: AnyChartMetricKind.dailySum,
          isPrimary: false,
          otherKind: AnyChartMetricKind.dailySum,
        ),
        ResolvedSeriesStyle.line,
      );

      // Explicit per-series Area override wins
      expect(
        AnyChartAnalyticsEngine.resolveSeriesStyle(
          viewMode: AnyChartViewMode.bar,
          seriesStyle: AnyChartSeriesStyle.area,
          kind: AnyChartMetricKind.dailySum,
          isPrimary: true,
        ),
        ResolvedSeriesStyle.area,
      );

      // Bucketing > 75 days collapses into clean buckets
      final yearDaily = List.generate(
        365,
        (i) => (dayOffset: i, value: 2000.0 + (i % 7) * 100),
      );
      final bucketed = AnyChartAnalyticsEngine.bucketBarSeries(
        dailyPoints: yearDaily,
        spanDays: 365,
      );
      expect(bucketed.length, lessThan(60));
      expect(bucketed.length, greaterThan(20));
    });
  });

  group('AnyChartProfileRepository', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('initializes 3 starter profiles and supports full CRUD', () async {
      final repo = AnyChartProfileRepository();
      final initial = await repo.load();
      expect(initial.profiles.length, 3);
      expect(initial.activeProfile.presetNameKey, 'recovery');

      // Auto-numbering
      final next1 = AnyChartProfileRepository.nextAutoProfileNumber(
        existingProfiles: initial.profiles,
        resolveDisplayName: (p) => p.name,
        formatAutoName: (n) => 'Profil $n',
      );
      expect(next1, 1);

      // Create Profil 1 & Profil 2
      final afterCreate1 = await repo.createProfile(
        name: 'Profil 1',
        primaryMetricId: 'nutrition.caffeine',
        secondaryMetricId: 'sleep.deep',
      );
      expect(afterCreate1.profiles.length, 4);
      expect(afterCreate1.activeProfile.name, 'Profil 1');

      final next2 = AnyChartProfileRepository.nextAutoProfileNumber(
        existingProfiles: afterCreate1.profiles,
        resolveDisplayName: (p) => p.name,
        formatAutoName: (n) => 'Profil $n',
      );
      expect(next2, 2);

      // Rename starter profile clears presetNameKey
      final renamed = await repo.renameProfile(
        profileId: 'starter_recovery',
        newName: 'Mein Schlaf-Check',
      );
      final target = renamed.profiles.firstWhere(
        (p) => p.id == 'starter_recovery',
      );
      expect(target.name, 'Mein Schlaf-Check');
      expect(target.presetNameKey, isNull);

      // Save updated options
      final updated = await repo.saveProfile(
        afterCreate1.activeProfile.copyWith(
          viewMode: AnyChartViewMode.scatter,
          smoothingEnabled: true,
          secondaryLagDays: 1,
        ),
      );
      expect(updated.activeProfile.viewMode, AnyChartViewMode.scatter);
      expect(updated.activeProfile.smoothingEnabled, isFalse);
      final reloaded = (await repo.load()).activeProfile;
      expect(reloaded.smoothingEnabled, isFalse);
      expect(
        reloaded.copyWith(viewMode: AnyChartViewMode.auto).smoothingEnabled,
        isTrue,
      );
      expect(updated.activeProfile.secondaryLagDays, 1);

      // Delete all profiles -> automatically creates fallback Profile 1
      var state = updated;
      for (final p in List.of(state.profiles)) {
        state = await repo.deleteProfile(p.id, fallbackAutoName: 'Profil 1');
      }
      expect(state.profiles.length, 1);
      expect(state.activeProfile.name, 'Profil 1');
    });

    test('recovers cleanly from corrupted stored JSON', () async {
      SharedPreferences.setMockInitialValues({
        'any_chart_profiles_v1': '{not valid json[[[',
      });
      final repo = AnyChartProfileRepository();
      final state = await repo.load();
      expect(state.profiles.length, 3);
    });
  });

  group('StatisticsHubPreferences default Any-Chart card', () {
    test('enables anyChart by default on fresh installs and legacy defaults', () async {
      SharedPreferences.setMockInitialValues({});
      final fresh = await StatisticsHubPreferences.loadPinnedCards();
      expect(fresh.contains(StatisticsHubCardId.anyChart), isTrue);
      expect(StatisticsHubCardId.fromStorageId('bodyNutrition'), isNull);

      // Previous v2 unmodified defaults migrate to include anyChart
      SharedPreferences.setMockInitialValues({
        'statistics_hub_pinned_cards_v2': [
          'bodyNutrition',
          'bodyMeasurements',
          'macros',
          'consistency',
          'muscleGroups',
          'performance',
        ],
      });
      final migrated = await StatisticsHubPreferences.loadPinnedCards();
      expect(migrated.contains(StatisticsHubCardId.anyChart), isTrue);

      // Ignore retired cards without reordering custom selections
      SharedPreferences.setMockInitialValues({
        'statistics_hub_pinned_cards_v2': ['macros', 'bodyNutrition', 'steps'],
      });
      final custom = await StatisticsHubPreferences.loadPinnedCards();
      expect(custom, [StatisticsHubCardId.macros, StatisticsHubCardId.steps]);
    });
  });
}
