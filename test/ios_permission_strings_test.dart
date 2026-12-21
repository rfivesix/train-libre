import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  const permissionKeys = {
    'NSCameraUsageDescription',
    'NSHealthShareUsageDescription',
    'NSHealthUpdateUsageDescription',
    'NSMicrophoneUsageDescription',
    'NSPhotoLibraryUsageDescription',
    'NSSpeechRecognitionUsageDescription',
  };

  for (final locale in ['es', 'nl']) {
    test(
      'Runner bundles permission strings and shortcuts in $locale',
      () async {
        final path = '$locale.lproj/InfoPlist.strings';
        final project = await File('ios/Runner.xcodeproj/project.pbxproj')
            .readAsString();
        expect(project, contains('path = $path;'));
        final strings = await File('ios/Runner/$path').readAsString();
        for (final key in {
          ...permissionKeys,
          'shortcut.addFood',
          'shortcut.startWorkout',
        }) {
          expect(strings, contains('"$key" = "'));
        }
      },
    );
  }

  // Microphone and speech recognition were previously asserted to be absent.
  // Meal dictation now needs both, so they moved into [permissionKeys] and are
  // localized like every other usage string.
  const removedSensitiveKeys = <String>{};

  test(
    'English InfoPlist permission strings exist for every iOS usage key',
    () async {
      final plist = await File('ios/Runner/Info.plist').readAsString();
      final englishStrings = await File('ios/Runner/en.lproj/InfoPlist.strings')
          .readAsString();

      for (final key in permissionKeys) {
        expect(plist, contains('<key>$key</key>'));
        expect(englishStrings, contains('"$key" = "Train Libre '));
      }

      for (final key in removedSensitiveKeys) {
        expect(plist, isNot(contains('<key>$key</key>')));
        expect(englishStrings, isNot(contains('"$key"')));
      }
    },
  );

  test(
    'German InfoPlist permission strings mirror existing iOS usage keys',
    () async {
      final germanStrings = await File('ios/Runner/de.lproj/InfoPlist.strings')
          .readAsString();

      for (final key in permissionKeys) {
        expect(germanStrings, contains('"$key" = "Train Libre '));
      }

      for (final key in removedSensitiveKeys) {
        expect(germanStrings, isNot(contains('"$key"')));
      }
    },
  );

  test(
    'camera and photo permission strings describe current meal inputs',
    () async {
      final plist = await File('ios/Runner/Info.plist').readAsString();
      final englishStrings = await File('ios/Runner/en.lproj/InfoPlist.strings')
          .readAsString();

      for (final source in [plist, englishStrings]) {
        expect(source, contains('barcode'));
        expect(source, contains('AI meal'));
        expect(source, contains('photo'));
      }
    },
  );
}
