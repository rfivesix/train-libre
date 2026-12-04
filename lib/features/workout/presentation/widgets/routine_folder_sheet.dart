import 'package:material_ui/material_ui.dart';

import '../../../../generated/app_localizations.dart';
import '../../../../util/design_constants.dart';
import '../../../../widgets/common/app_button.dart';
import '../../../app/presentation/widgets/glass_bottom_menu.dart';

/// Opens a glass bottom sheet to create or rename a routine folder.
///
/// The primary Save button stays disabled until the trimmed name is non-empty
/// and does not match any entry in [existingFolderNames] (case-insensitively),
/// except [initialName] when renaming the same folder.
Future<String?> showRoutineFolderEditorSheet({
  required BuildContext context,
  required Iterable<String> existingFolderNames,
  String? initialName,
  String? title,
}) {
  final l10n = AppLocalizations.of(context)!;
  return showGlassBottomMenu<String?>(
    context: context,
    title: title ?? l10n.workoutCreateFolderTitle,
    contentBuilder: (ctx, _) => _RoutineFolderEditorForm(
      existingFolderNames: existingFolderNames,
      initialName: initialName,
    ),
  );
}

/// Opens a glass confirmation sheet before deleting a routine folder.
Future<bool> showDeleteRoutineFolderConfirmation(BuildContext context) {
  final l10n = AppLocalizations.of(context)!;
  return showDeleteConfirmation(
    context,
    title: l10n.workoutDeleteFolderTitle,
    content: l10n.workoutDeleteFolderConfirmContent,
    confirmLabel: l10n.delete,
  );
}

class _RoutineFolderEditorForm extends StatefulWidget {
  const _RoutineFolderEditorForm({
    required this.existingFolderNames,
    this.initialName,
  });

  final Iterable<String> existingFolderNames;
  final String? initialName;

  @override
  State<_RoutineFolderEditorForm> createState() =>
      _RoutineFolderEditorFormState();
}

class _RoutineFolderEditorFormState extends State<_RoutineFolderEditorForm> {
  late final TextEditingController _controller;
  late final Set<String> _normalizedExistingNames;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName ?? '');
    final initialNormalized = widget.initialName?.trim().toLowerCase();
    _normalizedExistingNames = widget.existingFolderNames
        .map((name) => name.trim().toLowerCase())
        .where((name) => name.isNotEmpty && name != initialNormalized)
        .toSet();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  bool _isDuplicate(String trimmed) =>
      trimmed.isNotEmpty &&
      _normalizedExistingNames.contains(trimmed.toLowerCase());

  void _submitIfValid() {
    final trimmed = _controller.text.trim();
    if (trimmed.isEmpty || _isDuplicate(trimmed)) return;
    Navigator.of(context).pop(trimmed);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: _controller,
      builder: (context, value, _) {
        final trimmed = value.text.trim();
        final isDuplicate = _isDuplicate(trimmed);
        final canSave = trimmed.isNotEmpty && !isDuplicate;

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: DesignConstants.spacingXS),
            TextField(
              controller: _controller,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submitIfValid(),
              decoration: InputDecoration(
                hintText: l10n.workoutNewFolderHint,
                errorText: isDuplicate ? l10n.workoutFolderNameExists : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(
                    DesignConstants.borderRadiusM,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: AppButton.secondary(
                    onPressed: () => Navigator.of(context).pop(null),
                    label: l10n.cancel,
                    tooltip: l10n.cancel,
                  ),
                ),
                const SizedBox(width: DesignConstants.spacingM),
                Expanded(
                  child: AppButton.primary(
                    onPressed: canSave ? _submitIfValid : null,
                    label: l10n.save,
                    tooltip: l10n.save,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}
