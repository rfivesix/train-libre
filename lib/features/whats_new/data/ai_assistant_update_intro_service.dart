import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/whats_new_release.dart';
import 'whats_new_service.dart';

/// Tracks the one-time AI chat introduction for upgrades to 1.7.0.
class AiAssistantUpdateIntroService {
  AiAssistantUpdateIntroService._();

  static final AiAssistantUpdateIntroService instance =
      AiAssistantUpdateIntroService._();
  static const String _seenVersionKey = 'ai_assistant_intro_seen_version';
  static const String _introVersion = '1.7.0';

  Future<bool> isDue() async {
    try {
      final info = await PackageInfo.fromPlatform();
      final current = AppVersion.parse(info.version);
      final first = AppVersion.parse('$_introVersion-beta.1');
      // This was a migration for the 1.7.0 release only. Backups can lack
      // the intro marker even when the user has already used the assistant.
      if (current < first || current > AppVersion.parse(_introVersion)) {
        return false;
      }
      final prefs = await SharedPreferences.getInstance();
      if (prefs.containsKey(_seenVersionKey)) return false;
      final previous = prefs.getString(WhatsNewService.lastSeenVersionKey);
      if (previous == null) return false;
      final version = AppVersion.parse(previous);
      return version > const AppVersion(0, 0, 0) && version < first;
    } catch (_) {
      return false;
    }
  }

  Future<void> markSeen() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_seenVersionKey, _introVersion);
    } catch (_) {
      // A presentation preference must never block startup.
    }
  }

  Future<void> seedForFreshInstall() => markSeen();
}
