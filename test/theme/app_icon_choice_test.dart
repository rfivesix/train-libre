import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:train_libre/theme/app_color_choice.dart';
import 'package:train_libre/theme/app_icon_choice.dart';

void main() {
  group('AppIconVariant resolution', () {
    test('returns manual icon when color sync is disabled', () {
      for (final choice in AppColorChoice.values) {
        expect(
          resolveAppIconVariant(
            syncWithAppColor: false,
            manualIcon: AppIconVariant.gold,
            colorChoice: choice,
            customColor: const Color(0xFF2563EB),
            systemColor: const Color(0xFFE65100),
          ),
          AppIconVariant.gold,
        );
      }
    });

    test('picker order includes every bundled icon variant once', () {
      expect(appIconPickerOrder.length, AppIconVariant.values.length);
      expect(appIconPickerOrder.toSet(), AppIconVariant.values.toSet());
      expect(appIconPickerOrder.first, AppIconVariant.defaultLime);
    });

    test('maps every preset color choice to its matching bundled icon', () {
      final expected = <AppColorChoice, AppIconVariant>{
        AppColorChoice.trainLibre: AppIconVariant.defaultLime,
        AppColorChoice.monochrome: AppIconVariant.white,
        AppColorChoice.blue: AppIconVariant.blue,
        AppColorChoice.teal: AppIconVariant.teal,
        AppColorChoice.purple: AppIconVariant.purple,
        AppColorChoice.orange: AppIconVariant.orange,
        AppColorChoice.rose: AppIconVariant.rose,
      };

      for (final entry in expected.entries) {
        expect(
          resolveAppIconVariant(
            syncWithAppColor: true,
            manualIcon: AppIconVariant.defaultLime,
            colorChoice: entry.key,
            customColor: const Color(0xFF6750A4),
          ),
          entry.value,
          reason: 'Expected ${entry.key} -> ${entry.value}',
        );
      }
    });

    test('matches custom colors perceptually across the color wheel and neutrals', () {
      final cases = <Color, AppIconVariant>{
        const Color(0xFFF2F2F2): AppIconVariant.white,
        const Color(0xFFD9D9D9): AppIconVariant.white,
        const Color(0xFF707070): AppIconVariant.gray,
        const Color(0xFF454545): AppIconVariant.gray,
        const Color(0xFFCC2222): AppIconVariant.red,
        const Color(0xFFC52E3A): AppIconVariant.red,
        const Color(0xFFD45B84): AppIconVariant.rose,
        const Color(0xFFCC5588): AppIconVariant.rose,
        const Color(0xFFE65100): AppIconVariant.orange,
        const Color(0xFFD97706): AppIconVariant.orange,
        const Color(0xFFC49B00): AppIconVariant.gold,
        const Color(0xFFA6C800): AppIconVariant.defaultLime,
        const Color(0xFF55BB33): AppIconVariant.defaultLime,
        const Color(0xFF00897B): AppIconVariant.teal,
        const Color(0xFF14B8A6): AppIconVariant.teal,
        const Color(0xFF2563EB): AppIconVariant.blue,
        const Color(0xFF3B6FD8): AppIconVariant.blue,
        const Color(0xFF7952B3): AppIconVariant.purple,
        const Color(0xFF9D4EDD): AppIconVariant.purple,
      };

      for (final entry in cases.entries) {
        expect(
          resolveAppIconVariant(
            syncWithAppColor: true,
            manualIcon: AppIconVariant.defaultLime,
            colorChoice: AppColorChoice.custom,
            customColor: entry.key,
          ),
          entry.value,
          reason: 'Color ${entry.key} should match ${entry.value}',
        );
      }
    });

    test('matches Android system color when provided and falls back to default', () {
      expect(
        resolveAppIconVariant(
          syncWithAppColor: true,
          manualIcon: AppIconVariant.defaultLime,
          colorChoice: AppColorChoice.system,
          customColor: const Color(0xFF6750A4),
          systemColor: const Color(0xFF2563EB),
        ),
        AppIconVariant.blue,
      );
      expect(
        resolveAppIconVariant(
          syncWithAppColor: true,
          manualIcon: AppIconVariant.defaultLime,
          colorChoice: AppColorChoice.system,
          customColor: const Color(0xFF6750A4),
          systemColor: null,
        ),
        AppIconVariant.defaultLime,
      );
    });

    test('provides platform-appropriate light and dark preview glyph colors', () {
      expect(
        AppIconVariant.blue.previewGlyphColor(
          brightness: Brightness.light,
          platform: TargetPlatform.iOS,
        ),
        const Color(0xFF4B5C92),
      );
      expect(
        AppIconVariant.blue.previewGlyphColor(
          brightness: Brightness.dark,
          platform: TargetPlatform.iOS,
        ),
        const Color(0xFFB4C5FF),
      );
      expect(
        AppIconVariant.blue.previewGlyphColor(
          brightness: Brightness.light,
          platform: TargetPlatform.android,
        ),
        const Color(0xFFB4C5FF),
      );
    });

    test('round-trips native icon names cleanly', () {
      for (final variant in AppIconVariant.values) {
        expect(appIconVariantFromNativeName(variant.nativeIconName), variant);
      }
      expect(appIconVariantFromNativeName('trainlibre_unknown'), isNull);
    });
  });
}
