import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'app_color_choice.dart';

/// Ordered list of bundled app icon variants presented in the manual picker.
const List<AppIconVariant> appIconPickerOrder = [
  AppIconVariant.defaultLime,
  AppIconVariant.white,
  AppIconVariant.blue,
  AppIconVariant.teal,
  AppIconVariant.purple,
  AppIconVariant.orange,
  AppIconVariant.rose,
  AppIconVariant.red,
  AppIconVariant.gold,
  AppIconVariant.gray,
];

/// Bundled app icon variants compiled into iOS and Android app packages.
enum AppIconVariant {
  defaultLime,
  white,
  gray,
  blue,
  teal,
  purple,
  orange,
  rose,
  red,
  gold,
}

extension AppIconVariantMetadata on AppIconVariant {
  /// Native alternate icon identifier shared across iOS and Android channels.
  ///
  /// Returns `null` for the primary default Train Libre icon.
  String? get nativeIconName => switch (this) {
    AppIconVariant.defaultLime => null,
    AppIconVariant.white => 'trainlibre_white',
    AppIconVariant.gray => 'trainlibre_gray',
    AppIconVariant.blue => 'trainlibre_blue',
    AppIconVariant.teal => 'trainlibre_teal',
    AppIconVariant.purple => 'trainlibre_purple',
    AppIconVariant.orange => 'trainlibre_orange',
    AppIconVariant.rose => 'trainlibre_rose',
    AppIconVariant.red => 'trainlibre_red',
    AppIconVariant.gold => 'trainlibre_gold',
  };

  /// Relative Android `<activity-alias>` component name in AndroidManifest.xml.
  String get androidAliasName => switch (this) {
    AppIconVariant.defaultLime => '.LauncherDefault',
    AppIconVariant.white => '.LauncherWhite',
    AppIconVariant.gray => '.LauncherGray',
    AppIconVariant.blue => '.LauncherBlue',
    AppIconVariant.teal => '.LauncherTeal',
    AppIconVariant.purple => '.LauncherPurple',
    AppIconVariant.orange => '.LauncherOrange',
    AppIconVariant.rose => '.LauncherRose',
    AppIconVariant.red => '.LauncherRed',
    AppIconVariant.gold => '.LauncherGold',
  };

  /// Glyph color used by the iOS Icon Composer light appearance.
  Color get lightGlyphColor => switch (this) {
    AppIconVariant.defaultLime => const Color(0xFFDDFF00),
    AppIconVariant.white => const Color(0xFFD9D9D9),
    AppIconVariant.gray => const Color(0xFF686868),
    AppIconVariant.blue => const Color(0xFF4B5C92),
    AppIconVariant.teal => const Color(0xFF006B5F),
    AppIconVariant.purple => const Color(0xFF69548D),
    AppIconVariant.orange => const Color(0xFFE65100),
    AppIconVariant.rose => const Color(0xFF8F4A4F),
    AppIconVariant.red => const Color(0xFFC52E3A),
    AppIconVariant.gold => const Color(0xFF947000),
  };

  /// Glyph color used by the iOS Icon Composer dark appearance and Android
  /// dark-background adaptive launcher icons.
  Color get darkGlyphColor => switch (this) {
    AppIconVariant.defaultLime => const Color(0xFFDDFF00),
    AppIconVariant.white => const Color(0xFFFFFFFF),
    AppIconVariant.gray => const Color(0xFFBBBBBB),
    AppIconVariant.blue => const Color(0xFFB4C5FF),
    AppIconVariant.teal => const Color(0xFF82D5C7),
    AppIconVariant.purple => const Color(0xFFD4BBFC),
    AppIconVariant.orange => const Color(0xFFFFA726),
    AppIconVariant.rose => const Color(0xFFFFB3B6),
    AppIconVariant.red => const Color(0xFFFFB4AB),
    AppIconVariant.gold => const Color(0xFFFFDF92),
  };

  /// Preview glyph color reflecting how the icon appears on [platform] in
  /// [brightness].
  Color previewGlyphColor({
    required Brightness brightness,
    required TargetPlatform platform,
  }) {
    if (platform == TargetPlatform.iOS || platform == TargetPlatform.macOS) {
      return brightness == Brightness.dark ? darkGlyphColor : lightGlyphColor;
    }
    return darkGlyphColor;
  }
}

/// Resolves a native icon channel value (`null` or `'trainlibre_*'`) back to
/// its [AppIconVariant], or `null` if unknown.
AppIconVariant? appIconVariantFromNativeName(String? name) {
  for (final variant in AppIconVariant.values) {
    if (variant.nativeIconName == name) {
      return variant;
    }
  }
  return null;
}

/// Resolves the desired launcher icon variant for the given theme state.
AppIconVariant resolveAppIconVariant({
  required bool syncWithAppColor,
  required AppIconVariant manualIcon,
  required AppColorChoice colorChoice,
  required Color customColor,
  Color? systemColor,
}) {
  if (!syncWithAppColor) {
    return manualIcon;
  }

  return switch (colorChoice) {
    AppColorChoice.trainLibre => AppIconVariant.defaultLime,
    AppColorChoice.monochrome => AppIconVariant.white,
    AppColorChoice.blue => AppIconVariant.blue,
    AppColorChoice.teal => AppIconVariant.teal,
    AppColorChoice.purple => AppIconVariant.purple,
    AppColorChoice.orange => AppIconVariant.orange,
    AppColorChoice.rose => AppIconVariant.rose,
    AppColorChoice.custom => matchClosestAppIconVariant(customColor),
    AppColorChoice.system =>
      systemColor != null
          ? matchClosestAppIconVariant(systemColor)
          : AppIconVariant.defaultLime,
  };
}

const Map<AppIconVariant, Color> _chromaticAnchors = {
  AppIconVariant.red: Color(0xFFC52E3A),
  AppIconVariant.orange: Color(0xFFE65100),
  AppIconVariant.gold: Color(0xFFC49B00),
  AppIconVariant.defaultLime: Color(0xFFA6C800),
  AppIconVariant.teal: Color(0xFF00897B),
  AppIconVariant.blue: Color(0xFF3B6FD8),
  AppIconVariant.purple: Color(0xFF7E57C2),
  AppIconVariant.rose: Color(0xFFD45B84),
};

/// Finds the perceptually closest bundled icon variant for an arbitrary [color].
AppIconVariant matchClosestAppIconVariant(Color color) {
  final hsv = HSVColor.fromColor(color);
  if (hsv.saturation < 0.14) {
    return hsv.value >= 0.72 ? AppIconVariant.white : AppIconVariant.gray;
  }

  final target = _srgbToOklab(color);
  var bestVariant = AppIconVariant.defaultLime;
  var bestDistance = double.infinity;

  for (final entry in _chromaticAnchors.entries) {
    final anchor = _srgbToOklab(entry.value);
    final dl = target.$1 - anchor.$1;
    final da = target.$2 - anchor.$2;
    final db = target.$3 - anchor.$3;
    final distance = dl * dl + da * da + db * db;
    if (distance < bestDistance) {
      bestDistance = distance;
      bestVariant = entry.key;
    }
  }

  return bestVariant;
}

(double, double, double) _srgbToOklab(Color color) {
  final r = _srgbToLinear(color.r);
  final g = _srgbToLinear(color.g);
  final b = _srgbToLinear(color.b);

  final l = 0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b;
  final m = 0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b;
  final s = 0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b;

  final lCube = _cbrt(l);
  final mCube = _cbrt(m);
  final sCube = _cbrt(s);

  return (
    0.2104542553 * lCube + 0.7936177850 * mCube - 0.0040720468 * sCube,
    1.9779984951 * lCube - 2.4285922050 * mCube + 0.4505937099 * sCube,
    0.0259040371 * lCube + 0.7827717662 * mCube - 0.8086757660 * sCube,
  );
}

double _srgbToLinear(double channel) {
  if (channel <= 0.04045) {
    return channel / 12.92;
  }
  return math.pow((channel + 0.055) / 1.055, 2.4).toDouble();
}

double _cbrt(double x) {
  if (x == 0) return 0;
  return x < 0
      ? -math.pow(-x, 1 / 3).toDouble()
      : math.pow(x, 1 / 3).toDouble();
}
