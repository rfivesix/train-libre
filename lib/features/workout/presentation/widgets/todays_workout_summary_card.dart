// lib/widgets/todays_workout_summary_card.dart

import 'package:material_ui/material_ui.dart';

import '../../../../util/design_constants.dart';

import '../../../../generated/app_localizations.dart';

import 'package:provider/provider.dart';

import '../../../../services/unit_service.dart';
import '../../../../util/time_util.dart';
import '../../../../widgets/common/summary_card.dart';

import 'package:flutter_lucide/flutter_lucide.dart';

/// A summary card specifically for displaying today's workout activity.
///
/// Shows total [duration], [volume], [sets], and the number of performed workouts.
class TodaysWorkoutSummaryCard extends StatelessWidget {
  /// Combined duration of all workouts today.
  final Duration duration;

  /// Total weight lifted across all workouts today.
  final double volume;

  /// Total number of sets completed.
  final int sets;

  /// Total number of workout sessions logged today.
  final int workoutCount;

  /// Names of the completed sessions, in display order.
  final List<String?> workoutNames;

  /// Callback when the card is tapped.
  final VoidCallback onTap;

  const TodaysWorkoutSummaryCard({
    super.key,
    required this.duration,
    required this.volume,
    required this.sets,
    required this.workoutCount,
    required this.workoutNames,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    // Builds the subtitle text with all statistics.
    final unitService = Provider.of<UnitService>(context);
    final displayVolume = unitService.convertDisplayValue(
      volume,
      UnitDimension.weight,
    );
    final statsText =
        '${formatDuration(duration)}  •  ${displayVolume.toStringAsFixed(0)} ${unitService.suffixFor(UnitDimension.weight)}  •  ${l10n.setCount(sets)}';

    String displayName(String? name) =>
        name == null || name.trim().isEmpty ? l10n.freeWorkoutTitle : name;
    final title = workoutCount > 1
        ? l10n.workoutsLabel
        : displayName(workoutNames.isEmpty ? null : workoutNames.first);
    final subtitleText = workoutCount > 1
        ? workoutNames.map(displayName).join(', ')
        : statsText;

    return SummaryCard(
      // Match the padding of the other diary summary cards.
      padding: EdgeInsets.zero,
      margin: const EdgeInsets.symmetric(vertical: DesignConstants.spacingXS),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(DesignConstants.borderRadiusL),
        child: Padding(
          padding: const EdgeInsets.all(DesignConstants.spacingM),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.brightness == Brightness.dark
                            ? Colors.white
                            : Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: DesignConstants.spacingXS),
                    Text(
                      subtitleText,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurface,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: DesignConstants.spacingM),
              Icon(
                LucideIcons.chevron_right,
                color: theme.colorScheme.onSurface,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
