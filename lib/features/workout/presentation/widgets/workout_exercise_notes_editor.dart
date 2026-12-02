import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../generated/app_localizations.dart';
import '../../../app/presentation/widgets/glass_bottom_menu.dart';
import 'exercise_notes_dialog.dart';

/// Adds or edits a note for the current exercise in this workout.
Future<String?> showWorkoutExerciseNoteEditor(
  BuildContext context, {
  String? initialNote,
  String? Function(String)? validate,
}) {
  final l10n = AppLocalizations.of(context)!;
  return showGlassBottomMenu<String>(
    context: context,
    title: l10n.workoutExerciseNoteTitle,
    contentBuilder: (ctx, close) => ExerciseNotesDialog(
      initialNotes: initialNote,
      validate: validate,
      onSave: (note) => Navigator.of(ctx).pop(note),
      onDelete: () => Navigator.of(ctx).pop(''),
      onCancel: () => Navigator.of(ctx).pop(),
    ),
  );
}

Future<String?> showWorkoutExerciseNoteTypeMenu(
  BuildContext context, {
  required String currentType,
  required bool canPinExercise,
  required bool canPinRoutine,
  required bool exerciseAvailable,
  required bool routineAvailable,
}) {
  final l10n = AppLocalizations.of(context)!;
  return showGlassBottomMenu<String>(
    context: context,
    title: l10n.noteTypeTitle,
    contentBuilder: (ctx, close) {
      Widget option(
        String value,
        IconData icon,
        String title,
        String description,
        bool enabled,
      ) => ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(description),
        enabled: enabled,
        trailing: currentType == value ? const Icon(LucideIcons.check) : null,
        onTap: enabled ? () => Navigator.of(ctx).pop(value) : null,
      );
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          option(
            'workout',
            LucideIcons.sticky_note,
            l10n.workoutExerciseNoteTitle,
            l10n.workoutExerciseNoteDescription,
            true,
          ),
          option(
            'exercise',
            LucideIcons.pin,
            l10n.pinnedExerciseNoteTitle,
            l10n.pinnedExerciseNoteDescription,
            canPinExercise && exerciseAvailable,
          ),
          if (canPinRoutine)
            option(
              'routine',
              LucideIcons.bookmark,
              l10n.pinnedRoutineNoteTitle,
              l10n.pinnedRoutineNoteDescription,
              routineAvailable,
            ),
        ],
      );
    },
  );
}
