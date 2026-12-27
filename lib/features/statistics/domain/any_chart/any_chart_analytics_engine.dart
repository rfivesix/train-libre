import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../util/weight_smoothing_util.dart';
import '../body_nutrition_analytics_models.dart';
import 'any_chart_models.dart';

/// Pure statistical & transformation engine for Any-Chart comparisons.
///
/// Handles daily cleaning, incomplete-nutrition filtering, smoothing,
/// series statistics, lag-aware pairing, Pearson correlation, OLS trendlines,
/// and smart series render-style resolution.
class AnyChartAnalyticsEngine {
  const AnyChartAnalyticsEngine._();

  static const int minOverlapForCorrelation = 7;
  static const int minOverlapForSplitInsight = 8;
  static const int maxRawBarsBeforeBucketing = 75;

  /// Builds a complete [AnyChartComparisonResult] from raw daily points.
  static AnyChartComparisonResult buildComparison({
    required DateTimeRange range,
    required AnyChartMetricDescriptor primaryDescriptor,
    required List<DailyValuePoint> primaryRawPoints,
    Set<DateTime> primaryIncompleteDays = const {},
    AnyChartMetricDescriptor? secondaryDescriptor,
    List<DailyValuePoint> secondaryRawPoints = const [],
    Set<DateTime> secondaryIncompleteDays = const {},
    bool smoothingEnabled = false,
    int secondaryLagDays = 0,
  }) {
    final normalizedRange = DateTimeRange(
      start: _dateOnly(range.start),
      end: _dateOnly(range.end),
    );
    final safeLag = secondaryLagDays.clamp(-2, 2);

    final primarySeries = _buildSeries(
      range: normalizedRange,
      descriptor: primaryDescriptor,
      points: primaryRawPoints,
      incompleteDays: primaryIncompleteDays,
      smoothingEnabled: smoothingEnabled,
    );

    final secondaryRange = DateTimeRange(
      start: DateTime(
        normalizedRange.start.year,
        normalizedRange.start.month,
        normalizedRange.start.day + safeLag,
      ),
      end: DateTime(
        normalizedRange.end.year,
        normalizedRange.end.month,
        normalizedRange.end.day + safeLag,
      ),
    );

    final secondarySeries = secondaryDescriptor == null
        ? null
        : _buildSeries(
            range: secondaryRange,
            descriptor: secondaryDescriptor,
            points: secondaryRawPoints,
            incompleteDays: secondaryIncompleteDays,
            smoothingEnabled: smoothingEnabled,
          );

    // Overlapping smoothing windows change the relationship between days.
    final correlation = secondarySeries == null || smoothingEnabled
        ? null
        : computeCorrelation(
            primary: primarySeries.rawPoints,
            secondary: secondarySeries.rawPoints,
            secondaryLagDays: safeLag,
          );

    return AnyChartComparisonResult(
      range: normalizedRange,
      primary: primarySeries,
      secondary: secondarySeries,
      secondaryLagDays: safeLag,
      smoothingEnabled: smoothingEnabled,
      correlation: correlation,
    );
  }

  static AnyChartSeriesData _buildSeries({
    required DateTimeRange range,
    required AnyChartMetricDescriptor descriptor,
    required List<DailyValuePoint> points,
    required Set<DateTime> incompleteDays,
    required bool smoothingEnabled,
  }) {
    final excluded = descriptor.excludeIncompleteNutritionDays
        ? {for (final d in incompleteDays) _utcDay(d)}
        : const <DateTime>{};

    final startUtc = _utcDay(range.start);
    final endUtc = _utcDay(range.end);

    // Filter invalid / out-of-range / incomplete days and deduplicate per day.
    final grouped = <DateTime, ({double sum, int count})>{};
    for (final point in points) {
      if (!point.value.isFinite) continue;
      if (!descriptor.allowNegativeValues && point.value < 0) continue;
      if (!descriptor.allowZeroValues &&
          !descriptor.allowNegativeValues &&
          point.value == 0) {
        continue;
      }
      final dayUtc = _utcDay(point.day);
      if (dayUtc.isBefore(startUtc) || dayUtc.isAfter(endUtc)) continue;
      if (excluded.contains(dayUtc)) continue;

      final existing = grouped[dayUtc];
      grouped[dayUtc] = (
        sum: (existing?.sum ?? 0.0) + point.value,
        count: (existing?.count ?? 0) + 1,
      );
    }

    final sortedDays = grouped.keys.toList()..sort();
    final cleaned = <DailyValuePoint>[
      for (final dayUtc in sortedDays)
        DailyValuePoint(
          day: DateTime(dayUtc.year, dayUtc.month, dayUtc.day),
          value: descriptor.kind == AnyChartMetricKind.dailySum
              ? grouped[dayUtc]!.sum
              : grouped[dayUtc]!.sum / grouped[dayUtc]!.count,
        ),
    ];

    final display = smoothingEnabled && descriptor.supportsSmoothing
        ? smoothSeries(cleaned, kind: descriptor.kind)
        : cleaned;

    return AnyChartSeriesData(
      descriptor: descriptor,
      rawPoints: List.unmodifiable(cleaned),
      displayPoints: List.unmodifiable(display),
      excludedIncompleteDays: {
        for (final d in excluded)
          if (!d.isBefore(startUtc) && !d.isAfter(endUtc))
            DateTime(d.year, d.month, d.day),
      },
      stats: computeStats(cleaned, minVariance: descriptor.minVariance),
    );
  }

  /// Smooths a chronologically sorted series according to its metric kind:
  /// - [AnyChartMetricKind.dailySum]: 7-day trailing calendar-window average
  ///   (averages available tracked points within `[day - 6, day]`).
  /// - [AnyChartMetricKind.state] / [AnyChartMetricKind.rating]: EWMA
  ///   (`alpha = 0.35`, matching [WeightSmoothingUtil]).
  static List<DailyValuePoint> smoothSeries(
    List<DailyValuePoint> points, {
    required AnyChartMetricKind kind,
  }) {
    if (points.length <= 1) return List.of(points);
    if (kind != AnyChartMetricKind.dailySum) {
      return WeightSmoothingUtil.calculateEwmaDailyPoints(points);
    }

    final sorted = List<DailyValuePoint>.from(points)
      ..sort((a, b) => _utcDay(a.day).compareTo(_utcDay(b.day)));
    final result = <DailyValuePoint>[];
    var windowStart = 0;

    for (var i = 0; i < sorted.length; i++) {
      final currentUtc = _utcDay(sorted[i].day);
      while (windowStart < i &&
          currentUtc.difference(_utcDay(sorted[windowStart].day)).inDays >= 7) {
        windowStart++;
      }
      var sum = 0.0;
      var count = 0;
      for (var j = windowStart; j <= i; j++) {
        sum += sorted[j].value;
        count++;
      }
      result.add(DailyValuePoint(day: sorted[i].day, value: sum / count));
    }
    return result;
  }

  /// Computes descriptive summary statistics and weekly OLS slope.
  static AnyChartSeriesStats computeStats(
    List<DailyValuePoint> points, {
    double minVariance = 1.0,
  }) {
    if (points.isEmpty) return AnyChartSeriesStats.empty;

    var sum = 0.0;
    var minV = points.first.value;
    var maxV = points.first.value;
    for (final p in points) {
      sum += p.value;
      if (p.value < minV) minV = p.value;
      if (p.value > maxV) maxV = p.value;
    }

    final average = sum / points.length;
    final first = points.first.value;
    final latest = points.last.value;
    final change = points.length >= 2 ? latest - first : null;

    double? slopePerWeek;
    var direction = AnyChartTrendDirection.unclear;

    if (points.length >= 3) {
      final origin = _utcDay(points.first.day);
      final xs = <double>[];
      final ys = <double>[];
      for (final p in points) {
        xs.add(_utcDay(p.day).difference(origin).inDays.toDouble());
        ys.add(p.value);
      }
      final spanDays = xs.last - xs.first;
      if (spanDays >= 2) {
        final reg = _olsRegression(xs, ys);
        if (reg != null) {
          slopePerWeek = reg.slope * 7.0;
          final predictedChange = reg.slope * spanDays;
          final scale = math.max(minVariance, maxV - minV);
          final relChange = scale > 0 ? predictedChange.abs() / scale : 0.0;
          if (relChange < 0.12) {
            direction = AnyChartTrendDirection.stable;
          } else if (predictedChange > 0) {
            direction = AnyChartTrendDirection.rising;
          } else {
            direction = AnyChartTrendDirection.falling;
          }
        }
      }
    }

    return AnyChartSeriesStats(
      count: points.length,
      average: average,
      min: minV,
      max: maxV,
      first: first,
      latest: latest,
      change: change,
      slopePerWeek: slopePerWeek,
      trendDirection: direction,
    );
  }

  /// Pairs observations `(primary[day], secondary[day + secondaryLagDays])`
  /// and computes Pearson `r`, OLS trendline, and above/below-median split.
  static AnyChartCorrelationSummary computeCorrelation({
    required List<DailyValuePoint> primary,
    required List<DailyValuePoint> secondary,
    int secondaryLagDays = 0,
  }) {
    final secondaryByUtc = <DateTime, double>{
      for (final p in secondary) _utcDay(p.day): p.value,
    };

    final paired = <AnyChartPairedPoint>[];
    for (final p in primary) {
      final primaryUtc = _utcDay(p.day);
      final targetUtc = primaryUtc.add(Duration(days: secondaryLagDays));
      final secVal = secondaryByUtc[targetUtc];
      if (secVal != null && secVal.isFinite && p.value.isFinite) {
        paired.add(
          AnyChartPairedPoint(
            primaryDay: DateTime(
              primaryUtc.year,
              primaryUtc.month,
              primaryUtc.day,
            ),
            secondaryDay: DateTime(
              targetUtc.year,
              targetUtc.month,
              targetUtc.day,
            ),
            primaryValue: p.value,
            secondaryValue: secVal,
          ),
        );
      }
    }

    if (paired.length < minOverlapForCorrelation) {
      return AnyChartCorrelationSummary(
        overlapDays: paired.length,
        pearsonR: null,
        strength: AnyChartCorrelationStrength.insufficient,
        pairedPoints: List.unmodifiable(paired),
      );
    }

    final xs = [for (final p in paired) p.primaryValue];
    final ys = [for (final p in paired) p.secondaryValue];

    final meanX = xs.reduce((a, b) => a + b) / xs.length;
    final meanY = ys.reduce((a, b) => a + b) / ys.length;

    var cov = 0.0;
    var varX = 0.0;
    var varY = 0.0;
    for (var i = 0; i < xs.length; i++) {
      final dx = xs[i] - meanX;
      final dy = ys[i] - meanY;
      cov += dx * dy;
      varX += dx * dx;
      varY += dy * dy;
    }

    double? r;
    double? slope;
    double? intercept;
    if (varX > 1e-9 && varY > 1e-9) {
      r = (cov / math.sqrt(varX * varY)).clamp(-1.0, 1.0);
      slope = cov / varX;
      intercept = meanY - slope * meanX;
    }

    final strength = _classifyCorrelation(r);

    // High vs low split around primary median when enough overlap & variance exist.
    double? medianThreshold;
    double? highAvg;
    double? lowAvg;
    if (paired.length >= minOverlapForSplitInsight && varX > 1e-9) {
      final sortedX = List<double>.from(xs)..sort();
      final mid = sortedX.length ~/ 2;
      final median = sortedX.length.isOdd
          ? sortedX[mid]
          : (sortedX[mid - 1] + sortedX[mid]) / 2.0;

      final highYs = <double>[];
      final lowYs = <double>[];
      for (final p in paired) {
        if (p.primaryValue >= median) {
          highYs.add(p.secondaryValue);
        } else {
          lowYs.add(p.secondaryValue);
        }
      }
      if (highYs.length >= 3 && lowYs.length >= 3) {
        medianThreshold = median;
        highAvg = highYs.reduce((a, b) => a + b) / highYs.length;
        lowAvg = lowYs.reduce((a, b) => a + b) / lowYs.length;
      }
    }

    return AnyChartCorrelationSummary(
      overlapDays: paired.length,
      pearsonR: r,
      strength: strength,
      pairedPoints: List.unmodifiable(paired),
      regressionSlope: slope,
      regressionIntercept: intercept,
      primaryMedianThreshold: medianThreshold,
      secondaryAvgWhenPrimaryHigh: highAvg,
      secondaryAvgWhenPrimaryLow: lowAvg,
    );
  }

  /// Resolves the concrete rendering style (`line`, `bar`, `area`) for a series
  /// based on the global [viewMode], per-series override [seriesStyle], and
  /// the metric's semantic [kind].
  static ResolvedSeriesStyle resolveSeriesStyle({
    required AnyChartViewMode viewMode,
    required AnyChartSeriesStyle seriesStyle,
    required AnyChartMetricKind kind,
    required bool isPrimary,
    AnyChartMetricKind? otherKind,
  }) {
    if (seriesStyle != AnyChartSeriesStyle.auto) {
      return switch (seriesStyle) {
        AnyChartSeriesStyle.line => ResolvedSeriesStyle.line,
        AnyChartSeriesStyle.bar => ResolvedSeriesStyle.bar,
        AnyChartSeriesStyle.area => ResolvedSeriesStyle.area,
        AnyChartSeriesStyle.auto => ResolvedSeriesStyle.line,
      };
    }

    if (viewMode == AnyChartViewMode.line) {
      return ResolvedSeriesStyle.line;
    }
    if (viewMode == AnyChartViewMode.bar) {
      return ResolvedSeriesStyle.bar;
    }

    // Smart Combo (`auto`):
    // - State/rating metrics -> clean line.
    // - Daily sums -> bars, EXCEPT when BOTH metrics are daily sums: keep the
    //   primary series as crisp bars and the secondary series as a line so they
    //   remain effortlessly legible without bar collision.
    if (kind == AnyChartMetricKind.dailySum) {
      if (!isPrimary && otherKind == AnyChartMetricKind.dailySum) {
        return ResolvedSeriesStyle.line;
      }
      return ResolvedSeriesStyle.bar;
    }
    return ResolvedSeriesStyle.line;
  }

  /// Computes visually pleasing normalized bounds `[min, max]` for a series.
  static ({double min, double max}) computeAxisBounds({
    required List<double> values,
    required double minVariance,
    required bool anchorZeroIfBars,
    required bool allowNegativeValues,
    double? minBound,
    double? maxBound,
  }) {
    if (values.isEmpty) {
      final low = minBound ?? 0.0;
      final high = maxBound != null
          ? math.min(maxBound, low + math.max(1.0, minVariance))
          : low + math.max(1.0, minVariance);
      return (min: low, max: high > low ? high : low + 1.0);
    }
    var minVal = values.first;
    var maxVal = values.first;
    for (final v in values) {
      if (v < minVal) minVal = v;
      if (v > maxVal) maxVal = v;
    }

    ({double min, double max}) clampToBounds(double low, double high) {
      final effectiveMin = anchorZeroIfBars && minBound != null
          ? math.min(0.0, minBound)
          : minBound ?? (!allowNegativeValues ? 0.0 : double.negativeInfinity);
      final effectiveMax = maxBound ?? double.infinity;

      if (high > effectiveMax) {
        final overshoot = high - effectiveMax;
        high = effectiveMax;
        low -= overshoot;
      }
      if (low < effectiveMin) {
        final undershoot = effectiveMin - low;
        low = effectiveMin;
        high = math.min(effectiveMax, high + undershoot);
      }
      if ((high - low).abs() < 1e-9) {
        high = low + math.max(1.0, minVariance);
      }
      return (min: low, max: high);
    }

    if (anchorZeroIfBars) {
      final low = math.min(0.0, minVal * 1.08);
      final high = math.max(0.0, maxVal * 1.08);
      final span = math.max(minVariance, high - low);
      return high == 0 && low < 0
          ? clampToBounds(-span, 0)
          : clampToBounds(low, low + span);
    }

    final span = maxVal - minVal;
    if (span < minVariance) {
      final center = (minVal + maxVal) / 2.0;
      final half = minVariance / 2.0;
      return clampToBounds(center - half, center + half);
    }

    final pad = span * 0.12;
    return clampToBounds(minVal - pad, maxVal + pad);
  }

  /// Buckets dense bar series over long ranges (> 75 days) into multi-day
  /// averages so bars never become 1-pixel moiré noise.
  static List<({int startDayOffset, int endDayOffset, double value, int count})>
  bucketBarSeries({
    required List<({int dayOffset, double value})> dailyPoints,
    required int spanDays,
  }) {
    if (dailyPoints.isEmpty) return const [];
    if (spanDays <= maxRawBarsBeforeBucketing) {
      return [
        for (final p in dailyPoints)
          (
            startDayOffset: p.dayOffset,
            endDayOffset: p.dayOffset,
            value: p.value,
            count: 1,
          ),
      ];
    }

    final bucketDays = (spanDays / 42).ceil().clamp(2, 31);
    final buckets = <int, ({double sum, int count})>{};
    for (final p in dailyPoints) {
      final idx = p.dayOffset ~/ bucketDays;
      final prev = buckets[idx];
      buckets[idx] = (
        sum: (prev?.sum ?? 0.0) + p.value,
        count: (prev?.count ?? 0) + 1,
      );
    }
    final keys = buckets.keys.toList()..sort();
    return [
      for (final idx in keys)
        (
          startDayOffset: idx * bucketDays,
          endDayOffset: math.min(spanDays - 1, (idx + 1) * bucketDays - 1),
          value: buckets[idx]!.sum / buckets[idx]!.count,
          count: buckets[idx]!.count,
        ),
    ];
  }

  static AnyChartCorrelationStrength _classifyCorrelation(double? r) {
    if (r == null || !r.isFinite) {
      return AnyChartCorrelationStrength.insufficient;
    }
    if (r >= 0.55) return AnyChartCorrelationStrength.strongPositive;
    if (r >= 0.30) return AnyChartCorrelationStrength.moderatePositive;
    if (r >= 0.15) return AnyChartCorrelationStrength.weakPositive;
    if (r <= -0.55) return AnyChartCorrelationStrength.strongNegative;
    if (r <= -0.30) return AnyChartCorrelationStrength.moderateNegative;
    if (r <= -0.15) return AnyChartCorrelationStrength.weakNegative;
    return AnyChartCorrelationStrength.neutral;
  }

  static ({double slope, double intercept})? _olsRegression(
    List<double> xs,
    List<double> ys,
  ) {
    if (xs.length < 2 || xs.length != ys.length) return null;
    final meanX = xs.reduce((a, b) => a + b) / xs.length;
    final meanY = ys.reduce((a, b) => a + b) / ys.length;
    var cov = 0.0;
    var varX = 0.0;
    for (var i = 0; i < xs.length; i++) {
      final dx = xs[i] - meanX;
      cov += dx * (ys[i] - meanY);
      varX += dx * dx;
    }
    if (varX <= 1e-9) return null;
    final slope = cov / varX;
    return (slope: slope, intercept: meanY - slope * meanX);
  }

  static DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
  static DateTime _utcDay(DateTime d) => DateTime.utc(d.year, d.month, d.day);
}
