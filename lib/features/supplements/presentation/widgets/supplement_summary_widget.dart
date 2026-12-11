import 'package:material_ui/material_ui.dart';

import '../../domain/models/tracked_supplement.dart';
import '../../../../widgets/common/glass_progress_bar.dart';
import '../../../../widgets/common/summary_card.dart';
import '../../../../util/design_constants.dart';

import 'package:flutter_lucide/flutter_lucide.dart';

/// A widget that displays a list of tracked supplements for the current day.
///
/// Groups supplements into those with daily goals (checkmarks) and those with
/// daily limits (progress bars).
class SupplementSummaryWidget extends StatelessWidget {
  /// The list of supplement tracking data.
  final List<TrackedSupplement> trackedSupplements;

  /// Callback when a supplement bar is tapped, passing the selected supplement.
  final void Function(TrackedSupplement) onTapSupplement;

  const SupplementSummaryWidget({
    super.key,
    required this.trackedSupplements,
    required this.onTapSupplement,
  });

  @override
  Widget build(BuildContext context) {
    final goalOnlySupplements = trackedSupplements
        .where((ts) => ts.supplement.dailyLimit == null)
        .toList();

    final progressSupplements = trackedSupplements
        .where((ts) => ts.supplement.dailyLimit != null)
        .toList();

    if (goalOnlySupplements.isEmpty && progressSupplements.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      children: [
        ...goalOnlySupplements.map(
          (ts) => Semantics(
            button: true,
            child: GestureDetector(
              onTap: () => onTapSupplement(ts),
              child: _CheckmarkCard(trackedSupplement: ts),
            ),
          ),
        ),
        ...progressSupplements.map((ts) {
          final supplement = ts.supplement;
          return Semantics(
            button: true,
            child: GestureDetector(
              onTap: () => onTapSupplement(ts),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: DesignConstants.spacingXS,
                ),
                child: GlassProgressBar(
                  label: supplement.getLocalizedName(context),
                  unit: supplement.unit,
                  value: ts.totalDosedToday,
                  target: supplement.dailyLimit ?? supplement.dailyGoal!,
                  color: Colors.amber.shade600,
                  height: 54,
                  borderRadius: DesignConstants.borderRadiusL,
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _CheckmarkCard extends StatelessWidget {
  final TrackedSupplement trackedSupplement;
  const _CheckmarkCard({required this.trackedSupplement});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final supplement = trackedSupplement.supplement;
    final doseTaken = trackedSupplement.totalDosedToday;
    final goal = supplement.dailyGoal;
    final isDone = goal != null && goal > 0 ? doseTaken >= goal : doseTaken > 0;

    final String displayText;
    if (goal != null && goal > 0) {
      displayText =
          '${doseTaken.toStringAsFixed(1).replaceAll('.0', '')} / ${goal.toStringAsFixed(1).replaceAll('.0', '')} ${supplement.unit}';
    } else if (isDone) {
      displayText =
          '${doseTaken.toStringAsFixed(1).replaceAll('.0', '')} ${supplement.unit}';
    } else {
      displayText =
          '${supplement.dailyGoal?.toStringAsFixed(1).replaceAll('.0', '') ?? ''} ${supplement.unit}';
    }
    return SummaryCard(
      margin: const EdgeInsets.symmetric(vertical: DesignConstants.spacingXS),
      padding: const EdgeInsets.symmetric(horizontal: DesignConstants.spacingM),
      child: SizedBox(
        height: 54,
        child: Row(
          children: [
            Icon(
              isDone ? LucideIcons.circle_check : LucideIcons.circle,
              color: isDone
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurface.withValues(alpha: 0.56),
              size: 20,
            ),
            const SizedBox(width: DesignConstants.spacingM),
            Expanded(
              child: Text(
                supplement.getLocalizedName(context),
                style: theme.textTheme.titleMedium,
              ),
            ),
            Text(
              displayText,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
