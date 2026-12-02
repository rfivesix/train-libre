import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../../../util/design_constants.dart';

import '../../../../generated/app_localizations.dart';

import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../../widgets/common/app_button.dart';

class ExerciseNotesDialog extends StatefulWidget {
  final String? initialNotes;
  final Function(String) onSave;
  final VoidCallback onDelete;
  final VoidCallback onCancel;
  final String? Function(String)? validate;

  const ExerciseNotesDialog({
    super.key,
    this.initialNotes,
    required this.onSave,
    required this.onDelete,
    required this.onCancel,
    this.validate,
  });

  @override
  State<ExerciseNotesDialog> createState() => _ExerciseNotesDialogState();
}

class _ExerciseNotesDialogState extends State<ExerciseNotesDialog> {
  late final TextEditingController _controller;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialNotes ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextField(
          controller: _controller,
          onChanged: (_) {
            if (_error != null) setState(() => _error = null);
          },
          minLines: 2,
          maxLines: 5,
          maxLength: 10000,
          maxLengthEnforcement: MaxLengthEnforcement.enforced,
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
          decoration: InputDecoration(
            hintText: l10n.exerciseNoteHint,
            errorText: _error,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(
                DesignConstants.borderRadiusM,
              ),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: DesignConstants.spacingL),
        Row(
          children: [
            if (widget.initialNotes != null &&
                widget.initialNotes!.isNotEmpty) ...[
              IconButton(
                icon: Icon(
                  LucideIcons.trash,
                  color: Theme.of(context).colorScheme.error,
                ),
                tooltip: l10n.deleteNoteTooltip,
                onPressed: widget.onDelete,
              ),
              const SizedBox(width: DesignConstants.spacingS),
            ],
            Expanded(
              child: AppButton.secondary(
                onPressed: widget.onCancel,
                label: l10n.cancel,
                tooltip: l10n.cancel,
              ),
            ),
            const SizedBox(width: DesignConstants.spacingM),
            Expanded(
              child: AppButton.primary(
                onPressed: () {
                  final note = _controller.text.trim();
                  final error = widget.validate?.call(note);
                  if (error != null) {
                    setState(() => _error = error);
                    return;
                  }
                  widget.onSave(note);
                },
                label: l10n.save,
                tooltip: l10n.save,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
