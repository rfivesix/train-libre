import 'package:material_ui/material_ui.dart';

import '../../../../util/design_constants.dart';

import 'package:provider/provider.dart';

import '../../../../generated/app_localizations.dart';
import 'diary_health_summary_card.dart';
import '../../../pulse/domain/pulse_models.dart';
import '../../../pulse/presentation/pulse_analysis_screen.dart';
import '../../../sleep/presentation/widgets/sleep_period_scope_layout.dart';
import '../diary_view_model.dart';

import 'package:flutter_lucide/flutter_lucide.dart';

class PulseSummaryCard extends StatelessWidget {
  const PulseSummaryCard({super.key, this.showEmptySkeleton = true});

  final bool showEmptySkeleton;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Selector<
      DiaryViewModel,
      ({
        PulseAnalysisSummary? pulseSummary,
        PulseAnalysisSummary? previousPulseSummary,
        bool isLoading,
        DateTime selectedDate,
        bool showSkeleton,
      })
    >(
      selector: (context, vm) => (
        pulseSummary: vm.pulseSummary,
        previousPulseSummary: vm.previousPulseSummary,
        isLoading: vm.isPulseWidgetLoading,
        selectedDate: vm.selectedDate,
        showSkeleton:
            showEmptySkeleton &&
            !vm.hasDataForSelectedDate &&
            !vm.isSelectedDateToday,
      ),
      builder: (context, data, child) {
        final showSkeleton = data.showSkeleton;
        final reservingSpace =
            data.isLoading &&
            data.pulseSummary == null &&
            (data.previousPulseSummary?.hasData ?? false) &&
            !showSkeleton;
        final summary =
            data.pulseSummary ??
            (reservingSpace ? data.previousPulseSummary : null);
        if ((summary == null || !summary.hasData) && !showSkeleton) {
          return const SizedBox.shrink();
        }

        final rangeText = summary?.hasPulseRange == true
            ? '${summary!.minBpm!.round()}-${summary.maxBpm!.round()} ${l10n.sleepBpmUnit}'
            : '--';
        final resting = summary?.restingBpm;
        final restingText = resting == null
            ? '--'
            : '${resting.round()} ${l10n.sleepBpmUnit}';

        return Visibility(
          visible: !reservingSpace,
          maintainState: true,
          maintainAnimation: true,
          maintainSize: true,
          child: DiaryHealthSummaryCard(
            title: l10n.pulseTitle,
            subtitle: '${l10n.pulseRangeLabel}: $rangeText',
            destinationBuilder: (_) => PulseAnalysisScreen(
              initialDate: data.selectedDate,
              initialScope: SleepPeriodScope.day,
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      summary?.restingBpmIsEstimated == true
                          ? l10n.pulseEstimatedRestingLabel
                          : l10n.pulseRestingLabel,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      restingText,
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.brightness == Brightness.dark
                            ? Colors.white
                            : Colors.black,
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: DesignConstants.spacingS),
                Icon(
                  LucideIcons.chevron_right,
                  color: theme.colorScheme.onSurface,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
