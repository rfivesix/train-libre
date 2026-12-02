import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../../generated/app_localizations.dart';
import '../../analytics/domain/models/chart_data_point.dart';
import '../../../util/design_constants.dart';
import '../../profile/presentation/widgets/measurement_chart_widget.dart';
import '../../../widgets/common/value_summary_card.dart';
import '../../../widgets/common/period_page_view.dart';
import '../../statistics/domain/timeframe_block.dart';
import '../../sleep/presentation/widgets/sleep_period_scope_layout.dart';
import '../data/pulse_repository.dart';
import '../data/hrv_repository.dart';
import '../domain/pulse_models.dart';

import 'dart:async';

import '../../../services/telemetry/telemetry_service.dart';

class PulseAnalysisScreen extends StatelessWidget {
  const PulseAnalysisScreen({
    super.key,
    this._repository,
    this.initialScope = SleepPeriodScope.day,
    this.initialDate,
  });
  final PulseAnalysisRepository? _repository;
  final SleepPeriodScope initialScope;
  final DateTime? initialDate;
  @override
  Widget build(BuildContext context) => PeriodPageView(
    waitForPageReady: true,
    initialDate: initialDate ?? DateTime.now(),
    initialBlock: initialScope.block,
    shellBuilder: (context, date, block, select, pages) =>
        SleepPeriodScopeLayout(
          appBarTitle: _PulseCopy(context).title,
          selectedScope: SleepPeriodScope.values[block.index],
          anchorDate: date,
          onScopeChanged: (scope) => select(date, scope.block),
          onShiftPeriod: (direction) =>
              select(block.shift(date, direction), block),
          onAnchorChanged: (selection) => select(selection.anchorDate, block),
          paged: true,
          child: pages,
        ),
    builder: (context, date, block, isOrigin, select) => _PulsePeriodScreen(
      repository: _repository,
      initialScope: SleepPeriodScope.values[block.index],
      initialDate: date,
    ),
  );
}

class _PulsePeriodScreen extends StatefulWidget {
  const _PulsePeriodScreen({
    this._repository,
    this.initialScope = SleepPeriodScope.day,
    this.initialDate,
  });

  final PulseAnalysisRepository? _repository;
  final SleepPeriodScope initialScope;
  final DateTime? initialDate;

  @override
  State<_PulsePeriodScreen> createState() => _PulseAnalysisScreenState();
}

class _PulseAnalysisScreenState extends State<_PulsePeriodScreen> {
  static const Duration _minimumCurrentDayWindow = Duration(minutes: 1);
  late final PulseAnalysisRepository _repository;
  late SleepPeriodScope _scope;
  late DateTime _anchorDate;
  bool _isLoading = true;
  int _loadGeneration = 0;
  PulseAnalysisSummary? _summary;

  @override
  void initState() {
    super.initState();
    unawaited(
      TelemetryService.instance.trackScreenView(
        screenName: ScreenName.pulseOverview,
      ),
    );
    _repository = widget._repository ?? HealthPulseAnalysisRepository();
    _scope = widget.initialScope;
    final seed = widget.initialDate ?? DateTime.now();
    _anchorDate = DateTime(seed.year, seed.month, seed.day);
    _loadAnalysis();
  }

  Future<void> _loadAnalysis() async {
    final generation = ++_loadGeneration;
    setState(() => _isLoading = true);
    try {
      final summary = await _repository.getAnalysis(
        window: _windowFor(scope: _scope, anchorDate: _anchorDate),
      );
      if (!mounted || generation != _loadGeneration) return;
      setState(() {
        _summary = summary;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted || generation != _loadGeneration) return;
      debugPrint('PulseAnalysisScreen: failed to load analysis: $e');
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isLoading) PeriodPageReady.report(context);
    return SleepPeriodContent(
      child: _summary == null
          ? SizedBox(
              height: 240,
              child: Center(
                child: _isLoading
                    ? const CircularProgressIndicator()
                    : Text(AppLocalizations.of(context)!.noData),
              ),
            )
          : Stack(
              children: [
                _PulseAnalysisContent(summary: _summary!, scope: _scope),
                if (_isLoading)
                  const Positioned(
                    top: DesignConstants.spacingM,
                    right: DesignConstants.screenPaddingHorizontal,
                    child: SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
              ],
            ),
    );
  }

  PulseAnalysisWindow _windowFor({
    required SleepPeriodScope scope,
    required DateTime anchorDate,
  }) {
    final localNow = DateTime.now();
    final localStart = switch (scope) {
      SleepPeriodScope.day => DateTime(
        anchorDate.year,
        anchorDate.month,
        anchorDate.day,
      ),
      SleepPeriodScope.week => DateTime(
        anchorDate.year,
        anchorDate.month,
        anchorDate.day - (anchorDate.weekday - DateTime.monday),
      ),
      SleepPeriodScope.month => DateTime(anchorDate.year, anchorDate.month, 1),
    };
    final fullLocalEndExclusive = switch (scope) {
      SleepPeriodScope.day => DateTime(
        localStart.year,
        localStart.month,
        localStart.day + 1,
      ),
      SleepPeriodScope.week => DateTime(
        localStart.year,
        localStart.month,
        localStart.day + 7,
      ),
      SleepPeriodScope.month => DateTime(localStart.year, localStart.month + 1),
    };
    final isCurrentLocalDay =
        scope == SleepPeriodScope.day &&
        anchorDate.year == localNow.year &&
        anchorDate.month == localNow.month &&
        anchorDate.day == localNow.day;
    final localEndExclusive = isCurrentLocalDay
        ? (localNow.isAfter(localStart)
              ? localNow
              // Guard against zero-length windows during local midnight rollover.
              : localStart.add(_minimumCurrentDayWindow))
        : fullLocalEndExclusive;
    return PulseAnalysisWindow(
      startUtc: localStart.toUtc(),
      endUtc: localEndExclusive.toUtc(),
    );
  }
}

class _PulseAnalysisContent extends StatelessWidget {
  const _PulseAnalysisContent({required this.summary, required this.scope});

  static const double _chartHeight = 220;

  final PulseAnalysisSummary summary;
  final SleepPeriodScope scope;

  List<ChartDataPoint> _hrvChartPoints(HrvSummary hrv) {
    if (scope == SleepPeriodScope.day) {
      return [
        for (final sample in hrv.samples)
          ChartDataPoint(date: sample.startUtc.toLocal(), value: sample.sdnnMs),
      ];
    }

    final samplesByDay = <DateTime, List<HrvSample>>{};
    for (final sample in hrv.samples) {
      final local = sample.startUtc.toLocal();
      final day = DateTime(local.year, local.month, local.day, 12);
      samplesByDay.putIfAbsent(day, () => []).add(sample);
    }
    return [
      for (final entry in samplesByDay.entries)
        ChartDataPoint(
          date: entry.key,
          value:
              entry.value.fold<double>(
                0,
                (sum, sample) => sum + sample.sdnnMs,
              ) /
              entry.value.length,
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final copy = _PulseCopy(context);
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final timeFormatter = DateFormat.Hm(locale);
    final points = summary.chartSamples
        .map(
          (sample) => ChartDataPoint(
            date: sample.sampledAtUtc.toLocal(),
            value: sample.bpm,
          ),
        )
        .toList(growable: false);
    final isDay = scope == SleepPeriodScope.day;
    final restingLabel = summary.restingBpmIsEstimated
        ? l10n.pulseEstimatedRestingLabel
        : copy.restingLabel;
    final chartValue = isDay ? summary.averageBpm : summary.restingBpm;
    final hrv = summary.hrv;
    final averageHrv = hrv?.averageMs;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _KpiCard(summary: summary),
        const SizedBox(height: DesignConstants.spacingM),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: DesignConstants.screenPaddingHorizontal,
              ),
              child: Text(
                isDay ? copy.chartTitle : restingLabel,
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: DesignConstants.spacingS),
            if (summary.canRenderChart)
              MeasurementChartWidget.fromData(
                dataPoints: points,
                unit: l10n.sleepBpmUnit,
                axisMode: MeasurementChartAxisMode.time,
                valueFractionDigits: 0,
                height: _chartHeight,
                idleValueLabel: chartValue == null
                    ? null
                    : '${chartValue.round()} ${l10n.sleepBpmUnit}',
                idleDateLabel: chartValue == null ? null : copy.averageLabel,
                valueLabelBuilder: (value, unit) => '${value.round()} $unit',
                selectedDateLabelBuilder: (value) =>
                    scope == SleepPeriodScope.day
                    ? timeFormatter.format(value)
                    : DateFormat.MMMd(locale).format(value),
                axisLabelBuilder: (value, _) => scope == SleepPeriodScope.day
                    ? timeFormatter.format(value)
                    : DateFormat.MMMd(locale).format(value),
                emptyStateLabel: copy.noDataMessage(summary.noDataReason),
                edgeToEdge: true,
              )
            else
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: DesignConstants.screenPaddingHorizontal,
                ),
                child: SizedBox(
                  height: _chartHeight,
                  child: Center(
                    child: Text(
                      summary.sampleCount > 0
                          ? copy.insufficientData
                          : copy.noDataMessage(summary.noDataReason),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ),
              ),
            if (summary.sampleCount > 0) ...[
              const SizedBox(height: DesignConstants.spacingS),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: DesignConstants.screenPaddingHorizontal,
                ),
                child: Text(
                  '${copy.sampleCount(summary.sampleCount)} - ${copy.qualityLabel(summary.quality)}',
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: Theme.of(context).colorScheme.outline),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: DesignConstants.spacingM),
        if (hrv != null && hrv.state != HrvState.unavailable) ...[
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: DesignConstants.screenPaddingHorizontal,
            ),
            child: Text(
              l10n.hrvTitle,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(height: DesignConstants.spacingS),
          if (hrv.samples.isNotEmpty)
            MeasurementChartWidget.fromData(
              dataPoints: _hrvChartPoints(hrv),
              unit: 'ms',
              axisMode: MeasurementChartAxisMode.time,
              valueFractionDigits: 0,
              height: _chartHeight,
              idleValueLabel: averageHrv == null
                  ? null
                  : '${averageHrv.round()} ms',
              idleDateLabel: copy.averageLabel,
              selectedDateLabelBuilder: (value) => scope == SleepPeriodScope.day
                  ? timeFormatter.format(value)
                  : DateFormat.MMMd(locale).format(value),
              axisLabelBuilder: (value, _) => scope == SleepPeriodScope.day
                  ? timeFormatter.format(value)
                  : DateFormat.MMMd(locale).format(value),
              emptyStateLabel: l10n.hrvNoData,
              edgeToEdge: true,
            )
          else
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: DesignConstants.screenPaddingHorizontal,
              ),
              child: Text(
                hrv.state == HrvState.queryFailed
                    ? l10n.hrvQueryFailed
                    : l10n.hrvNoData,
              ),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: DesignConstants.screenPaddingHorizontal,
              vertical: DesignConstants.spacingS,
            ),
            child: Text(
              '${l10n.pulseSampleCount(hrv.sampleCount)} · ${l10n.hrvMethodNote}',
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: Theme.of(context).colorScheme.outline),
            ),
          ),
          const SizedBox(height: DesignConstants.spacingM),
        ],
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: DesignConstants.screenPaddingHorizontal,
          ),
          child: Text(
            copy.methodNote,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: Theme.of(context).colorScheme.outline),
          ),
        ),
      ],
    );
  }
}

class _KpiCard extends StatelessWidget {
  const _KpiCard({required this.summary});

  final PulseAnalysisSummary summary;

  Widget _buildTwoColumnGrid(List<Widget> items) {
    final rows = <Widget>[];
    for (var i = 0; i < items.length; i += 2) {
      final left = items[i];
      final right = i + 1 < items.length ? items[i + 1] : const SizedBox();
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: left),
              const SizedBox(width: DesignConstants.spacingS),
              Expanded(child: right),
            ],
          ),
        ),
      );
      if (i + 2 < items.length) {
        rows.add(const SizedBox(height: DesignConstants.spacingS));
      }
    }
    return Column(children: rows);
  }

  @override
  Widget build(BuildContext context) {
    final copy = _PulseCopy(context);
    final l10n = AppLocalizations.of(context)!;

    final range = summary.minBpm == null || summary.maxBpm == null
        ? '--'
        : '${summary.minBpm!.round()}-${summary.maxBpm!.round()}';
    final average = summary.averageBpm == null
        ? '--'
        : '${summary.averageBpm!.round()}';
    final resting = summary.restingBpm == null
        ? '--'
        : '${summary.restingBpm!.round()}';

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: DesignConstants.screenPaddingHorizontal,
      ),
      child: _buildTwoColumnGrid([
        ValueSummaryCard(
          label: copy.rangeLabel,
          value: summary.minBpm == null ? range : '$range ${l10n.sleepBpmUnit}',
        ),
        ValueSummaryCard(
          label: copy.averageLabel,
          value: summary.averageBpm == null
              ? average
              : '$average ${l10n.sleepBpmUnit}',
        ),
        ValueSummaryCard(
          label: copy.restingLabel,
          subtitle: summary.restingBpmIsEstimated
              ? l10n.pulseEstimateLabel
              : null,
          value: summary.restingBpm == null
              ? resting
              : '$resting ${l10n.sleepBpmUnit}',
        ),
        if (summary.hrv != null && summary.hrv!.state != HrvState.unavailable)
          ValueSummaryCard(
            label: l10n.hrvTitle,
            value: summary.hrv!.averageMs == null
                ? '--'
                : '${summary.hrv!.averageMs!.round()} ms',
          ),
      ]),
    );
  }
}

class _PulseCopy {
  _PulseCopy(BuildContext context) : l10n = AppLocalizations.of(context)!;

  final AppLocalizations l10n;

  String get title => l10n.pulseTitle;
  String get chartTitle => l10n.pulseChartTitle;
  String get rangeLabel => l10n.pulseRangeLabel;
  String get averageLabel => l10n.pulseAverageLabel;
  String get restingLabel => l10n.pulseRestingLabel;
  String get insufficientData => l10n.pulseInsufficientData;
  String get methodNote => l10n.pulseMethodNote;

  String sampleCount(int count) => l10n.pulseSampleCount(count);

  String qualityLabel(PulseDataQuality quality) {
    return switch (quality) {
      PulseDataQuality.ready => l10n.pulseQualityReady,
      PulseDataQuality.limited => l10n.pulseQualityLimited,
      PulseDataQuality.insufficient => l10n.pulseQualityInsufficient,
      PulseDataQuality.noData => l10n.pulseQualityNoData,
    };
  }

  String noDataMessage(PulseNoDataReason reason) {
    return switch (reason) {
      PulseNoDataReason.disabled => l10n.pulseNoDataDisabled,
      PulseNoDataReason.permissionDenied => l10n.pulseNoDataPermissionDenied,
      PulseNoDataReason.platformUnavailable => l10n.pulseNoDataUnavailable,
      PulseNoDataReason.queryFailed => l10n.pulseNoDataQueryFailed,
      _ => l10n.pulseNoDataDefault,
    };
  }
}
