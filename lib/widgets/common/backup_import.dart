import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/infrastructure/backup_manager.dart';
import '../../generated/app_localizations.dart';
import 'long_running_operation_overlay.dart';

/// Returns null if the user cancelled the operation or password prompt.
Future<bool?> runBackupImport(
  BuildContext context,
  String filePath, {
  required Future<String?> Function() askPassword,
}) async {
  final l10n = AppLocalizations.of(context)!;
  var needsPassword = false;

  Future<bool?> attempt([String? password]) async {
    var restored = false;
    final completed = await LongRunningOperationOverlay.run(
      context: context,
      title: l10n.backupImportTitle,
      initialStatus: l10n.backupImportTitle,
      icon: LucideIcons.download,
      operation: (token, updateProgress) async {
        restored = await BackupManager.instance.importFullBackupAuto(
          filePath,
          passphrase: password,
          token: token,
          onPassphraseRequired: () => needsPassword = true,
          onProgress: (table, progress) {
            updateProgress(l10n.progressImportingTable(table), progress);
          },
        );
      },
    );
    return completed ? restored : null;
  }

  final result = await attempt();
  if (!needsPassword || result == null || !context.mounted) return result;
  final password = await askPassword();
  if (password == null || !context.mounted) return null;
  return attempt(password);
}
