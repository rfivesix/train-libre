import 'dart:convert';
import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:train_libre/theme/app_icon_choice.dart';

void main() {
  group('iOS and Android app icon bundle contract', () {
    test('all 10 iOS Icon Composer bundles exist with matching light/dark colors', () {
      for (final variant in AppIconVariant.values) {
        final bundleName = variant.nativeIconName ?? 'trainlibre_icon_v2';
        final iconJsonFile = File('ios/Runner/$bundleName.icon/icon.json');
        expect(
          iconJsonFile.existsSync(),
          isTrue,
          reason: 'Missing ${iconJsonFile.path}',
        );

        final data =
            jsonDecode(iconJsonFile.readAsStringSync()) as Map<String, dynamic>;
        final groups = data['groups'] as List<dynamic>;
        final layer =
            (groups.first as Map<String, dynamic>)['layers'].first
                as Map<String, dynamic>;

        if (variant == AppIconVariant.defaultLime) {
          final solid = (layer['fill'] as Map<String, dynamic>)['solid'] as String;
          expect(_parseSrgbColor(solid), variant.lightGlyphColor);
        } else {
          final specs = layer['fill-specializations'] as List<dynamic>;
          Color? light;
          Color? dark;
          for (final spec in specs.cast<Map<String, dynamic>>()) {
            final solid =
                ((spec['value'] as Map<String, dynamic>)['solid']) as String;
            final color = _parseSrgbColor(solid);
            if (spec['appearance'] == 'dark') {
              dark = color;
            } else {
              light = color;
            }
          }
          expect(light, variant.lightGlyphColor, reason: '$bundleName light');
          expect(dark, variant.darkGlyphColor, reason: '$bundleName dark');
        }
      }
    });

    test('Xcode project registers all 9 alternate app icons in all build configs', () {
      final pbxproj = File('ios/Runner.xcodeproj/project.pbxproj')
          .readAsStringSync();
      final alternateNames = AppIconVariant.values
          .map((v) => v.nativeIconName)
          .whereType<String>()
          .toList()
        ..sort();
      final expectedLine =
          'ASSETCATALOG_COMPILER_ALTERNATE_APPICON_NAMES = "${alternateNames.join(' ')}";';
      final matches = RegExp(
        RegExp.escape(expectedLine),
      ).allMatches(pbxproj).length;
      expect(matches, 3);
    });

    test('AndroidManifest configures 10 launcher aliases while keeping MainActivity enabled', () {
      final manifest = File('android/app/src/main/AndroidManifest.xml')
          .readAsStringSync();

      final mainActivityMatch = RegExp(
        r'<activity\s+android:name="\.MainActivity"[\s\S]*?</activity>',
      ).firstMatch(manifest);
      expect(mainActivityMatch, isNotNull);
      expect(
        mainActivityMatch!.group(0),
        isNot(contains('android.intent.category.LAUNCHER')),
      );

      for (final variant in AppIconVariant.values) {
        final alias = variant.androidAliasName;
        final aliasMatch = RegExp(
          '<activity-alias[^>]*android:name="${RegExp.escape(alias)}"[\\s\\S]*?</activity-alias>',
        ).firstMatch(manifest);
        expect(aliasMatch, isNotNull, reason: 'Missing alias $alias');
        final block = aliasMatch!.group(0)!;
        expect(
          block,
          contains('android:enabled="${variant == AppIconVariant.defaultLime}"'),
          reason: 'Unexpected enabled state on $alias',
        );
        expect(block, contains('android:targetActivity=".MainActivity"'));
        expect(block, contains('android.intent.category.LAUNCHER'));

        if (variant != AppIconVariant.defaultLime) {
          final slug = variant.nativeIconName!.replaceFirst('trainlibre_', '');
          expect(
            File('android/app/src/main/res/drawable/ic_launcher_foreground_$slug.xml')
                .existsSync(),
            isTrue,
          );
          expect(
            File('android/app/src/main/res/mipmap-anydpi-v26/ic_launcher_$slug.xml')
                .existsSync(),
            isTrue,
          );
          expect(
            File('android/app/src/main/res/mipmap-anydpi-v26/ic_launcher_${slug}_round.xml')
                .existsSync(),
            isTrue,
          );
        }
      }
    });
  });
}

Color _parseSrgbColor(String srgb) {
  final parts = srgb
      .replaceFirst('srgb:', '')
      .split(',')
      .map(double.parse)
      .toList();
  return Color.fromARGB(
    (parts[3] * 255).round(),
    (parts[0] * 255).round(),
    (parts[1] * 255).round(),
    (parts[2] * 255).round(),
  );
}
