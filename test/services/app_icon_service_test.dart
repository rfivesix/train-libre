import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:train_libre/services/app_icon_service.dart';
import 'package:train_libre/theme/app_icon_choice.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel(MethodChannelAppIconBridge.channelName);

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('forwards isSupported, getCurrentIcon, and setIcon on iOS and Android', () async {
    for (final platform in [TargetPlatform.iOS, TargetPlatform.android]) {
      debugDefaultTargetPlatformOverride = platform;
      final recordedCalls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            recordedCalls.add(call);
            switch (call.method) {
              case 'isSupported':
                return true;
              case 'getCurrentIcon':
                return 'trainlibre_purple';
              case 'setIcon':
                return true;
              default:
                return null;
            }
          });

      final service = AppIconService();
      expect(await service.isSupported(), isTrue);
      expect(await service.getCurrentIcon(), AppIconVariant.purple);
      expect(
        await service.applyVariant(AppIconVariant.blue),
        AppIconApplyStatus.applied,
      );
      expect(
        await service.applyVariant(AppIconVariant.defaultLime),
        AppIconApplyStatus.applied,
      );

      expect(recordedCalls.map((c) => c.method), [
        'isSupported',
        'getCurrentIcon',
        'setIcon',
        'setIcon',
      ]);
      expect(recordedCalls[2].arguments, {'iconName': 'trainlibre_blue'});
      expect(recordedCalls[3].arguments, {'iconName': null});
    }
  });

  test('maps PlatformException and MissingPluginException cleanly', () async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          if (call.method == 'setIcon') {
            throw PlatformException(code: 'set_icon_failed', message: 'Denied');
          }
          throw PlatformException(code: 'unsupported', message: 'No');
        });

    final service = AppIconService();
    expect(await service.isSupported(), isFalse);
    expect(await service.getCurrentIcon(), isNull);
    expect(
      await service.applyVariant(AppIconVariant.red),
      AppIconApplyStatus.failed,
    );

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          throw PlatformException(code: 'unsupported', message: 'Unsupported');
        });
    expect(
      await service.applyVariant(AppIconVariant.red),
      AppIconApplyStatus.unsupported,
    );

    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
    expect(await service.isSupported(), isFalse);
    expect(
      await service.applyVariant(AppIconVariant.teal),
      AppIconApplyStatus.unsupported,
    );
  });
}
