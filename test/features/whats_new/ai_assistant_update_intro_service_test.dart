import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:train_libre/features/whats_new/data/ai_assistant_update_intro_service.dart';
import 'package:train_libre/features/whats_new/data/whats_new_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final service = AiAssistantUpdateIntroService.instance;
  void install(String version, {String? previous}) {
    PackageInfo.setMockInitialValues(
      appName: 'Train Libre',
      packageName: 'test',
      version: version,
      buildNumber: '1',
      buildSignature: '',
    );
    SharedPreferences.setMockInitialValues({
      WhatsNewService.lastSeenVersionKey: ?previous,
    });
  }

  test('the original upgrade is eligible once', () async {
    for (final version in ['1.7.0-beta.1', '1.7.0+42']) {
      install(version, previous: '1.6.1');
      expect(await service.isDue(), isTrue);
      await service.markSeen();
      expect(await service.isDue(), isFalse);
    }
  });
  test('missing intro marker does not trigger a later release', () async {
    for (final version in [
      '1.6.0',
      '1.7.1',
      '1.8.0-beta.1',
      '1.8.0',
      '2.0.0',
    ]) {
      install(version, previous: '1.6.0');
      expect(await service.isDue(), isFalse, reason: version);
    }
  });
  test(
    'a fresh install, unknown history or existing 1.7 user is not an upgrade',
    () async {
      for (final previous in [
        null,
        '',
        'invalid',
        '1.7.0-beta.1',
        '1.7.0',
        '1.7.1',
      ]) {
        install('1.7.0', previous: previous);
        expect(await service.isDue(), isFalse, reason: previous);
      }
      await service.seedForFreshInstall();
      expect(await service.isDue(), isFalse);
    },
  );
}
