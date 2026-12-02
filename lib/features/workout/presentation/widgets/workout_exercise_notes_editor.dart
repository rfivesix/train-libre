import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../generated/app_localizations.dart';
import '../../../app/presentation/widgets/glass_bottom_menu.dart';
import 'exercise_notes_dialog.dart';

/// Returns the selected scope and edited note, or null when cancelled.
Future<({String scope, String note})?> showWorkoutExerciseNotesEditor(
  BuildContext context, {
  required bool canEditRoutineNote,
  String? pinnedNote,
  String? routineNote,
  String? workoutNote,
}) async {
  final l10n = AppLocalizations.of(context)!;
  final scope = await showGlassBottomMenu<String>(
    context: context,
    title: l10n.noteTypeTitle,
    contentBuilder: (ctx, close) {
      Widget option(
        String key,
        IconData icon,
        String title,
        String description,
      ) => ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(description),
        onTap: () => Navigator.of(ctx).pop(key),
      );
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          option(
            'exercise',
            LucideIcons.pin,
            l10n.pinnedExerciseNoteTitle,
            l10n.pinnedExerciseNoteDescription,
          ),
          if (canEditRoutineNote)
            option(
              'routine',
              LucideIcons.bookmark,
              l10n.pinnedRoutineNoteTitle,
              l10n.pinnedRoutineNoteDescription,
            ),
          option(
            'workout',
            LucideIcons.file_text,
            l10n.workoutExerciseNoteTitle,
            l10n.workoutExerciseNoteDescription,
          ),
        ],
      );
    },
  );
  if (scope == null || !context.mounted) return null;
  final result = await showGlassBottomMenu<String>(
    context: context,
    title: switch (scope) {
      'exercise' => l10n.pinnedExerciseNoteTitle,
      'routine' => l10n.pinnedRoutineNoteTitle,
      _ => l10n.workoutExerciseNoteTitle,
    },
    contentBuilder: (ctx, close) => ExerciseNotesDialog(
      initialNotes: switch (scope) {
        'exercise' => pinnedNote,
        'routine' => routineNote,
        _ => workoutNote,
      },
      onSave: (note) => Navigator.of(ctx).pop(note),
      onDelete: () => Navigator.of(ctx).pop(''),
      onCancel: () => Navigator.of(ctx).pop(),
    ),
  );
  return result == null ? null : (scope: scope, note: result);
}
