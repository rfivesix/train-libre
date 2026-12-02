import 'package:material_ui/material_ui.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

import '../../statistics/domain/analytics_state.dart';
import '../../statistics/domain/consistency_domain_service.dart';
import '../../statistics/domain/consistency_payload_models.dart';
import '../../workout/data/sources/workout_local_data_source.dart';
import '../../workout/domain/models/workout_log.dart';
import '../../workout/presentation/workout_log_detail_screen.dart';
import '../../app/presentation/widgets/glass_bottom_menu.dart';
import '../../../generated/app_localizations.dart';
import '../../../util/design_constants.dart';
import 'widgets/analytics_chart_defaults.dart';
import 'widgets/training_heatmap.dart';
import '../../../widgets/common/global_app_bar.dart';
import '../../../widgets/common/period_page_view.dart';
import '../../statistics/domain/calendar_period_sequence.dart';
import '../../../widgets/common/seamless_loading_overlay.dart';
import '../../../widgets/common/common.dart';

import 'package:provider/provider.dart';

import '../../../services/unit_service.dart';
import '../../../util/timeframe_label_formatter.dart';
import '../../../widgets/common/platform_adaptive_pickers.dart'
    as adaptive_pickers;
import '../../statistics/domain/timeframe_block.dart';

import 'dart:async';
import 'dart:math' as math;

import '../../../services/telemetry/telemetry_service.dart';

enum _ConsistencyMetric { volume, duration, frequency }

class ConsistencyTrackerScreen extends StatefulWidget {
  final TimeframeBlock initialBlock;
  final bool initialIsRolling;

  const ConsistencyTrackerScreen({
    super.key,
    this.initialBlock = TimeframeBlock.threeMonths,
    this.initialIsRolling = true,
  }) : _embedded = false,
       _initialAnchor = null,
       _initialMetric = _ConsistencyMetric.volume,
       _onMetricChanged = null;

  const ConsistencyTrackerScreen._page({
    required this.initialBlock,
    required this.initialIsRolling,
    required DateTime anchor,
    required _ConsistencyMetric metric,
    required this._onMetricChanged,
  }) : _embedded = true,
       _initialAnchor = anchor,
       _initialMetric = metric;
  final bool _embedded;
  final DateTime? _initialAnchor;
  final _ConsistencyMetric _initialMetric;
  final ValueChanged<_ConsistencyMetric>? _onMetricChanged;

  @override
  State<ConsistencyTrackerScreen> createState() =>
      _ConsistencyTrackerScreenState();
}

class _ConsistencyTrackerScreenState extends State<ConsistencyTrackerScreen> {
  bool _isRolling = true;
  TimeframeBlock _activeBlock = TimeframeBlock.threeMonths;
  DateTime _anchorDate = DateTime.now();

  final List<TimeframeBlock> _validBlocks = const [
    TimeframeBlock.month,
    TimeframeBlock.threeMonths,
    TimeframeBlock.sixMonths,
    TimeframeBlock.year,
  ];

  List<String> _timeRanges(AppLocalizations l10n) => [
    l10n.filter1MonthShort,
    l10n.filter3MonthsShort,
    l10n.filter6MonthsShort,
    l10n.filter1YearShort,
  ];

  bool _isLoading = true;
  TrainingStatsPayload _trainingStats = const TrainingStatsPayload(
    totalWorkouts: 0,
    thisWeekCount: 0,
    avgPerWeek: 0.0,
    streakWeeks: 0,
  );
  List<WeeklyConsistencyMetricPayload> _weeklyMetrics = const [];
  Map<DateTime, int> _timeframeWorkoutDayCounts = const {};
  _ConsistencyMetric _selectedMetric = _ConsistencyMetric.volume;
  DateTime? _selectedDay;
  int _timeframeLoadGeneration = 0;

  @override
  void initState() {
    super.initState();
    _activeBlock = _validBlocks.contains(widget.initialBlock)
        ? widget.initialBlock
        : TimeframeBlock.month;
    _isRolling = widget.initialIsRolling;
    _anchorDate = widget._initialAnchor ?? _anchorDate;
    _selectedMetric = widget._initialMetric;
    if (!widget._embedded) {
      unawaited(
        TelemetryService.instance.trackScreenView(
          screenName: ScreenName.consistencyTracker,
        ),
      );
    }
    _loadTimeframeData();
  }

  @override
  void didUpdateWidget(ConsistencyTrackerScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget._embedded && widget._initialMetric != oldWidget._initialMetric) {
      _selectedMetric = widget._initialMetric;
    }
  }

  Future<void> _loadTimeframeData() async {
    final generation = ++_timeframeLoadGeneration;
    setState(() => _isLoading = true);
    final bounds = _isRolling
        ? _activeBlock.getRollingBounds()
        : _activeBlock.getBounds(_anchorDate, DateTime(2020));
    final untilDate = _isRolling ? DateTime.now() : bounds.end;

    final weeksBack = switch (_activeBlock) {
      TimeframeBlock.month => 4,
      TimeframeBlock.threeMonths => 13,
      TimeframeBlock.sixMonths => 26,
      TimeframeBlock.year => 52,
      _ => 4,
    };

    final daysBack = DateTime.now()
        .difference(bounds.start)
        .inDays
        .clamp(1, 3650);

    final stats = WorkoutLocalDataSource.instance.getTrainingStats();
    final weekly = WorkoutLocalDataSource.instance.getWeeklyConsistencyMetrics(
      weeksBack: weeksBack,
      untilDate: untilDate,
    );
    final dayCounts = WorkoutLocalDataSource.instance.getWorkoutDayCounts(
      daysBack: daysBack + 7,
    );

    final results = await Future.wait([stats, weekly, dayCounts]);
    if (!mounted || generation != _timeframeLoadGeneration) return;

    final rangeStart = _normalize(bounds.start);
    final rangeEnd = _normalize(bounds.end);
    final keepSelected =
        _selectedDay != null &&
        !_selectedDay!.isBefore(rangeStart) &&
        !_selectedDay!.isAfter(rangeEnd);

    setState(() {
      _trainingStats = TrainingStatsPayload.fromMap(
        results[0] as Map<String, dynamic>,
      );
      _weeklyMetrics = (results[1] as List<Map<String, dynamic>>)
          .map(WeeklyConsistencyMetricPayload.fromMap)
          .toList();
      _timeframeWorkoutDayCounts = results[2] as Map<DateTime, int>;
      if (!keepSelected) {
        _selectedDay = null;
      }
      _isLoading = false;
    });
  }

  int _computeMaxStreak(List<WeeklyConsistencyMetricPayload> weeklyMetrics) {
    int maxStreak = 0;
    int currentStreak = 0;
    for (final m in weeklyMetrics) {
      if (m.count > 0) {
        currentStreak++;
        if (currentStreak > maxStreak) {
          maxStreak = currentStreak;
        }
      } else {
        currentStreak = 0;
      }
    }
    return maxStreak;
  }

  DateTime _normalize(DateTime date) =>
      DateTime(date.year, date.month, date.day);

  int _dailyCount(DateTime day) =>
      _timeframeWorkoutDayCounts[_normalize(day)] ?? 0;

  double _metricValue(WeeklyConsistencyMetricPayload row) {
    return switch (_selectedMetric) {
      _ConsistencyMetric.volume => row.tonnage,
      _ConsistencyMetric.duration => row.durationMinutes,
      _ConsistencyMetric.frequency => row.count.toDouble(),
    };
  }

  String _metricUnit(AppLocalizations l10n) {
    return switch (_selectedMetric) {
      _ConsistencyMetric.volume => context.read<UnitService>().suffixFor(
        UnitDimension.weight,
      ),
      _ConsistencyMetric.duration => 'min',
      _ConsistencyMetric.frequency => l10n.workoutsLabel,
    };
  }

  String _formatAxisValue(double value) {
    final roundedValue = value.round();
    if (_selectedMetric == _ConsistencyMetric.volume) {
      if (roundedValue >= 1000) {
        return '${(roundedValue / 1000).round()}k';
      }
      return '$roundedValue';
    }
    return '$roundedValue';
  }

  String _formatWeekRange(
    BuildContext context,
    WeeklyConsistencyMetricPayload row,
  ) {
    final format = DateFormat.Md(Localizations.localeOf(context).toString());
    final start = _normalize(row.weekStart);
    final end = start.add(const Duration(days: 6));
    return '${format.format(start)} – ${format.format(end)}';
  }

  double _chartBarWidth(int numberOfWeeks) {
    if (numberOfWeeks > 26) return 4;
    if (numberOfWeeks > 13) return 7;
    return 12;
  }

  double _chartInterval(List<WeeklyConsistencyMetricPayload> metrics) {
    final maxValue = metrics.fold<double>(
      0,
      (currentMax, metric) => math.max(currentMax, _metricValue(metric)),
    );
    if (maxValue <= 0) return 1;

    final roughInterval = maxValue / 5;
    final magnitude = math.pow(
      10,
      (math.log(roughInterval) / math.ln10).floor(),
    );
    final normalized = roughInterval / magnitude;
    final multiplier = normalized <= 1
        ? 1
        : normalized <= 2
        ? 2
        : normalized <= 5
        ? 5
        : 10;
    return (multiplier * magnitude).toDouble();
  }

  double _chartMaxY(
    List<WeeklyConsistencyMetricPayload> metrics,
    double interval,
  ) {
    final maxValue = metrics.fold<double>(
      0,
      (currentMax, metric) => math.max(currentMax, _metricValue(metric)),
    );
    return (maxValue / interval).ceil() * interval;
  }

  double get _yAxisReservedSize {
    return switch (_selectedMetric) {
      _ConsistencyMetric.volume => 36,
      _ConsistencyMetric.duration => 30,
      _ConsistencyMetric.frequency => 20,
    };
  }

  Widget _yAxisTick(BuildContext context, double value) {
    return SizedBox(
      width: _yAxisReservedSize,
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.centerRight,
        child: Text(
          _formatAxisValue(value),
          maxLines: 1,
          softWrap: false,
          textAlign: TextAlign.right,
          style: Theme.of(context).textTheme.labelSmall,
        ),
      ),
    );
  }

  bool _shouldShowWeekLabel({required int index, required int total}) {
    if (total <= 6 || index == 0 || index == total - 1) return true;

    // Keep at most about six labels on compact phone charts. The individual
    // weekly values remain accessible through the bar tooltip.
    final interval = (total / 5).ceil();
    return index % interval == 0;
  }

  @override
  Widget build(BuildContext context) {
    if (widget._embedded && !_isLoading) PeriodPageReady.report(context);
    final l10n = AppLocalizations.of(context)!;

    final hasNoData = _weeklyMetrics.isEmpty;
    final bounds = _isRolling
        ? _activeBlock.getRollingBounds()
        : _activeBlock.getBounds(_anchorDate, DateTime(2020));
    final displayMetrics = hasNoData
        ? getMockWeeklyMetrics(bounds)
        : _weeklyMetrics;
    final displayStats = hasNoData ? getMockTrainingStats() : _trainingStats;

    final trainingDaysPerWeek = hasNoData
        ? 2.5
        : (_isRolling
              ? ConsistencyDomainService.computeTrainingDaysPerWeekLast4(
                  workoutDayCounts: _timeframeWorkoutDayCounts,
                )
              : ((_timeframeWorkoutDayCounts.entries
                        .where(
                          (e) =>
                              (e.key.isAfter(bounds.start) ||
                                  e.key.isAtSameMomentAs(bounds.start)) &&
                              (e.key.isBefore(bounds.end) ||
                                  e.key.isAtSameMomentAs(bounds.end)) &&
                              e.value > 0,
                        )
                        .length) /
                    (_weeklyMetrics.isEmpty
                        ? 1.0
                        : _weeklyMetrics.length.toDouble())));

    final rhythmDelta = hasNoData
        ? 0.5
        : ConsistencyDomainService.computeRhythmDelta(
            weeklyMetrics: _weeklyMetrics,
          );

    final rollingConsistency = hasNoData
        ? 80.0
        : ConsistencyDomainService.rollingConsistencyPercent(
            weeklyMetrics: _weeklyMetrics,
          );

    final double topPadding = widget._embedded
        ? MediaQuery.paddingOf(context).top
        : MediaQuery.paddingOf(context).top + kToolbarHeight + 56;

    Widget bodyContent = _buildBodyContent(
      context,
      bounds,
      hasNoData ? _mockHeatmapDayCounts(bounds) : _timeframeWorkoutDayCounts,
      displayStats,
      displayMetrics,
      trainingDaysPerWeek,
      rhythmDelta,
      rollingConsistency,
      _isRolling,
      l10n,
    );

    if (hasNoData) {
      bodyContent = ActiveGapOverlay(
        message: l10n.emptyStateActiveGapOverlay,
        background: Skeletonizer(
          enabled: true,
          child: IgnorePointer(child: bodyContent),
        ),
      );
    }

    final timeframeFilter = TimeRangeFilter(
      ranges: _timeRanges(l10n),
      selectedIndex: _validBlocks.indexOf(_activeBlock),
      onSelected: (index) {
        setState(() {
          _activeBlock = _validBlocks[index];
          _isRolling = _activeBlock != TimeframeBlock.maxBlock;
          _anchorDate = DateTime.now();
        });
        _loadTimeframeData();
      },
      onPrevious: () {
        setState(() {
          final currentBounds = _activeBlock.getBounds(
            DateTime.now(),
            DateTime(2020),
          );
          final myBounds = _activeBlock.getBounds(_anchorDate, DateTime(2020));
          final isOngoing =
              !_isRolling &&
              myBounds.start.isAtSameMomentAs(currentBounds.start);

          if (isOngoing) {
            _isRolling = true;
          } else if (_isRolling) {
            _isRolling = false;
            _anchorDate = _activeBlock.shift(DateTime.now(), -1);
          } else {
            _anchorDate = _activeBlock.shift(_anchorDate, -1);
          }
        });
        _loadTimeframeData();
      },
      onNext: () {
        setState(() {
          if (_isRolling) {
            _isRolling = false;
            _anchorDate = DateTime.now();
          } else {
            final previousAnchor = _activeBlock.shift(DateTime.now(), -1);
            final previousBounds = _activeBlock.getBounds(
              previousAnchor,
              DateTime(2020),
            );
            final myBounds = _activeBlock.getBounds(
              _anchorDate,
              DateTime(2020),
            );
            final isPreviousToOngoing =
                !_isRolling &&
                myBounds.start.isAtSameMomentAs(previousBounds.start);

            if (isPreviousToOngoing) {
              _isRolling = true;
            } else {
              _anchorDate = _activeBlock.shift(_anchorDate, 1);
            }
          }
        });
        _loadTimeframeData();
      },
      displayDate: _isRolling
          ? TimeframeLabelFormatter.formatRolling(_activeBlock, l10n)
          : TimeframeLabelFormatter.format(_activeBlock, _anchorDate, l10n),
      onTapDateDisplay: () async {
        final selected = await adaptive_pickers.showAdaptiveTimeframePicker(
          context: context,
          activeBlock: _activeBlock,
          initialAnchor: _anchorDate,
          earliestAvailableDay: DateTime(2020),
          initialIsRolling: _isRolling,
        );
        if (selected != null) {
          setState(() {
            _anchorDate = selected.anchorDate;
            _isRolling = selected.isRolling;
          });
          _loadTimeframeData();
        }
      },
      nextEnabled: _isRolling
          ? true
          : !_activeBlock
                .getBounds(_anchorDate, DateTime(2020))
                .start
                .isAtSameMomentAs(
                  _activeBlock.getBounds(DateTime.now(), DateTime(2020)).start,
                ),
    );

    final scaffold = Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlobalAppBar(
        title: l10n.consistencyTrackerTitle,
        bottom: timeframeFilter,
      ),
      body: SeamlessLoadingOverlay(
        isLoading: _isLoading,
        isEmpty: false, // Handle empty state at timeframe/content level
        extendBodyBehindAppBar: true,
        child: SingleChildScrollView(
          controller: PeriodScrollController.maybeOf(context),
          padding: DesignConstants.screenPadding.copyWith(
            top: topPadding + DesignConstants.spacingS,
            bottom: DesignConstants.bottomContentSpacer,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [bodyContent],
          ),
        ),
      ),
    );
    if (widget._embedded) return scaffold.body!;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: scaffold.appBar,
      body: CalendarPeriodPageView(
        waitForPageReady: true,
        block: _activeBlock,
        selection: CalendarPeriodSelection(
          anchor: _anchorDate,
          isRolling: _isRolling,
        ),
        onChanged: (selection) {
          setState(() {
            _anchorDate = selection.anchor;
            _isRolling = selection.isRolling;
          });
          _loadTimeframeData();
        },
        builder: (context, selection) => ConsistencyTrackerScreen._page(
          initialBlock: _activeBlock,
          initialIsRolling: selection.isRolling,
          anchor: selection.anchor,
          metric: _selectedMetric,
          onMetricChanged: (value) => setState(() => _selectedMetric = value),
        ),
      ),
    );
  }

  Widget _calendarLegend(AppLocalizations l10n) {
    Widget item(String count, double alpha) {
      return Tooltip(
        message: '$count ${l10n.workoutsLabel}',
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary
                    .withValues(alpha: alpha),
                borderRadius: BorderRadius.circular(2.5),
              ),
            ),
            const SizedBox(width: 4),
            Text(count, style: Theme.of(context).textTheme.labelSmall),
          ],
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        item('1', TrainingHeatmap.alphaForCount(1)),
        const SizedBox(width: 8),
        item('2', TrainingHeatmap.alphaForCount(2)),
        const SizedBox(width: 8),
        item('3+', TrainingHeatmap.alphaForCount(3)),
      ],
    );
  }

  Map<DateTime, int> _mockHeatmapDayCounts(DateTimeRange range) {
    final counts = <DateTime, int>{};
    final start = _normalize(range.start);
    final end = _normalize(range.end);
    var day = start;
    var index = 0;
    while (!day.isAfter(end)) {
      if (index % 3 == 0) {
        counts[day] = (index % 3) + 1;
      } else if (index % 5 == 0) {
        counts[day] = 2;
      }
      day = day.add(const Duration(days: 1));
      index++;
    }
    return counts;
  }

  List<WeeklyConsistencyMetricPayload> getMockWeeklyMetrics(
    DateTimeRange range,
  ) {
    final start = range.start;
    final end = range.end;
    final duration = end.difference(start);
    final weeks = (duration.inDays / 7).ceil().clamp(4, 52);

    return List.generate(weeks, (i) {
      final date = start.add(Duration(days: i * 7));
      return WeeklyConsistencyMetricPayload(
        weekStart: date,
        weekLabel: 'W${i + 1}',
        count: i % 3 + 1,
        durationMinutes: 45.0 + (i % 2) * 15.0,
        tonnage: 1500.0 + i * 200.0,
      );
    });
  }

  TrainingStatsPayload getMockTrainingStats() {
    return const TrainingStatsPayload(
      totalWorkouts: 24,
      thisWeekCount: 3,
      avgPerWeek: 2.5,
      streakWeeks: 4,
    );
  }

  Widget _buildBodyContent(
    BuildContext context,
    DateTimeRange bounds,
    Map<DateTime, int> heatmapCounts,
    TrainingStatsPayload stats,
    List<WeeklyConsistencyMetricPayload> weeklyMetrics,
    double trainingDaysPerWeek,
    double rhythmDelta,
    double rollingConsistency,
    bool isRolling,
    AppLocalizations l10n,
  ) {
    // ⚡ Bolt Optimization: Single-pass loop for sum aggregation
    // Replaces `.map().fold()`, preventing intermediate Iterable allocation on every UI render.
    int timeframeTotalWorkouts = 0;
    if (weeklyMetrics.isNotEmpty) {
      for (final metric in weeklyMetrics) {
        timeframeTotalWorkouts += metric.count;
      }
    }
    final total = isRolling ? stats.totalWorkouts : timeframeTotalWorkouts;
    final streak = isRolling
        ? stats.streakWeeks
        : _computeMaxStreak(weeklyMetrics);
    final avgPerWeek = isRolling
        ? stats.avgPerWeek
        : (weeklyMetrics.isEmpty
              ? 0.0
              : timeframeTotalWorkouts / weeklyMetrics.length.toDouble());

    final timeframeSubtitle = l10n.analyticsInTimeframe;
    final chartInterval = _chartInterval(weeklyMetrics);
    final chartMaxY = _chartMaxY(weeklyMetrics, chartInterval);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSectionHeader(title: l10n.analyticsKpisHeader),
        Column(
          children: [
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: ValueSummaryCard(
                      label: l10n.workoutsLabel,
                      value: '$timeframeTotalWorkouts',
                      subtitle: isRolling
                          ? l10n.analyticsThisWeekSummary(stats.thisWeekCount)
                          : timeframeSubtitle,
                    ),
                  ),
                  const SizedBox(width: DesignConstants.spacingS),
                  Expanded(
                    child: ValueSummaryCard(
                      label: l10n.avgPerWeekLabel,
                      value: avgPerWeek.toStringAsFixed(1),
                      subtitle: l10n.analyticsTrainingDaysCompact(
                        trainingDaysPerWeek.toStringAsFixed(1),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: DesignConstants.spacingS),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: ValueSummaryCard(
                      label: l10n.streakLabel,
                      value: '$streak',
                      subtitle: isRolling
                          ? l10n.analyticsConsecutiveWeeks
                          : timeframeSubtitle,
                    ),
                  ),
                  const SizedBox(width: DesignConstants.spacingS),
                  Expanded(
                    child: ValueSummaryCard(
                      label: l10n.analyticsRollingConsistency,
                      value: '${rollingConsistency.toStringAsFixed(0)}%',
                      subtitle: l10n.analyticsAtLeast2PerWeekCompact,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: DesignConstants.spacingM),
        AppSectionHeader(
          title: l10n.consistencyTrackerTitle,
          action: PlatformAdaptiveChipDropdown<_ConsistencyMetric>(
            selectedValue: _selectedMetric,
            onSelected: (val) {
              setState(() => _selectedMetric = val);
              widget._onMetricChanged?.call(val);
            },
            items: [
              PlatformAdaptivePopupMenuItem(
                value: _ConsistencyMetric.volume,
                label: l10n.metricsVolumeLifted,
              ),
              PlatformAdaptivePopupMenuItem(
                value: _ConsistencyMetric.duration,
                label: l10n.durationLabel,
              ),
              PlatformAdaptivePopupMenuItem(
                value: _ConsistencyMetric.frequency,
                label: l10n.workoutsPerWeekLabel,
              ),
            ],
          ),
        ),
        const SizedBox(height: DesignConstants.spacingS),
        RepaintBoundary(
          child: SizedBox(
            height: 210,
            child:
                (weeklyMetrics.isEmpty ||
                    weeklyMetrics.every((m) => _metricValue(m) <= 0))
                ? AnalyticsChartDefaults.stateView(
                    context: context,
                    l10n: l10n,
                    status: AnalyticsStatus.empty,
                    emptyLabel: l10n.noWorkoutDataLabel,
                    height: 210,
                  )
                : BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      minY: 0,
                      maxY: chartMaxY,
                      borderData: AnalyticsChartDefaults.noBorder,
                      gridData: AnalyticsChartDefaults.themeAwareCompactGrid(
                        context,
                      ),
                      barTouchData: BarTouchData(
                        enabled: true,
                        touchTooltipData: BarTouchTooltipData(
                          fitInsideHorizontally: true,
                          fitInsideVertically: true,
                          tooltipBorderRadius: BorderRadius.circular(16),
                          tooltipMargin: 12,
                          tooltipPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          getTooltipColor: (_) {
                            final isDark =
                                Theme.of(context).brightness == Brightness.dark;
                            return isDark
                                ? DesignConstants.summaryCardDarkMode
                                : DesignConstants.summaryCardSecondaryLightMode;
                          },
                          tooltipBorder: BorderSide(
                            color: Theme.of(context).colorScheme.onSurface
                                .withValues(alpha: 0.08),
                          ),
                          getTooltipItem: (group, groupIndex, rod, rodIndex) {
                            final i = group.x.toInt();
                            if (i < 0 || i >= weeklyMetrics.length) {
                              return null;
                            }
                            final row = weeklyMetrics[i];
                            return BarTooltipItem(
                              '${_formatWeekRange(context, row)}\n${_metricValue(row).round()} ${_metricUnit(l10n)}',
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface,
                                    fontWeight: FontWeight.w600,
                                  ) ??
                                  TextStyle(
                                    color: Theme.of(context)
                                        .colorScheme
                                        .onSurface,
                                  ),
                            );
                          },
                        ),
                      ),
                      titlesData: AnalyticsChartDefaults.standardTitles(
                        leftTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            interval: chartInterval,
                            reservedSize: _yAxisReservedSize,
                            getTitlesWidget: (value, meta) =>
                                _yAxisTick(context, value),
                          ),
                        ),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            reservedSize: 30,
                            getTitlesWidget: (value, meta) {
                              final i = value.toInt();
                              if (i < 0 ||
                                  i >= weeklyMetrics.length ||
                                  !_shouldShowWeekLabel(
                                    index: i,
                                    total: weeklyMetrics.length,
                                  )) {
                                return const SizedBox.shrink();
                              }
                              final label = weeklyMetrics[i].weekLabel;
                              return AnalyticsChartDefaults.tickLabel(
                                context,
                                label,
                              );
                            },
                          ),
                        ),
                      ),
                      barGroups: weeklyMetrics.asMap().entries.map((entry) {
                        final value = _metricValue(entry.value);
                        final isEmptyWeek = value <= 0;
                        final displayY = isEmptyWeek
                            ? (chartMaxY > 0 ? chartMaxY * 0.025 : 0.05)
                            : value;
                        return BarChartGroupData(
                          x: entry.key,
                          barRods: [
                            BarChartRodData(
                              toY: displayY,
                              width: _chartBarWidth(weeklyMetrics.length),
                              borderRadius: BorderRadius.circular(4),
                              color: isEmptyWeek
                                  ? Theme.of(context).colorScheme.onSurface
                                        .withValues(alpha: 0.14)
                                  : Theme.of(context).colorScheme.primary
                                        .withValues(
                                          alpha: _weeklyBarAlpha(
                                            index: entry.key,
                                            total: weeklyMetrics.length,
                                          ),
                                        ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'X: ${l10n.analyticsViewWeek} · ${_isRolling ? TimeframeLabelFormatter.formatRolling(_activeBlock, l10n) : TimeframeLabelFormatter.format(_activeBlock, _anchorDate, l10n)}',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: DesignConstants.spacingM),
        AppSectionHeader(
          title: l10n.trainingCalendarLabel,
          action: _calendarLegend(l10n),
        ),
        const SizedBox(height: DesignConstants.spacingXS),
        RepaintBoundary(
          child: TrainingHeatmap(
            startDate: bounds.start,
            endDate: bounds.end,
            dayCounts: heatmapCounts,
            selectedDay: _selectedDay,
            onDayTap: (selectedDay) {
              setState(() => _selectedDay = selectedDay);
              if (_dailyCount(selectedDay) > 0) {
                unawaited(_openDayWorkouts(selectedDay));
              }
            },
          ),
        ),
        if (_selectedDay != null) ...[
          const SizedBox(height: DesignConstants.spacingS),
          Text(
            l10n.analyticsSelectedDayWorkouts(
              '${_selectedDay!.day}.${_selectedDay!.month}.${_selectedDay!.year}',
              _dailyCount(_selectedDay!),
            ),
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
        const SizedBox(height: DesignConstants.spacingM),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l10n.analyticsTotalSessions,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            Text(
              '$total',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _openDayWorkouts(DateTime day) async {
    final start = DateTime(day.year, day.month, day.day);
    final end = DateTime(day.year, day.month, day.day, 23, 59, 59);
    final logs = await WorkoutLocalDataSource.instance
        .getWorkoutLogsForDateRange(start, end);
    if (!mounted || logs.isEmpty) return;

    final validLogs = logs.where((w) => w.id != null).toList(growable: false);
    if (validLogs.isEmpty) return;

    if (validLogs.length == 1) {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => WorkoutLogDetailScreen(logId: validLogs.first.id!),
        ),
      );
      return;
    }

    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final timeFormat = DateFormat.Hm(locale);

    showGlassBottomMenu(
      context: context,
      title: l10n.analyticsSelectWorkout,
      contentBuilder: (ctx, close) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final log in validLogs)
              _WorkoutDayPickerRow(
                log: log,
                timeFormat: timeFormat,
                fallbackTitle: l10n.workoutsLabel,
                onTap: () {
                  close();
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => WorkoutLogDetailScreen(logId: log.id!),
                    ),
                  );
                },
              ),
          ],
        );
      },
    );
  }

  double _weeklyBarAlpha({required int index, required int total}) {
    if (total <= 1) return 1.0;
    final fraction = index / (total - 1);
    return 0.45 + fraction * 0.55;
  }
}

class _WorkoutDayPickerRow extends StatelessWidget {
  const _WorkoutDayPickerRow({
    required this.log,
    required this.timeFormat,
    required this.fallbackTitle,
    required this.onTap,
  });

  final WorkoutLog log;
  final DateFormat timeFormat;
  final String fallbackTitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final routineName = log.routineName?.trim();
    final title = (routineName != null && routineName.isNotEmpty)
        ? routineName
        : fallbackTitle;
    final startStr = timeFormat.format(log.startTime);
    final durationMinutes = log.endTime?.difference(log.startTime).inMinutes;
    final subtitle = durationMinutes != null && durationMinutes > 0
        ? '$startStr · $durationMinutes min'
        : startStr;

    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
