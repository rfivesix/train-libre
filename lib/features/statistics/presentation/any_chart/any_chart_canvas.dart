import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../generated/app_localizations.dart';
import '../../../../services/haptic_feedback_service.dart';
import '../../../../services/unit_service.dart';
import '../../../../util/design_constants.dart';
import '../../../analytics/presentation/widgets/analytics_chart_defaults.dart';
import '../../domain/analytics_state.dart';
import '../../domain/any_chart/any_chart_analytics_engine.dart';
import '../../domain/any_chart/any_chart_models.dart';
import '../../domain/body_nutrition_analytics_models.dart';
import 'any_chart_l10n.dart';

/// Unified interactive dual-axis chart supporting Smart Combo (bars + lines),
/// dual lines, grouped bars, area curves, and correlation scatter plots.
///
/// Mirrors Train Libre's edge-to-edge full-bleed styling (floating hard-shadow
/// axis labels, compact Hub preview mode, haptic touch scrubbing, glass tooltip)
/// while guaranteeing pixel-perfect alignment between bars and lines across any
/// timeframe from 7 days to multi-year Max history.
class AnyChartCanvas extends StatefulWidget {
  const AnyChartCanvas({
    super.key,
    required this.comparison,
    required this.viewMode,
    this.primaryStyle = AnyChartSeriesStyle.auto,
    this.secondaryStyle = AnyChartSeriesStyle.auto,
    this.showDataPoints = false,
    this.compact = false,
    this.edgeToEdge = false,
    this.height = 256.0,
  });

  final AnyChartComparisonResult comparison;
  final AnyChartViewMode viewMode;
  final AnyChartSeriesStyle primaryStyle;
  final AnyChartSeriesStyle secondaryStyle;
  final bool showDataPoints;
  final bool compact;
  final bool edgeToEdge;
  final double height;

  @override
  State<AnyChartCanvas> createState() => _AnyChartCanvasState();
}

class _AnyChartCanvasState extends State<AnyChartCanvas> {
  int? _activeDayOffset;
  int? _activeScatterIndex;

  @override
  void didUpdateWidget(AnyChartCanvas oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.comparison.range != widget.comparison.range ||
        oldWidget.viewMode != widget.viewMode ||
        oldWidget.comparison.primary.descriptor.id !=
            widget.comparison.primary.descriptor.id ||
        oldWidget.comparison.secondary?.descriptor.id !=
            widget.comparison.secondary?.descriptor.id) {
      _activeDayOffset = null;
      _activeScatterIndex = null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final units = Provider.of<UnitService>(context);
    final locale = Localizations.localeOf(context).toString();
    final comparison = widget.comparison;

    if (widget.viewMode == AnyChartViewMode.scatter && !widget.compact) {
      return _buildScatterView(context, l10n, units, locale);
    }

    if (!comparison.hasAnyData) {
      return AnalyticsChartDefaults.stateView(
        context: context,
        l10n: l10n,
        status: AnalyticsStatus.empty,
        emptyLabel: l10n.chart_no_data_for_period,
        height: widget.compact ? 80 : widget.height,
      );
    }

    return _buildTimeSeriesView(context, l10n, units, locale);
  }

  // ---------------------------------------------------------------------------
  // Time-Series Dual-Axis Combo / Line / Bar / Area View
  // ---------------------------------------------------------------------------

  Widget _buildTimeSeriesView(
    BuildContext context,
    AppLocalizations l10n,
    UnitService units,
    String locale,
  ) {
    final theme = Theme.of(context);
    final comparison = widget.comparison;
    final primary = comparison.primary;
    final secondary = comparison.secondary;
    final lagDays = comparison.secondaryLagDays;

    final colors = AnyChartL10n.resolveSeriesColors(
      context,
      primary.descriptor,
      secondary?.descriptor,
    );

    final primaryResolvedStyle = AnyChartAnalyticsEngine.resolveSeriesStyle(
      viewMode: widget.viewMode == AnyChartViewMode.scatter
          ? AnyChartViewMode.auto
          : widget.viewMode,
      seriesStyle: widget.primaryStyle,
      kind: primary.descriptor.kind,
      isPrimary: true,
      otherKind: secondary?.descriptor.kind,
    );
    final secondaryResolvedStyle = secondary == null
        ? null
        : AnyChartAnalyticsEngine.resolveSeriesStyle(
            viewMode: widget.viewMode == AnyChartViewMode.scatter
                ? AnyChartViewMode.auto
                : widget.viewMode,
            seriesStyle: widget.secondaryStyle,
            kind: secondary.descriptor.kind,
            isPrimary: false,
            otherKind: primary.descriptor.kind,
          );

    final firstDay = DateTime.utc(
      comparison.range.start.year,
      comparison.range.start.month,
      comparison.range.start.day,
    );
    final lastDay = DateTime.utc(
      comparison.range.end.year,
      comparison.range.end.month,
      comparison.range.end.day,
    );
    final spanDays = math.max(1, lastDay.difference(firstDay).inDays + 1);

    List<_PlottedDayPoint> toPlotted(
      AnyChartSeriesData series, {
      required int xShiftDays,
    }) {
      final result = <_PlottedDayPoint>[];
      for (final DailyValuePoint p in series.displayPoints) {
        final dayUtc = DateTime.utc(p.day.year, p.day.month, p.day.day);
        final offset = dayUtc.difference(firstDay).inDays - xShiftDays;
        if (offset < 0 || offset >= spanDays) continue;
        final displayValue = series.descriptor.toDisplayValue(p.value, units);
        if (!displayValue.isFinite) continue;
        result.add(
          _PlottedDayPoint(
            dayOffset: offset,
            actualDay: p.day,
            canonicalValue: p.value,
            displayValue: displayValue,
          ),
        );
      }
      result.sort((a, b) => a.dayOffset.compareTo(b.dayOffset));
      return result;
    }

    final primaryPoints = toPlotted(primary, xShiftDays: 0);
    final secondaryPoints = secondary == null
        ? const <_PlottedDayPoint>[]
        : toPlotted(secondary, xShiftDays: lagDays);

    final primaryBounds = AnyChartAnalyticsEngine.computeAxisBounds(
      values: [for (final p in primaryPoints) p.displayValue],
      minVariance: primary.descriptor.displayMinVariance(units),
      anchorZeroIfBars: primaryResolvedStyle == ResolvedSeriesStyle.bar,
      allowNegativeValues: primary.descriptor.allowNegativeValues,
      minBound: primary.descriptor.minBound,
      maxBound: primary.descriptor.maxBound,
    );
    final secondaryBounds = secondary == null
        ? null
        : AnyChartAnalyticsEngine.computeAxisBounds(
            values: [for (final p in secondaryPoints) p.displayValue],
            minVariance: secondary.descriptor.displayMinVariance(units),
            anchorZeroIfBars: secondaryResolvedStyle == ResolvedSeriesStyle.bar,
            allowNegativeValues: secondary.descriptor.allowNegativeValues,
            minBound: secondary.descriptor.minBound,
            maxBound: secondary.descriptor.maxBound,
          );

    final primaryScale = _AxisScale(
      min: primaryBounds.min,
      max: primaryBounds.max,
    );
    final secondaryScale = secondaryBounds == null
        ? null
        : _AxisScale(min: secondaryBounds.min, max: secondaryBounds.max);

    final bottomAxisHeight = widget.compact ? 0.0 : 34.0;
    final topInset = widget.compact ? 6.0 : 22.0;
    final hasBars =
        primaryResolvedStyle == ResolvedSeriesStyle.bar ||
        secondaryResolvedStyle == ResolvedSeriesStyle.bar;

    final chartBody = LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;
        // Reserve half a column for the first and last day. Curves use the full viewport.
        final singlePoint =
            primaryPoints.length == 1 || secondaryPoints.length == 1;
        final horizontalPad = switch (widget) {
          _ when hasBars => math.min(13.0, width / (2 * spanDays)),
          AnyChartCanvas(compact: true) => 8.0,
          AnyChartCanvas(edgeToEdge: false) => 20.0,
          _ when singlePoint => 11.0,
          AnyChartCanvas(showDataPoints: true) => 5.0,
          _ => 0.0,
        };
        final plotRect = Rect.fromLTRB(
          horizontalPad,
          topInset,
          math.max(horizontalPad + 1, width - horizontalPad),
          math.max(topInset + 1, height - bottomAxisHeight),
        );

        int? resolveNearestDay(Offset localPosition) {
          final normX = ((localPosition.dx - plotRect.left) / plotRect.width)
              .clamp(0.0, 1.0);
          final candidate = spanDays <= 1
              ? 0
              : (normX * (spanDays - 1)).round().clamp(0, spanDays - 1);

          final availableOffsets = <int>{
            for (final p in primaryPoints) p.dayOffset,
            for (final p in secondaryPoints) p.dayOffset,
          };
          if (availableOffsets.isEmpty) return null;

          if (availableOffsets.contains(candidate)) return candidate;
          int nearest = candidate;
          var bestDist = 1 << 30;
          for (final o in availableOffsets) {
            final d = (o - candidate).abs();
            if (d < bestDist) {
              bestDist = d;
              nearest = o;
            }
          }
          return nearest;
        }

        void updateScrub(Offset localPosition) {
          if (widget.compact) return;
          final nearest = resolveNearestDay(localPosition);
          if (nearest == null || nearest == _activeDayOffset) return;
          setState(() => _activeDayOffset = nearest);
          if (HapticFeedbackService.instance.isEnabled) {
            HapticFeedback.lightImpact();
          }
        }

        void toggleTapScrub(Offset localPosition) {
          if (widget.compact) return;
          final nearest = resolveNearestDay(localPosition);
          if (nearest == null) return;
          setState(() {
            _activeDayOffset = _activeDayOffset == nearest ? null : nearest;
          });
          if (_activeDayOffset != null &&
              HapticFeedbackService.instance.isEnabled) {
            HapticFeedback.lightImpact();
          }
        }

        void clearScrub() {
          if (_activeDayOffset != null) {
            setState(() => _activeDayOffset = null);
          }
        }

        final primaryByOffset = {for (final p in primaryPoints) p.dayOffset: p};
        final secondaryByOffset = {
          for (final p in secondaryPoints) p.dayOffset: p,
        };

        final activeDay = _activeDayOffset;

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapUp: widget.compact
              ? null
              : (details) => toggleTapScrub(details.localPosition),
          onHorizontalDragStart: widget.compact
              ? null
              : (details) => updateScrub(details.localPosition),
          onHorizontalDragUpdate: widget.compact
              ? null
              : (details) => updateScrub(details.localPosition),
          onHorizontalDragEnd: widget.compact ? null : (_) => clearScrub(),
          onHorizontalDragCancel: widget.compact ? null : clearScrub,
          onLongPressStart: widget.compact
              ? null
              : (details) => updateScrub(details.localPosition),
          onLongPressMoveUpdate: widget.compact
              ? null
              : (details) => updateScrub(details.localPosition),
          onLongPressEnd: widget.compact ? null : (_) => clearScrub(),
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              CustomPaint(
                size: Size(width, height),
                painter: _AnyTimeSeriesPainter(
                  plotRect: plotRect,
                  spanDays: spanDays,
                  primaryPoints: primaryPoints,
                  secondaryPoints: secondaryPoints,
                  primaryScale: primaryScale,
                  secondaryScale: secondaryScale,
                  primaryStyle: primaryResolvedStyle,
                  secondaryStyle: secondaryResolvedStyle,
                  primaryColor: colors.primary,
                  secondaryColor: colors.secondary,
                  primaryKind: primary.descriptor.kind,
                  secondaryKind: secondary?.descriptor.kind,
                  showZeroBaseline:
                      primary.descriptor.allowNegativeValues ||
                      (secondary?.descriptor.allowNegativeValues ?? false),
                  gridColor: theme.colorScheme.outline.withValues(alpha: 0.15),
                  crosshairColor: theme.colorScheme.onSurface.withValues(
                    alpha: 0.28,
                  ),
                  dotStrokeColor: theme.scaffoldBackgroundColor,
                  compact: widget.compact,
                  showAllDataPoints: widget.showDataPoints,
                  activeDayOffset: activeDay,
                ),
              ),
              if (!widget.compact) ...[
                // Bottom X-axis date labels
                ..._buildXAxisLabels(
                  context: context,
                  plotRect: plotRect,
                  firstDay: firstDay,
                  spanDays: spanDays,
                  locale: locale,
                ),
                // Left Y-axis labels (Primary)
                if (primaryPoints.isNotEmpty)
                  ..._buildYAxisLabels(
                    context: context,
                    plotRect: plotRect,
                    scale: primaryScale,
                    descriptor: primary.descriptor,
                    units: units,
                    locale: locale,
                    color: colors.primary,
                    alignRight: false,
                  ),
                // Right Y-axis labels (Secondary)
                if (secondary != null &&
                    secondaryPoints.isNotEmpty &&
                    secondaryScale != null)
                  ..._buildYAxisLabels(
                    context: context,
                    plotRect: plotRect,
                    scale: secondaryScale,
                    descriptor: secondary.descriptor,
                    units: units,
                    locale: locale,
                    color: colors.secondary,
                    alignRight: true,
                  ),
                // Floating scrub tooltip
                if (activeDay != null)
                  _buildTimeSeriesTooltip(
                    context: context,
                    l10n: l10n,
                    units: units,
                    locale: locale,
                    plotRect: plotRect,
                    chartWidth: width,
                    spanDays: spanDays,
                    activeDayOffset: activeDay,
                    firstDay: firstDay,
                    primaryPoint: primaryByOffset[activeDay],
                    secondaryPoint: secondaryByOffset[activeDay],
                    primaryDescriptor: primary.descriptor,
                    secondaryDescriptor: secondary?.descriptor,
                    primaryColor: colors.primary,
                    secondaryColor: colors.secondary,
                    lagDays: lagDays,
                  ),
              ],
            ],
          ),
        );
      },
    );

    return SizedBox(
      width: double.infinity,
      height: widget.compact ? 80.0 : widget.height,
      child: chartBody,
    );
  }

  List<Widget> _buildYAxisLabels({
    required BuildContext context,
    required Rect plotRect,
    required _AxisScale scale,
    required AnyChartMetricDescriptor descriptor,
    required UnitService units,
    required String locale,
    required Color color,
    required bool alignRight,
  }) {
    final theme = Theme.of(context);
    final bgColor = theme.scaffoldBackgroundColor;
    final hardShadows = [
      for (final dx in const <double>[-2, -1, 0, 1, 2])
        for (final dy in const <double>[-2, -1, 0, 1, 2])
          if (dx != 0 || dy != 0)
            Shadow(color: bgColor, offset: Offset(dx, dy), blurRadius: 0),
    ];
    const ticks = [1.0, 0.5, 0.0];
    return [
      for (final norm in ticks)
        Positioned(
          top: (plotRect.bottom - norm * plotRect.height - 16).clamp(
            2.0,
            plotRect.bottom - 16,
          ),
          left: alignRight ? null : 16.0,
          right: alignRight ? 16.0 : null,
          child: IgnorePointer(
            child: Text(
              AnyChartL10n.formatAxisTick(
                scale.fromNorm(norm),
                descriptor,
                units,
                locale: locale,
              ),
              maxLines: 1,
              softWrap: false,
              textAlign: alignRight ? TextAlign.right : TextAlign.left,
              style: theme.textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: color,
                shadows: hardShadows,
              ),
            ),
          ),
        ),
    ];
  }

  List<Widget> _buildXAxisLabels({
    required BuildContext context,
    required Rect plotRect,
    required DateTime firstDay,
    required int spanDays,
    required String locale,
  }) {
    final theme = Theme.of(context);
    final positions = _xLabelPositions(spanDays);
    final useMonthFormat = spanDays > 180;
    final fmt = useMonthFormat
        ? DateFormat('MMM yy', locale)
        : DateFormat('dd.MM', locale);

    final widgets = <Widget>[];
    for (final offset in positions) {
      final frac = spanDays <= 1 ? 0.5 : offset / (spanDays - 1);
      final x = plotRect.left + frac * plotRect.width;
      final isFirst = offset == 0;
      final isLast = offset == spanDays - 1;
      final day = firstDay.add(Duration(days: offset));
      final label = fmt.format(day);

      widgets.add(
        Positioned(
          top: plotRect.bottom + 8,
          left: isFirst
              ? 16.0
              : isLast
              ? null
              : (x - 28).clamp(plotRect.left, plotRect.right - 56),
          right: isLast ? 16.0 : null,
          child: IgnorePointer(
            child: SizedBox(
              width: isFirst || isLast ? null : 56,
              child: Text(
                label,
                maxLines: 1,
                softWrap: false,
                textAlign: isFirst
                    ? TextAlign.left
                    : isLast
                    ? TextAlign.right
                    : TextAlign.center,
                style: theme.textTheme.bodySmall?.copyWith(
                  fontSize: 11,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.55),
                ),
              ),
            ),
          ),
        ),
      );
    }
    return widgets;
  }

  Widget _buildTimeSeriesTooltip({
    required BuildContext context,
    required AppLocalizations l10n,
    required UnitService units,
    required String locale,
    required Rect plotRect,
    required double chartWidth,
    required int spanDays,
    required int activeDayOffset,
    required DateTime firstDay,
    required _PlottedDayPoint? primaryPoint,
    required _PlottedDayPoint? secondaryPoint,
    required AnyChartMetricDescriptor primaryDescriptor,
    required AnyChartMetricDescriptor? secondaryDescriptor,
    required Color primaryColor,
    required Color secondaryColor,
    required int lagDays,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final primaryDay = firstDay.add(Duration(days: activeDayOffset));
    final dateFmt = DateFormat.MMMd(locale);
    final headerText = lagDays != 0 && secondaryDescriptor != null
        ? '${dateFmt.format(primaryDay)} (${AnyChartL10n.formatLagOffset(lagDays)}d → ${dateFmt.format(primaryDay.add(Duration(days: lagDays)))})'
        : dateFmt.format(primaryDay);

    final frac = spanDays <= 1 ? 0.5 : activeDayOffset / (spanDays - 1);
    final xCenter = plotRect.left + frac * plotRect.width;
    final tooltipWidth = math.min(220.0, chartWidth - 24.0);
    final left = (xCenter - tooltipWidth / 2).clamp(
      12.0,
      chartWidth - tooltipWidth - 12.0,
    );

    return Positioned(
      left: left,
      top: 4,
      child: IgnorePointer(
        child: Container(
          width: tooltipWidth,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: isDark
                ? DesignConstants.summaryCardSecondaryDarkMode.withValues(
                    alpha: 0.96,
                  )
                : Colors.white.withValues(alpha: 0.96),
            borderRadius: BorderRadius.circular(DesignConstants.borderRadiusM),
            border: Border.all(
              color: theme.colorScheme.outline.withValues(alpha: 0.16),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.12),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                headerText,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
                ),
              ),
              const SizedBox(height: 4),
              _tooltipRow(
                context: context,
                color: primaryColor,
                isCircle: true,
                label: AnyChartL10n.metricLabel(l10n, primaryDescriptor),
                value: AnyChartL10n.formatValue(
                  primaryPoint?.canonicalValue,
                  primaryDescriptor,
                  units,
                  locale: locale,
                ),
              ),
              if (secondaryDescriptor != null) ...[
                const SizedBox(height: 3),
                _tooltipRow(
                  context: context,
                  color: secondaryColor,
                  isCircle: false,
                  label: AnyChartL10n.metricLabel(l10n, secondaryDescriptor),
                  value: AnyChartL10n.formatValue(
                    secondaryPoint?.canonicalValue,
                    secondaryDescriptor,
                    units,
                    locale: locale,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _tooltipRow({
    required BuildContext context,
    required Color color,
    required bool isCircle,
    required String label,
    required String value,
  }) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
            borderRadius: isCircle ? null : BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.78),
            ),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          value,
          maxLines: 1,
          style: theme.textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.onSurface,
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Scatter / Correlation View
  // ---------------------------------------------------------------------------

  Widget _buildScatterView(
    BuildContext context,
    AppLocalizations l10n,
    UnitService units,
    String locale,
  ) {
    final comparison = widget.comparison;
    final secondary = comparison.secondary;
    if (secondary == null) {
      return AnalyticsChartDefaults.stateView(
        context: context,
        l10n: l10n,
        status: AnalyticsStatus.empty,
        emptyLabel: l10n.anyChartScatterNeedsTwoMetrics,
        height: widget.height,
      );
    }

    final correlation = comparison.correlation;
    final paired = correlation?.pairedPoints ?? const <AnyChartPairedPoint>[];
    if (paired.length < 2) {
      return AnalyticsChartDefaults.stateView(
        context: context,
        l10n: l10n,
        status: AnalyticsStatus.insufficient,
        insufficientLabel: l10n.anyChartScatterInsufficientPoints,
        height: widget.height,
      );
    }

    final theme = Theme.of(context);
    final colors = AnyChartL10n.resolveSeriesColors(
      context,
      comparison.primary.descriptor,
      secondary.descriptor,
    );

    final displayXs = [
      for (final p in paired)
        comparison.primary.descriptor.toDisplayValue(p.primaryValue, units),
    ];
    final displayYs = [
      for (final p in paired)
        secondary.descriptor.toDisplayValue(p.secondaryValue, units),
    ];

    final xBounds = AnyChartAnalyticsEngine.computeAxisBounds(
      values: displayXs,
      minVariance: comparison.primary.descriptor.displayMinVariance(units),
      anchorZeroIfBars: false,
      allowNegativeValues: comparison.primary.descriptor.allowNegativeValues,
      minBound: comparison.primary.descriptor.minBound,
      maxBound: comparison.primary.descriptor.maxBound,
    );
    final yBounds = AnyChartAnalyticsEngine.computeAxisBounds(
      values: displayYs,
      minVariance: secondary.descriptor.displayMinVariance(units),
      anchorZeroIfBars: false,
      allowNegativeValues: secondary.descriptor.allowNegativeValues,
      minBound: secondary.descriptor.minBound,
      maxBound: secondary.descriptor.maxBound,
    );

    final xScale = _AxisScale(min: xBounds.min, max: xBounds.max);
    final yScale = _AxisScale(min: yBounds.min, max: yBounds.max);

    // Compute OLS regression line in display units for visual trendline.
    double? displaySlope;
    double? displayIntercept;
    if (paired.length >= AnyChartAnalyticsEngine.minOverlapForCorrelation) {
      final meanX = displayXs.reduce((a, b) => a + b) / displayXs.length;
      final meanY = displayYs.reduce((a, b) => a + b) / displayYs.length;
      var cov = 0.0;
      var varX = 0.0;
      for (var i = 0; i < displayXs.length; i++) {
        final dx = displayXs[i] - meanX;
        cov += dx * (displayYs[i] - meanY);
        varX += dx * dx;
      }
      if (varX > 1e-9) {
        displaySlope = cov / varX;
        displayIntercept = meanY - displaySlope * meanX;
      }
    }

    final scatterBody = LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final height = constraints.maxHeight;
        final plotRect = Rect.fromLTRB(
          widget.edgeToEdge ? 0 : 24.0,
          22.0,
          math.max(25.0, width - (widget.edgeToEdge ? 0 : 24.0)),
          math.max(23.0, height - 38.0),
        );

        void pickNearest(Offset pos) {
          var bestIdx = -1;
          var bestDistSq = double.infinity;
          for (var i = 0; i < paired.length; i++) {
            final px =
                plotRect.left + xScale.toNorm(displayXs[i]) * plotRect.width;
            final py =
                plotRect.bottom - yScale.toNorm(displayYs[i]) * plotRect.height;
            final dx = px - pos.dx;
            final dy = py - pos.dy;
            final dSq = dx * dx + dy * dy;
            if (dSq < bestDistSq) {
              bestDistSq = dSq;
              bestIdx = i;
            }
          }
          if (bestIdx >= 0 && bestIdx != _activeScatterIndex) {
            setState(() => _activeScatterIndex = bestIdx);
            if (HapticFeedbackService.instance.isEnabled) {
              HapticFeedback.lightImpact();
            }
          }
        }

        void clearActive() {
          if (_activeScatterIndex != null) {
            setState(() => _activeScatterIndex = null);
          }
        }

        final activeIdx = _activeScatterIndex;
        final activePair = activeIdx != null && activeIdx < paired.length
            ? paired[activeIdx]
            : null;

        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: (d) => pickNearest(d.localPosition),
          onTapUp: (_) => clearActive(),
          onTapCancel: clearActive,
          onPanStart: (d) => pickNearest(d.localPosition),
          onPanUpdate: (d) => pickNearest(d.localPosition),
          onPanEnd: (_) => clearActive(),
          onPanCancel: clearActive,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              CustomPaint(
                size: Size(width, height),
                painter: _AnyScatterPainter(
                  plotRect: plotRect,
                  xs: displayXs,
                  ys: displayYs,
                  xScale: xScale,
                  yScale: yScale,
                  dotColor: colors.primary,
                  trendColor: colors.secondary,
                  gridColor: theme.colorScheme.outline.withValues(alpha: 0.15),
                  strokeColor: theme.scaffoldBackgroundColor,
                  slope: displaySlope,
                  intercept: displayIntercept,
                  activeIndex: activeIdx,
                ),
              ),
              ..._buildYAxisLabels(
                context: context,
                plotRect: plotRect,
                scale: yScale,
                descriptor: secondary.descriptor,
                units: units,
                locale: locale,
                color: colors.secondary,
                alignRight: false,
              ),
              // Bottom X-axis (Primary min / mid / max)
              for (final norm in const [0.0, 0.5, 1.0])
                Positioned(
                  top: plotRect.bottom + 8,
                  left: norm == 0.0
                      ? 20.0
                      : norm == 1.0
                      ? null
                      : plotRect.left + plotRect.width * 0.5 - 38,
                  right: norm == 1.0 ? 20.0 : null,
                  child: IgnorePointer(
                    child: SizedBox(
                      width: norm == 0.5 ? 76 : null,
                      child: Text(
                        AnyChartL10n.formatAxisTick(
                          xScale.fromNorm(norm),
                          comparison.primary.descriptor,
                          units,
                          locale: locale,
                        ),
                        maxLines: 1,
                        textAlign: norm == 0.0
                            ? TextAlign.left
                            : norm == 1.0
                            ? TextAlign.right
                            : TextAlign.center,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: colors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                ),
              if (activePair != null && activeIdx != null)
                _buildScatterTooltip(
                  context: context,
                  l10n: l10n,
                  units: units,
                  locale: locale,
                  chartWidth: width,
                  pair: activePair,
                  primaryDescriptor: comparison.primary.descriptor,
                  secondaryDescriptor: secondary.descriptor,
                  primaryColor: colors.primary,
                  secondaryColor: colors.secondary,
                  lagDays: comparison.secondaryLagDays,
                ),
            ],
          ),
        );
      },
    );

    return SizedBox(
      width: double.infinity,
      height: widget.height,
      child: scatterBody,
    );
  }

  Widget _buildScatterTooltip({
    required BuildContext context,
    required AppLocalizations l10n,
    required UnitService units,
    required String locale,
    required double chartWidth,
    required AnyChartPairedPoint pair,
    required AnyChartMetricDescriptor primaryDescriptor,
    required AnyChartMetricDescriptor secondaryDescriptor,
    required Color primaryColor,
    required Color secondaryColor,
    required int lagDays,
  }) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final dateFmt = DateFormat.MMMd(locale);
    final header = lagDays != 0
        ? '${dateFmt.format(pair.primaryDay)} → ${dateFmt.format(pair.secondaryDay)}'
        : dateFmt.format(pair.primaryDay);

    final tooltipWidth = math.min(220.0, chartWidth - 24.0);
    return Positioned(
      right: 16,
      top: 4,
      child: IgnorePointer(
        child: Container(
          width: tooltipWidth,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: isDark
                ? DesignConstants.summaryCardSecondaryDarkMode.withValues(
                    alpha: 0.96,
                  )
                : Colors.white.withValues(alpha: 0.96),
            borderRadius: BorderRadius.circular(DesignConstants.borderRadiusM),
            border: Border.all(
              color: theme.colorScheme.outline.withValues(alpha: 0.16),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.12),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                header,
                style: theme.textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
                ),
              ),
              const SizedBox(height: 4),
              _tooltipRow(
                context: context,
                color: primaryColor,
                isCircle: true,
                label: AnyChartL10n.metricLabel(l10n, primaryDescriptor),
                value: AnyChartL10n.formatValue(
                  pair.primaryValue,
                  primaryDescriptor,
                  units,
                  locale: locale,
                ),
              ),
              const SizedBox(height: 3),
              _tooltipRow(
                context: context,
                color: secondaryColor,
                isCircle: false,
                label: AnyChartL10n.metricLabel(l10n, secondaryDescriptor),
                value: AnyChartL10n.formatValue(
                  pair.secondaryValue,
                  secondaryDescriptor,
                  units,
                  locale: locale,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<int> _xLabelPositions(int spanDays) {
    if (spanDays <= 1) return const [0];
    if (spanDays <= 5) {
      return [0, spanDays - 1];
    }
    final step = ((spanDays - 1) / 3).round().clamp(1, spanDays - 1);
    final result = <int>[0];
    for (var pos = step; pos < spanDays - 1; pos += step) {
      if ((spanDays - 1) - pos >= step * 0.55) {
        result.add(pos);
      }
    }
    result.add(spanDays - 1);
    return result;
  }
}

class _PlottedDayPoint {
  const _PlottedDayPoint({
    required this.dayOffset,
    required this.actualDay,
    required this.canonicalValue,
    required this.displayValue,
  });

  final int dayOffset;
  final DateTime actualDay;
  final double canonicalValue;
  final double displayValue;
}

class _AxisScale {
  const _AxisScale({required this.min, required this.max});

  final double min;
  final double max;

  double get span => (max - min).abs() < 1e-9 ? 1.0 : (max - min);

  double toNorm(double value) => ((value - min) / span).clamp(0.0, 1.0);

  double fromNorm(double norm) => min + norm * span;
}

class _AnyTimeSeriesPainter extends CustomPainter {
  const _AnyTimeSeriesPainter({
    required this.plotRect,
    required this.spanDays,
    required this.primaryPoints,
    required this.secondaryPoints,
    required this.primaryScale,
    required this.secondaryScale,
    required this.primaryStyle,
    required this.secondaryStyle,
    required this.primaryColor,
    required this.secondaryColor,
    required this.primaryKind,
    required this.secondaryKind,
    required this.showZeroBaseline,
    required this.gridColor,
    required this.crosshairColor,
    required this.dotStrokeColor,
    required this.compact,
    required this.showAllDataPoints,
    required this.activeDayOffset,
  });

  final Rect plotRect;
  final int spanDays;
  final List<_PlottedDayPoint> primaryPoints;
  final List<_PlottedDayPoint> secondaryPoints;
  final _AxisScale primaryScale;
  final _AxisScale? secondaryScale;
  final ResolvedSeriesStyle primaryStyle;
  final ResolvedSeriesStyle? secondaryStyle;
  final Color primaryColor;
  final Color secondaryColor;
  final AnyChartMetricKind primaryKind;
  final AnyChartMetricKind? secondaryKind;
  final bool showZeroBaseline;
  final Color gridColor;
  final Color crosshairColor;
  final Color dotStrokeColor;
  final bool compact;
  final bool showAllDataPoints;
  final int? activeDayOffset;

  double _xForOffset(double offset) {
    if (spanDays <= 1) return plotRect.center.dx;
    final frac = (offset / (spanDays - 1)).clamp(0.0, 1.0);
    return plotRect.left + frac * plotRect.width;
  }

  double _yForNorm(double norm) {
    return plotRect.bottom - norm.clamp(0.0, 1.0) * plotRect.height;
  }

  @override
  void paint(Canvas canvas, Size size) {
    // 1. Subtle horizontal grid lines
    if (!compact) {
      final gridPaint = Paint()
        ..color = gridColor
        ..strokeWidth = 1.0;
      for (final norm in const [0.0, 0.5, 1.0]) {
        final y = _yForNorm(norm);
        canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
      }
    }

    // Optional 0-baseline if negative values exist (e.g. calorie balance)
    if (showZeroBaseline && !compact) {
      final zeroScale = primaryScale.min < 0 && primaryScale.max > 0
          ? primaryScale
          : (secondaryScale != null &&
                    secondaryScale!.min < 0 &&
                    secondaryScale!.max > 0
                ? secondaryScale
                : null);
      if (zeroScale != null) {
        final zeroY = _yForNorm(zeroScale.toNorm(0));
        _drawDashedLine(
          canvas,
          Offset(plotRect.left, zeroY),
          Offset(plotRect.right, zeroY),
          Paint()
            ..color = crosshairColor
            ..strokeWidth = 1.0,
          dash: 4,
          gap: 4,
        );
      }
    }

    canvas.save();
    canvas.clipRect(
      Rect.fromLTRB(0, plotRect.top - 12, size.width, plotRect.bottom + 12),
    );

    final bothBars =
        primaryStyle == ResolvedSeriesStyle.bar &&
        secondaryStyle == ResolvedSeriesStyle.bar &&
        primaryPoints.isNotEmpty &&
        secondaryPoints.isNotEmpty;

    // 2. Render BAR layers first (behind lines)
    if (primaryStyle == ResolvedSeriesStyle.bar && primaryPoints.isNotEmpty) {
      final pairedWithLine =
          secondaryStyle != null &&
          secondaryStyle != ResolvedSeriesStyle.bar &&
          secondaryPoints.isNotEmpty;
      _paintBars(
        canvas: canvas,
        points: primaryPoints,
        scale: primaryScale,
        color: primaryColor,
        slotIndex: bothBars ? 0 : null,
        totalSlots: bothBars ? 2 : 1,
        opacity: pairedWithLine ? 0.52 : 0.78,
      );
    }
    if (secondaryStyle == ResolvedSeriesStyle.bar &&
        secondaryPoints.isNotEmpty &&
        secondaryScale != null) {
      final pairedWithLine =
          primaryStyle != ResolvedSeriesStyle.bar && primaryPoints.isNotEmpty;
      _paintBars(
        canvas: canvas,
        points: secondaryPoints,
        scale: secondaryScale!,
        color: secondaryColor,
        slotIndex: bothBars ? 1 : null,
        totalSlots: bothBars ? 2 : 1,
        opacity: pairedWithLine ? 0.52 : 0.78,
      );
    }

    // 3. Render LINE / AREA layers in foreground (secondary first, primary on top)
    if (secondaryStyle != null &&
        secondaryStyle != ResolvedSeriesStyle.bar &&
        secondaryPoints.isNotEmpty &&
        secondaryScale != null) {
      _paintCurve(
        canvas: canvas,
        points: secondaryPoints,
        scale: secondaryScale!,
        color: secondaryColor,
        isArea: secondaryStyle == ResolvedSeriesStyle.area,
        isPrimary: false,
        kind: secondaryKind ?? AnyChartMetricKind.state,
      );
    }
    if (primaryStyle != ResolvedSeriesStyle.bar && primaryPoints.isNotEmpty) {
      _paintCurve(
        canvas: canvas,
        points: primaryPoints,
        scale: primaryScale,
        color: primaryColor,
        isArea: primaryStyle == ResolvedSeriesStyle.area,
        isPrimary: true,
        kind: primaryKind,
      );
    }

    // 4. Vertical crosshair + active highlight dots while scrubbing
    if (!compact && activeDayOffset != null) {
      final x = _xForOffset(activeDayOffset!.toDouble());
      canvas.drawLine(
        Offset(x, plotRect.top),
        Offset(x, plotRect.bottom),
        Paint()
          ..color = crosshairColor
          ..strokeWidth = 1.2,
      );
      _paintActiveHighlight(
        canvas: canvas,
        points: primaryPoints,
        scale: primaryScale,
        color: primaryColor,
        isCircle: true,
      );
      if (secondaryScale != null) {
        _paintActiveHighlight(
          canvas: canvas,
          points: secondaryPoints,
          scale: secondaryScale!,
          color: secondaryColor,
          isCircle: false,
        );
      }
    }

    canvas.restore();
  }

  void _paintBars({
    required Canvas canvas,
    required List<_PlottedDayPoint> points,
    required _AxisScale scale,
    required Color color,
    required int? slotIndex,
    required int totalSlots,
    required double opacity,
  }) {
    final buckets = AnyChartAnalyticsEngine.bucketBarSeries(
      dailyPoints: [
        for (final p in points) (dayOffset: p.dayOffset, value: p.displayValue),
      ],
      spanDays: spanDays,
    );
    if (buckets.isEmpty) return;

    final baselineY = _yForNorm(scale.toNorm(0));
    for (final b in buckets) {
      // The final bucket may cover fewer days than the others.
      final bucketSpan = b.endDayOffset - b.startDayOffset + 1;
      final rawColWidth = plotRect.width * bucketSpan / spanDays;
      final totalBarWidth = math.min(rawColWidth * 0.78, 26.0);
      final gap = math.min(2.0, totalBarWidth * 0.12);
      final singleBarWidth = totalSlots > 1
          ? (totalBarWidth - gap) / totalSlots
          : totalBarWidth;
      final centerOffset = (b.startDayOffset + b.endDayOffset) / 2.0;
      var cx = _xForOffset(centerOffset);
      if (slotIndex != null && totalSlots == 2) {
        cx += (slotIndex == 0 ? -1 : 1) * ((singleBarWidth + gap) / 2);
      }
      final valY = _yForNorm(scale.toNorm(b.value));
      final top = math.min(valY, baselineY);
      final bottom = math.max(valY, baselineY);
      final barHeight = bottom - top;

      final isActive =
          activeDayOffset != null &&
          activeDayOffset! >= b.startDayOffset &&
          activeDayOffset! <= b.endDayOffset;

      final rect = RRect.fromRectAndCorners(
        Rect.fromLTWH(cx - singleBarWidth / 2, top, singleBarWidth, barHeight),
        topLeft: valY < baselineY ? const Radius.circular(4) : Radius.zero,
        topRight: valY < baselineY ? const Radius.circular(4) : Radius.zero,
        bottomLeft: valY > baselineY ? const Radius.circular(4) : Radius.zero,
        bottomRight: valY > baselineY ? const Radius.circular(4) : Radius.zero,
      );

      final paint = Paint()
        ..color = color.withValues(alpha: isActive ? 0.92 : opacity)
        ..style = PaintingStyle.fill;
      if (barHeight > 0) canvas.drawRRect(rect, paint);
      if (!compact &&
          (isActive || (showAllDataPoints && singleBarWidth >= 4))) {
        _drawMarker(
          canvas,
          Offset(cx, valY),
          color,
          isCircle: identical(points, primaryPoints),
          radius: isActive ? 4 : 2,
        );
      }
    }
  }

  void _paintCurve({
    required Canvas canvas,
    required List<_PlottedDayPoint> points,
    required _AxisScale scale,
    required Color color,
    required bool isArea,
    required bool isPrimary,
    required AnyChartMetricKind kind,
  }) {
    final offsets = <Offset>[
      for (final p in points)
        Offset(
          _xForOffset(p.dayOffset.toDouble()),
          _yForNorm(scale.toNorm(p.displayValue)),
        ),
    ];

    if (offsets.length == 1) {
      if (!compact) {
        canvas.drawCircle(
          offsets.first,
          11.0,
          Paint()..color = color.withValues(alpha: 0.20),
        );
      }
      _drawMarker(
        canvas,
        offsets.first,
        color,
        isCircle: isPrimary,
        radius: compact ? 3.5 : 5.2,
      );
      return;
    }

    // Split into contiguous segments where long gaps (> 6 days) get a subtle
    // dashed bridge instead of a misleading solid bar.
    final linePath = Path();
    final fillPath = Path();
    final gapBridges = <(Offset, Offset)>[];

    final gap = kind == AnyChartMetricKind.dailySum ? 4 : 7;
    var segStart = 0;
    for (var i = 0; i < points.length; i++) {
      final isGapBreak =
          i > 0 && (points[i].dayOffset - points[i - 1].dayOffset) > gap;

      if (isGapBreak) {
        _appendSmoothSegment(linePath, fillPath, offsets.sublist(segStart, i));
        gapBridges.add((offsets[i - 1], offsets[i]));
        segStart = i;
      }
    }
    _appendSmoothSegment(linePath, fillPath, offsets.sublist(segStart));

    if (isArea) {
      final fillPaint = Paint()
        ..shader = ui.Gradient.linear(
          Offset(0, plotRect.top),
          Offset(0, plotRect.bottom),
          [color.withValues(alpha: 0.44), color.withValues(alpha: 0.10)],
        );
      canvas.drawPath(fillPath, fillPaint);
    }

    // Subtle dashed gap bridges
    final bridgePaint = Paint()
      ..color = color.withValues(alpha: 0.38)
      ..strokeWidth = compact ? 1.5 : 2.0
      ..strokeCap = StrokeCap.round;
    for (final (a, b) in gapBridges) {
      _drawDashedLine(canvas, a, b, bridgePaint, dash: 4, gap: 5);
    }

    // Primary foreground curve stroke
    final strokePaint = Paint()
      ..color = color
      ..strokeWidth = compact ? 2.6 : (isPrimary ? 3.2 : 2.8)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(linePath, strokePaint);

    // Always mark isolated observations, even when point markers are off.
    if (showAllDataPoints && !compact && offsets.length <= 65) {
      for (final o in offsets) {
        _drawMarker(canvas, o, color, isCircle: isPrimary, radius: 3.4);
      }
    } else if (compact) {
      const radius = 2.8;
      _drawMarker(
        canvas,
        offsets.first,
        color,
        isCircle: isPrimary,
        radius: radius,
      );
      _drawMarker(
        canvas,
        offsets.last,
        color,
        isCircle: isPrimary,
        radius: radius,
      );
    } else {
      for (var i = 0; i < points.length; i++) {
        final day = points[i].dayOffset;
        if ((i == 0 || day - points[i - 1].dayOffset > gap) &&
            (i == points.length - 1 || points[i + 1].dayOffset - day > gap)) {
          _drawMarker(
            canvas,
            offsets[i],
            color,
            isCircle: isPrimary,
            radius: 4.2,
          );
        }
      }
    }
  }

  void _appendSmoothSegment(Path linePath, Path fillPath, List<Offset> seg) {
    if (seg.isEmpty) return;
    linePath.moveTo(seg.first.dx, seg.first.dy);
    if (seg.length == 1) return;

    fillPath.moveTo(seg.first.dx, plotRect.bottom);
    fillPath.lineTo(seg.first.dx, seg.first.dy);

    for (var i = 0; i < seg.length - 1; i++) {
      final p0 = i > 0 ? seg[i - 1] : seg[i];
      final p1 = seg[i];
      final p2 = seg[i + 1];
      final p3 = i + 2 < seg.length ? seg[i + 2] : p2;

      // Clamped Catmull-Rom tension (0.18) prevents unnatural overshoot on
      // sharp peaks while preserving Train Libre's silky curve feel.
      const tension = 0.18;
      final minY = math.min(p1.dy, p2.dy);
      final maxY = math.max(p1.dy, p2.dy);
      final cp1x = p1.dx + (p2.dx - p0.dx) * tension;
      final cp1y = (p1.dy + (p2.dy - p0.dy) * tension).clamp(minY, maxY);
      final cp2x = p2.dx - (p3.dx - p1.dx) * tension;
      final cp2y = (p2.dy - (p3.dy - p1.dy) * tension).clamp(minY, maxY);

      linePath.cubicTo(cp1x, cp1y, cp2x, cp2y, p2.dx, p2.dy);
      fillPath.cubicTo(cp1x, cp1y, cp2x, cp2y, p2.dx, p2.dy);
    }

    fillPath.lineTo(seg.last.dx, plotRect.bottom);
    fillPath.close();
  }

  void _paintActiveHighlight({
    required Canvas canvas,
    required List<_PlottedDayPoint> points,
    required _AxisScale scale,
    required Color color,
    required bool isCircle,
  }) {
    if ((isCircle ? primaryStyle : secondaryStyle) == ResolvedSeriesStyle.bar) {
      return;
    }
    final target = activeDayOffset;
    if (target == null) return;
    for (final p in points) {
      if (p.dayOffset == target) {
        final center = Offset(
          _xForOffset(p.dayOffset.toDouble()),
          _yForNorm(scale.toNorm(p.displayValue)),
        );
        canvas.drawCircle(
          center,
          10.0,
          Paint()..color = color.withValues(alpha: 0.22),
        );
        _drawMarker(canvas, center, color, isCircle: isCircle, radius: 5.2);
        break;
      }
    }
  }

  void _drawMarker(
    Canvas canvas,
    Offset center,
    Color color, {
    required bool isCircle,
    required double radius,
  }) {
    final fill = Paint()
      ..color = color
      ..style = PaintingStyle.fill;
    final stroke = Paint()
      ..color = dotStrokeColor
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    if (isCircle) {
      canvas.drawCircle(center, radius, fill);
      canvas.drawCircle(center, radius, stroke);
    } else {
      final rect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: center,
          width: radius * 1.9,
          height: radius * 1.9,
        ),
        const Radius.circular(2.5),
      );
      canvas.drawRRect(rect, fill);
      canvas.drawRRect(rect, stroke);
    }
  }

  void _drawDashedLine(
    Canvas canvas,
    Offset start,
    Offset end,
    Paint paint, {
    required double dash,
    required double gap,
  }) {
    final total = (end - start).distance;
    if (total <= 0) return;
    final dir = (end - start) / total;
    var dist = 0.0;
    while (dist < total) {
      final segEnd = math.min(total, dist + dash);
      canvas.drawLine(start + dir * dist, start + dir * segEnd, paint);
      dist += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _AnyTimeSeriesPainter oldDelegate) {
    return oldDelegate.primaryPoints != primaryPoints ||
        oldDelegate.secondaryPoints != secondaryPoints ||
        oldDelegate.primaryStyle != primaryStyle ||
        oldDelegate.secondaryStyle != secondaryStyle ||
        oldDelegate.primaryColor != primaryColor ||
        oldDelegate.secondaryColor != secondaryColor ||
        oldDelegate.activeDayOffset != activeDayOffset ||
        oldDelegate.showAllDataPoints != showAllDataPoints ||
        oldDelegate.spanDays != spanDays;
  }
}

class _AnyScatterPainter extends CustomPainter {
  const _AnyScatterPainter({
    required this.plotRect,
    required this.xs,
    required this.ys,
    required this.xScale,
    required this.yScale,
    required this.dotColor,
    required this.trendColor,
    required this.gridColor,
    required this.strokeColor,
    required this.slope,
    required this.intercept,
    required this.activeIndex,
  });

  final Rect plotRect;
  final List<double> xs;
  final List<double> ys;
  final _AxisScale xScale;
  final _AxisScale yScale;
  final Color dotColor;
  final Color trendColor;
  final Color gridColor;
  final Color strokeColor;
  final double? slope;
  final double? intercept;
  final int? activeIndex;

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1.0;

    for (final norm in const [0.0, 0.5, 1.0]) {
      final y = plotRect.bottom - norm * plotRect.height;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
      final x = plotRect.left + norm * plotRect.width;
      canvas.drawLine(
        Offset(x, plotRect.top),
        Offset(x, plotRect.bottom),
        gridPaint,
      );
    }

    canvas.save();
    canvas.clipRect(plotRect.inflate(6));

    // Regression trendline
    if (slope != null && intercept != null) {
      final yAtMin = slope! * xScale.min + intercept!;
      final yAtMax = slope! * xScale.max + intercept!;
      final pStart = Offset(
        plotRect.left,
        plotRect.bottom - yScale.toNorm(yAtMin) * plotRect.height,
      );
      final pEnd = Offset(
        plotRect.right,
        plotRect.bottom - yScale.toNorm(yAtMax) * plotRect.height,
      );
      final trendPaint = Paint()
        ..color = trendColor.withValues(alpha: 0.72)
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round;

      final total = (pEnd - pStart).distance;
      if (total > 0) {
        final dir = (pEnd - pStart) / total;
        var d = 0.0;
        while (d < total) {
          final next = math.min(total, d + 6.0);
          canvas.drawLine(pStart + dir * d, pStart + dir * next, trendPaint);
          d += 11.0;
        }
      }
    }

    // Scatter points
    final fillPaint = Paint()
      ..color = dotColor.withValues(alpha: 0.75)
      ..style = PaintingStyle.fill;
    final borderPaint = Paint()
      ..color = strokeColor
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    for (var i = 0; i < xs.length; i++) {
      final isActive = i == activeIndex;
      final center = Offset(
        plotRect.left + xScale.toNorm(xs[i]) * plotRect.width,
        plotRect.bottom - yScale.toNorm(ys[i]) * plotRect.height,
      );
      if (isActive) {
        canvas.drawCircle(
          center,
          12,
          Paint()..color = dotColor.withValues(alpha: 0.22),
        );
      }
      final r = isActive ? 6.5 : 4.8;
      canvas.drawCircle(center, r, fillPaint);
      canvas.drawCircle(center, r, borderPaint);
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _AnyScatterPainter oldDelegate) {
    return oldDelegate.xs != xs ||
        oldDelegate.ys != ys ||
        oldDelegate.activeIndex != activeIndex ||
        oldDelegate.dotColor != dotColor ||
        oldDelegate.trendColor != trendColor;
  }
}
