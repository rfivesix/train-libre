import 'dart:math' as math;

import 'package:drift/drift.dart' as drift;
import 'package:material_ui/material_ui.dart';

import '../../../../data/database_helper.dart';
import '../../../../data/drift_database.dart' as db;
import '../../../../services/bls_food_catalog_refresh_service.dart';
import '../../../../services/health/health_platform_heart_rate.dart';
import '../../../../util/date_util.dart';
import '../../../../util/util_convert.dart';
import '../../../../util/weight_smoothing_util.dart';
import '../../../diary/data/sources/product_local_data_source.dart';
import '../../../diary/domain/models/fluid_entry.dart';
import '../../../diary/domain/models/food_entry.dart';
import '../../../diary/domain/models/food_item.dart';
import '../../../diary/domain/models/macro_entry.dart';
import '../../../pulse/data/hrv_repository.dart';
import '../../../pulse/data/pulse_aggregate_store.dart';
import '../../../pulse/domain/pulse_models.dart';
import '../../../sleep/data/persistence/dao/sleep_canonical_dao.dart';
import '../../../sleep/data/repository/sleep_query_repository.dart';
import '../../../sleep/domain/derived/nightly_sleep_analysis.dart';
import '../../../steps/data/steps_aggregation_repository.dart';
import '../../domain/any_chart/any_chart_analytics_engine.dart';
import '../../domain/any_chart/any_chart_models.dart';
import '../../domain/body_nutrition_analytics_models.dart';
import 'any_chart_metric_catalog.dart';

/// Raw daily series fetched for one Any-Chart metric before engine aggregation.
class AnyChartMetricRawSeries {
  const AnyChartMetricRawSeries({
    required this.points,
    this.incompleteNutritionDays = const {},
  });

  final List<DailyValuePoint> points;
  final Set<DateTime> incompleteNutritionDays;
}

/// Fetches daily series for every built-in and dynamically discovered
/// Any-Chart metric across Train Libre's local SQLite & health stores.
class AnyChartDataRepository {
  AnyChartDataRepository({
    DatabaseHelper? databaseHelper,
    this._productDataSource,
    this._stepsRepository,
    this._sleepRepository,
    HealthRestingHeartRateDataSource? restingHeartRateDataSource,
    this._hrvRepository,
    AnyChartMetricCatalog? catalog,
  }) : _databaseHelper = databaseHelper,
       _restingHeartRateDataSource =
           restingHeartRateDataSource ?? const HealthPlatformHeartRate(),
       _catalog =
           catalog ?? AnyChartMetricCatalog(databaseHelper: databaseHelper);

  final DatabaseHelper? _databaseHelper;
  final ProductLocalDataSource? _productDataSource;
  final StepsAggregationRepository? _stepsRepository;
  final SleepQueryRepository? _sleepRepository;
  final HealthRestingHeartRateDataSource _restingHeartRateDataSource;
  final HealthHrvRepository? _hrvRepository;
  final AnyChartMetricCatalog _catalog;

  DatabaseHelper get _helper => _databaseHelper ?? DatabaseHelper.instance;
  ProductLocalDataSource get _products =>
      _productDataSource ?? ProductLocalDataSource.instance;

  AnyChartMetricCatalog get catalog => _catalog;

  /// Loads and computes a complete [AnyChartComparisonResult] for [profile]
  /// over [range].
  Future<AnyChartComparisonResult> loadComparison({
    required AnyChartProfile profile,
    required DateTimeRange range,
    String languageCode = 'en',
  }) async {
    final normalizedStart = _dateOnly(range.start);
    final normalizedEnd = _dateOnly(range.end);
    final effectiveRange = DateTimeRange(
      start: normalizedStart,
      end: normalizedEnd,
    );

    final primaryDescriptorFuture = _catalog.resolveDescriptor(
      profile.primaryMetricId,
      languageCode: languageCode,
    );
    final secondaryDescriptorFuture = profile.secondaryMetricId == null
        ? Future<AnyChartMetricDescriptor?>.value(null)
        : _catalog.resolveDescriptor(
            profile.secondaryMetricId!,
            languageCode: languageCode,
          );

    final primaryDescriptor = await primaryDescriptorFuture;
    final secondaryDescriptor = await secondaryDescriptorFuture;

    // Fetch secondary across the exact shifted window `[start + lag .. end + lag]`
    // so secondary KPIs, plotted series, and paired correlation stay 100% in sync.
    final lag = profile.secondaryLagDays.clamp(-2, 2);
    final secondaryFetchRange = secondaryDescriptor == null
        ? effectiveRange
        : DateTimeRange(
            start: normalizedStart.calendarDayOffset(lag),
            end: normalizedEnd.calendarDayOffset(lag),
          );

    final primaryRawFuture = fetchMetricSeries(
      metricId: primaryDescriptor.id,
      range: effectiveRange,
      languageCode: languageCode,
    );
    final secondaryRawFuture = secondaryDescriptor == null
        ? Future<AnyChartMetricRawSeries?>.value(null)
        : fetchMetricSeries(
            metricId: secondaryDescriptor.id,
            range: secondaryFetchRange,
            languageCode: languageCode,
          );

    final primaryRaw = await primaryRawFuture;
    final secondaryRaw = await secondaryRawFuture;

    // If secondary has a non-zero lag, shift secondary points onto the primary
    // calendar axis *only* for time-series display? No — we keep real dates in
    // `secondaryRaw` and let correlation pair `(day, day + lag)` while the
    // chart also shifts secondary X by `-lag` so the user visually sees the
    // aligned peaks/valleys!
    return AnyChartAnalyticsEngine.buildComparison(
      range: effectiveRange,
      primaryDescriptor: primaryDescriptor,
      primaryRawPoints: primaryRaw.points,
      primaryIncompleteDays: primaryRaw.incompleteNutritionDays,
      secondaryDescriptor: secondaryDescriptor,
      secondaryRawPoints: secondaryRaw?.points ?? const [],
      secondaryIncompleteDays: secondaryRaw?.incompleteNutritionDays ?? const {},
      smoothingEnabled: profile.smoothingEnabled,
      secondaryLagDays: lag,
    );
  }

  /// Resolves the earliest recorded calendar day across [metricIds] so
  /// `TimeframeBlock.maxBlock` frames the user's real data cleanly.
  Future<DateTime?> getEarliestDateForMetrics(List<String> metricIds) async {
    final database = await _helper.database;
    final dates = <DateTime>[];

    Future<void> addEpochQuery(String sql, {bool millis = true}) async {
      try {
        final row = await database.customSelect(sql).getSingleOrNull();
        final raw = row?.readNullable<int>('earliest');
        if (raw == null || raw <= 0) return;
        final dt = DateTime.fromMillisecondsSinceEpoch(
          millis ? raw : raw * 1000,
          isUtc: true,
        ).toLocal();
        dates.add(_dateOnly(dt));
      } catch (_) {}
    }

    Future<void> addIsoQuery(String sql) async {
      try {
        final row = await database.customSelect(sql).getSingleOrNull();
        final raw = row?.readNullable<String>('earliest');
        if (raw == null || raw.isEmpty) return;
        final dt = DateTime.tryParse(raw);
        if (dt != null) dates.add(_dateOnly(dt));
      } catch (_) {}
    }

    for (final id in metricIds) {
      if (id.startsWith('sleep.')) {
        await addIsoQuery(
          'SELECT MIN(night_date) AS earliest FROM sleep_nightly_analyses',
        );
      } else if (id == 'pulse.hrv') {
        await addEpochQuery(
          'SELECT MIN(start_ms) AS earliest FROM pulse_hrv_samples',
          millis: true,
        );
      } else if (id.startsWith('pulse.')) {
        await addEpochQuery(
          'SELECT MIN(bucket_start_ms) AS earliest FROM pulse_hourly_aggregates',
          millis: true,
        );
      } else if (id.startsWith('nutrition.') ||
          id.startsWith(AnyChartMetricCatalog.micronutrientPrefix)) {
        final d1 = await _helper.getEarliestFoodEntryDate();
        final d2 = await _helper.getEarliestFluidEntryDate();
        final d3 = await _helper.getEarliestMacroEntryDate();
        for (final d in [d1, d2, d3]) {
          if (d != null) dates.add(_dateOnly(d));
        }
      } else if (id.startsWith('body.') ||
          id.startsWith(AnyChartMetricCatalog.measurementPrefix)) {
        final d = await _helper.getEarliestMeasurementDate();
        if (d != null) dates.add(_dateOnly(d));
      } else if (id == 'activity.steps') {
        final repo =
            _stepsRepository ??
            HealthStepsAggregationRepository(dbHelper: _helper);
        final d = await repo.getEarliestAvailableDate();
        if (d != null) dates.add(_dateOnly(d));
      } else if (id.startsWith('training.') ||
          id.startsWith(AnyChartMetricCatalog.exerciseE1rmPrefix) ||
          id.startsWith('activity.cardio_')) {
        await addEpochQuery(
          'SELECT MIN(start_time) AS earliest FROM workout_logs WHERE deleted_at IS NULL AND end_time IS NOT NULL',
          millis: false,
        );
      } else if (id.startsWith('wellbeing.')) {
        await addEpochQuery(
          'SELECT MIN(occurred_at) AS earliest FROM wellbeing_entries WHERE deleted_at IS NULL',
          millis: false,
        );
      } else if (id.startsWith('supplements.') ||
          id.startsWith(AnyChartMetricCatalog.supplementPrefix)) {
        await addEpochQuery(
          'SELECT MIN(taken_at) AS earliest FROM supplement_logs WHERE deleted_at IS NULL',
          millis: false,
        );
      }
    }

    if (dates.isEmpty) return null;
    dates.sort();
    return dates.first;
  }

  /// Fetches daily points for a single [metricId] inside [range].
  Future<AnyChartMetricRawSeries> fetchMetricSeries({
    required String metricId,
    required DateTimeRange range,
    String languageCode = 'en',
  }) async {
    final start = _dateOnly(range.start);
    final end = _dateOnly(range.end);
    final normalizedRange = DateTimeRange(start: start, end: end);

    try {
      if (metricId.startsWith('sleep.')) {
        return await _fetchSleepMetric(metricId, normalizedRange);
      }
      if (metricId.startsWith('pulse.')) {
        return await _fetchPulseMetric(metricId, normalizedRange);
      }
      if (metricId.startsWith('nutrition.')) {
        return await _fetchNutritionMetric(metricId, normalizedRange);
      }
      if (metricId.startsWith(AnyChartMetricCatalog.micronutrientPrefix)) {
        final code = metricId.substring(
          AnyChartMetricCatalog.micronutrientPrefix.length,
        );
        return await _fetchMicronutrientMetric(
          code,
          normalizedRange,
          languageCode: languageCode,
        );
      }
      if (metricId == 'body.weight' || metricId == 'body.weight_trend') {
        return await _fetchWeightMetric(
          normalizedRange,
          smoothedEwma: metricId == 'body.weight_trend',
        );
      }
      if (metricId == 'body.fat_percent') {
        return await _fetchMeasurementMetric('fat_percent', normalizedRange);
      }
      if (metricId.startsWith(AnyChartMetricCatalog.measurementPrefix)) {
        final key = metricId.substring(
          AnyChartMetricCatalog.measurementPrefix.length,
        );
        return await _fetchMeasurementMetric(key, normalizedRange);
      }
      if (metricId == 'activity.steps') {
        return await _fetchStepsMetric(normalizedRange);
      }
      if (metricId.startsWith('activity.cardio_')) {
        return await _fetchCardioMetric(metricId, normalizedRange);
      }
      if (metricId.startsWith('training.')) {
        return await _fetchTrainingMetric(metricId, normalizedRange);
      }
      if (metricId.startsWith(AnyChartMetricCatalog.exerciseE1rmPrefix)) {
        final exerciseId = metricId.substring(
          AnyChartMetricCatalog.exerciseE1rmPrefix.length,
        );
        return await _fetchExerciseE1rmMetric(exerciseId, normalizedRange);
      }
      if (metricId.startsWith('wellbeing.')) {
        return await _fetchWellbeingMetric(metricId, normalizedRange);
      }
      if (metricId == 'supplements.total_logs') {
        return await _fetchSupplementCountMetric(normalizedRange);
      }
      if (metricId.startsWith(AnyChartMetricCatalog.supplementPrefix)) {
        final suppId = metricId.substring(
          AnyChartMetricCatalog.supplementPrefix.length,
        );
        return await _fetchSingleSupplementMetric(suppId, normalizedRange);
      }
    } catch (_) {
      return const AnyChartMetricRawSeries(points: []);
    }
    return const AnyChartMetricRawSeries(points: []);
  }

  // ---------------------------------------------------------------------------
  // Sleep
  // ---------------------------------------------------------------------------

  Future<AnyChartMetricRawSeries> _fetchSleepMetric(
    String metricId,
    DateTimeRange range,
  ) async {
    final database = await _helper.database;
    final repo =
        _sleepRepository ?? DriftSleepQueryRepository(database: database);
    final analyses = await repo.getAnalysesInRange(
      fromInclusive: range.start,
      toInclusive: range.end,
    );
    if (analyses.isEmpty) {
      return const AnyChartMetricRawSeries(points: []);
    }

    if (metricId == 'sleep.deep' ||
        metricId == 'sleep.rem' ||
        metricId == 'sleep.light' ||
        metricId == 'sleep.awake') {
      final targetStage = metricId.split('.').last;
      final sessionIds = [for (final a in analyses) a.sessionId];
      final segments = await SleepCanonicalStageSegmentsDao(
        database,
      ).findBySessionIds(sessionIds);
      final dayBySessionId = {
        for (final a in analyses) a.sessionId: _dateOnly(a.nightDate),
      };
      final minutesByDay = <DateTime, double>{};
      for (final seg in segments) {
        if (seg.stage != targetStage) continue;
        final day = dayBySessionId[seg.sessionId];
        if (day == null) continue;
        final mins = seg.endedAt.difference(seg.startedAt).inSeconds / 60.0;
        if (mins <= 0) continue;
        minutesByDay.update(day, (v) => v + mins, ifAbsent: () => mins);
      }
      // For awake, fall back to nightly analysis wake minutes if stage rows
      // aren't present.
      if (targetStage == 'awake' && minutesByDay.isEmpty) {
        for (final a in analyses) {
          if (a.interruptionsWakeMinutes != null) {
            minutesByDay[_dateOnly(a.nightDate)] = a.interruptionsWakeMinutes!
                .toDouble();
          }
        }
      }
      return AnyChartMetricRawSeries(
        points: _sortedPoints(minutesByDay),
      );
    }

    final points = <DailyValuePoint>[];
    for (final a in analyses) {
      final day = _dateOnly(a.nightDate);
      final double? value = switch (metricId) {
        'sleep.score' => a.score,
        'sleep.duration' =>
          a.totalSleepMinutes == null ? null : a.totalSleepMinutes! / 60.0,
        'sleep.efficiency' => _resolveSleepEfficiency(a),
        'sleep.regularity' => a.regularitySri,
        'sleep.interruptions' => a.interruptionsCount?.toDouble(),
        'sleep.resting_hr' => a.restingHeartRateBpm,
        _ => null,
      };
      if (value != null && value.isFinite) {
        points.add(DailyValuePoint(day: day, value: value));
      }
    }
    points.sort((a, b) => a.day.compareTo(b.day));
    return AnyChartMetricRawSeries(points: points);
  }

  static double? _resolveSleepEfficiency(NightlySleepAnalysis analysis) {
    final direct = analysis.sleepEfficiencyPct;
    if (direct != null && direct.isFinite && direct > 0) return direct;
    final sleepMins = analysis.totalSleepMinutes;
    final start = analysis.sessionStartAtUtc;
    final end = analysis.sessionEndAtUtc;
    if (sleepMins == null || sleepMins <= 0 || start == null || end == null) {
      return null;
    }
    final tibMins = end.difference(start).inSeconds / 60.0;
    if (tibMins <= 0) return null;
    return ((sleepMins / tibMins) * 100.0).clamp(0.0, 100.0);
  }

  // ---------------------------------------------------------------------------
  // Pulse & HRV
  // ---------------------------------------------------------------------------

  Future<AnyChartMetricRawSeries> _fetchPulseMetric(
    String metricId,
    DateTimeRange range,
  ) async {
    final database = await _helper.database;
    final startUtc = DateTime(
      range.start.year,
      range.start.month,
      range.start.day,
    ).toUtc();
    final endUtc = DateTime(
      range.end.year,
      range.end.month,
      range.end.day + 1,
    ).toUtc();

    if (metricId == 'pulse.hrv') {
      final byDay = <DateTime, List<double>>{};
      try {
        final hrvRepo =
            _hrvRepository ?? HealthHrvRepository(database: database);
        final summary = await hrvRepo.getSummary(
          fromUtc: startUtc,
          toUtc: endUtc,
        );
        for (final s in summary.samples) {
          final local = s.startUtc.toLocal();
          byDay.putIfAbsent(_dateOnly(local), () => []).add(s.sdnnMs);
        }
      } catch (_) {}

      // Fall back to cached/seeded SQLite HRV samples when HealthKit has none
      // (e.g., simulator developer sample data or offline platforms).
      if (byDay.isEmpty) {
        try {
          final rows = await database
              .customSelect(
                '''
                SELECT start_ms, sdnn_ms
                FROM pulse_hrv_samples
                WHERE start_ms >= ? AND start_ms < ?
                ORDER BY start_ms ASC
                ''',
                variables: [
                  drift.Variable<int>(startUtc.millisecondsSinceEpoch),
                  drift.Variable<int>(endUtc.millisecondsSinceEpoch),
                ],
              )
              .get();
          for (final row in rows) {
            final ms = row.read<int>('start_ms');
            final sdnn = row.read<double>('sdnn_ms');
            if (!sdnn.isFinite || sdnn <= 0) continue;
            final local = DateTime.fromMillisecondsSinceEpoch(
              ms,
              isUtc: true,
            ).toLocal();
            byDay.putIfAbsent(_dateOnly(local), () => []).add(sdnn);
          }
        } catch (_) {}
      }

      return AnyChartMetricRawSeries(
        points: _sortedMeanPoints(byDay),
      );
    }

    if (metricId == 'pulse.resting') {
      final byDay = <DateTime, double>{};
      // 1. Live HealthKit/HealthConnect resting HR samples when available.
      try {
        final rows = await _restingHeartRateDataSource
            .readRestingHeartRateSamples(fromUtc: startUtc, toUtc: endUtc);
        final latestTimestamp = <DateTime, DateTime>{};
        for (final row in rows) {
          if (!row.bpm.isFinite || row.bpm <= 0) continue;
          final day = _dateOnly(row.sampledAtUtc.toLocal());
          final prevTs = latestTimestamp[day];
          if (prevTs == null || row.sampledAtUtc.isAfter(prevTs)) {
            latestTimestamp[day] = row.sampledAtUtc;
            byDay[day] = row.bpm;
          }
        }
      } catch (_) {}

      // 2. Fill missing days from sleep resting HR (derived from overnight HR).
      try {
        final sleepRepo =
            _sleepRepository ?? DriftSleepQueryRepository(database: database);
        final sleepRows = await sleepRepo.getAnalysesInRange(
          fromInclusive: range.start,
          toInclusive: range.end,
        );
        for (final s in sleepRows) {
          final rhr = s.restingHeartRateBpm;
          if (rhr == null || !rhr.isFinite || rhr <= 0) continue;
          byDay.putIfAbsent(_dateOnly(s.nightDate), () => rhr);
        }
      } catch (_) {}

      // 3. Fill remaining days from quietest overnight hourly pulse buckets.
      final buckets = await _readPulseBucketsSafe(database, startUtc, endUtc);
      final bucketMinsByDay = <DateTime, List<double>>{};
      for (final b in buckets) {
        if (b.sampleCount <= 0) continue;
        final local = b.bucketStartUtc.toLocal();
        final day = _dateOnly(local);
        if (byDay.containsKey(day)) continue;
        bucketMinsByDay.putIfAbsent(day, () => []).add(b.averageBpm);
      }
      for (final entry in bucketMinsByDay.entries) {
        final sorted = List<double>.from(entry.value)..sort();
        // Take the lowest quartile mean as a clean resting estimate.
        final takeCount = math.max(1, (sorted.length * 0.25).ceil());
        final slice = sorted.take(takeCount);
        byDay[entry.key] = slice.reduce((a, b) => a + b) / takeCount;
      }

      return AnyChartMetricRawSeries(points: _sortedPoints(byDay));
    }

    // pulse.avg / pulse.min / pulse.max from hourly aggregates.
    final buckets = await _readPulseBucketsSafe(database, startUtc, endUtc);
    final sumByDay = <DateTime, double>{};
    final countByDay = <DateTime, int>{};
    final minByDay = <DateTime, double>{};
    final maxByDay = <DateTime, double>{};

    for (final b in buckets) {
      if (b.sampleCount <= 0) continue;
      final day = _dateOnly(b.bucketStartUtc.toLocal());
      sumByDay.update(day, (v) => v + b.sumBpm, ifAbsent: () => b.sumBpm);
      countByDay.update(
        day,
        (v) => v + b.sampleCount,
        ifAbsent: () => b.sampleCount,
      );
      minByDay.update(
        day,
        (v) => math.min(v, b.minBpm),
        ifAbsent: () => b.minBpm,
      );
      maxByDay.update(
        day,
        (v) => math.max(v, b.maxBpm),
        ifAbsent: () => b.maxBpm,
      );
    }

    final result = <DateTime, double>{};
    for (final day in countByDay.keys) {
      final value = switch (metricId) {
        'pulse.avg' => sumByDay[day]! / countByDay[day]!,
        'pulse.min' => minByDay[day]!,
        'pulse.max' => maxByDay[day]!,
        _ => 0.0,
      };
      if (value.isFinite && value > 0) {
        result[day] = value;
      }
    }
    return AnyChartMetricRawSeries(points: _sortedPoints(result));
  }

  Future<List<PulseAggregateBucket>> _readPulseBucketsSafe(
    db.AppDatabase database,
    DateTime startUtc,
    DateTime endUtc,
  ) async {
    try {
      return await PulseAggregateStore(database).readBuckets(
        PulseAnalysisWindow(startUtc: startUtc, endUtc: endUtc),
      );
    } catch (_) {
      return const [];
    }
  }

  // ---------------------------------------------------------------------------
  // Nutrition, Hydration, Caffeine & BLS Micronutrients
  // ---------------------------------------------------------------------------

  Future<AnyChartMetricRawSeries> _fetchNutritionMetric(
    String metricId,
    DateTimeRange range,
  ) async {
    final start = range.start;
    final endOfDay = DateTime(
      range.end.year,
      range.end.month,
      range.end.day,
      23,
      59,
      59,
    );

    if (metricId == 'nutrition.water') {
      final fluids = await _helper.getFluidEntriesForDateRange(start, endOfDay);
      final totals = <DateTime, double>{};
      for (final f in fluids) {
        final day = _dateOnly(f.timestamp);
        totals.update(
          day,
          (v) => v + f.quantityInMl,
          ifAbsent: () => f.quantityInMl.toDouble(),
        );
      }
      return AnyChartMetricRawSeries(points: _sortedPoints(totals));
    }

    if (metricId == 'nutrition.caffeine') {
      return _fetchCaffeineMetric(start, endOfDay);
    }

    final results = await Future.wait<dynamic>([
      _helper.getEntriesForDateRange(start, endOfDay),
      _helper.getFluidEntriesForDateRange(start, endOfDay),
      _helper.getMacroEntriesForDateRange(start, endOfDay),
      _helper.getIncompleteNutritionDays(start, endOfDay),
    ]);
    final foodEntries = results[0] as List<FoodEntry>;
    final fluidEntries = results[1] as List<FluidEntry>;
    final macroEntries = results[2] as List<MacroEntry>;
    final incompleteDays = results[3] as Set<DateTime>;

    final barcodes = foodEntries
        .where((e) => e.archiveLocalId == null)
        .map((e) => e.barcode)
        .toSet()
        .toList(growable: false);
    final archiveIds = foodEntries
        .map((e) => e.archiveLocalId)
        .whereType<int>()
        .toSet()
        .toList(growable: false);
    final productList = barcodes.isEmpty
        ? const <FoodItem>[]
        : await _products.getProductsByBarcodes(barcodes);
    final productsByBarcode = <String, FoodItem>{
      for (final item in productList) item.barcode: item,
    };
    final productsByArchiveId = archiveIds.isEmpty
        ? const <int, FoodItem>{}
        : await _products.getProductsByArchiveIds(archiveIds);

    final dailyTotals = <DateTime, double>{};
    final trackedDays = <DateTime>{};
    final fluidFoodSignatures = <int, List<int>>{};

    void addValue(DateTime day, double value) {
      trackedDays.add(day);
      if (!value.isFinite) return;
      dailyTotals.update(day, (v) => v + value, ifAbsent: () => value);
    }

    for (final entry in foodEntries) {
      final item = entry.archiveLocalId != null
          ? productsByArchiveId[entry.archiveLocalId!]
          : productsByBarcode[entry.barcode];
      if (item == null) continue;

      if (item.isFluid || (item.isLiquid ?? false)) {
        fluidFoodSignatures
            .putIfAbsent(entry.quantityInGrams, () => [])
            .add(entry.timestamp.millisecondsSinceEpoch);
      }

      final day = _dateOnly(entry.timestamp);
      final ratio = entry.quantityInGrams / 100.0;
      final value = switch (metricId) {
        'nutrition.calories' || 'nutrition.calorie_delta' =>
          item.calories * ratio,
        'nutrition.protein' => item.protein * ratio,
        'nutrition.carbs' => item.carbs * ratio,
        'nutrition.fat' => item.fat * ratio,
        'nutrition.sugar' => (item.sugar ?? 0.0) * ratio,
        'nutrition.fiber' => (item.fiber ?? 0.0) * ratio,
        'nutrition.salt' => (item.salt ?? 0.0) * ratio,
        _ => 0.0,
      };
      addValue(day, value);
    }

    for (final entry in macroEntries) {
      final day = _dateOnly(entry.timestamp);
      final value = switch (metricId) {
        'nutrition.calories' || 'nutrition.calorie_delta' =>
          entry.totalCalories,
        'nutrition.protein' => entry.totalProtein,
        'nutrition.carbs' => entry.totalCarbs,
        'nutrition.fat' => entry.totalFat,
        'nutrition.sugar' => entry.totalSugar ?? 0.0,
        'nutrition.fiber' => entry.totalFiber ?? 0.0,
        'nutrition.salt' => entry.totalSalt ?? 0.0,
        _ => 0.0,
      };
      addValue(day, value);
    }

    for (final entry in fluidEntries) {
      if (entry.linkedFoodEntryId != null || entry.linkedMacroEntryId != null) {
        continue;
      }
      var isDuplicate = false;
      final matching = fluidFoodSignatures[entry.quantityInMl];
      if (matching != null) {
        final ms = entry.timestamp.millisecondsSinceEpoch;
        for (final candidate in matching) {
          if ((ms - candidate).abs() < 2000) {
            isDuplicate = true;
            break;
          }
        }
      }
      if (isDuplicate) continue;

      final day = _dateOnly(entry.timestamp);
      final factor = entry.quantityInMl / 100.0;
      final double value = switch (metricId) {
        'nutrition.calories' || 'nutrition.calorie_delta' =>
          (entry.kcal ?? 0).toDouble(),
        'nutrition.carbs' => (entry.carbsPer100ml ?? 0.0) * factor,
        'nutrition.sugar' => (entry.sugarPer100ml ?? 0.0) * factor,
        _ => 0.0,
      };
      if (value > 0) {
        addValue(day, value);
      }
    }

    if (metricId == 'nutrition.calorie_delta') {
      final database = await _helper.database;
      final goals =
          await (database.select(database.dailyGoalsHistory)
                ..where((t) => t.deletedAt.isNull())
                ..orderBy([(t) => drift.OrderingTerm.asc(t.createdAt)]))
              .get();
      final settings = await database.select(database.appSettings).get();
      final fallbackTarget = settings.isNotEmpty
          ? settings.first.targetCalories
          : 2500;

      final deltaMap = <DateTime, double>{};
      for (final day in trackedDays) {
        final intake = dailyTotals[day] ?? 0.0;
        if (intake <= 0) continue;
        final target = _resolveCalorieTarget(day, goals, fallbackTarget);
        deltaMap[day] = intake - target;
      }
      return AnyChartMetricRawSeries(
        points: _sortedPoints(deltaMap),
        incompleteNutritionDays: incompleteDays,
      );
    }

    return AnyChartMetricRawSeries(
      points: _sortedPoints(dailyTotals),
      incompleteNutritionDays: incompleteDays,
    );
  }

  Future<AnyChartMetricRawSeries> _fetchCaffeineMetric(
    DateTime start,
    DateTime endOfDay,
  ) async {
    final database = await _helper.database;
    final totals = <DateTime, double>{};

    // 1. Macro entries carrying caffeine directly.
    final macroEntries = await _helper.getMacroEntriesForDateRange(
      start,
      endOfDay,
    );
    for (final entry in macroEntries) {
      final caff = entry.totalCaffeine ?? 0.0;
      if (caff <= 0) continue;
      final day = _dateOnly(entry.timestamp);
      totals.update(day, (v) => v + caff, ifAbsent: () => caff);
    }

    // 2. Supplement logs for the caffeine supplement (includes auto-linked
    // coffee/energy drinks logged in Diary).
    final linkedFluidIds = <String>{};
    final suppRows = await database
        .customSelect(
          '''
          SELECT sl.taken_at, sl.amount, COALESCE(sl.unit, s.unit) AS unit,
                 sl.source_fluid_log_id
          FROM supplement_logs sl
          JOIN supplements s ON s.id = sl.supplement_id
          WHERE sl.deleted_at IS NULL
            AND s.deleted_at IS NULL
            AND (s.code = 'caffeine' OR LOWER(s.name) IN ('caffeine', 'koffein'))
            AND sl.taken_at >= ? AND sl.taken_at <= ?
          ''',
          variables: [
            drift.Variable<int>(start.millisecondsSinceEpoch ~/ 1000),
            drift.Variable<int>(endOfDay.millisecondsSinceEpoch ~/ 1000),
          ],
        )
        .get();
    for (final row in suppRows) {
      final sec = row.read<int>('taken_at');
      final amount = row.read<double>('amount');
      final unit = normalizeSupplementUnit(row.readNullable<String>('unit'));
      final sourceFluid = row.readNullable<String>('source_fluid_log_id');
      if (sourceFluid != null) linkedFluidIds.add(sourceFluid);
      if (!compatibleSupplementUnits(unit, 'mg')) continue;
      final mg = convert(amount, unit, 'mg');
      if (mg <= 0) continue;
      final day = _dateOnly(DateTime.fromMillisecondsSinceEpoch(sec * 1000));
      totals.update(day, (v) => v + mg, ifAbsent: () => mg);
    }

    // 3. Unlinked fluid entries that carry caffeinePer100ml directly.
    final fluidRows =
        await (database.select(database.fluidLogs)..where(
              (t) =>
                  t.deletedAt.isNull() &
                  t.consumedAt.isBiggerOrEqualValue(start) &
                  t.consumedAt.isSmallerOrEqualValue(endOfDay) &
                  t.caffeinePer100ml.isNotNull(),
            ))
            .get();
    for (final row in fluidRows) {
      if (linkedFluidIds.contains(row.id)) continue;
      final mg = (row.caffeinePer100ml ?? 0.0) * (row.amountMl / 100.0);
      if (mg <= 0) continue;
      final day = _dateOnly(row.consumedAt);
      totals.update(day, (v) => v + mg, ifAbsent: () => mg);
    }

    return AnyChartMetricRawSeries(points: _sortedPoints(totals));
  }

  Future<AnyChartMetricRawSeries> _fetchMicronutrientMetric(
    String nutrientCode,
    DateTimeRange range, {
    required String languageCode,
  }) async {
    final installed = await BlsFoodCatalogRefreshService.instance.isInstalled();
    if (!installed) return const AnyChartMetricRawSeries(points: []);

    final start = range.start;
    final endOfDay = DateTime(
      range.end.year,
      range.end.month,
      range.end.day,
      23,
      59,
      59,
    );
    final (foodEntries, incompleteDays) = await (
      _helper.getEntriesForDateRange(start, endOfDay),
      _helper.getIncompleteNutritionDays(
        start,
        DateTime(range.end.year, range.end.month, range.end.day + 1),
      ),
    ).wait;

    final blsEntries = foodEntries
        .where((e) => e.barcode.startsWith('bls:') && e.quantityInGrams > 0)
        .toList(growable: false);
    if (blsEntries.isEmpty) {
      return AnyChartMetricRawSeries(
        points: const [],
        incompleteNutritionDays: incompleteDays,
      );
    }

    final facts = await const BlsNutrientRepository().getFactsForBarcodes(
      blsEntries.map((e) => e.barcode),
      languageCode,
    );
    final valuePer100ByBarcode = <String, double>{};
    for (final f in facts) {
      if (f.code == nutrientCode && f.value != null && f.value!.isFinite) {
        valuePer100ByBarcode[f.barcode] = f.value!;
      }
    }

    final totals = <DateTime, double>{};
    for (final entry in blsEntries) {
      final per100 = valuePer100ByBarcode[entry.barcode];
      if (per100 == null) continue;
      final day = _dateOnly(entry.timestamp);
      final amount = per100 * entry.quantityInGrams / 100.0;
      totals.update(day, (v) => v + amount, ifAbsent: () => amount);
    }

    return AnyChartMetricRawSeries(
      points: _sortedPoints(totals),
      incompleteNutritionDays: incompleteDays,
    );
  }

  int _resolveCalorieTarget(
    DateTime day,
    List<db.DailyGoalsHistoryData> history,
    int fallback,
  ) {
    final endOfDay = DateTime(day.year, day.month, day.day, 23, 59, 59);
    int? matched;
    for (final row in history) {
      if (!row.createdAt.isAfter(endOfDay)) {
        matched = row.targetCalories;
      } else {
        break;
      }
    }
    return matched ?? fallback;
  }

  // ---------------------------------------------------------------------------
  // Body Measurements
  // ---------------------------------------------------------------------------

  Future<AnyChartMetricRawSeries> _fetchWeightMetric(
    DateTimeRange range, {
    required bool smoothedEwma,
  }) async {
    final fetchRange = smoothedEwma
        ? DateTimeRange(
            start: range.start.calendarDayOffset(-14),
            end: DateTime(
              range.end.year,
              range.end.month,
              range.end.day,
              23,
              59,
              59,
            ),
          )
        : DateTimeRange(
            start: range.start,
            end: DateTime(
              range.end.year,
              range.end.month,
              range.end.day,
              23,
              59,
              59,
            ),
          );
    final points = await _helper.getChartDataForTypeAndRange(
      'weight',
      fetchRange,
    );
    final byDay = <DateTime, double>{};
    for (final p in points) {
      if (!p.value.isFinite || p.value <= 0) continue;
      byDay[_dateOnly(p.date)] = p.value;
    }
    final daily = _sortedPoints(byDay);
    if (!smoothedEwma) {
      return AnyChartMetricRawSeries(points: daily);
    }
    final smoothed = WeightSmoothingUtil.calculateEwmaDailyPoints(daily);
    return AnyChartMetricRawSeries(points: smoothed);
  }

  Future<AnyChartMetricRawSeries> _fetchMeasurementMetric(
    String typeKey,
    DateTimeRange range,
  ) async {
    final fetchRange = DateTimeRange(
      start: range.start,
      end: DateTime(range.end.year, range.end.month, range.end.day, 23, 59, 59),
    );
    final points = await _helper.getChartDataForTypeAndRange(
      typeKey,
      fetchRange,
    );
    final byDay = <DateTime, double>{};
    for (final p in points) {
      if (!p.value.isFinite || p.value <= 0) continue;
      byDay[_dateOnly(p.date)] = p.value;
    }
    return AnyChartMetricRawSeries(points: _sortedPoints(byDay));
  }

  // ---------------------------------------------------------------------------
  // Steps & Cardio
  // ---------------------------------------------------------------------------

  Future<AnyChartMetricRawSeries> _fetchStepsMetric(DateTimeRange range) async {
    final repo =
        _stepsRepository ??
        HealthStepsAggregationRepository(dbHelper: _helper);
    final daysBack =
        DateTime.utc(range.end.year, range.end.month, range.end.day)
            .difference(
              DateTime.utc(
                range.start.year,
                range.start.month,
                range.start.day,
              ),
            )
            .inDays +
        1;
    final agg = await repo.getRangeAggregation(
      endDate: range.end,
      daysBack: math.max(1, daysBack),
    );
    return AnyChartMetricRawSeries(
      points: [
        for (final bucket in agg.dailyTotals)
          if (bucket.steps > 0)
            DailyValuePoint(
              day: _dateOnly(bucket.start),
              value: bucket.steps.toDouble(),
            ),
      ],
    );
  }

  Future<AnyChartMetricRawSeries> _fetchCardioMetric(
    String metricId,
    DateTimeRange range,
  ) async {
    final database = await _helper.database;
    final start = range.start;
    final endOfDay = DateTime(
      range.end.year,
      range.end.month,
      range.end.day,
      23,
      59,
      59,
    );
    final rows = await database
        .customSelect(
          '''
          SELECT wl.start_time, ca.duration_seconds, ca.distance, ca.kcal
          FROM cardio_activities ca
          JOIN workout_logs wl ON wl.id = ca.workout_log_id
          WHERE ca.deleted_at IS NULL
            AND wl.deleted_at IS NULL
            AND wl.start_time >= ? AND wl.start_time <= ?
          ''',
          variables: [
            drift.Variable<int>(start.millisecondsSinceEpoch ~/ 1000),
            drift.Variable<int>(endOfDay.millisecondsSinceEpoch ~/ 1000),
          ],
        )
        .get();

    final totals = <DateTime, double>{};
    for (final row in rows) {
      final startSec = row.read<int>('start_time');
      final day = _dateOnly(DateTime.fromMillisecondsSinceEpoch(startSec * 1000));
      final double val = switch (metricId) {
        'activity.cardio_duration' =>
          (row.readNullable<int>('duration_seconds') ?? 0) / 60.0,
        'activity.cardio_distance' => row.readNullable<double>('distance') ?? 0,
        'activity.cardio_calories' =>
          (row.readNullable<int>('kcal') ?? 0).toDouble(),
        _ => 0.0,
      };
      if (val <= 0) continue;
      totals.update(day, (v) => v + val, ifAbsent: () => val);
    }
    return AnyChartMetricRawSeries(points: _sortedPoints(totals));
  }

  // ---------------------------------------------------------------------------
  // Training & Per-Exercise e1RM
  // ---------------------------------------------------------------------------

  Future<AnyChartMetricRawSeries> _fetchTrainingMetric(
    String metricId,
    DateTimeRange range,
  ) async {
    final database = await _helper.database;
    final start = range.start;
    final endOfDay = DateTime(
      range.end.year,
      range.end.month,
      range.end.day,
      23,
      59,
      59,
    );

    final workouts =
        await (database.select(database.workoutLogs)..where(
              (t) =>
                  t.deletedAt.isNull() &
                  t.endTime.isNotNull() &
                  t.startTime.isBiggerOrEqualValue(start) &
                  t.startTime.isSmallerOrEqualValue(endOfDay),
            ))
            .get();

    if (workouts.isEmpty) {
      return const AnyChartMetricRawSeries(points: []);
    }

    if (metricId == 'training.workouts') {
      final counts = <DateTime, double>{};
      for (final w in workouts) {
        final day = _dateOnly(w.startTime);
        counts.update(day, (v) => v + 1, ifAbsent: () => 1);
      }
      return AnyChartMetricRawSeries(points: _sortedPoints(counts));
    }

    if (metricId == 'training.duration') {
      final minutes = <DateTime, double>{};
      for (final w in workouts) {
        final mins = w.endTime!.difference(w.startTime).inSeconds / 60.0;
        if (mins <= 0) continue;
        final day = _dateOnly(w.startTime);
        minutes.update(day, (v) => v + mins, ifAbsent: () => mins);
      }
      return AnyChartMetricRawSeries(points: _sortedPoints(minutes));
    }

    final workoutDayById = {
      for (final w in workouts) w.id: _dateOnly(w.startTime),
    };
    final sets =
        await (database.select(database.setLogs)..where(
              (t) =>
                  t.deletedAt.isNull() &
                  t.isCompleted.equals(true) &
                  t.workoutLogId.isIn(workoutDayById.keys),
            ))
            .get();

    if (metricId == 'training.avg_rpe' || metricId == 'training.avg_rir') {
      final valuesByDay = <DateTime, List<double>>{};
      for (final s in sets) {
        if (_isWarmupSet(s.setType)) continue;
        final day = workoutDayById[s.workoutLogId];
        if (day == null) continue;
        final val = metricId == 'training.avg_rpe'
            ? s.rpe
            : s.rir?.toDouble();
        if (val == null || !val.isFinite) continue;
        valuesByDay.putIfAbsent(day, () => []).add(val);
      }
      return AnyChartMetricRawSeries(points: _sortedMeanPoints(valuesByDay));
    }

    if (metricId == 'training.max_e1rm') {
      final maxByDay = <DateTime, double>{};
      for (final s in sets) {
        if (_isWarmupSet(s.setType)) continue;
        final day = workoutDayById[s.workoutLogId];
        if (day == null) continue;
        final e1rm = _computeE1rm(s.weight, s.reps);
        if (e1rm == null) continue;
        maxByDay.update(day, (v) => math.max(v, e1rm), ifAbsent: () => e1rm);
      }
      return AnyChartMetricRawSeries(points: _sortedPoints(maxByDay));
    }

    // volume / sets / reps
    final totals = <DateTime, double>{};
    for (final s in sets) {
      if (_isWarmupSet(s.setType)) continue;
      final day = workoutDayById[s.workoutLogId];
      if (day == null) continue;
      final double add = switch (metricId) {
        'training.volume' => (s.weight ?? 0.0) * (s.reps ?? 0),
        'training.sets' => 1.0,
        'training.reps' => (s.reps ?? 0).toDouble(),
        _ => 0.0,
      };
      if (add <= 0) continue;
      totals.update(day, (v) => v + add, ifAbsent: () => add);
    }
    return AnyChartMetricRawSeries(points: _sortedPoints(totals));
  }

  Future<AnyChartMetricRawSeries> _fetchExerciseE1rmMetric(
    String exerciseId,
    DateTimeRange range,
  ) async {
    final database = await _helper.database;
    final start = range.start;
    final endOfDay = DateTime(
      range.end.year,
      range.end.month,
      range.end.day,
      23,
      59,
      59,
    );

    final rows = await database
        .customSelect(
          '''
          SELECT wl.start_time, sl.weight, sl.reps, sl.set_type
          FROM set_logs sl
          JOIN workout_logs wl ON wl.id = sl.workout_log_id
          WHERE sl.deleted_at IS NULL
            AND wl.deleted_at IS NULL
            AND wl.end_time IS NOT NULL
            AND sl.is_completed = 1
            AND sl.exercise_id = ?
            AND wl.start_time >= ? AND wl.start_time <= ?
          ''',
          variables: [
            drift.Variable<String>(exerciseId),
            drift.Variable<int>(start.millisecondsSinceEpoch ~/ 1000),
            drift.Variable<int>(endOfDay.millisecondsSinceEpoch ~/ 1000),
          ],
        )
        .get();

    final bestByDay = <DateTime, double>{};
    for (final row in rows) {
      if (_isWarmupSet(row.readNullable<String>('set_type'))) {
        continue;
      }
      final e1rm = _computeE1rm(
        row.readNullable<double>('weight'),
        row.readNullable<int>('reps'),
      );
      if (e1rm == null) continue;
      final startSec = row.read<int>('start_time');
      final day = _dateOnly(DateTime.fromMillisecondsSinceEpoch(startSec * 1000));
      bestByDay.update(day, (v) => math.max(v, e1rm), ifAbsent: () => e1rm);
    }
    return AnyChartMetricRawSeries(points: _sortedPoints(bestByDay));
  }

  static bool _isWarmupSet(String? setType) =>
      setType != null && setType.trim().toLowerCase() == 'warmup';

  static double? _computeE1rm(double? weight, int? reps) {
    if (weight == null || reps == null) return null;
    if (!weight.isFinite || weight <= 0 || reps <= 0 || reps > 20) return null;
    if (reps == 1) return weight;
    return weight * (1.0 + reps / 30.0);
  }

  // ---------------------------------------------------------------------------
  // Wellbeing
  // ---------------------------------------------------------------------------

  Future<AnyChartMetricRawSeries> _fetchWellbeingMetric(
    String metricId,
    DateTimeRange range,
  ) async {
    final database = await _helper.database;
    final start = range.start;
    final endOfDay = DateTime(
      range.end.year,
      range.end.month,
      range.end.day,
      23,
      59,
      59,
    );

    final targetKind = switch (metricId) {
      'wellbeing.energy' => 'energy',
      'wellbeing.sleep_feeling' => 'sleep',
      'wellbeing.hunger' => 'hunger',
      'wellbeing.satiety' => 'satiety',
      'wellbeing.complaints_count' ||
      'wellbeing.complaint_severity' => 'complaint',
      'wellbeing.bowel_count' => 'bowel',
      _ => null,
    };
    if (targetKind == null) {
      return const AnyChartMetricRawSeries(points: []);
    }

    final rows =
        await (database.select(database.wellbeingEntries)..where(
              (t) =>
                  t.deletedAt.isNull() &
                  t.kind.equals(targetKind) &
                  t.occurredAt.isBiggerOrEqualValue(start) &
                  t.occurredAt.isSmallerOrEqualValue(endOfDay),
            ))
            .get();

    if (metricId == 'wellbeing.complaints_count' ||
        metricId == 'wellbeing.bowel_count') {
      final counts = <DateTime, double>{};
      for (final r in rows) {
        final day = _dateOnly(r.occurredAt);
        counts.update(day, (v) => v + 1, ifAbsent: () => 1);
      }
      return AnyChartMetricRawSeries(points: _sortedPoints(counts));
    }

    final valuesByDay = <DateTime, List<double>>{};
    for (final r in rows) {
      final int? raw = metricId == 'wellbeing.complaint_severity'
          ? r.severity
          : r.value;
      if (raw == null || raw <= 0) continue;
      final day = _dateOnly(r.occurredAt);
      valuesByDay.putIfAbsent(day, () => []).add(raw.toDouble());
    }
    return AnyChartMetricRawSeries(points: _sortedMeanPoints(valuesByDay));
  }

  // ---------------------------------------------------------------------------
  // Supplements
  // ---------------------------------------------------------------------------

  Future<AnyChartMetricRawSeries> _fetchSupplementCountMetric(
    DateTimeRange range,
  ) async {
    final database = await _helper.database;
    final endOfDay = DateTime(
      range.end.year,
      range.end.month,
      range.end.day,
      23,
      59,
      59,
    );
    final rows =
        await (database.select(database.supplementLogs)..where(
              (t) =>
                  t.deletedAt.isNull() &
                  t.takenAt.isBiggerOrEqualValue(range.start) &
                  t.takenAt.isSmallerOrEqualValue(endOfDay),
            ))
            .get();
    final counts = <DateTime, double>{};
    for (final r in rows) {
      final day = _dateOnly(r.takenAt);
      counts.update(day, (v) => v + 1, ifAbsent: () => 1);
    }
    return AnyChartMetricRawSeries(points: _sortedPoints(counts));
  }

  Future<AnyChartMetricRawSeries> _fetchSingleSupplementMetric(
    String supplementId,
    DateTimeRange range,
  ) async {
    final database = await _helper.database;
    final supplement = await (database.select(
      database.supplements,
    )..where((t) => t.id.equals(supplementId))).getSingleOrNull();
    if (supplement == null) return const AnyChartMetricRawSeries(points: []);

    final endOfDay = DateTime(
      range.end.year,
      range.end.month,
      range.end.day,
      23,
      59,
      59,
    );
    final rows =
        await (database.select(database.supplementLogs)..where(
              (t) =>
                  t.deletedAt.isNull() &
                  t.supplementId.equals(supplementId) &
                  t.takenAt.isBiggerOrEqualValue(range.start) &
                  t.takenAt.isSmallerOrEqualValue(endOfDay),
            ))
            .get();

    final targetUnit = normalizeSupplementUnit(supplement.unit);
    final totals = <DateTime, double>{};
    for (final r in rows) {
      final logUnit = normalizeSupplementUnit(r.unit ?? supplement.unit);
      final double converted = compatibleSupplementUnits(logUnit, targetUnit)
          ? convert(r.amount, logUnit, targetUnit)
          : r.amount;
      if (!converted.isFinite || converted <= 0) continue;
      final day = _dateOnly(r.takenAt);
      totals.update(day, (v) => v + converted, ifAbsent: () => converted);
    }
    return AnyChartMetricRawSeries(points: _sortedPoints(totals));
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

  static List<DailyValuePoint> _sortedPoints(Map<DateTime, double> byDay) {
    final keys = byDay.keys.toList()..sort();
    return [for (final k in keys) DailyValuePoint(day: k, value: byDay[k]!)];
  }

  static List<DailyValuePoint> _sortedMeanPoints(
    Map<DateTime, List<double>> byDay,
  ) {
    final keys = byDay.keys.toList()..sort();
    return [
      for (final k in keys)
        DailyValuePoint(
          day: k,
          value: byDay[k]!.reduce((a, b) => a + b) / byDay[k]!.length,
        ),
    ];
  }
}
