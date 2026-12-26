import 'dart:async';
import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../../services/haptic_feedback_service.dart';

import '../../../../generated/app_localizations.dart';
import '../../../analytics/domain/models/chart_data_point.dart';
import '../../../../services/unit_service.dart';
import '../../../../util/design_constants.dart';
import '../../domain/repositories/profile_repository.dart';
import '../../../../util/weight_smoothing_util.dart';

enum MeasurementChartAxisMode { day, time }

/// A widget for visualizing body measurement data in a line chart.
///
/// Fetches and displays historical data for a specific [chartType] and [dateRange].
class MeasurementChartWidget extends StatefulWidget {
  final IProfileRepository? repository;

  const MeasurementChartWidget({
    super.key,
    required this.chartType,
    required this.dateRange,
    required this.unit,
    this.valueDimension,
    this.emptyStateLabel,
    this.referenceLineValue,
    this.valueFractionDigits = 1,
    this.valueLabelBuilder,
    this.selectedDateLabelBuilder,
    this.idleValueLabel,
    this.idleDateLabel,
    this.axisLabelBuilder,
    this.repository,
    this.edgeToEdge = false,
    this.domainDateRange,
    this.trajectoryStart,
    this.trajectoryEnd,
    this.smoothWeightTrend,
    this.connectDataPoints = true,
    this.stepLine = false,
    this.trailingSummaryLabel,
    this.trendOnly = false,
    this.showAxes = true,
    this.onSelection,
    this.height = 250,
  }) : dataPoints = null,
       axisMode = MeasurementChartAxisMode.day;

  const MeasurementChartWidget.fromData({
    super.key,
    required this.dataPoints,
    required this.unit,
    this.valueDimension,
    this.axisMode = MeasurementChartAxisMode.time,
    this.emptyStateLabel,
    this.referenceLineValue,
    this.valueFractionDigits = 1,
    this.valueLabelBuilder,
    this.selectedDateLabelBuilder,
    this.idleValueLabel,
    this.idleDateLabel,
    this.axisLabelBuilder,
    this.repository,
    this.edgeToEdge = false,
    this.domainDateRange,
    this.trajectoryStart,
    this.trajectoryEnd,
    this.smoothWeightTrend,
    this.connectDataPoints = true,
    this.stepLine = false,
    this.trailingSummaryLabel,
    this.trendOnly = false,
    this.showAxes = true,
    this.onSelection,
    this.height = 250,
  }) : chartType = null,
       dateRange = null;

  /// Whether the chart should render from edge to edge of the screen, removing internal padding and overlaying right titles.
  final bool edgeToEdge;

  /// The type of measurement (e.g., 'weight', 'fat_percent').
  final String? chartType;

  /// The time period to display in the chart.
  final DateTimeRange? dateRange;

  /// Optional fixed domain date range for the horizontal axis.
  final DateTimeRange? domainDateRange;

  /// Optional linear trajectory target line start point.
  final ChartDataPoint? trajectoryStart;

  /// Optional linear trajectory target line end point.
  final ChartDataPoint? trajectoryEnd;

  /// Optional direct datapoints to render without querying the measurement DB.
  final List<ChartDataPoint>? dataPoints;

  /// Horizontal axis mode for label and x-value projection.
  final MeasurementChartAxisMode axisMode;

  /// The unit of measurement for axis labeling.
  final String unit;

  /// Optional dimension used to convert metric values into display units.
  final UnitDimension? valueDimension;

  /// Optional empty state label override.
  final String? emptyStateLabel;

  /// Optional horizontal reference line value.
  final double? referenceLineValue;

  /// Digits used by default value formatting.
  final int valueFractionDigits;

  /// Optional display value builder for the selected point.
  final String Function(double value, String unit)? valueLabelBuilder;

  /// Optional selected point date label formatter.
  final String Function(DateTime value)? selectedDateLabelBuilder;

  /// Optional value and date labels shown until the user selects a point.
  final String? idleValueLabel;
  final String? idleDateLabel;

  /// Optional bottom axis label formatter.
  final String Function(DateTime value, int spanUnits)? axisLabelBuilder;

  /// Whether to render an EWMA smoothed weight trend curve alongside a ghost
  /// line connecting raw measurements. Defaults to true when [chartType] is 'weight' or 'body_weight'.
  final bool? smoothWeightTrend;

  /// Whether consecutive measurements should be joined by a line.
  final bool connectDataPoints;

  /// Hold a running best until the next recorded change.
  final bool stepLine;

  /// Optional summary text displayed at the trailing end of the header row.
  final String? trailingSummaryLabel;

  /// Compact trend with its header supplied by the containing card.
  final bool trendOnly;
  final bool showAxes;
  final ValueChanged<ChartDataPoint?>? onSelection;
  final double height;

  bool get usesExternalData => dataPoints != null;

  @override
  State<MeasurementChartWidget> createState() => _MeasurementChartWidgetState();
}

class _MeasurementChartWidgetState extends State<MeasurementChartWidget> {
  List<ChartDataPoint> _dataPoints = [];
  bool _isLoadingChart = true;
  int? _touchedIndex;
  StreamSubscription<List<ChartDataPoint>>? _chartDataSubscription;

  bool get _shouldSmoothWeight {
    if (widget.smoothWeightTrend != null) return widget.smoothWeightTrend!;
    final type = widget.chartType?.toLowerCase();
    return type == 'weight' || type == 'body_weight';
  }

  @override
  void initState() {
    super.initState();
    if (widget.usesExternalData) {
      _applyExternalData(notify: false);
    } else {
      _subscribeToChartData();
    }
  }

  @override
  void didUpdateWidget(covariant MeasurementChartWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.usesExternalData) {
      _cancelSubscription();
      if (oldWidget.dataPoints != widget.dataPoints ||
          oldWidget.axisMode != widget.axisMode ||
          oldWidget.valueFractionDigits != widget.valueFractionDigits ||
          oldWidget.referenceLineValue != widget.referenceLineValue) {
        _applyExternalData();
      }
      return;
    }
    if (oldWidget.chartType != widget.chartType ||
        _dateRangeChanged(oldWidget.dateRange, widget.dateRange) ||
        oldWidget.axisMode != widget.axisMode ||
        oldWidget.usesExternalData != widget.usesExternalData) {
      _subscribeToChartData();
    }
  }

  @override
  void dispose() {
    _cancelSubscription();
    super.dispose();
  }

  void _cancelSubscription() {
    _chartDataSubscription?.cancel();
    _chartDataSubscription = null;
  }

  bool _dateRangeChanged(DateTimeRange? previous, DateTimeRange? next) {
    if (previous == null || next == null) return previous != next;
    return previous.start != next.start || previous.end != next.end;
  }

  void _applyExternalData({bool notify = true}) {
    final sorted = List<ChartDataPoint>.from(widget.dataPoints ?? const [])
      ..sort((a, b) => a.date.compareTo(b.date));
    if (!notify) {
      _dataPoints = sorted;
      _isLoadingChart = false;
      _touchedIndex = null;
      return;
    }
    if (!mounted) return;
    setState(() {
      _dataPoints = sorted;
      _isLoadingChart = false;
      _touchedIndex = null;
    });
  }

  void _subscribeToChartData() {
    _cancelSubscription();
    final chartType = widget.chartType;
    final dateRange = widget.dateRange;
    if (chartType == null || dateRange == null) {
      if (!mounted) return;
      setState(() {
        _dataPoints = const <ChartDataPoint>[];
        _isLoadingChart = false;
        _touchedIndex = null;
      });
      return;
    }

    setState(() {
      _isLoadingChart = true;
      _touchedIndex = null;
    });
    final repo = widget.repository ?? context.read<IProfileRepository>();
    _chartDataSubscription = repo
        .watchChartDataForTypeAndRange(chartType, dateRange)
        .listen(
          (data) {
            if (mounted) {
              final sorted = List<ChartDataPoint>.from(data)
                ..sort((a, b) => a.date.compareTo(b.date));
              setState(() {
                _dataPoints = sorted;
                _isLoadingChart = false;
              });
            }
          },
          onError: (Object err) {
            if (mounted) {
              setState(() {
                _dataPoints = const <ChartDataPoint>[];
                _isLoadingChart = false;
              });
            }
          },
        );
  }

  void _setTouchedIndexWithHaptics(int? newIndex) {
    if (newIndex == _touchedIndex) return;
    _touchedIndex = newIndex;
    widget.onSelection?.call(newIndex == null ? null : _dataPoints[newIndex]);
    if (newIndex != null) {
      if (HapticFeedbackService.instance.isEnabled) {
        HapticFeedback.lightImpact();
      }
    }
    if (mounted) setState(() {});
  }

  void _handleTouchCallback(FlTouchEvent event, LineTouchResponse? response) {
    if (!event.isInterestedForInteractions || event is FlTapUpEvent) {
      _setTouchedIndexWithHaptics(null);
      return;
    }

    final spots = response?.lineBarSpots;
    if (spots != null && spots.isNotEmpty) {
      final matchingSpot = spots.firstWhere(
        (s) => s.bar.spots.length == _dataPoints.length,
        orElse: () => spots.first,
      );
      final idx = matchingSpot.spotIndex;
      _setTouchedIndexWithHaptics(idx);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    if (_isLoadingChart && _dataPoints.isEmpty) {
      return SizedBox(
        height: widget.height,
        child: const Center(child: CircularProgressIndicator()),
      );
    }
    if (_dataPoints.isEmpty) {
      return SizedBox(
        height: widget.height,
        child: Center(
          child: Text(widget.emptyStateLabel ?? l10n.chart_no_data_for_period),
        ),
      );
    }

    final int lastIdx = _dataPoints.length - 1;
    final int shownIdx =
        (_touchedIndex != null &&
            _touchedIndex! >= 0 &&
            _touchedIndex! < _dataPoints.length)
        ? _touchedIndex!
        : lastIdx;

    final ChartDataPoint displayPoint = _dataPoints[shownIdx];
    final double displayNumericValue = _displayValue(displayPoint.value);
    final bool hasSelectedPoint = _touchedIndex != null;
    final String displayValue =
        !hasSelectedPoint && widget.idleValueLabel != null
        ? widget.idleValueLabel!
        : widget.valueLabelBuilder?.call(displayNumericValue, widget.unit) ??
              '${displayNumericValue.toStringAsFixed(widget.valueFractionDigits)} ${widget.unit}';
    final String displayDate = !hasSelectedPoint && widget.idleDateLabel != null
        ? widget.idleDateLabel!
        : widget.selectedDateLabelBuilder?.call(displayPoint.date) ??
              _defaultSelectedDateLabel(context, displayPoint.date);

    final DateTime firstDate = widget.domainDateRange != null
        ? (widget.axisMode == MeasurementChartAxisMode.day
              ? _atStartOfDay(widget.domainDateRange!.start)
              : widget.domainDateRange!.start)
        : (widget.axisMode == MeasurementChartAxisMode.day
              ? _atStartOfDay(_dataPoints.first.date)
              : _dataPoints.first.date);
    final DateTime lastDate = widget.domainDateRange != null
        ? (widget.axisMode == MeasurementChartAxisMode.day
              ? _atStartOfDay(widget.domainDateRange!.end)
              : widget.domainDateRange!.end)
        : (widget.axisMode == MeasurementChartAxisMode.day
              ? _atStartOfDay(_dataPoints.last.date)
              : _dataPoints.last.date);

    final int spanUnits = widget.axisMode == MeasurementChartAxisMode.day
        ? lastDate.difference(firstDate).inDays
        : lastDate.difference(firstDate).inMinutes;
    final double lastX = widget.axisMode == MeasurementChartAxisMode.day
        ? spanUnits.toDouble()
        : _minutesBetween(firstDate, lastDate);
    // Evenly spaced time labels keep the endpoints clear when the visible
    // period ends just after a regular tick.
    final double labelInterval = widget.axisMode == MeasurementChartAxisMode.day
        ? math.max(1, (spanUnits / 3).ceil()).toDouble()
        : lastX >= 3
        ? lastX / 3
        : math.max(1.0, lastX);

    double xForPoint(ChartDataPoint point) {
      if (widget.axisMode == MeasurementChartAxisMode.day) {
        return _atStartOfDay(point.date)
            .difference(firstDate)
            .inDays
            .toDouble();
      }
      return _minutesBetween(firstDate, point.date);
    }

    DateTime dateAtAxisValue(double value) {
      if (widget.axisMode == MeasurementChartAxisMode.day) {
        return firstDate.add(Duration(days: value.round()));
      }
      return firstDate.add(
        Duration(
          microseconds: (value * Duration.microsecondsPerMinute).round(),
        ),
      );
    }

    String axisLabelFor(DateTime value) {
      return widget.axisLabelBuilder?.call(value, spanUnits) ??
          _defaultAxisLabel(value, spanUnits);
    }

    final double? referenceLineValue = _displayValueOrNull(
      widget.referenceLineValue ??
          (widget.usesExternalData ? null : _dataPoints.first.value),
    );

    double minVal = double.infinity;
    double maxVal = double.negativeInfinity;

    for (final p in _dataPoints) {
      final val = _displayValue(p.value);
      if (val < minVal) minVal = val;
      if (val > maxVal) maxVal = val;
    }
    if (widget.trajectoryStart != null) {
      final val = _displayValue(widget.trajectoryStart!.value);
      if (val < minVal) minVal = val;
      if (val > maxVal) maxVal = val;
    }
    if (widget.trajectoryEnd != null) {
      final val = _displayValue(widget.trajectoryEnd!.value);
      if (val < minVal) minVal = val;
      if (val > maxVal) maxVal = val;
    }
    if (referenceLineValue != null) {
      minVal = math.min(minVal, referenceLineValue);
      maxVal = math.max(maxVal, referenceLineValue);
    }
    final double yRange = maxVal - minVal;
    final double yPadding = yRange > 0
        ? yRange * 0.2
        : (minVal == 0 ? 1.0 : minVal * 0.2).abs();
    final double yMin = minVal - yPadding;
    final double yMax = maxVal + yPadding;

    final List<FlSpot> spots = _dataPoints
        .map((point) => FlSpot(xForPoint(point), _displayValue(point.value)))
        .toList();

    final bool shouldSmooth = _shouldSmoothWeight && _dataPoints.length >= 2;
    final List<FlSpot> smoothedSpots = shouldSmooth
        ? WeightSmoothingUtil.calculateEwma(_dataPoints)
              .map((p) => FlSpot(xForPoint(p), _displayValue(p.value)))
              .toList()
        : const [];

    // Resolved once per build: `bar.spots.indexOf(spot)` inside `checkToShowDot`
    // is called for every spot on every frame, so it turns a drag along the
    // chart into O(n^2) work.
    final FlSpot? touchedSpot =
        (_touchedIndex != null &&
            _touchedIndex! >= 0 &&
            _touchedIndex! < spots.length)
        ? spots[_touchedIndex!]
        : null;

    // Built once instead of per axis label: 24 Shadow objects per title add up
    // fast on a long axis.
    final Color axisLabelBackground = Theme.of(context).scaffoldBackgroundColor;
    final List<Shadow> hardShadows = [
      for (final dx in <double>[-2, -1, 0, 1, 2])
        for (final dy in <double>[-2, -1, 0, 1, 2])
          if (dx != 0 || dy != 0)
            Shadow(
              color: axisLabelBackground,
              offset: Offset(dx, dy),
              blurRadius: 0,
            ),
    ];

    final valueStyle = Theme.of(context).textTheme.headlineMedium
        ?.copyWith(fontWeight: FontWeight.bold);
    final secondaryStyle = Theme.of(context).textTheme.bodyMedium?.copyWith(
      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
    );
    final headerWidth = math.max(
      1.0,
      MediaQuery.sizeOf(context).width -
          (widget.edgeToEdge ? 2 * DesignConstants.screenPaddingHorizontal : 0),
    );
    Size measureHeaderText(String text, TextStyle? style) {
      final painter = TextPainter(
        text: TextSpan(text: text, style: style),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout(maxWidth: headerWidth);
      final size = painter.size;
      painter.dispose();
      return size;
    }

    final valueSize = measureHeaderText(displayValue, valueStyle);
    final dateSize = displayDate.isEmpty
        ? Size.zero
        : measureHeaderText(displayDate, secondaryStyle);
    final leftWidth =
        valueSize.width +
        (displayDate.isEmpty ? 0 : DesignConstants.spacingS + dateSize.width);
    var headerHeight = leftWidth <= headerWidth
        ? math.max(valueSize.height, dateSize.height)
        : valueSize.height + DesignConstants.spacingXS + dateSize.height;
    if (widget.trailingSummaryLabel != null) {
      final summarySize = measureHeaderText(
        widget.trailingSummaryLabel!,
        secondaryStyle?.copyWith(fontWeight: FontWeight.w500),
      );
      headerHeight =
          leftWidth + DesignConstants.spacingS + summarySize.width <=
              headerWidth
          ? math.max(headerHeight, summarySize.height)
          : headerHeight + DesignConstants.spacingXS + summarySize.height;
    }
    final chartHeight = widget.trendOnly
        ? widget.height
        : widget.height + math.max(0.0, headerHeight - 40.0);

    final chartWidget = SizedBox(
      height: chartHeight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!widget.trendOnly)
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: widget.edgeToEdge
                    ? DesignConstants.screenPaddingHorizontal
                    : 0.0,
              ),
              child: LayoutBuilder(
                builder: (context, constraints) => Wrap(
                  spacing: DesignConstants.spacingS,
                  runSpacing: DesignConstants.spacingXS,
                  alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth: constraints.maxWidth,
                      ),
                      child: Wrap(
                        spacing: DesignConstants.spacingS,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(displayValue, style: valueStyle),
                          if (displayDate.isNotEmpty)
                            Text(displayDate, style: secondaryStyle),
                        ],
                      ),
                    ),
                    if (widget.trailingSummaryLabel != null)
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: constraints.maxWidth,
                        ),
                        child: Text(
                          widget.trailingSummaryLabel!,
                          textAlign: TextAlign.right,
                          style: secondaryStyle?.copyWith(
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          if (!widget.trendOnly)
            const SizedBox(height: DesignConstants.spacingS),
          Expanded(
            child: LineChart(
              LineChartData(
                minX: 0,
                maxX: lastX == 0 ? 1 : lastX,
                minY: yMin,
                maxY: yMax,
                baselineY: yMin,
                clipData: const FlClipData.all(),
                lineTouchData: LineTouchData(
                  enabled: widget.showAxes,
                  handleBuiltInTouches: true,
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipItems: (touchedSpots) =>
                        List<LineTooltipItem?>.filled(
                          touchedSpots.length,
                          null,
                          growable: false,
                        ),
                  ),
                  touchCallback: _handleTouchCallback,
                ),
                extraLinesData: referenceLineValue == null
                    ? const ExtraLinesData()
                    : ExtraLinesData(
                        horizontalLines: [
                          HorizontalLine(
                            y: referenceLineValue,
                            color: Colors.grey.withValues(alpha: 0.5),
                            strokeWidth: 1,
                            dashArray: [3, 4],
                          ),
                        ],
                      ),
                gridData: const FlGridData(show: false),
                borderData: FlBorderData(show: false),
                titlesData: FlTitlesData(
                  show: widget.showAxes,
                  leftTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  rightTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: !widget.trendOnly,
                      minIncluded: widget.trajectoryStart == null,
                      maxIncluded: widget.trajectoryStart == null,
                      reservedSize: widget.edgeToEdge ? 40 : 56,
                      getTitlesWidget: (value, meta) {
                        final textWidget = Text(
                          value.toStringAsFixed(0),
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.onSurface
                                    .withValues(alpha: 0.6),
                                shadows: hardShadows,
                              ),
                          textAlign: TextAlign.right,
                        );

                        if (widget.edgeToEdge) {
                          return SideTitleWidget(
                            meta: meta,
                            space: 4,
                            child: textWidget,
                          );
                        }

                        return textWidget;
                      },
                    ),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 32,
                      // fl_chart materialises one widget per axis step between
                      // minX and maxX. With `interval: 1` a chart in `time`
                      // mode asks for a widget per minute — tens of thousands
                      // of them for a month-wide range, which blocks the UI
                      // isolate for seconds. Stepping by the interval that is
                      // actually labelled keeps this to a handful of widgets.
                      interval: labelInterval,
                      getTitlesWidget: (value, meta) {
                        if (value < 0 || value > lastX) {
                          return const SizedBox.shrink();
                        }

                        final date = dateAtAxisValue(value);
                        return SideTitleWidget(
                          meta: meta,
                          space: 8,
                          fitInside: SideTitleFitInsideData.fromTitleMeta(
                            meta,
                            enabled: widget.edgeToEdge || widget.trendOnly,
                            distanceFromEdge: 16.0,
                          ),
                          child: Text(
                            axisLabelFor(date),
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurface
                                      .withValues(alpha: 0.6),
                                ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                lineBarsData: [
                  if (widget.trajectoryStart != null &&
                      widget.trajectoryEnd != null)
                    LineChartBarData(
                      spots: [
                        FlSpot(
                          xForPoint(widget.trajectoryStart!),
                          _displayValue(widget.trajectoryStart!.value),
                        ),
                        FlSpot(
                          xForPoint(widget.trajectoryEnd!),
                          _displayValue(widget.trajectoryEnd!.value),
                        ),
                      ],
                      isCurved: false,
                      color: Colors.grey.withValues(alpha: 0.45),
                      barWidth: 2.0,
                      dashArray: [6, 4],
                      isStrokeCapRound: true,
                      dotData: FlDotData(
                        show: true,
                        checkToShowDot: (spot, bar) => true,
                        getDotPainter: (spot, percent, bar, index) =>
                            FlDotCirclePainter(
                              radius: 3.5,
                              color: Colors.grey.withValues(alpha: 0.6),
                              strokeWidth: 1.5,
                              strokeColor: Theme.of(context)
                                  .scaffoldBackgroundColor,
                            ),
                      ),
                    ),
                  if (shouldSmooth) ...[
                    if (!widget.trendOnly)
                      // Raw measurement line: muted grey line matching the smoothed line's width, without distracting permanent dots
                      LineChartBarData(
                        spots: spots,
                        isCurved: false,
                        color: Theme.of(context).colorScheme.onSurface
                            .withValues(alpha: 0.28),
                        barWidth: widget.edgeToEdge ? 3.5 : 4.0,
                        isStrokeCapRound: true,
                        dotData: FlDotData(
                          show: true,
                          checkToShowDot: (spot, bar) =>
                              touchedSpot != null &&
                              spot.x == touchedSpot.x &&
                              spot.y == touchedSpot.y,
                          getDotPainter: (spot, percent, bar, index) =>
                              FlDotCirclePainter(
                                radius: 6,
                                color: Theme.of(context).colorScheme.primary,
                                strokeWidth: 2,
                                strokeColor: Theme.of(context)
                                    .scaffoldBackgroundColor,
                              ),
                        ),
                      ),
                    // Smoothed trend line: clean prominent curve in primary color
                    LineChartBarData(
                      spots: widget.trendOnly && spots.length == 2
                          ? spots
                          : smoothedSpots,
                      isCurved: true,
                      curveSmoothness: 0.15,
                      color: Theme.of(context).colorScheme.primary,
                      barWidth: widget.edgeToEdge ? 3.5 : 4.0,
                      isStrokeCapRound: true,
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(
                        show: !widget.trendOnly,
                        gradient: LinearGradient(
                          colors: [
                            Theme.of(context).colorScheme.primary
                                .withValues(alpha: 0.25),
                            Theme.of(context).colorScheme.primary
                                .withValues(alpha: 0.0),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                  ] else
                    LineChartBarData(
                      spots: spots,
                      isCurved: false,
                      isStepLineChart: widget.stepLine,
                      lineChartStepData: const LineChartStepData(
                        stepDirection: LineChartStepData.stepDirectionForward,
                      ),
                      color: widget.connectDataPoints
                          ? Theme.of(context).colorScheme.primary
                          : Colors.transparent,
                      barWidth: widget.edgeToEdge ? 3.5 : 4.0,
                      isStrokeCapRound: true,
                      dotData: FlDotData(
                        show: true,
                        checkToShowDot: (spot, bar) =>
                            !widget.connectDataPoints ||
                            spots.length == 1 ||
                            (touchedSpot != null && spot == touchedSpot),
                        getDotPainter: (spot, percent, bar, index) =>
                            FlDotCirclePainter(
                              radius: widget.connectDataPoints ? 6 : 3,
                              color: Theme.of(context).colorScheme.primary,
                              strokeWidth: 2,
                              strokeColor: Theme.of(context)
                                  .scaffoldBackgroundColor,
                            ),
                      ),
                      belowBarData: BarAreaData(
                        show: widget.connectDataPoints,
                        gradient: LinearGradient(
                          colors: [
                            Theme.of(context).colorScheme.primary
                                .withValues(alpha: 0.3),
                            Theme.of(context).colorScheme.primary
                                .withValues(alpha: 0.0),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );

    if (widget.trendOnly && widget.showAxes) {
      final number = NumberFormat(
        '0.#',
        Localizations.localeOf(context).toString(),
      );
      return Stack(
        children: [
          chartWidget,
          Positioned(
            top: 0,
            bottom: 32,
            right: 12,
            child: IgnorePointer(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final value in [yMax, (yMin + yMax) / 2, yMin])
                    Text(
                      number.format(value),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        shadows: hardShadows,
                        color: Theme.of(context).colorScheme.onSurface
                            .withValues(alpha: .65),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      );
    }
    if (widget.edgeToEdge) {
      return SizedBox(
        width: double.infinity,
        height: chartHeight,
        child: OverflowBox(
          maxWidth: MediaQuery.of(context).size.width,
          minWidth: MediaQuery.of(context).size.width,
          maxHeight: chartHeight,
          minHeight: chartHeight,
          child: chartWidget,
        ),
      );
    }
    return chartWidget;
  }

  double _displayValue(double value) {
    final dimension = _effectiveDimension;
    if (dimension == null) return value;
    return context.read<UnitService>().convertDisplayValue(value, dimension);
  }

  double? _displayValueOrNull(double? value) {
    if (value == null) return null;
    return _displayValue(value);
  }

  UnitDimension? get _effectiveDimension {
    final explicit = widget.valueDimension;
    if (explicit != null) return explicit;

    switch (widget.unit.toLowerCase()) {
      case 'kg':
      case 'lbs':
        return UnitDimension.weight;
      case 'cm':
      case 'in':
        return UnitDimension.height;
      case 'ml':
      case 'fl oz':
        return UnitDimension.liquid;
      default:
        return null;
    }
  }

  DateTime _atStartOfDay(DateTime value) =>
      DateTime(value.year, value.month, value.day);

  double _minutesBetween(DateTime start, DateTime end) =>
      end.difference(start).inMicroseconds / Duration.microsecondsPerMinute;

  String _defaultSelectedDateLabel(BuildContext context, DateTime value) {
    final locale = Localizations.localeOf(context).toString();
    if (widget.axisMode == MeasurementChartAxisMode.day) {
      return DateFormat.yMMMd(locale).format(value);
    }
    return DateFormat.Hm(locale).format(value);
  }

  String _defaultAxisLabel(DateTime value, int spanUnits) {
    final locale = Localizations.localeOf(context).toString();
    if (widget.axisMode == MeasurementChartAxisMode.time) {
      return DateFormat.Hm(locale).format(value);
    }
    if (spanUnits > 365 * 2) return DateFormat('yyyy', locale).format(value);
    if (spanUnits > 365) return DateFormat('MM.yyyy', locale).format(value);
    return DateFormat('dd.MM', locale).format(value);
  }
}
