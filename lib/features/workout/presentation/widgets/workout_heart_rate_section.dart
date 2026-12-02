import 'package:material_ui/material_ui.dart';

import '../../../../widgets/common/app_section_header.dart';
import '../../../../util/design_constants.dart';

import 'package:intl/intl.dart';

import '../../../../generated/app_localizations.dart';
import '../../../../services/health/workout_heart_rate_models.dart';
import '../../../analytics/domain/models/chart_data_point.dart';
import '../../../profile/presentation/widgets/measurement_chart_widget.dart';

/// A self-contained section to display heart rate metrics and charts for a workout window.
class WorkoutHeartRateSection extends StatelessWidget {
  final WorkoutHeartRateSummary summary;
  final bool pulseTrackingEnabled;

  const WorkoutHeartRateSection({
    super.key,
    required this.summary,
    required this.pulseTrackingEnabled,
  });

  @override
  Widget build(BuildContext context) {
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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: DesignConstants.screenPaddingHorizontal,
          ),
          child: AppSectionHeader(
            title: l10n.workoutHeartRateSectionTitle,
            padding: EdgeInsets.zero,
          ),
        ),
        const SizedBox(height: DesignConstants.spacingS),
        if (summary.canRenderChart)
          MeasurementChartWidget.fromData(
            dataPoints: points,
            unit: l10n.sleepBpmUnit,
            axisMode: MeasurementChartAxisMode.time,
            valueFractionDigits: 0,
            idleValueLabel: summary.averageBpm == null
                ? null
                : '${summary.averageBpm!.round()} ${l10n.sleepBpmUnit}',
            idleDateLabel: '',
            trailingSummaryLabel: summary.hasSummaryMetrics
                ? _summaryLabel(l10n)
                : null,
            valueLabelBuilder: (value, unit) => '${value.round()} $unit',
            selectedDateLabelBuilder: (value) => timeFormatter.format(value),
            axisLabelBuilder: (value, _) => timeFormatter.format(value),
            edgeToEdge: true,
          )
        else if (summary.hasSummaryMetrics)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: DesignConstants.screenPaddingHorizontal,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${summary.averageBpm!.round()} ${l10n.sleepBpmUnit}',
                  style: Theme.of(context).textTheme.headlineMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                Text(
                  _summaryLabel(l10n),
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: Theme.of(context).colorScheme.outline),
                ),
                Text(
                  summary.quality == WorkoutHeartRateDataQuality.insufficient
                      ? l10n.workoutHeartRateLimitedChartHint
                      : _heartRateNoDataMessage(l10n, summary.noDataReason),
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: Theme.of(context).colorScheme.outline),
                ),
              ],
            ),
          )
        else
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: DesignConstants.screenPaddingHorizontal,
            ),
            child: Text(_heartRateNoDataMessage(l10n, summary.noDataReason)),
          ),
        const SizedBox(height: DesignConstants.spacingS),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: DesignConstants.screenPaddingHorizontal,
          ),
          child: Text(
            '${l10n.workoutHeartRateSampleCount(summary.sampleCount)} • ${_heartRateQualityLabel(l10n, summary.quality)}',
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: Theme.of(context).colorScheme.outline),
          ),
        ),
      ],
    );
  }

  String _summaryLabel(AppLocalizations l10n) =>
      '${l10n.workoutHeartRateMinLabel}: ${summary.minBpm!.round()} ${l10n.sleepBpmUnit} · '
      '${l10n.workoutHeartRateAverageLabel}: ${summary.averageBpm!.round()} ${l10n.sleepBpmUnit} · '
      '${l10n.workoutHeartRateMaxLabel}: ${summary.maxBpm!.round()} ${l10n.sleepBpmUnit}';

  String _heartRateQualityLabel(
    AppLocalizations l10n,
    WorkoutHeartRateDataQuality quality,
  ) {
    return switch (quality) {
      WorkoutHeartRateDataQuality.ready => l10n.workoutHeartRateQualityReady,
      WorkoutHeartRateDataQuality.limited =>
        l10n.workoutHeartRateQualityLimited,
      WorkoutHeartRateDataQuality.insufficient =>
        l10n.workoutHeartRateQualityInsufficient,
      WorkoutHeartRateDataQuality.noData => l10n.workoutHeartRateQualityNoData,
    };
  }

  String _heartRateNoDataMessage(
    AppLocalizations l10n,
    WorkoutHeartRateNoDataReason reason,
  ) {
    return switch (reason) {
      WorkoutHeartRateNoDataReason.permissionDenied =>
        l10n.workoutHeartRateNoDataPermission,
      WorkoutHeartRateNoDataReason.platformUnavailable =>
        l10n.workoutHeartRateNoDataUnavailable,
      WorkoutHeartRateNoDataReason.workoutNotFinished =>
        l10n.workoutHeartRateNoDataWorkoutNotFinished,
      WorkoutHeartRateNoDataReason.invalidWorkoutWindow =>
        l10n.workoutHeartRateNoDataInvalidWindow,
      WorkoutHeartRateNoDataReason.queryFailed =>
        l10n.workoutHeartRateNoDataQueryFailed,
      _ => l10n.workoutHeartRateNoDataGeneral,
    };
  }
}
