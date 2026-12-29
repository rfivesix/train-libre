import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../profile/domain/models/user_gender.dart';
import '../domain/body_3d_settings.dart';

/// Persists global 3D body model settings in [SharedPreferences].
class Body3dSettingsService extends ChangeNotifier {
  Body3dSettingsService({this._prefs, Body3dSettings? initialSettings})
    : _settings = initialSettings ?? const Body3dSettings();

  static const _storageKey = 'body_3d_settings_v1';

  SharedPreferences? _prefs;
  Body3dSettings _settings;

  Body3dSettings get settings => _settings;

  /// Loads persisted settings and applies the profile's default gender when the
  /// user has not explicitly chosen a 3D body sex override.
  Future<void> initialize({
    required SharedPreferences prefs,
    required UserGender profileGender,
  }) async {
    _prefs = prefs;
    final profileSex = profileGender == UserGender.female
        ? Body3dSex.female
        : Body3dSex.male;
    final raw = prefs.getString(_storageKey);
    if (raw == null || raw.isEmpty) {
      _settings = Body3dSettings(
        sex: profileSex,
        sexOverridden: false,
        preset: Body3dPreset.athletic,
        morphs: Body3dPreset.athletic.valuesFor(profileSex),
        bodyFat: profileSex == Body3dSex.female ? 22.0 : 14.0,
        skinEnabled: false,
      );
      notifyListeners();
      return;
    }

    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final sexOverridden = map['sexOverridden'] == true;
      final sex = sexOverridden
          ? Body3dSex.fromId(map['sex'] as String?)
          : profileSex;
      final preset = Body3dPreset.fromId(map['preset'] as String?);
      final morphMap = map['morphs'] as Map<String, dynamic>?;
      final defaultMorphs = preset.valuesFor(sex);
      final morphs = morphMap == null
          ? defaultMorphs
          : Body3dMorphValues(
              muscle:
                  (morphMap['muscle'] as num?)?.toDouble() ??
                  defaultMorphs.muscle,
              shoulders:
                  (morphMap['shoulders'] as num?)?.toDouble() ??
                  defaultMorphs.shoulders,
              waist:
                  (morphMap['waist'] as num?)?.toDouble() ??
                  defaultMorphs.waist,
              hips:
                  (morphMap['hips'] as num?)?.toDouble() ?? defaultMorphs.hips,
            ).clamped();

      final equipmentMap = map['equipment'] as Map<String, dynamic>?;
      final equipmentFormat = Body3dDumbbellFormat.fromId(
        equipmentMap?['dumbbellFormat'] as String?,
      );
      final equipment = equipmentMap == null
          ? const Body3dEquipmentSettings()
          : Body3dEquipmentSettings(
              barbellPlates:
                  (equipmentMap['barbellPlates'] as num?)?.round() ?? 2,
              dumbbellFormat: equipmentFormat,
              dumbbellDiameterCm:
                  (equipmentMap['dumbbellDiameterCm'] as num?)?.toDouble() ??
                  equipmentFormat.defaultDiameterCm,
              dumbbellLengthCm:
                  (equipmentMap['dumbbellLengthCm'] as num?)?.toDouble() ??
                  equipmentFormat.defaultLengthCm,
              cableStackPlates:
                  (equipmentMap['cableStackPlates'] as num?)?.round() ?? 6,
            ).clamped();

      _settings = Body3dSettings(
        sex: sex,
        sexOverridden: sexOverridden,
        preset: preset,
        morphs: morphs,
        bodyFat:
            (map['bodyFat'] as num?)?.toDouble() ??
            (sex == Body3dSex.female ? 22.0 : 14.0),
        skinEnabled: map['skinEnabled'] == true,
        viewMode: Body3dViewMode.fromId(map['viewMode'] as String?),
        skinOpacity: (map['skinOpacity'] as num?)?.toDouble() ?? 1.0,
        xrayOpacity: (map['xrayOpacity'] as num?)?.toDouble() ?? 0.22,
        staticPose: Body3dStaticPose.fromId(map['staticPose'] as String?),
        equipment: equipment,
      );
    } catch (_) {
      _settings = Body3dSettings(
        sex: profileSex,
        morphs: Body3dPreset.athletic.valuesFor(profileSex),
        bodyFat: profileSex == Body3dSex.female ? 22.0 : 14.0,
      );
    }
    notifyListeners();
  }

  /// Resolves settings using the current [UserGender] from `ProfileService`.
  Body3dSettings resolveFor(UserGender profileGender) {
    final profileSex = profileGender == UserGender.female
        ? Body3dSex.female
        : Body3dSex.male;
    return _settings.withProfileSex(profileSex);
  }

  Future<void> update(Body3dSettings next) async {
    if (next == _settings) return;
    _settings = next;
    notifyListeners();
    await _persist();
  }

  Future<void> setSex(Body3dSex sex) async {
    final nextMorphs = _settings.preset == Body3dPreset.custom
        ? _settings.morphs
        : _settings.preset.valuesFor(sex);
    await update(
      _settings.copyWith(sex: sex, sexOverridden: true, morphs: nextMorphs),
    );
  }

  Future<void> setPreset(Body3dPreset preset) async {
    await update(
      _settings.copyWith(
        preset: preset,
        morphs: preset.valuesFor(_settings.sex),
      ),
    );
  }

  Future<void> setMorphs(Body3dMorphValues morphs) async {
    await update(
      _settings.copyWith(preset: Body3dPreset.custom, morphs: morphs),
    );
  }

  Future<void> setBodyFat(double bodyFat) async {
    await update(_settings.copyWith(bodyFat: bodyFat));
  }

  Future<void> setSkinEnabled(bool enabled) async {
    await update(_settings.copyWith(skinEnabled: enabled));
  }

  Future<void> setViewMode(Body3dViewMode mode) async {
    await update(_settings.copyWith(viewMode: mode));
  }

  Future<void> setSkinOpacity(double opacity) async {
    await update(_settings.copyWith(skinOpacity: opacity));
  }

  Future<void> setXrayOpacity(double opacity) async {
    await update(_settings.copyWith(xrayOpacity: opacity));
  }

  Future<void> setStaticPose(Body3dStaticPose pose) async {
    await update(_settings.copyWith(staticPose: pose));
  }

  Future<void> setEquipment(Body3dEquipmentSettings equipment) async {
    await update(_settings.copyWith(equipment: equipment));
  }

  Future<void> setBarbellPlates(int plates) async {
    await setEquipment(_settings.equipment.copyWith(barbellPlates: plates));
  }

  Future<void> setDumbbellFormat(Body3dDumbbellFormat format) async {
    if (format == Body3dDumbbellFormat.custom) {
      await setEquipment(
        _settings.equipment.copyWith(
          dumbbellFormat: Body3dDumbbellFormat.custom,
          dumbbellDiameterCm: _settings.equipment.effectiveDumbbellDiameterCm,
          dumbbellLengthCm: _settings.equipment.effectiveDumbbellLengthCm,
        ),
      );
      return;
    }
    await setEquipment(
      _settings.equipment.copyWith(
        dumbbellFormat: format,
        dumbbellDiameterCm: format.defaultDiameterCm,
        dumbbellLengthCm: format.defaultLengthCm,
      ),
    );
  }

  Future<void> setCustomDumbbellDimensions({
    double? diameterCm,
    double? lengthCm,
  }) async {
    await setEquipment(
      _settings.equipment.copyWith(
        dumbbellFormat: Body3dDumbbellFormat.custom,
        dumbbellDiameterCm:
            diameterCm ?? _settings.equipment.effectiveDumbbellDiameterCm,
        dumbbellLengthCm:
            lengthCm ?? _settings.equipment.effectiveDumbbellLengthCm,
      ),
    );
  }

  Future<void> setCableStackPlates(int plates) async {
    await setEquipment(_settings.equipment.copyWith(cableStackPlates: plates));
  }

  Future<void> resetToDefaults(UserGender profileGender) async {
    final profileSex = profileGender == UserGender.female
        ? Body3dSex.female
        : Body3dSex.male;
    await update(
      Body3dSettings(
        sex: profileSex,
        sexOverridden: false,
        preset: Body3dPreset.athletic,
        morphs: Body3dPreset.athletic.valuesFor(profileSex),
        bodyFat: profileSex == Body3dSex.female ? 22.0 : 14.0,
        skinEnabled: false,
        viewMode: Body3dViewMode.normal,
        skinOpacity: 1.0,
        xrayOpacity: 0.22,
        staticPose: Body3dStaticPose.stand,
        equipment: const Body3dEquipmentSettings(),
      ),
    );
  }

  Future<void> _persist() async {
    final prefs = _prefs;
    if (prefs == null) return;
    final encoded = jsonEncode({
      'sex': _settings.sex.id,
      'sexOverridden': _settings.sexOverridden,
      'preset': _settings.preset.id,
      'morphs': _settings.morphs.toJson(),
      'bodyFat': _settings.bodyFat,
      'skinEnabled': _settings.skinEnabled,
      'viewMode': _settings.viewMode.id,
      'skinOpacity': _settings.skinOpacity,
      'xrayOpacity': _settings.xrayOpacity,
      'staticPose': _settings.staticPose.id,
      'equipment': _settings.equipment.toStorageJson(),
    });
    await prefs.setString(_storageKey, encoded);
  }
}
