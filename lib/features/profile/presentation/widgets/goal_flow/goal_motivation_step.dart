import 'package:material_ui/material_ui.dart';

import '../../../../../generated/app_localizations.dart';
import '../../../../../util/design_constants.dart';
import 'goal_flow_state.dart';

class GoalMotivationStep extends StatelessWidget {
  final GoalFlowState state;
  final EdgeInsetsGeometry padding;

  const GoalMotivationStep({
    super.key,
    required this.state,
    this.padding = const EdgeInsets.symmetric(
      horizontal: DesignConstants.spacingL,
    ),
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.finishWorkoutNotesLabel,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: DesignConstants.spacingS),
          const SizedBox(height: DesignConstants.spacingL),
          InkWell(
            onTap: () => state.reasonFocusNode.requestFocus(),
            borderRadius: BorderRadius.circular(DesignConstants.borderRadiusM),
            child: TextField(
              key: const ValueKey('reason_text_field'),
              focusNode: state.reasonFocusNode,
              controller: state.reasonController,
              minLines: 3,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(
                    DesignConstants.borderRadiusM,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: DesignConstants.spacingM),
          Text(
            l10n.goalReasonPrivacyNotice,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }
}
