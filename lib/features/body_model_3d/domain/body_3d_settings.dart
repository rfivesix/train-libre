import 'package:flutter/foundation.dart';

/// Supported biological body models bundled in `assets/3d/model/`.
enum Body3dSex {
  male('male'),
  female('female');

  const Body3dSex(this.id);
  final String id;

  static Body3dSex fromId(String? raw) {
    return raw?.toLowerCase() == 'female' ? Body3dSex.female : Body3dSex.male;
  }
}

/// Parametric physique presets shipped in `human-muscle-rig` `.morphs.bin`.
enum Body3dPreset {
  standard('default'),
  athletic('athletic'),
  classic('classic'),
  custom('custom');

  const Body3dPreset(this.id);
  final String id;

  static Body3dPreset fromId(String? raw) {
    return Body3dPreset.values.firstWhere(
      (p) => p.id == raw,
      orElse: () => Body3dPreset.athletic,
    );
  }

  /// Exact preset axis values matching `human-muscle-rig` `.morphs.bin`.
  Body3dMorphValues valuesFor(Body3dSex sex) {
    switch (this) {
      case Body3dPreset.standard:
        return const Body3dMorphValues(
          muscle: 0.0,
          shoulders: 0.0,
          waist: 0.0,
          hips: 0.0,
        );
      case Body3dPreset.athletic:
        return sex == Body3dSex.female
            ? const Body3dMorphValues(
                muscle: 0.75,
                shoulders: 0.0,
                waist: -0.35,
                hips: 0.25,
              )
            : const Body3dMorphValues(
                muscle: 0.85,
                shoulders: 0.25,
                waist: -0.25,
                hips: -0.05,
              );
      case Body3dPreset.classic:
        return sex == Body3dSex.female
            ? const Body3dMorphValues(
                muscle: 1.10,
                shoulders: 0.15,
                waist: -0.50,
                hips: 0.40,
              )
            : const Body3dMorphValues(
                muscle: 1.15,
                shoulders: 0.45,
                waist: -0.35,
                hips: -0.10,
              );
      case Body3dPreset.custom:
        return Body3dPreset.athletic.valuesFor(sex);
    }
  }
}

/// Viewer rendering mode supported by the embedded 3D body view.
enum Body3dViewMode {
  normal('normal'),
  xray('xray');

  const Body3dViewMode(this.id);
  final String id;

  static Body3dViewMode fromId(String? raw) {
    return raw == 'xray' ? Body3dViewMode.xray : Body3dViewMode.normal;
  }
}

/// Selectable static poses used in the Recovery screen and non-animated
/// Exercise Detail views.
enum Body3dStaticPose {
  stand('stand', 'Neutral', 'Neutral'),
  frontDoubleBiceps(
    'front_double_biceps',
    'Front Double Biceps',
    'Doppelbizeps vorne',
  ),
  frontLatSpread('front_lat_spread', 'Front Lat Spread', 'Lat-Spread vorne'),
  sideChest('side_chest', 'Side Chest', 'Seitliche Brust'),
  sideTriceps('side_triceps', 'Side Triceps', 'Seitlicher Trizeps'),
  backDoubleBiceps(
    'back_double_biceps',
    'Back Double Biceps',
    'Doppelbizeps hinten',
  ),
  backLatSpread('back_lat_spread', 'Back Lat Spread', 'Lat-Spread hinten'),
  abdominalAndThighs('abdominal_and_thighs', 'Abs & Thighs', 'Bauch & Beine'),
  mostMuscular('most_muscular', 'Most Muscular', 'Most Muscular'),
  vacuumPose('vacuum_pose', 'Vacuum Pose', 'Vakuum-Pose'),
  archerThreeQuarterBack(
    'the_archer_three_quarter_back',
    'The Archer (¾ Back)',
    'The Archer (¾ Rücken)',
  );

  const Body3dStaticPose(this.id, this.labelEn, this.labelDe);
  final String id;
  final String labelEn;
  final String labelDe;

  String labelFor({required bool isGerman}) => isGerman ? labelDe : labelEn;

  static Body3dStaticPose fromId(String? raw) {
    return Body3dStaticPose.values.firstWhere(
      (p) => p.id == raw,
      orElse: () => Body3dStaticPose.stand,
    );
  }
}

/// Normalized physique morph weights in `human-muscle-rig` scale:
/// - `muscle`: 0.0 .. 1.25
/// - `shoulders`: -1.0 .. 1.0
/// - `waist`: -1.0 .. 1.0
/// - `hips`: -1.0 .. 1.0
@immutable
class Body3dMorphValues {
  const Body3dMorphValues({
    required this.muscle,
    required this.shoulders,
    required this.waist,
    required this.hips,
  });

  final double muscle;
  final double shoulders;
  final double waist;
  final double hips;

  Body3dMorphValues clamped() => Body3dMorphValues(
    muscle: muscle.clamp(0.0, 1.25),
    shoulders: shoulders.clamp(-1.0, 1.0),
    waist: waist.clamp(-1.0, 1.0),
    hips: hips.clamp(-1.0, 1.0),
  );

  Map<String, double> toJson() => {
    'muscle': muscle,
    'shoulders': shoulders,
    'waist': waist,
    'hips': hips,
  };

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Body3dMorphValues &&
          (muscle - other.muscle).abs() < 1e-4 &&
          (shoulders - other.shoulders).abs() < 1e-4 &&
          (waist - other.waist).abs() < 1e-4 &&
          (hips - other.hips).abs() < 1e-4;

  @override
  int get hashCode => Object.hash(
    (muscle * 1000).round(),
    (shoulders * 1000).round(),
    (waist * 1000).round(),
    (hips * 1000).round(),
  );
}

/// Global settings for all embedded 3D body models across Train Libre.
///
/// Defaults chosen for Train Libre 1.9.0:
/// - Sex follows `ProfileService.gender` until explicitly overridden.
/// - Physique preset defaults to [Body3dPreset.athletic].
/// - Mannequin skin defaults to **OFF** (performance-friendly on mobile).
/// - When skin is enabled, V2 dynamic skin (`skin=v2`) is always used.
@immutable
class Body3dSettings {
  const Body3dSettings({
    this.sex = Body3dSex.male,
    this.sexOverridden = false,
    this.preset = Body3dPreset.athletic,
    this.morphs = const Body3dMorphValues(
      muscle: 0.85,
      shoulders: 0.25,
      waist: -0.25,
      hips: -0.05,
    ),
    this.bodyFat = 14.0,
    this.skinEnabled = false,
    this.viewMode = Body3dViewMode.normal,
    this.skinOpacity = 1.0,
    this.xrayOpacity = 0.22,
    this.staticPose = Body3dStaticPose.stand,
  });

  final Body3dSex sex;
  final bool sexOverridden;
  final Body3dPreset preset;
  final Body3dMorphValues morphs;
  final double bodyFat;
  final bool skinEnabled;
  final Body3dViewMode viewMode;
  final double skinOpacity;
  final double xrayOpacity;
  final Body3dStaticPose staticPose;

  /// V2 dynamic skin is always used whenever mannequin skin is enabled.
  bool get dynamicSkin => true;

  /// Maximum body fat percentage for the selected sex.
  double get bodyFatMax => sex == Body3dSex.female ? 42.0 : 35.0;

  /// Biological default body fat percentage for the selected sex.
  double get defaultBodyFat => sex == Body3dSex.female ? 22.0 : 14.0;

  Body3dSettings copyWith({
    Body3dSex? sex,
    bool? sexOverridden,
    Body3dPreset? preset,
    Body3dMorphValues? morphs,
    double? bodyFat,
    bool? skinEnabled,
    Body3dViewMode? viewMode,
    double? skinOpacity,
    double? xrayOpacity,
    Body3dStaticPose? staticPose,
  }) {
    final nextSex = sex ?? this.sex;
    final nextMaxBf = nextSex == Body3dSex.female ? 42.0 : 35.0;
    return Body3dSettings(
      sex: nextSex,
      sexOverridden: sexOverridden ?? this.sexOverridden,
      preset: preset ?? this.preset,
      morphs: (morphs ?? this.morphs).clamped(),
      bodyFat: (bodyFat ?? this.bodyFat).clamp(0.0, nextMaxBf),
      skinEnabled: skinEnabled ?? this.skinEnabled,
      viewMode: viewMode ?? this.viewMode,
      skinOpacity: (skinOpacity ?? this.skinOpacity).clamp(0.0, 1.0),
      xrayOpacity: (xrayOpacity ?? this.xrayOpacity).clamp(0.0, 1.0),
      staticPose: staticPose ?? this.staticPose,
    );
  }

  /// Effective settings with the profile's gender applied if the user has not
  /// explicitly overridden sex inside the 3D body settings screen.
  Body3dSettings withProfileSex(Body3dSex profileSex) {
    if (sexOverridden || sex == profileSex) return this;
    final nextMorphs = preset == Body3dPreset.custom
        ? morphs
        : preset.valuesFor(profileSex);
    return copyWith(
      sex: profileSex,
      morphs: nextMorphs,
      bodyFat: profileSex == Body3dSex.female ? 22.0 : 14.0,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Body3dSettings &&
          sex == other.sex &&
          sexOverridden == other.sexOverridden &&
          preset == other.preset &&
          morphs == other.morphs &&
          (bodyFat - other.bodyFat).abs() < 0.05 &&
          skinEnabled == other.skinEnabled &&
          viewMode == other.viewMode &&
          (skinOpacity - other.skinOpacity).abs() < 1e-3 &&
          (xrayOpacity - other.xrayOpacity).abs() < 1e-3 &&
          staticPose == other.staticPose;

  @override
  int get hashCode => Object.hash(
    sex,
    sexOverridden,
    preset,
    morphs,
    (bodyFat * 10).round(),
    skinEnabled,
    viewMode,
    (skinOpacity * 100).round(),
    (xrayOpacity * 100).round(),
    staticPose,
  );
}
