import '../../statistics/domain/timeframe_block.dart';

import 'package:material_ui/material_ui.dart';

import '../../statistics/presentation/widgets/body_nutrition_normalized_trend_chart.dart';
import '../../statistics/presentation/statistics_formatter.dart';
import '../../../generated/app_localizations.dart';
import '../../../util/body_nutrition_analytics_utils.dart';
import '../../../util/design_constants.dart';
import '../../../widgets/common/global_app_bar.dart';
import '../../../widgets/common/period_page_view.dart';
import '../../statistics/domain/calendar_period_sequence.dart';

import '../../../widgets/common/common.dart';

import 'package:provider/provider.dart';

import '../../../services/unit_service.dart';
import '../../../util/timeframe_label_formatter.dart';
import '../../../widgets/common/platform_adaptive_pickers.dart'
    as adaptive_pickers;

import 'package:skeletonizer/skeletonizer.dart';

import 'dart:async';

import '../../../services/telemetry/telemetry_service.dart';

typedef BodyNutritionAnalyticsLoader =
    Future<BodyNutritionAnalyticsResult> Function({
      required TimeframeBlock selectedBlockType,
      required DateTime anchorDate,
      bool isRolling,
    });

class BodyNutritionCorrelationScreen extends StatefulWidget {
  final TimeframeBlock initialBlock;
  final DateTime? initialAnchorDate;
  final bool initialIsRolling;
  final BodyNutritionAnalyticsLoader? analyticsLoader;

  const BodyNutritionCorrelationScreen({
    super.key,
    this.initialBlock = TimeframeBlock.month,
    this.initialAnchorDate,
    this.initialIsRolling = true,
    this.analyticsLoader,
  }) : _embedded = false;

  const BodyNutritionCorrelationScreen._page({
    required this.initialBlock,
    required this.initialAnchorDate,
    required this.initialIsRolling,
    required this.analyticsLoader,
  }) : _embedded = true;
  final bool _embedded;

  @override
  State<BodyNutritionCorrelationScreen> createState() =>
      _BodyNutritionCorrelationScreenState();
}

class _BodyNutritionCorrelationScreenState
    extends State<BodyNutritionCorrelationScreen> {
  bool _isRolling = true;
  bool _isLoading = true;

  TimeframeBlock _activeBlock = TimeframeBlock.month;
  DateTime _anchorDate = DateTime.now();

  final List<TimeframeBlock> _validBlocks = const [
    TimeframeBlock.week,
    TimeframeBlock.month,
    TimeframeBlock.threeMonths,
    TimeframeBlock.sixMonths,
    TimeframeBlock.year,
    TimeframeBlock.maxBlock,
  ];

  BodyNutritionAnalyticsResult? _analytics;
  int _loadEpoch = 0;

  @override
  void initState() {
    super.initState();
    if (!widget._embedded) {
      unawaited(
        TelemetryService.instance.trackScreenView(
          screenName: ScreenName.bodyNutritionCorrelation,
        ),
      );
    }
    _activeBlock = _validBlocks.contains(widget.initialBlock)
        ? widget.initialBlock
        : TimeframeBlock.month;
    _anchorDate = widget.initialAnchorDate ?? _anchorDate;
    _isRolling =
        widget.initialIsRolling && _activeBlock != TimeframeBlock.maxBlock;
    _load();
  }

  Future<void> _load() async {
    final loadEpoch = ++_loadEpoch;
    setState(() => _isLoading = true);
    try {
      final loader =
          widget.analyticsLoader ?? BodyNutritionAnalyticsUtils.build;
      final analytics = await loader(
        selectedBlockType: _activeBlock,
        anchorDate: _anchorDate,
        isRolling: _isRolling,
      );
      if (!mounted || loadEpoch != _loadEpoch) return;
      setState(() {
        _analytics = analytics;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted || loadEpoch != _loadEpoch) return;
      setState(() {
        _analytics = null;
        _isLoading = false;
      });
    }
  }

  List<String> _ranges(AppLocalizations l10n) => [
    l10n.filter7DaysShort,
    l10n.filter1MonthShort,
    l10n.filter3MonthsShort,
    l10n.filter6MonthsShort,
    l10n.filter1YearShort,
    l10n.filterMax,
  ];

  @override
  Widget build(BuildContext context) {
    if (widget._embedded && !_isLoading) PeriodPageReady.report(context);
    final l10n = AppLocalizations.of(context)!;
    final topPadding = widget._embedded
        ? MediaQuery.paddingOf(context).top
        : MediaQuery.paddingOf(context).top + kToolbarHeight + 56;

    final isInitialLoading = _isLoading && _analytics == null;
    final hasNoData =
        !_isLoading && (_analytics == null || !_analytics!.hasAnyData);
    final useMockData =
        isInitialLoading || _analytics == null || !_analytics!.hasAnyData;
    final mockRange = _activeBlock == TimeframeBlock.maxBlock
        ? TimeframeBlock.month.getRollingBounds()
        : (_analytics?.range ??
              (_isRolling
                  ? _activeBlock.getRollingBounds()
                  : _activeBlock.getBounds(_anchorDate, DateTime(2020))));
    final displayAnalytics = useMockData
        ? BodyNutritionAnalyticsResult.mockPreview(mockRange)
        : _analytics!;

    Widget bodyContent = _buildBodyContent(l10n, displayAnalytics);

    if (hasNoData) {
      bodyContent = ActiveGapOverlay(
        message: l10n.emptyStateActiveGapOverlay,
        background: Skeletonizer(
          enabled: true,
          child: IgnorePointer(child: bodyContent),
        ),
      );
    } else if (useMockData) {
      bodyContent = Skeletonizer(
        enabled: true,
        child: IgnorePointer(child: bodyContent),
      );
    }

    final timeframeFilter = TimeRangeFilter(
      ranges: _ranges(l10n),
      selectedIndex: _validBlocks.indexOf(_activeBlock),
      onSelected: (index) {
        setState(() {
          _activeBlock = _validBlocks[index];
          _isRolling = _activeBlock != TimeframeBlock.maxBlock;
          _anchorDate = DateTime.now();
        });
        _load();
      },
      onPrevious: _activeBlock == TimeframeBlock.maxBlock
          ? null
          : () {
              setState(() {
                final currentBounds = _activeBlock.getBounds(
                  DateTime.now(),
                  DateTime(2020),
                );
                final myBounds = _activeBlock.getBounds(
                  _anchorDate,
                  DateTime(2020),
                );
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
              _load();
            },
      onNext: _activeBlock == TimeframeBlock.maxBlock
          ? null
          : () {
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
              _load();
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
          _load();
        }
      },
      nextEnabled: _activeBlock == TimeframeBlock.maxBlock
          ? false
          : (_isRolling
                ? true
                : !_activeBlock
                      .getBounds(_anchorDate, DateTime(2020))
                      .start
                      .isAtSameMomentAs(
                        _activeBlock
                            .getBounds(DateTime.now(), DateTime(2020))
                            .start,
                      )),
      showDateNavigation: _activeBlock != TimeframeBlock.maxBlock,
    );

    final scaffold = Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlobalAppBar(
        title: l10n.bodyNutritionCorrelationTitle,
        bottom: timeframeFilter,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            controller: PeriodScrollController.maybeOf(context),
            padding: EdgeInsets.only(
              top: topPadding + DesignConstants.spacingS,
              bottom: DesignConstants.bottomContentSpacer,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [bodyContent],
            ),
          ),
          if (_isLoading)
            Positioned(
              top: topPadding + DesignConstants.spacingM,
              right: DesignConstants.spacingM,
              child: const SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
        ],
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
          _load();
        },
        builder: (context, selection) => BodyNutritionCorrelationScreen._page(
          initialBlock: _activeBlock,
          initialAnchorDate: selection.anchor,
          initialIsRolling: selection.isRolling,
          analyticsLoader: widget.analyticsLoader,
        ),
      ),
    );
  }

  // Removed _buildRangeChips

  Widget _buildSummaryCard(
    AppLocalizations l10n,
    BodyNutritionAnalyticsResult data,
  ) {
    final unitService = Provider.of<UnitService>(context);
    final locale = Localizations.localeOf(context).toString();
    final weightUnit = unitService.suffixFor(UnitDimension.weight);
    final currentWeight = data.currentWeightKg == null
        ? '-'
        : StatisticsPresentationFormatter.formatLocalizedWeight(
            data.currentWeightKg!,
            unitService,
            locale: locale,
          );
    final weightChange = data.weightChangeKg == null
        ? '-'
        : StatisticsPresentationFormatter.formatLocalizedWeightChange(
            data.weightChangeKg!,
            unitService,
            locale: locale,
          );
    final slopePerWeekKg = data.weightTrend.slopePerWeek;
    final weightRateValue = slopePerWeekKg == null
        ? '-'
        : l10n.analyticsSlopePerWeekUnit(
            '${slopePerWeekKg >= 0 ? '+' : '-'}${unitService.convertDisplayValue(slopePerWeekKg.abs(), UnitDimension.weight).toStringAsFixed(1)}',
            weightUnit,
          );
    final avgCalories = data.loggedCalorieDays <= 0
        ? '-'
        : '${data.avgDailyCalories.round()} ${l10n.analyticsKcalPerDay}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSectionHeader(title: l10n.sectionBodyNutrition),
        LayoutBuilder(
          builder: (context, constraints) {
            final crossAxisCount = constraints.maxWidth < 430 ? 2 : 4;
            final gridItems = [
              ValueSummaryCard(
                label: l10n.metricsCurrentWeight,
                value: currentWeight,
              ),
              ValueSummaryCard(
                label: l10n.metricsWeightChange,
                value: weightChange,
              ),
              ValueSummaryCard(
                label: l10n.analyticsWeightSlopePerWeek,
                value: weightRateValue,
              ),
              ValueSummaryCard(
                label: l10n.metricsAvgCalories,
                value: avgCalories,
              ),
              ValueSummaryCard(
                label: l10n.analyticsWeightTrendLabel(weightUnit),
                value:
                    StatisticsPresentationFormatter.bodyNutritionTrendDirectionLabel(
                      l10n,
                      data.weightTrend.direction,
                    ),
              ),
              ValueSummaryCard(
                label: l10n.analyticsCaloriesTrendLabel,
                value:
                    StatisticsPresentationFormatter.bodyNutritionTrendDirectionLabel(
                      l10n,
                      data.calorieTrend.direction,
                    ),
              ),
            ];

            final rows = <Widget>[];
            for (var i = 0; i < gridItems.length; i += crossAxisCount) {
              final rowChildren = <Widget>[];
              for (var j = 0; j < crossAxisCount; j++) {
                if (j > 0) {
                  rowChildren.add(
                    const SizedBox(width: DesignConstants.spacingS),
                  );
                }
                final itemIndex = i + j;
                rowChildren.add(
                  Expanded(
                    child: itemIndex < gridItems.length
                        ? gridItems[itemIndex]
                        : const SizedBox(),
                  ),
                );
              }
              rows.add(
                IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: rowChildren,
                  ),
                ),
              );
              if (i + crossAxisCount < gridItems.length) {
                rows.add(const SizedBox(height: DesignConstants.spacingS));
              }
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: rows,
            );
          },
        ),
      ],
    );
  }

  Widget _buildTrendComparisonCard(
    AppLocalizations l10n,
    BodyNutritionAnalyticsResult data,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 12,
          runSpacing: 8,
          children: [
            _legendDot(
              color: Theme.of(context).colorScheme.primary,
              label: l10n.analyticsWeightTrendLabel(
                context.read<UnitService>().suffixFor(UnitDimension.weight),
              ),
              shape: BoxShape.circle,
            ),
            _legendDot(
              color: const Color(0xFFF97316),
              label: l10n.analyticsCaloriesTrendLabel,
              shape: BoxShape.rectangle,
            ),
          ],
        ),
        const SizedBox(height: 10),
        RepaintBoundary(
          child: SizedBox(
            height: 250,
            child: BodyNutritionNormalizedTrendChart(
              range: data.range,
              weightSeries: data.weightDaily,
              calorieSeries: data.caloriesDaily,
              incompleteNutritionDays: data.incompleteNutritionDays,
              edgeToEdge: true,
            ),
          ),
        ),
      ],
    );
  }

  Widget _legendDot({
    required Color color,
    required String label,
    required BoxShape shape,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(
            color: color,
            shape: shape,
            borderRadius: shape == BoxShape.rectangle
                ? BorderRadius.circular(2)
                : null,
          ),
        ),
        const SizedBox(width: 6),
        Text(label, style: Theme.of(context).textTheme.labelSmall),
      ],
    );
  }

  Widget _buildBodyContent(
    AppLocalizations l10n,
    BodyNutritionAnalyticsResult analytics,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: DesignConstants.screenPaddingHorizontal,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSummaryCard(l10n, analytics),
          const SizedBox(height: DesignConstants.spacingM),
          AppSectionHeader(title: l10n.analyticsBodyNutritionTrendContext),
          _buildTrendComparisonCard(l10n, analytics),
        ],
      ),
    );
  }
}
