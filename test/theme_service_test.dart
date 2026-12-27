import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:train_libre/services/app_icon_service.dart';
import 'package:train_libre/services/theme_service.dart';
import 'package:train_libre/theme/app_color_choice.dart';
import 'package:train_libre/theme/app_icon_choice.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAppIconPlatformBridge implements AppIconPlatformBridge {
  final List<String?> appliedIcons = <String?>[];
  bool nextSetIconResult = true;

  @override
  Future<String?> getCurrentIcon() async =>
      appliedIcons.isEmpty ? null : appliedIcons.last;

  @override
  Future<bool> isSupported() async => true;

  @override
  Future<bool> setIcon(String? iconName) async {
    appliedIcons.add(iconName);
    return nextSetIconResult;
  }
}

Future<void> _waitForThemeServiceInit() async {
  await Future<void>.delayed(const Duration(milliseconds: 10));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ThemeService defaults and persistence', () {
    test('workout e1rm display preference persists', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final service = ThemeService();
      await _waitForThemeServiceInit();
      expect(service.showWorkoutE1rm, isFalse);
      await service.setShowWorkoutE1rm(true);
      final restored = ThemeService();
      await _waitForThemeServiceInit();
      expect(restored.showWorkoutE1rm, isTrue);
      service.dispose();
      restored.dispose();
    });
    test('fresh installs follow the system even after onboarding', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final first = ThemeService(isFreshInstall: true);
      expect(first.themeMode, ThemeMode.system);
      await _waitForThemeServiceInit();
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('theme_mode'), ThemeMode.system.index);
      final next = ThemeService();
      await _waitForThemeServiceInit();
      expect(next.themeMode, ThemeMode.system);
      first.dispose();
      next.dispose();
    });

    test('a saved theme takes priority during onboarding', () async {
      SharedPreferences.setMockInitialValues({'theme_mode': ThemeMode.light.index});
      final service = ThemeService(isFreshInstall: true);
      await _waitForThemeServiceInit();
      expect(service.themeMode, ThemeMode.light);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('theme_mode'), ThemeMode.light.index);
      service.dispose();
    });

    test('existing installations without a saved theme stay dark', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});

      final service = ThemeService();
      await _waitForThemeServiceInit();

      expect(service.themeMode, ThemeMode.dark);
      expect(service.visualStyle, 1);
      expect(service.isAiEnabled, true);
      expect(service.appColorChoice, AppColorChoice.trainLibre);
      expect(service.materialColorsEnabled, false);
      expect(service.hapticsEnabled, true);
    });

    test('migrates the previous Android system color preference', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'theme_mode': ThemeMode.dark.index,
        'visual_style': 1,
        'ai_enabled': true,
        'material_colors_enabled': true,
        'haptics_enabled': false,
      });

      final service = ThemeService();
      await _waitForThemeServiceInit();

      expect(service.themeMode, ThemeMode.dark);
      expect(service.visualStyle, 1);
      expect(service.isAiEnabled, true);
      expect(service.appColorChoice, AppColorChoice.system);
      expect(service.materialColorsEnabled, true);
      expect(service.hapticsEnabled, false);

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('app_color_choice'), 'system');
    });

    test(
      'setters persist changed values and update observable state',
      () async {
        SharedPreferences.setMockInitialValues(<String, Object>{});
        final service = ThemeService();
        await _waitForThemeServiceInit();

        await service.setThemeMode(ThemeMode.light);
        await service.setVisualStyle(1); // Test writing style 1
        await service.setAiEnabled(false);
        await service.setAppColorChoice(AppColorChoice.blue);
        await service.setCustomAppColor(const Color(0xFF7952B3));
        await service.setHapticsEnabled(false);

        final prefs = await SharedPreferences.getInstance();
        expect(service.themeMode, ThemeMode.light);
        expect(service.visualStyle, 1);
        expect(service.isAiEnabled, false);
        expect(service.appColorChoice, AppColorChoice.custom);
        expect(service.customAppColor, const Color(0xFF7952B3));
        expect(service.materialColorsEnabled, false);
        expect(service.hapticsEnabled, false);
        expect(prefs.getInt('theme_mode'), ThemeMode.light.index);
        expect(prefs.getInt('visual_style'), 1);
        expect(prefs.getBool('ai_enabled'), false);
        expect(prefs.getString('app_color_choice'), 'custom');
        expect(prefs.getInt('custom_app_color'), 0xFF7952B3);
        expect(prefs.getBool('material_colors_enabled'), isNull);
        expect(prefs.getBool('haptics_enabled'), false);

        final reloadedService = ThemeService();
        await _waitForThemeServiceInit();
        expect(reloadedService.appColorChoice, AppColorChoice.custom);
        expect(reloadedService.customAppColor, const Color(0xFF7952B3));
      },
    );

    test('setters are no-ops when assigning existing values', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'theme_mode': ThemeMode.dark.index,
        'visual_style': 1,
        'ai_enabled': true,
        'app_color_choice': 'system',
        'material_colors_enabled': true,
        'haptics_enabled': true,
      });

      final service = ThemeService();
      await _waitForThemeServiceInit();
      var notifications = 0;
      service.addListener(() {
        notifications++;
      });

      await service.setThemeMode(ThemeMode.dark);
      await service.setVisualStyle(1);
      await service.setAiEnabled(true);
      await service.setMaterialColorsEnabled(true);
      await service.setAppColorChoice(AppColorChoice.system);
      await service.setHapticsEnabled(true);

      expect(notifications, 0);
    });

    test('persists app icon settings and syncs native icon without startup call', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'app_color_choice': 'blue',
      });
      final bridge = _FakeAppIconPlatformBridge();
      final service = ThemeService(
        appIconService: AppIconService(bridge: bridge),
      );
      await _waitForThemeServiceInit();

      // Startup restoration must never trigger a native icon switch prompt.
      expect(bridge.appliedIcons, isEmpty);
      expect(service.syncAppIconWithColor, isFalse);
      expect(service.manualAppIcon, AppIconVariant.defaultLime);
      expect(service.resolvedAppIcon, AppIconVariant.defaultLime);

      // Selecting a manual icon while sync is off updates the native icon.
      expect(
        await service.setManualAppIcon(AppIconVariant.gold),
        AppIconApplyStatus.applied,
      );
      expect(bridge.appliedIcons, ['trainlibre_gold']);
      expect(service.resolvedAppIcon, AppIconVariant.gold);

      // Changing app color while sync is off does not trigger an icon switch.
      await service.setAppColorChoice(AppColorChoice.orange);
      expect(bridge.appliedIcons, ['trainlibre_gold']);

      // Turning sync on switches to the app-color-matched icon (orange).
      expect(
        await service.setSyncAppIconWithColor(true),
        AppIconApplyStatus.applied,
      );
      expect(bridge.appliedIcons, ['trainlibre_gold', 'trainlibre_orange']);
      expect(service.resolvedAppIcon, AppIconVariant.orange);

      // Custom color matches closest bundled icon while sync is on.
      await service.setCustomAppColor(const Color(0xFFCC2222));
      expect(bridge.appliedIcons, [
        'trainlibre_gold',
        'trainlibre_orange',
        'trainlibre_red',
      ]);

      // Turning sync off restores the saved manual icon (gold).
      expect(
        await service.setSyncAppIconWithColor(false),
        AppIconApplyStatus.applied,
      );
      expect(bridge.appliedIcons.last, 'trainlibre_gold');
      expect(service.resolvedAppIcon, AppIconVariant.gold);

      // Reloading restores persisted settings without triggering native calls.
      final reloadBridge = _FakeAppIconPlatformBridge();
      final reloaded = ThemeService(
        appIconService: AppIconService(bridge: reloadBridge),
      );
      await _waitForThemeServiceInit();
      expect(reloaded.syncAppIconWithColor, isFalse);
      expect(reloaded.manualAppIcon, AppIconVariant.gold);
      expect(reloadBridge.appliedIcons, isEmpty);
    });
  });
}
