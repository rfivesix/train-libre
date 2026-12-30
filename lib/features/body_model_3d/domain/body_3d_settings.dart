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
  max('max'),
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
      case Body3dPreset.max:
        return const Body3dMorphValues(
          muscle: 1.25,
          shoulders: 1.0,
          waist: -0.30,
          hips: -1.0,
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

/// Visual dumbbell size preset for 3D exercise animations.
enum Body3dDumbbellFormat {
  compact('compact', 'Compact (light)', 'Kompakt (leicht)', 14.0, 5.5),
  standard('standard', 'Standard (medium)', 'Standard (mittel)', 18.0, 7.5),
  heavy('heavy', 'Heavy (large)', 'Massiv (schwer)', 21.0, 9.5),
  custom('custom', 'Custom dimensions', 'Eigene Maße', 18.0, 7.5);

  const Body3dDumbbellFormat(
    this.id,
    this.labelEn,
    this.labelDe,
    this.defaultDiameterCm,
    this.defaultLengthCm,
  );

  final String id;
  final String labelEn;
  final String labelDe;
  final double defaultDiameterCm;
  final double defaultLengthCm;

  String labelFor({required bool isGerman}) => isGerman ? labelDe : labelEn;

  static Body3dDumbbellFormat fromId(String? raw) {
    return Body3dDumbbellFormat.values.firstWhere(
      (f) => f.id == raw,
      orElse: () => Body3dDumbbellFormat.standard,
    );
  }
}

/// Visual weight & equipment proportions applied when loading 3D exercise
/// animations (barbell plate count, dumbbell head format, cable stack load).
@immutable
class Body3dEquipmentSettings {
  const Body3dEquipmentSettings({
    this.barbellPlates = 2,
    this.dumbbellFormat = Body3dDumbbellFormat.standard,
    this.dumbbellDiameterCm = 18.0,
    this.dumbbellLengthCm = 7.5,
    this.cableStackPlates = 6,
  });

  /// Number of 20 kg plates rendered on each sleeve of a barbell (`1..6`).
  final int barbellPlates;

  /// Selected dumbbell size preset (`compact`, `standard`, `heavy`, `custom`).
  final Body3dDumbbellFormat dumbbellFormat;

  /// Dumbbell weight-head diameter in centimetres (`12..32`).
  final double dumbbellDiameterCm;

  /// Dumbbell weight-head length in centimetres (`4..18`).
  final double dumbbellLengthCm;

  /// Number of moving weight plates on cable tower stacks (`1..20`).
  final int cableStackPlates;

  /// Effective head diameter in cm (preset value unless [dumbbellFormat] is
  /// [Body3dDumbbellFormat.custom]).
  double get effectiveDumbbellDiameterCm =>
      dumbbellFormat == Body3dDumbbellFormat.custom
      ? dumbbellDiameterCm
      : dumbbellFormat.defaultDiameterCm;

  /// Effective head length in cm (preset value unless [dumbbellFormat] is
  /// [Body3dDumbbellFormat.custom]).
  double get effectiveDumbbellLengthCm =>
      dumbbellFormat == Body3dDumbbellFormat.custom
      ? dumbbellLengthCm
      : dumbbellFormat.defaultLengthCm;

  /// Approximate total Olympic barbell weight (20 kg bar + 20 kg plates).
  int get estimatedBarbellKg => 20 + barbellPlates * 40;

  Body3dEquipmentSettings clamped() => Body3dEquipmentSettings(
    barbellPlates: barbellPlates.clamp(1, 6),
    dumbbellFormat: dumbbellFormat,
    dumbbellDiameterCm: dumbbellDiameterCm.clamp(12.0, 32.0),
    dumbbellLengthCm: dumbbellLengthCm.clamp(4.0, 18.0),
    cableStackPlates: cableStackPlates.clamp(1, 20),
  );

  Body3dEquipmentSettings copyWith({
    int? barbellPlates,
    Body3dDumbbellFormat? dumbbellFormat,
    double? dumbbellDiameterCm,
    double? dumbbellLengthCm,
    int? cableStackPlates,
  }) => Body3dEquipmentSettings(
    barbellPlates: barbellPlates ?? this.barbellPlates,
    dumbbellFormat: dumbbellFormat ?? this.dumbbellFormat,
    dumbbellDiameterCm: dumbbellDiameterCm ?? this.dumbbellDiameterCm,
    dumbbellLengthCm: dumbbellLengthCm ?? this.dumbbellLengthCm,
    cableStackPlates: cableStackPlates ?? this.cableStackPlates,
  ).clamped();

  /// Payload passed to the WebView JS equipment configurator.
  Map<String, Object> toViewerJson() => {
    'barbellPlates': barbellPlates,
    'stackPlates': cableStackPlates,
    'dumbbellRadius': effectiveDumbbellDiameterCm / 200.0,
    'dumbbellLength': effectiveDumbbellLengthCm / 100.0,
  };

  /// Persisted JSON representation in `SharedPreferences`.
  Map<String, Object> toStorageJson() => {
    'barbellPlates': barbellPlates,
    'dumbbellFormat': dumbbellFormat.id,
    'dumbbellDiameterCm': dumbbellDiameterCm,
    'dumbbellLengthCm': dumbbellLengthCm,
    'cableStackPlates': cableStackPlates,
  };

  /// Stable cache discriminator so changing equipment triggers a clip reload.
  String get cacheKey =>
      '$barbellPlates|${dumbbellFormat.id}|${effectiveDumbbellDiameterCm.toStringAsFixed(1)}|${effectiveDumbbellLengthCm.toStringAsFixed(1)}|$cableStackPlates';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Body3dEquipmentSettings &&
          barbellPlates == other.barbellPlates &&
          dumbbellFormat == other.dumbbellFormat &&
          (dumbbellDiameterCm - other.dumbbellDiameterCm).abs() < 0.05 &&
          (dumbbellLengthCm - other.dumbbellLengthCm).abs() < 0.05 &&
          cableStackPlates == other.cableStackPlates;

  @override
  int get hashCode => Object.hash(
    barbellPlates,
    dumbbellFormat,
    (dumbbellDiameterCm * 10).round(),
    (dumbbellLengthCm * 10).round(),
    cableStackPlates,
  );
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
    this.equipment = const Body3dEquipmentSettings(),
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
  final Body3dEquipmentSettings equipment;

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
    Body3dEquipmentSettings? equipment,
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
      equipment: (equipment ?? this.equipment).clamped(),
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
          staticPose == other.staticPose &&
          equipment == other.equipment;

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
    equipment,
  );
}
