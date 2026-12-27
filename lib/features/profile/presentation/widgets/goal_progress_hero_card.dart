import '../../../../widgets/common/card_morph_route.dart';
import '../../../../widgets/common/morph_source.dart';

import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../generated/app_localizations.dart';
import '../../../../services/unit_service.dart';
import '../../../../util/design_constants.dart';
import '../../../../widgets/common/glass_progress_bar.dart';
import '../../domain/models/goal_model.dart';
import '../../domain/models/goal_progress.dart';
import '../../domain/repositories/goal_repository.dart';
import '../create_goal_flow.dart';
import '../goal_detail_screen.dart';
import 'goal_format.dart';

class GoalProgressHeroCard extends StatelessWidget {
  final Goal? goal;
  final GoalProgress? progress;
  final IGoalRepository? repository;
  final VoidCallback onRefresh;

  const GoalProgressHeroCard({
    super.key,
    required this.goal,
    required this.progress,
    required this.repository,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    context.watch<UnitService>();
    final theme = Theme.of(context);
    final strings = AppLocalizations.of(context)!;
    final active = goal;
    final current = progress?.currentValue;
    final reached = progress?.isTargetMet == true;
    final fill = reached || progress?.isInToleranceBand == true
        ? 1.0
        : progress?.progressPercentage ?? 0.0;
    final card = GlassProgressBar.card(
      progress: fill,
      color: theme.colorScheme.primary.withValues(
        alpha: theme.brightness == Brightness.dark ? .19 : .14,
      ),
      child: Padding(
        padding: DesignConstants.cardPadding,
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    active == null
                        ? strings.noActiveGoalTitle
                        : active.title.isEmpty
                        ? strings.myGoalsActiveGoalSectionHeader
                        : active.title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: DesignConstants.spacingXS),
                  Wrap(
                    spacing: DesignConstants.spacingM,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      if (current != null)
                        Text(
                          goalWeight(context, current),
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      Text(
                        active == null
                            ? strings.goalNewAction
                            : goalStatusText(context, progress),
                        style: theme.textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Icon(
              reached ? LucideIcons.trophy : LucideIcons.chevron_right,
              color: reached
                  ? theme.colorScheme.primary
                  : theme.colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
    final repo = repository;
    if (repo == null) return card;
    return MorphSourceScope(
      builder: (_, hide) => Builder(
        builder: (origin) => Semantics(
          button: true,
          value: progress?.progressPercentage == null
              ? null
              : NumberFormat.percentPattern(
                  Localizations.localeOf(context).toString(),
                ).format(fill.clamp(0, 1)),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () async {
              await Navigator.of(context).push<void>(
                active == null
                    ? MaterialPageRoute<void>(
                        builder: (_) => CreateGoalFlow(repository: repo),
                      )
                    : CardMorphRoute<void>(
                        sourceContext: origin,
                        sourceBuilder: (_) => card,
                        onSourceVisibilityChanged: hide,
                        builder: (_) => GoalDetailScreen(
                          goalId: active.id,
                          repository: repo,
                        ),
                      ),
              );
              if (context.mounted) onRefresh();
            },
            child: card,
          ),
        ),
      ),
    );
  }
}
