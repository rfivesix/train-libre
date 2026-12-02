import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../generated/app_localizations.dart';
import '../../../../util/design_constants.dart';
import '../../../../util/time_util.dart';
import 'set_row_style.dart';

/// Rest and workout-note controls shown under an exercise header.
class LiveWorkoutExerciseDetails extends StatelessWidget {
  const LiveWorkoutExerciseDetails({
    super.key,
    required this.pauseSeconds,
    required this.notes,
    required this.onEditPause,
    required this.onAddNote,
    required this.onEditNote,
    required this.onDeleteNote,
    this.noteTypes = const [],
    this.onChangeNoteType,
  });

  final int? pauseSeconds;
  final List<String> notes;
  final List<String> noteTypes;
  final ValueChanged<int>? onChangeNoteType;
  final VoidCallback onEditPause;
  final VoidCallback onAddNote;
  final ValueChanged<int> onEditNote;
  final Future<void> Function(int index, String note) onDeleteNote;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final pause = pauseSeconds != null && pauseSeconds! > 0
        ? formatPauseDuration(pauseSeconds)
        : l10n.timerOffLabel;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _ExerciseAction(
                icon: LucideIcons.timer,
                label: pause,
                onTap: onEditPause,
              ),
              _ExerciseAction(
                icon: LucideIcons.sticky_note_plus,
                label: l10n.wbNote,
                onTap: onAddNote,
              ),
            ],
          ),
          for (var index = 0; index < notes.length; index++)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Dismissible(
                key: ValueKey('live_workout_note_${index}_${notes[index]}'),
                direction: DismissDirection.endToStart,
                confirmDismiss: (_) async {
                  await onDeleteNote(index, notes[index]);
                  return false;
                },
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    color: DesignConstants.brandRedColor,
                    borderRadius: BorderRadius.circular(
                      DesignConstants.borderRadiusS,
                    ),
                  ),
                  child: Text(
                    l10n.delete,
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                child: Semantics(
                  label: l10n.workoutExerciseNoteTitle,
                  button: true,
                  child: InkWell(
                    onTap: () => onEditNote(index),
                    borderRadius: BorderRadius.circular(
                      DesignConstants.borderRadiusS,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Semantics(
                            button: true,
                            label: l10n.noteTypeTitle,
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => onChangeNoteType?.call(index),
                              child: Icon(
                                index < noteTypes.length &&
                                        noteTypes[index] == 'exercise'
                                    ? LucideIcons.pin
                                    : index < noteTypes.length &&
                                          noteTypes[index] == 'routine'
                                    ? LucideIcons.bookmark
                                    : LucideIcons.sticky_note,
                                size: 20,
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              notes[index],
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.brightness == Brightness.dark
                                    ? Colors.white
                                    : Colors.black,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ExerciseAction extends StatelessWidget {
  const _ExerciseAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: SetRowTile(
        width: null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 20),
              const SizedBox(width: 8),
              Text(label, style: workoutActionTextStyle(context)),
            ],
          ),
        ),
      ),
    );
  }
}
