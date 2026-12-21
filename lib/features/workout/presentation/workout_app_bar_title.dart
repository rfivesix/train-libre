import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../generated/app_localizations.dart';
import '../../../widgets/common/card_morph_route.dart';
import '../../../widgets/common/glass_pill_button.dart';
import '../../../widgets/common/morph_source.dart';
import 'live_workout_screen.dart';
import 'live_workout_view_model.dart';
import 'workout_clock.dart';

/// Uses only the space left by the toolbar's leading and action buttons.
class WorkoutAppBarTitle extends StatelessWidget {
  const WorkoutAppBarTitle({super.key, required this.title});

  final Widget title;

  void _resume(
    BuildContext source,
    MorphSourceVisibilityCallback setHidden,
    bool compact,
  ) {
    final session = source.read<LiveWorkoutViewModel>();
    final log = session.workoutLog;
    if (log == null ||
        !session.isActive ||
        ModalRoute.of(source)?.isCurrent != true) {
      return;
    }
    final existing = LiveWorkoutScreen.activeRoute;
    if (existing != null && existing.isActive) {
      existing.navigator!.popUntil((route) => identical(route, existing));
      return;
    }
    Navigator.of(source).push(
      CardMorphRoute<void>(
        sourceRect: CardMorphRoute.measureRect(source),
        sourceBorderRadius: 18,
        onSourceVisibilityChanged: setHidden,
        sourceBuilder: (_) => _WorkoutShortcut(compact: compact),
        builder: (_) => LiveWorkoutScreen(workoutLog: log),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final active = context.select<LiveWorkoutViewModel?, bool>(
      (session) => session?.isActive ?? false,
    );
    if (!active || ModalRoute.of(context) is! PageRoute) return title;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        if (width < 52) return title;
        final compact =
            width < 200 || MediaQuery.textScalerOf(context).scale(14) > 20;
        return Row(
          children: [
            Expanded(child: title),
            const SizedBox(width: 8),
            MorphSourceScope(
              builder: (source, setHidden) {
                return _WorkoutShortcut(
                  compact: compact,
                  onTap: () => _resume(source, setHidden, compact),
                );
              },
            ),
          ],
        );
      },
    );
  }
}

class _WorkoutShortcut extends StatelessWidget {
  const _WorkoutShortcut({required this.compact, this.onTap});

  final bool compact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final clock = WorkoutClock.fromSession(
      context.watch<LiveWorkoutViewModel>(),
    );
    final theme = Theme.of(context);
    final accent = clock.accent(theme.colorScheme);
    final l10n = AppLocalizations.of(context)!;
    return Semantics(
      button: true,
      label:
          '${l10n.continue_workout_button}, ${clock.label(l10n)} ${clock.text}',
      excludeSemantics: true,
      onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: compact ? 44 : 104,
          height: 44,
          child: Center(
            child: GlassPillButton(
              height: 36,
              padding: const EdgeInsets.symmetric(horizontal: 9),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(LucideIcons.dumbbell, size: 18, color: accent),
                  if (!compact) ...[
                    const SizedBox(width: 6),
                    Expanded(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          clock.text,
                          style: theme.textTheme.labelLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: clock.mode == WorkoutClockMode.workout
                                ? theme.colorScheme.onSurface
                                : accent,
                            fontFeatures: const [FontFeature.tabularFigures()],
                            decoration: TextDecoration.none,
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
