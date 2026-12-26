// lib/features/profile/presentation/widgets/active_goal_dashboard_widget.dart

import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../generated/app_localizations.dart';
import '../../../../services/unit_service.dart';
import '../../../../util/design_constants.dart';
import '../../../../widgets/common/app_button.dart';
import '../../../../widgets/common/app_section_header.dart';
import '../../../../widgets/common/summary_card.dart';
import '../../../analytics/domain/models/chart_data_point.dart';
import '../../domain/models/goal_model.dart';
import '../../domain/models/goal_progress.dart';
import '../add_measurement_screen.dart';
import 'goal_format.dart';
import 'measurement_chart_widget.dart';

class ActiveGoalDashboardWidget extends StatelessWidget {
  final Goal goal;
  final GoalProgress? progress;
  final List<ChartDataPoint> chartPoints;
  final VoidCallback? onRefresh;
  final Future<void> Function()? onBaselineRecorded;

  final bool bleedChartToEdges;
  final Widget? bottomActions;

  const ActiveGoalDashboardWidget({
    super.key,
    required this.goal,
    required this.progress,
    required this.chartPoints,
    this.onRefresh,
    this.onBaselineRecorded,

    this.bleedChartToEdges = false,
    this.bottomActions,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final unitService = context.watch<UnitService>();

    String formatWeight(double? value) =>
        value == null ? '—' : goalWeight(context, value);
    final activeGoal = goal;
    final dateFormat = DateFormat.yMMMd(
      Localizations.localeOf(context).toString(),
    );
    final isWaiting = progress?.isWaitingForBaseline == true;
    final isActive = goal.status == GoalStatus.active;
    final reached = isActive && progress?.isTargetMet == true;
    final rate = goal.desiredWeeklyRateKg;
    final delta = progress?.deltaSinceStart;
    Widget stat(String label, String value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: DesignConstants.spacingXS),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: theme.textTheme.titleSmall,
            ),
          ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!isActive)
          _GoalStatusPill(
            label: goal.status == GoalStatus.retired
                ? l10n.goalStatusRetired
                : l10n.goalStatusSuperseded,
            active: false,
          ),
        if (reached)
          SummaryCard(
            margin: EdgeInsets.zero,
            child: Row(
              children: [
                Icon(
                  LucideIcons.trophy,
                  size: 36,
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: DesignConstants.spacingM),
                Expanded(
                  child: Text(
                    l10n.goalJourneyTargetReached,
                    style: theme.textTheme.titleLarge,
                  ),
                ),
              ],
            ),
          ),
        if (!isWaiting) ...[
          if (chartPoints.isEmpty) ...[
            Text(
              [
                l10n.goalCurrentHeader,
                if (progress?.currentDate != null)
                  dateFormat.format(progress!.currentDate!),
              ].join(' · '),
            ),
            Text(
              formatWeight(progress?.currentValue),
              style: theme.textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
          if (isActive)
            Text(
              [
                if (delta != null)
                  '${delta > 0 ? "+" : ""}${formatWeight(delta)}',
                if (!reached) goalStatusText(context, progress),
              ].join(' · '),
              style: theme.textTheme.bodyLarge?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
        ],
        const SizedBox(height: DesignConstants.spacingL),
        // The first missing measurement is the only action shown in this state.
        if (isWaiting && isActive) ...[
          Container(
            padding: const EdgeInsets.all(DesignConstants.spacingM),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(
                DesignConstants.borderRadiusM,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.goalWaitingForBaselineCalloutDescription,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
                  ),
                ),
                const SizedBox(height: DesignConstants.spacingM),
                AppButton.primary(
                  label: l10n.recordFirstMeasurementButton,
                  onPressed: () async {
                    await Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const AddMeasurementScreen(),
                      ),
                    );
                    if (onBaselineRecorded != null) {
                      await onBaselineRecorded!();
                    } else {
                      onRefresh?.call();
                    }
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: DesignConstants.spacingL),
        ],

        // Visual Chart View
        if (!isWaiting && chartPoints.isNotEmpty) ...[
          AppSectionHeader(
            title: l10n.goalWeightHistoryChartTitle,
            padding: EdgeInsets.zero,
          ),
          const SizedBox(height: DesignConstants.spacingS),
          Builder(
            builder: (context) {
              final startWeight =
                  progress?.baselineValue ?? chartPoints.first.value;
              final now = DateTime.now();
              final end =
                  activeGoal.retiredAt ??
                  (activeGoal.targetDate?.isAfter(now) == true
                      ? activeGoal.targetDate!
                      : now);
              final domainEnd =
                  end.isAfter(activeGoal.startDate) &&
                      !DateUtils.isSameDay(end, activeGoal.startDate)
                  ? end
                  : activeGoal.startDate.add(const Duration(days: 1));
              final targetDate = activeGoal.targetDate ?? domainEnd;
              final targetWeight = activeGoal.targetValue ?? startWeight;

              final chart = SizedBox(
                height: 250,
                child: MeasurementChartWidget.fromData(
                  dataPoints: chartPoints,
                  valueDimension: UnitDimension.weight,
                  idleValueLabel: progress?.currentValue == null
                      ? null
                      : formatWeight(progress!.currentValue),
                  idleDateLabel: progress?.currentDate == null
                      ? null
                      : dateFormat.format(progress!.currentDate!),
                  valueLabelBuilder: (value, unit) =>
                      '${NumberFormat("0.0", Localizations.localeOf(context).toString()).format(value)} $unit',
                  axisMode: MeasurementChartAxisMode.day,
                  domainDateRange: DateTimeRange(
                    start: activeGoal.startDate,
                    end: domainEnd,
                  ),
                  trajectoryStart: ChartDataPoint(
                    date: activeGoal.startDate,
                    value: startWeight,
                  ),
                  trajectoryEnd: ChartDataPoint(
                    date: targetDate,
                    value: targetWeight,
                  ),
                  unit: unitService.unitString(UnitDimension.weight),
                  emptyStateLabel: l10n.emptyStateMeasurements,
                  edgeToEdge: true,
                  smoothWeightTrend: true,
                ),
              );

              if (bleedChartToEdges) {
                return SizedBox(
                  height: 250,
                  child: OverflowBox(
                    maxWidth: MediaQuery.of(context).size.width,
                    minWidth: MediaQuery.of(context).size.width,
                    alignment: Alignment.center,
                    child: chart,
                  ),
                );
              }

              return chart;
            },
          ),
          Wrap(
            spacing: 16,
            runSpacing: 6,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(LucideIcons.minus, color: theme.colorScheme.primary),
                  Flexible(child: Text(l10n.goalTrendLegend)),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('– –  ', style: TextStyle(color: Colors.grey)),
                  Flexible(child: Text(l10n.goalTargetLegend)),
                ],
              ),
            ],
          ),
          const SizedBox(height: DesignConstants.spacingL),
        ],
        SummaryCard(
          margin: EdgeInsets.zero,
          child: Column(
            children: [
              stat(
                l10n.goalStartLabel,
                [
                  formatWeight(progress?.baselineValue),
                  if (progress?.baselineDate != null)
                    dateFormat.format(progress!.baselineDate!),
                ].join(' · '),
              ),
              if (rate != null && !goal.isMaintenanceOrRecomp)
                stat(
                  l10n.goalWeeklyRateLabel,
                  '${NumberFormat("0.##", Localizations.localeOf(context).toString()).format(unitService.convertDisplayValue(rate, UnitDimension.weight))} ${unitService.unitString(UnitDimension.weight)} / ${l10n.weekShort}',
                ),
              stat(
                l10n.goalTargetHeader,
                [
                  if (goal.isMaintenanceOrRecomp) "± ${goalWeight(context, 1)}",
                  if (goal.targetValue != null)
                    formatWeight(goal.targetValue)
                  else if (!goal.isMaintenanceOrRecomp)
                    l10n.goalDirectionalOnly,
                  if (goal.targetDate != null)
                    dateFormat.format(goal.targetDate!),
                ].join(' · '),
              ),
            ],
          ),
        ),
        const SizedBox(height: DesignConstants.spacingL),
        if (bottomActions != null) ...[bottomActions!],
      ],
    );
  }
}

class _GoalStatusPill extends StatelessWidget {
  final String label;
  final bool active;

  const _GoalStatusPill({required this.label, required this.active});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = active ? Colors.green : theme.colorScheme.onSurface;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(DesignConstants.borderRadiusS),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: color.withValues(alpha: active ? 1 : 0.7),
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
