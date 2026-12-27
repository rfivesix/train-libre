import 'dart:math' as math;

import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../services/unit_service.dart';
import '../body_nutrition_analytics_models.dart';

/// Semantic categories for organizing Any-Chart metrics in pickers and menus.
enum AnyChartMetricCategory {
  sleep,
  pulse,
  nutrition,
  body,
  activity,
  training,
  wellbeing,
  supplements,
  micronutrients,
}

/// Describes the statistical nature of a metric so `auto` chart styling,
/// smoothing, and gap-bridging behave naturally without manual setup.
enum AnyChartMetricKind {
  /// Continuous physiological state or measurement (e.g. weight, sleep score,
  /// resting HR, HRV). Defaults to a smooth line.
  state,

  /// Discrete daily total / count (e.g. calories, protein, steps, volume,
  /// water). Defaults to bars (or line when paired with another daily sum).
  dailySum,

  /// Subjective rating scale (e.g. energy 1-5, RPE 1-10). Defaults to a line.
  rating,
}

/// Identifies how metric values should be converted and formatted with
/// [UnitService].
enum AnyChartUnitKind {
  none,
  points,
  hours,
  minutes,
  percent,
  bpm,
  ms,
  kcal,
  kcalDelta,
  grams,
  milligrams,
  weight,
  bodyLength,
  liquid,
  distance,
  steps,
  count,
  score5,
  rpe,
  custom,
}

/// High-level chart view mode selectable in the minimal options sheet.
enum AnyChartViewMode {
  /// Smart Combo: chooses line/bar based on each metric's [AnyChartMetricKind].
  auto,

  /// Both series drawn as lines.
  line,

  /// Both series drawn as side-by-side / single bars.
  bar,

  /// Correlation scatter plot (X = primary, Y = secondary) with OLS trendline.
  scatter,
}

/// Per-series visual rendering style override.
enum AnyChartSeriesStyle { auto, line, bar, area }

/// Concrete rendering style after resolving [AnyChartViewMode],
/// [AnyChartSeriesStyle], and [AnyChartMetricKind].
enum ResolvedSeriesStyle { line, bar, area }

/// Strength classification for Pearson correlation between two daily series.
enum AnyChartCorrelationStrength {
  insufficient,
  strongPositive,
  moderatePositive,
  weakPositive,
  neutral,
  weakNegative,
  moderateNegative,
  strongNegative,
}

/// Direction of a single series across the selected timeframe.
enum AnyChartTrendDirection { rising, falling, stable, unclear }

/// Immutable definition of a selectable Any-Chart metric.
class AnyChartMetricDescriptor {
  const AnyChartMetricDescriptor({
    required this.id,
    required this.category,
    required this.kind,
    required this.unitKind,
    required this.defaultAccentColor,
    required this.icon,
    this.fractionDigits = 0,
    this.minVariance = 1.0,
    this.minBound,
    this.maxBound,
    this.customUnit,
    this.customLabel,
    this.measurementKey,
    this.isHigherBetter,
    this.supportsSmoothing = true,
    this.excludeIncompleteNutritionDays = false,
    this.allowZeroValues = false,
    this.allowNegativeValues = false,
    this.hasRecordedData = false,
  });

  final String id;
  final AnyChartMetricCategory category;
  final AnyChartMetricKind kind;
  final AnyChartUnitKind unitKind;
  final Color defaultAccentColor;
  final IconData icon;
  final int fractionDigits;
  final double minVariance;
  final double? minBound;
  final double? maxBound;

  /// Unit string when [unitKind] is [AnyChartUnitKind.custom] (e.g. supplement
  /// or BLS micronutrient unit).
  final String? customUnit;

  /// Human-readable label for dynamically discovered metrics (e.g. a user's
  /// supplement, custom body measurement, BLS nutrient, or logged exercise).
  final String? customLabel;

  /// Key into `AppLocalizations.getLocalizedMeasurementName` when this metric
  /// represents a standard body measurement.
  final String? measurementKey;

  final bool? isHigherBetter;
  final bool supportsSmoothing;
  final bool excludeIncompleteNutritionDays;

  /// Whether 0 is a meaningful recorded observation (e.g. 0 interruptions or
  /// 0 complaints) rather than a missing value.
  final bool allowZeroValues;

  /// Whether negative values are valid (e.g. calorie surplus/deficit delta).
  final bool allowNegativeValues;

  /// Hint set by the catalog when recorded history exists for this metric.
  final bool hasRecordedData;

  AnyChartMetricDescriptor copyWith({
    bool? hasRecordedData,
    String? customLabel,
    String? customUnit,
  }) {
    return AnyChartMetricDescriptor(
      id: id,
      category: category,
      kind: kind,
      unitKind: unitKind,
      defaultAccentColor: defaultAccentColor,
      icon: icon,
      fractionDigits: fractionDigits,
      minVariance: minVariance,
      minBound: minBound,
      maxBound: maxBound,
      customUnit: customUnit ?? this.customUnit,
      customLabel: customLabel ?? this.customLabel,
      measurementKey: measurementKey,
      isHigherBetter: isHigherBetter,
      supportsSmoothing: supportsSmoothing,
      excludeIncompleteNutritionDays: excludeIncompleteNutritionDays,
      allowZeroValues: allowZeroValues,
      allowNegativeValues: allowNegativeValues,
      hasRecordedData: hasRecordedData ?? this.hasRecordedData,
    );
  }

  /// Converts a canonical metric value into the active display unit system.
  double toDisplayValue(double metricValue, UnitService units) {
    return switch (unitKind) {
      AnyChartUnitKind.weight => units.convertDisplayValue(
        metricValue,
        UnitDimension.weight,
      ),
      AnyChartUnitKind.bodyLength => units.convertDisplayValue(
        metricValue,
        UnitDimension.height,
      ),
      AnyChartUnitKind.liquid => units.convertDisplayValue(
        metricValue,
        UnitDimension.liquid,
      ),
      AnyChartUnitKind.distance => units.convertDisplayValue(
        metricValue,
        UnitDimension.distance,
      ),
      _ => metricValue,
    };
  }

  /// Returns the display unit suffix for this metric under [units].
  String unitSuffix(UnitService units) {
    return switch (unitKind) {
      AnyChartUnitKind.none => '',
      AnyChartUnitKind.points => 'pts',
      AnyChartUnitKind.hours => 'h',
      AnyChartUnitKind.minutes => 'min',
      AnyChartUnitKind.percent => '%',
      AnyChartUnitKind.bpm => 'bpm',
      AnyChartUnitKind.ms => 'ms',
      AnyChartUnitKind.kcal => 'kcal',
      AnyChartUnitKind.kcalDelta => 'kcal',
      AnyChartUnitKind.grams => 'g',
      AnyChartUnitKind.milligrams => 'mg',
      AnyChartUnitKind.weight => units.suffixFor(UnitDimension.weight),
      AnyChartUnitKind.bodyLength => units.suffixFor(UnitDimension.height),
      AnyChartUnitKind.liquid => units.suffixFor(UnitDimension.liquid),
      AnyChartUnitKind.distance => units.suffixFor(UnitDimension.distance),
      AnyChartUnitKind.steps => '',
      AnyChartUnitKind.count => '',
      AnyChartUnitKind.score5 => '/5',
      AnyChartUnitKind.rpe => '',
      AnyChartUnitKind.custom => customUnit ?? '',
    };
  }

  /// Converts [minVariance] into display units when the underlying unit system
  /// scales the values.
  double displayMinVariance(UnitService units) {
    return switch (unitKind) {
      AnyChartUnitKind.weight => units.convertDisplayValue(
        minVariance,
        UnitDimension.weight,
      ),
      AnyChartUnitKind.bodyLength => units.convertDisplayValue(
        minVariance,
        UnitDimension.height,
      ),
      AnyChartUnitKind.liquid => units.convertDisplayValue(
        minVariance,
        UnitDimension.liquid,
      ),
      AnyChartUnitKind.distance => units.convertDisplayValue(
        minVariance,
        UnitDimension.distance,
      ),
      _ => minVariance,
    };
  }

  static AnyChartMetricDescriptor fallback(String id) {
    return AnyChartMetricDescriptor(
      id: id,
      category: AnyChartMetricCategory.body,
      kind: AnyChartMetricKind.state,
      unitKind: AnyChartUnitKind.none,
      defaultAccentColor: const Color(0xFF0A84FF),
      icon: LucideIcons.chart_line,
      customLabel: id,
    );
  }
}

/// Summary statistics for a single metric series inside a timeframe.
class AnyChartSeriesStats {
  const AnyChartSeriesStats({
    required this.count,
    required this.average,
    required this.min,
    required this.max,
    required this.first,
    required this.latest,
    required this.change,
    required this.slopePerWeek,
    required this.trendDirection,
  });

  final int count;
  final double? average;
  final double? min;
  final double? max;
  final double? first;
  final double? latest;
  final double? change;
  final double? slopePerWeek;
  final AnyChartTrendDirection trendDirection;

  static const empty = AnyChartSeriesStats(
    count: 0,
    average: null,
    min: null,
    max: null,
    first: null,
    latest: null,
    change: null,
    slopePerWeek: null,
    trendDirection: AnyChartTrendDirection.unclear,
  );
}

/// One metric's resolved daily points, smoothed points, and statistics.
class AnyChartSeriesData {
  const AnyChartSeriesData({
    required this.descriptor,
    required this.rawPoints,
    required this.displayPoints,
    required this.excludedIncompleteDays,
    required this.stats,
  });

  final AnyChartMetricDescriptor descriptor;

  /// Cleaned daily points in canonical units.
  final List<DailyValuePoint> rawPoints;

  /// Points to plot (equals [rawPoints] when smoothing is off, or smoothed
  /// series when smoothing is enabled).
  final List<DailyValuePoint> displayPoints;

  /// Calendar days skipped because the user marked nutrition incomplete.
  final Set<DateTime> excludedIncompleteDays;

  final AnyChartSeriesStats stats;

  bool get hasData => rawPoints.isNotEmpty;
}

/// A paired observation on calendar day [primaryDay] matched with
/// [secondaryDay] (`primaryDay + secondaryLagDays`).
class AnyChartPairedPoint {
  const AnyChartPairedPoint({
    required this.primaryDay,
    required this.secondaryDay,
    required this.primaryValue,
    required this.secondaryValue,
  });

  final DateTime primaryDay;
  final DateTime secondaryDay;
  final double primaryValue;
  final double secondaryValue;
}

/// Statistical correlation & high/low split summary between two series.
class AnyChartCorrelationSummary {
  const AnyChartCorrelationSummary({
    required this.overlapDays,
    required this.pearsonR,
    required this.strength,
    required this.pairedPoints,
    this.regressionSlope,
    this.regressionIntercept,
    this.primaryMedianThreshold,
    this.secondaryAvgWhenPrimaryHigh,
    this.secondaryAvgWhenPrimaryLow,
  });

  final int overlapDays;
  final double? pearsonR;
  final AnyChartCorrelationStrength strength;
  final List<AnyChartPairedPoint> pairedPoints;
  final double? regressionSlope;
  final double? regressionIntercept;
  final double? primaryMedianThreshold;
  final double? secondaryAvgWhenPrimaryHigh;
  final double? secondaryAvgWhenPrimaryLow;

  bool get hasSplitInsight =>
      primaryMedianThreshold != null &&
      secondaryAvgWhenPrimaryHigh != null &&
      secondaryAvgWhenPrimaryLow != null;
}

/// Full evaluated comparison payload for Any-Chart card and screen.
class AnyChartComparisonResult {
  const AnyChartComparisonResult({
    required this.range,
    required this.primary,
    required this.secondary,
    required this.secondaryLagDays,
    required this.smoothingEnabled,
    required this.correlation,
  });

  final DateTimeRange range;
  final AnyChartSeriesData primary;
  final AnyChartSeriesData? secondary;
  final int secondaryLagDays;
  final bool smoothingEnabled;
  final AnyChartCorrelationSummary? correlation;

  bool get hasAnyData =>
      primary.hasData || (secondary?.hasData ?? false);

  bool get hasBothData =>
      primary.hasData && (secondary?.hasData ?? false);

  /// Deterministic synthetic preview used behind [Skeletonizer] and empty-state
  /// overlays so loading/empty states look native to Train Libre.
  factory AnyChartComparisonResult.mockPreview({
    required DateTimeRange range,
    required AnyChartMetricDescriptor primaryDescriptor,
    AnyChartMetricDescriptor? secondaryDescriptor,
    int secondaryLagDays = 0,
    bool smoothingEnabled = false,
  }) {
    final start = DateTime(range.start.year, range.start.month, range.start.day);
    final end = DateTime(range.end.year, range.end.month, range.end.day);
    final rawDays =
        DateTime.utc(end.year, end.month, end.day)
            .difference(DateTime.utc(start.year, start.month, start.day))
            .inDays +
        1;
    final spanDays = math.max(7, math.min(rawDays, 30));
    final effectiveStart = rawDays < 7
        ? DateTime(start.year, start.month, start.day)
        : start;
    final effectiveEnd = rawDays < 7
        ? DateTime(start.year, start.month, start.day + spanDays - 1)
        : end;

    List<DailyValuePoint> buildMockSeries(
      AnyChartMetricDescriptor d,
      double phase,
    ) {
      final (base, amp) = switch (d.unitKind) {
        AnyChartUnitKind.points => (78.0, 9.0),
        AnyChartUnitKind.hours => (7.4, 0.8),
        AnyChartUnitKind.minutes => (95.0, 22.0),
        AnyChartUnitKind.percent => (86.0, 6.0),
        AnyChartUnitKind.bpm => (56.0, 4.5),
        AnyChartUnitKind.ms => (62.0, 11.0),
        AnyChartUnitKind.kcal => (2350.0, 260.0),
        AnyChartUnitKind.kcalDelta => (40.0, 220.0),
        AnyChartUnitKind.grams => (165.0, 24.0),
        AnyChartUnitKind.milligrams => (180.0, 75.0),
        AnyChartUnitKind.weight => (78.5, 0.8),
        AnyChartUnitKind.bodyLength => (82.0, 1.2),
        AnyChartUnitKind.liquid => (2650.0, 450.0),
        AnyChartUnitKind.distance => (6.5, 2.2),
        AnyChartUnitKind.steps => (8400.0, 2400.0),
        AnyChartUnitKind.score5 => (3.8, 0.9),
        AnyChartUnitKind.rpe => (7.8, 0.8),
        _ => (50.0, 14.0),
      };
      return List<DailyValuePoint>.generate(spanDays, (i) {
        final day = DateTime(
          effectiveStart.year,
          effectiveStart.month,
          effectiveStart.day + i,
        );
        final wave =
            math.sin((i / math.max(1, spanDays - 1)) * math.pi * 2.4 + phase) *
                amp +
            math.cos(i * 0.9 + phase) * (amp * 0.35);
        final value = d.allowNegativeValues
            ? base + wave
            : math.max(0.1, base + wave);
        return DailyValuePoint(day: day, value: value);
      }, growable: false);
    }

    final primaryPoints = buildMockSeries(primaryDescriptor, 0.2);
    final secondaryPoints = secondaryDescriptor == null
        ? null
        : buildMockSeries(secondaryDescriptor, 0.9);

    AnyChartSeriesStats mockStats(List<DailyValuePoint> pts) {
      final sum = pts.fold<double>(0, (a, b) => a + b.value);
      final minV = pts.map((e) => e.value).reduce(math.min);
      final maxV = pts.map((e) => e.value).reduce(math.max);
      return AnyChartSeriesStats(
        count: pts.length,
        average: sum / pts.length,
        min: minV,
        max: maxV,
        first: pts.first.value,
        latest: pts.last.value,
        change: pts.last.value - pts.first.value,
        slopePerWeek: 0,
        trendDirection: AnyChartTrendDirection.stable,
      );
    }

    return AnyChartComparisonResult(
      range: DateTimeRange(start: effectiveStart, end: effectiveEnd),
      primary: AnyChartSeriesData(
        descriptor: primaryDescriptor,
        rawPoints: primaryPoints,
        displayPoints: primaryPoints,
        excludedIncompleteDays: const {},
        stats: mockStats(primaryPoints),
      ),
      secondary: secondaryDescriptor == null || secondaryPoints == null
          ? null
          : AnyChartSeriesData(
              descriptor: secondaryDescriptor,
              rawPoints: secondaryPoints,
              displayPoints: secondaryPoints,
              excludedIncompleteDays: const {},
              stats: mockStats(secondaryPoints),
            ),
      secondaryLagDays: secondaryLagDays,
      smoothingEnabled: smoothingEnabled,
      correlation: null,
    );
  }
}

/// A user-configurable comparison profile persisted locally.
class AnyChartProfile {
  const AnyChartProfile({
    required this.id,
    required this.name,
    required this.primaryMetricId,
    this.secondaryMetricId,
    this.presetNameKey,
    this.viewMode = AnyChartViewMode.auto,
    this.primaryStyle = AnyChartSeriesStyle.auto,
    this.secondaryStyle = AnyChartSeriesStyle.auto,
    bool smoothingEnabled = false,
    this.secondaryLagDays = 0,
    this.showDataPoints = false,
  }) : _timelineSmoothing = smoothingEnabled;

  final String id;

  /// Custom user-defined name (or fallback name). When [presetNameKey] is set,
  /// the UI resolves the localized preset name until the user renames it.
  final String name;

  /// Stable localization key for the built-in starter profiles (`recovery`,
  /// `body_nutrition`, `activity_sleep`), cleared once renamed by the user.
  final String? presetNameKey;

  final String primaryMetricId;
  final String? secondaryMetricId;
  final AnyChartViewMode viewMode;
  final AnyChartSeriesStyle primaryStyle;
  final AnyChartSeriesStyle secondaryStyle;
  // Keep the timeline preference across mode switches and older saved profiles.
  final bool _timelineSmoothing;
  bool get smoothingEnabled =>
      viewMode != AnyChartViewMode.scatter && _timelineSmoothing;

  final int secondaryLagDays;
  final bool showDataPoints;

  AnyChartProfile copyWith({
    String? id,
    String? name,
    String? presetNameKey,
    bool clearPresetNameKey = false,
    String? primaryMetricId,
    String? secondaryMetricId,
    bool clearSecondaryMetric = false,
    AnyChartViewMode? viewMode,
    AnyChartSeriesStyle? primaryStyle,
    AnyChartSeriesStyle? secondaryStyle,
    bool? smoothingEnabled,
    int? secondaryLagDays,
    bool? showDataPoints,
  }) {
    return AnyChartProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      presetNameKey: clearPresetNameKey
          ? null
          : (presetNameKey ?? this.presetNameKey),
      primaryMetricId: primaryMetricId ?? this.primaryMetricId,
      secondaryMetricId: clearSecondaryMetric
          ? null
          : (secondaryMetricId ?? this.secondaryMetricId),
      viewMode: viewMode ?? this.viewMode,
      primaryStyle: primaryStyle ?? this.primaryStyle,
      secondaryStyle: secondaryStyle ?? this.secondaryStyle,
      smoothingEnabled: smoothingEnabled ?? _timelineSmoothing,
      secondaryLagDays: secondaryLagDays ?? this.secondaryLagDays,
      showDataPoints: showDataPoints ?? this.showDataPoints,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    if (presetNameKey != null) 'presetNameKey': presetNameKey,
    'primaryMetricId': primaryMetricId,
    if (secondaryMetricId != null) 'secondaryMetricId': secondaryMetricId,
    'viewMode': viewMode.name,
    'primaryStyle': primaryStyle.name,
    'secondaryStyle': secondaryStyle.name,
    'smoothingEnabled': _timelineSmoothing,
    'secondaryLagDays': secondaryLagDays,
    'showDataPoints': showDataPoints,
  };

  static AnyChartProfile? fromJson(Map<String, dynamic> map) {
    final id = map['id'];
    final primaryMetricId = map['primaryMetricId'];
    if (id is! String ||
        id.isEmpty ||
        primaryMetricId is! String ||
        primaryMetricId.isEmpty) {
      return null;
    }
    final rawName = map['name'];
    final name = rawName is String ? rawName : '';
    final presetKey = map['presetNameKey'] is String
        ? map['presetNameKey'] as String
        : null;
    final secondary = map['secondaryMetricId'] is String &&
            (map['secondaryMetricId'] as String).isNotEmpty
        ? map['secondaryMetricId'] as String
        : null;
    final viewMode = _enumByName(
      AnyChartViewMode.values,
      map['viewMode'],
      AnyChartViewMode.auto,
    );
    final primaryStyle = _enumByName(
      AnyChartSeriesStyle.values,
      map['primaryStyle'],
      AnyChartSeriesStyle.auto,
    );
    final secondaryStyle = _enumByName(
      AnyChartSeriesStyle.values,
      map['secondaryStyle'],
      AnyChartSeriesStyle.auto,
    );
    final rawLag = map['secondaryLagDays'];
    final lag = rawLag is num ? rawLag.toInt().clamp(-2, 2) : 0;

    return AnyChartProfile(
      id: id,
      name: name,
      presetNameKey: presetKey,
      primaryMetricId: primaryMetricId,
      secondaryMetricId: secondary,
      viewMode: viewMode,
      primaryStyle: primaryStyle,
      secondaryStyle: secondaryStyle,
      smoothingEnabled: map['smoothingEnabled'] == true,
      secondaryLagDays: lag,
      showDataPoints: map['showDataPoints'] == true,
    );
  }

  static T _enumByName<T extends Enum>(List<T> values, Object? raw, T fallback) {
    if (raw is! String) return fallback;
    for (final v in values) {
      if (v.name == raw) return v;
    }
    return fallback;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AnyChartProfile &&
        other.id == id &&
        other.name == name &&
        other.presetNameKey == presetNameKey &&
        other.primaryMetricId == primaryMetricId &&
        other.secondaryMetricId == secondaryMetricId &&
        other.viewMode == viewMode &&
        other.primaryStyle == primaryStyle &&
        other.secondaryStyle == secondaryStyle &&
        other._timelineSmoothing == _timelineSmoothing &&
        other.secondaryLagDays == secondaryLagDays &&
        other.showDataPoints == showDataPoints;
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    presetNameKey,
    primaryMetricId,
    secondaryMetricId,
    viewMode,
    primaryStyle,
    secondaryStyle,
    _timelineSmoothing,
    secondaryLagDays,
    showDataPoints,
  );
}
