import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:train_libre/features/body_model_3d/data/body_3d_settings_service.dart';
import 'package:train_libre/features/body_model_3d/domain/body_3d_settings.dart';
import 'package:train_libre/features/profile/domain/models/user_gender.dart';

void main() {
  group('Body3dSettings defaults', () {
    test('defaults to athletic preset, skin OFF, V2 dynamic, neutral pose', () {
      const settings = Body3dSettings();
      expect(settings.preset, Body3dPreset.athletic);
      expect(settings.skinEnabled, isFalse);
      expect(settings.dynamicSkin, isTrue);
      expect(settings.viewMode, Body3dViewMode.normal);
      expect(settings.staticPose, Body3dStaticPose.stand);
      expect(settings.morphs, Body3dPreset.athletic.valuesFor(Body3dSex.male));
    });

    test('includes neutral plus all 10 bodybuilding poses', () {
      expect(Body3dStaticPose.values.length, 11);
      expect(Body3dStaticPose.values.first, Body3dStaticPose.stand);
    });

    test('follows profile gender when sex is not explicitly overridden', () {
      const settings = Body3dSettings();
      final resolvedFemale = settings.withProfileSex(Body3dSex.female);
      expect(resolvedFemale.sex, Body3dSex.female);
      expect(
        resolvedFemale.morphs,
        Body3dPreset.athletic.valuesFor(Body3dSex.female),
      );
      expect(resolvedFemale.bodyFat, 22.0);
    });

    test('clamps morph sliders and body fat bounds', () {
      final settings = const Body3dSettings(sex: Body3dSex.male).copyWith(
        morphs: const Body3dMorphValues(
          muscle: 99,
          shoulders: -99,
          waist: 99,
          hips: -99,
        ),
        bodyFat: 99,
        skinOpacity: 2.0,
        xrayOpacity: -1.0,
      );
      expect(settings.morphs.muscle, 1.25);
      expect(settings.morphs.shoulders, -1.0);
      expect(settings.morphs.waist, 1.0);
      expect(settings.morphs.hips, -1.0);
      expect(settings.bodyFat, 35.0);
      expect(settings.skinOpacity, 1.0);
      expect(settings.xrayOpacity, 0.0);
    });

    test('provides exact Max physique preset values', () {
      const expected = Body3dMorphValues(
        muscle: 1.25,
        shoulders: 1.0,
        waist: -0.30,
        hips: -1.0,
      );
      expect(Body3dPreset.fromId('max'), Body3dPreset.max);
      expect(Body3dPreset.max.valuesFor(Body3dSex.male), expected);
      expect(Body3dPreset.max.valuesFor(Body3dSex.female), expected);
    });
  });

  group('Body3dSettingsService persistence', () {
    test('initializes from profile gender and persists updates', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final service = Body3dSettingsService();
      await service.initialize(prefs: prefs, profileGender: UserGender.female);
      expect(service.settings.sex, Body3dSex.female);
      expect(service.settings.preset, Body3dPreset.athletic);
      expect(service.settings.skinEnabled, isFalse);

      await service.setSkinEnabled(true);
      await service.setBodyFat(18.5);
      await service.setStaticPose(Body3dStaticPose.frontDoubleBiceps);
      await service.setViewMode(Body3dViewMode.xray);

      final reloaded = Body3dSettingsService();
      await reloaded.initialize(prefs: prefs, profileGender: UserGender.male);
      // Sex was not overridden, so it still tracks profileGender.
      expect(reloaded.settings.sex, Body3dSex.male);
      expect(reloaded.settings.skinEnabled, isTrue);
      expect(reloaded.settings.bodyFat, 18.5);
      expect(reloaded.settings.staticPose, Body3dStaticPose.frontDoubleBiceps);
      expect(reloaded.settings.viewMode, Body3dViewMode.xray);
    });

    test('explicit sex choice overrides profile gender', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final service = Body3dSettingsService();
      await service.initialize(prefs: prefs, profileGender: UserGender.male);
      await service.setSex(Body3dSex.female);

      final reloaded = Body3dSettingsService();
      await reloaded.initialize(prefs: prefs, profileGender: UserGender.male);
      expect(reloaded.settings.sex, Body3dSex.female);
      expect(reloaded.settings.sexOverridden, isTrue);
    });

    test('persists and resets equipment weight settings', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final service = Body3dSettingsService();
      await service.initialize(prefs: prefs, profileGender: UserGender.male);
      expect(service.settings.equipment.barbellPlates, 2);
      expect(
        service.settings.equipment.dumbbellFormat,
        Body3dDumbbellFormat.standard,
      );
      expect(service.settings.equipment.cableStackPlates, 6);

      await service.setBarbellPlates(4);
      await service.setDumbbellFormat(Body3dDumbbellFormat.heavy);
      await service.setCableStackPlates(14);

      expect(service.settings.equipment.estimatedBarbellKg, 180);
      expect(service.settings.equipment.effectiveDumbbellDiameterCm, 21.0);
      expect(service.settings.equipment.effectiveDumbbellLengthCm, 9.5);

      await service.setCustomDumbbellDimensions(
        diameterCm: 24.0,
        lengthCm: 11.5,
      );
      expect(
        service.settings.equipment.dumbbellFormat,
        Body3dDumbbellFormat.custom,
      );

      final reloaded = Body3dSettingsService();
      await reloaded.initialize(prefs: prefs, profileGender: UserGender.male);
      expect(reloaded.settings.equipment.barbellPlates, 4);
      expect(
        reloaded.settings.equipment.dumbbellFormat,
        Body3dDumbbellFormat.custom,
      );
      expect(reloaded.settings.equipment.effectiveDumbbellDiameterCm, 24.0);
      expect(reloaded.settings.equipment.effectiveDumbbellLengthCm, 11.5);
      expect(reloaded.settings.equipment.cableStackPlates, 14);
      expect(reloaded.settings.equipment.toViewerJson(), {
        'barbellPlates': 4,
        'stackPlates': 14,
        'dumbbellRadius': 0.12,
        'dumbbellLength': 0.115,
      });

      await reloaded.resetToDefaults(UserGender.male);
      expect(reloaded.settings.equipment, const Body3dEquipmentSettings());
    });

    test('clamps equipment bounds cleanly', () {
      final eq = const Body3dEquipmentSettings().copyWith(
        barbellPlates: 99,
        dumbbellFormat: Body3dDumbbellFormat.custom,
        dumbbellDiameterCm: 2.0,
        dumbbellLengthCm: 99.0,
        cableStackPlates: 0,
      );
      expect(eq.barbellPlates, 6);
      expect(eq.effectiveDumbbellDiameterCm, 12.0);
      expect(eq.effectiveDumbbellLengthCm, 18.0);
      expect(eq.cableStackPlates, 1);
    });
  });
}
