import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../generated/app_localizations.dart';
import '../../../services/health/steps_sync_service.dart';
import '../../../services/telemetry/telemetry_service.dart';
import '../../../util/design_constants.dart';
import '../../../util/timeframe_label_formatter.dart';
import '../../../widgets/common/global_app_bar.dart';
import '../../../widgets/common/platform_adaptive_pickers.dart'
    as adaptive_pickers;
import '../../../widgets/common/seamless_loading_overlay.dart';
import '../../../widgets/common/time_range_filter.dart';
import '../../../widgets/common/period_page_view.dart';
import '../../statistics/domain/timeframe_block.dart';
import '../data/steps_aggregation_repository.dart';
import '../domain/steps_models.dart';
import 'widgets/steps_day_chart.dart';
import 'widgets/steps_month_chart.dart';
import 'widgets/steps_week_chart.dart';

class StepsModuleScreen extends StatelessWidget {
  const StepsModuleScreen({
    super.key,
    this.repository,
    this.initialScope = StepsScope.day,
    this.initialDate,
    this.targetStepsLoader,
  });
  final StepsAggregationRepository? repository;
  final StepsScope initialScope;
  final DateTime? initialDate;
  final Future<int> Function()? targetStepsLoader;

  @override
  Widget build(BuildContext context) => PeriodPageView(
    waitForPageReady: true,
    initialDate: initialDate ?? DateTime.now(),
    initialBlock: TimeframeBlock.values[initialScope.index],
    shellBuilder: (context, date, block, select, pages) {
      final l10n = AppLocalizations.of(context)!;
      final filter = TimeRangeFilter(
        ranges: [
          l10n.stepsModuleDay,
          l10n.filter7DaysShort,
          l10n.filter1MonthShort,
        ],
        selectedIndex: block.index,
        onSelected: (index) => select(date, TimeframeBlock.values[index]),
        onPrevious: () => select(block.shift(date, -1), block),
        onNext: () => select(block.shift(date, 1), block),
        displayDate: TimeframeLabelFormatter.format(block, date, l10n),
        onTapDateDisplay: () async {
          final selected = await adaptive_pickers.showAdaptiveTimeframePicker(
            context: context,
            activeBlock: block,
            initialAnchor: date,
            earliestAvailableDay: DateTime(2020),
            initialIsRolling: false,
            supportRolling: false,
          );
          if (selected != null) select(selected.anchorDate, block);
        },
        nextEnabled: block
            .getBounds(date, DateTime(2020))
            .end
            .isBefore(DateTime.now()),
      );
      final appBar = GlobalAppBar(title: l10n.steps, bottom: filter);
      return Scaffold(
        extendBodyBehindAppBar: true,
        appBar: appBar,
        body: Padding(
          padding: EdgeInsets.only(
            top:
                MediaQuery.paddingOf(context).top + appBar.preferredSize.height,
          ),
          child: pages,
        ),
      );
    },
    builder: (context, date, block, isOrigin, select) => _StepsPeriodScreen(
      repository: repository,
      initialScope: StepsScope.values[block.index],
      initialDate: date,
      targetStepsLoader: targetStepsLoader,
    ),
  );
}

class _StepsPeriodScreen extends StatefulWidget {
  const _StepsPeriodScreen({
    this.repository,
    this.initialScope = StepsScope.day,
    this.initialDate,
    this.targetStepsLoader,
  });

  final StepsAggregationRepository? repository;
  final StepsScope initialScope;
  final DateTime? initialDate;
  final Future<int> Function()? targetStepsLoader;

  @override
  State<_StepsPeriodScreen> createState() => _StepsModuleScreenState();
}

class _StepsModuleScreenState extends State<_StepsPeriodScreen> {
  late final StepsAggregationRepository _repository;
  late StepsScope _scope;
  late DateTime _anchorDate;

  bool _isLoading = true;
  bool _loadFailed = false;
  DayStepsAggregation? _dayData;
  WeekStepsAggregation? _weekData;
  MonthStepsAggregation? _monthData;
  int _dailyGoal = StepsSyncService.defaultStepsGoal;
  int _requestId = 0;
  StreamSubscription<DayStepsAggregation>? _dayStepsSubscription;

  @override
  void initState() {
    super.initState();
    unawaited(
      TelemetryService.instance.trackScreenView(
        screenName: ScreenName.stepsOverview,
      ),
    );
    _repository = widget.repository ?? HealthStepsAggregationRepository();
    _scope = widget.initialScope;
    _anchorDate = DateUtils.dateOnly(widget.initialDate ?? DateTime.now());
    _loadScopeData();
  }

  @override
  void dispose() {
    _dayStepsSubscription?.cancel();
    super.dispose();
  }

  Future<void> _loadScopeData() async {
    final requestId = ++_requestId;
    final anchor = _anchorDate;
    final scope = _scope;
    _dayStepsSubscription?.cancel();
    _dayStepsSubscription = null;
    setState(() {
      _isLoading = true;
      _loadFailed = false;
      _dayData = null;
      _weekData = null;
      _monthData = null;
    });

    bool isCurrent() => mounted && requestId == _requestId;

    void handleError(Object error) {
      if (!isCurrent()) return;
      debugPrint('StepsModuleScreen: failed to load steps: $error');
      setState(() {
        _isLoading = false;
        _loadFailed = _dayData == null;
      });
    }

    try {
      final goal =
          await (widget.targetStepsLoader?.call() ??
              _repository.getCurrentTargetStepsOrDefault());
      if (!isCurrent()) return;
      _dailyGoal = goal > 0 ? goal : StepsSyncService.defaultStepsGoal;

      switch (scope) {
        case StepsScope.day:
          _dayStepsSubscription = _repository
              .watchDayAggregation(anchor)
              .listen((data) {
                if (!isCurrent()) return;
                setState(() {
                  _dayData = data;
                  _isLoading = false;
                  _loadFailed = false;
                });
              }, onError: handleError);
        case StepsScope.week:
          final data = await _repository.getWeekAggregation(anchor);
          if (!isCurrent()) return;
          setState(() {
            _weekData = data;
            _isLoading = false;
          });
        case StepsScope.month:
          final data = await _repository.getMonthAggregation(anchor);
          if (!isCurrent()) return;
          setState(() {
            _monthData = data;
            _isLoading = false;
          });
      }
    } catch (error) {
      handleError(error);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isLoading) PeriodPageReady.report(context);
    final l10n = AppLocalizations.of(context)!;
    final padding = MediaQuery.paddingOf(context);
    return SeamlessLoadingOverlay(
      isLoading: _isLoading,
      isEmpty: true,
      child: SingleChildScrollView(
        controller: PeriodScrollController.maybeOf(context),
        padding: EdgeInsets.fromLTRB(
          DesignConstants.cardPaddingInternal,
          DesignConstants.spacingL,
          DesignConstants.cardPaddingInternal,
          padding.bottom + DesignConstants.spacingXL,
        ),
        child: _loadFailed
            ? Text(l10n.noData)
            : switch (_scope) {
                StepsScope.day => StepsDayChart(
                  data: _dayData,
                  dailyGoal: _dailyGoal,
                ),
                StepsScope.week => StepsWeekChart(
                  data: _weekData,
                  dailyGoal: _dailyGoal,
                ),
                StepsScope.month => StepsMonthChart(
                  data: _monthData,
                  anchorDate: _anchorDate,
                  dailyGoal: _dailyGoal,
                ),
              },
      ),
    );
  }
}
