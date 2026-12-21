import 'package:shared_preferences/shared_preferences.dart';

import '../../services/telemetry/telemetry_service.dart';
import 'catalog_state_prefs.dart';

/// Consent, device identities and upload destinations belong to the receiving
/// installation. Apply the same exclusions to old backups on the way in.
abstract final class BackupPreferences {
  static const pendingTelemetryChoice = 'telemetry_restore_question_pending';
  static bool deviceOnly(String key) =>
      CatalogStatePrefs.isCatalogStateKey(key) ||
      key.startsWith('telemetry_') ||
      key.startsWith('auto_backup_') ||
      key.startsWith('ai_api_key_') ||
      const {
        'profileImagePath',
        'last_auto_backup_timestamp',
        'is_icloud_sync_enabled',
        'icloud_last_sync_timestamp',
        'hasAcceptedConsent',
        'acceptedLegalVersion',
        'ai_secure_storage_device_only_v1',
        'notify_diary_scheduled',
      }.contains(key);

  static Future<void> afterSuccessfulRestore(SharedPreferences prefs) async {
    await TelemetryService.instance.optOut();
    await prefs.setBool('telemetry_opt_in', false);
    await prefs.setBool(pendingTelemetryChoice, true);
  }
}
