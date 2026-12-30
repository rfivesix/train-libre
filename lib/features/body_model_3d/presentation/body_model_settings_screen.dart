import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../services/profile_service.dart';
import '../../../util/design_constants.dart';
import '../../../widgets/common/app_scrollbar.dart';
import '../../../widgets/common/app_section_header.dart';
import '../../../widgets/common/app_segmented_control.dart';
import '../../../widgets/common/bottom_content_spacer.dart';
import '../../../widgets/common/global_app_bar.dart';
import '../../../widgets/common/platform_adaptive_dropdown.dart';
import '../../../widgets/common/platform_adaptive_slider.dart';
import '../../../widgets/common/platform_adaptive_switch_list_tile.dart';
import '../../../widgets/common/summary_card.dart';
import '../data/body_3d_settings_service.dart';
import '../domain/body_3d_settings.dart';
import 'widgets/exercise_3d_model_view.dart';

/// "Mein Körper" / 3D body model configuration screen accessible from Profile.
///
/// Reuses Train Libre's native adaptive widgets directly on the scaffold
/// surface (only the live 3D preview sits inside a [SummaryCard]).
class BodyModelSettingsScreen extends StatelessWidget {
  const BodyModelSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDe = Localizations.localeOf(context).languageCode == 'de';
    final profileGender = context.watch<ProfileService>().gender;
    final service = context.watch<Body3dSettingsService>();
    final settings = service.resolveFor(profileGender);
    final topPadding =
        MediaQuery.paddingOf(context).top +
        kToolbarHeight +
        DesignConstants.spacingM;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlobalAppBar(
        title: isDe ? 'Mein Körper' : 'My Body',
        actions: [
          IconButton(
            tooltip: isDe ? 'Zurücksetzen' : 'Reset',
            icon: const Icon(LucideIcons.rotate_ccw),
            onPressed: () => service.resetToDefaults(profileGender),
          ),
        ],
      ),
      body: AppScrollbar(
        builder: (context, scrollController) => ListView(
          controller: scrollController,
          padding: EdgeInsets.fromLTRB(
            DesignConstants.spacingM,
            topPadding,
            DesignConstants.spacingM,
            DesignConstants.spacingL,
          ),
          children: [
            // ── Live 3D preview (only element inside a card) ─────────────
            SummaryCard(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  vertical: DesignConstants.spacingS,
                ),
                child: Exercise3dModelView(settings: settings, height: 360),
              ),
            ),
            const SizedBox(height: DesignConstants.spacingL),

            // ── Geschlecht ───────────────────────────────────────────────
            AppSectionHeader(title: isDe ? 'Geschlecht' : 'Sex'),
            const SizedBox(height: DesignConstants.spacingS),
            PlatformAdaptiveDropdownFormField<Body3dSex>(
              value: settings.sex,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(
                    DesignConstants.borderRadiusM,
                  ),
                ),
              ),
              items: [
                DropdownMenuItem(
                  value: Body3dSex.male,
                  child: Text(isDe ? 'Männlich' : 'Male'),
                ),
                DropdownMenuItem(
                  value: Body3dSex.female,
                  child: Text(isDe ? 'Weiblich' : 'Female'),
                ),
              ],
              onChanged: (value) {
                if (value != null) service.setSex(value);
              },
            ),
            const SizedBox(height: DesignConstants.spacingL),

            // ── Körpertyp + optionale Proportionen-Slider ────────────────
            AppSectionHeader(title: isDe ? 'Körpertyp' : 'Physique'),
            const SizedBox(height: DesignConstants.spacingS),
            PlatformAdaptiveDropdownFormField<Body3dPreset>(
              value: settings.preset,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(
                    DesignConstants.borderRadiusM,
                  ),
                ),
              ),
              items: [
                const DropdownMenuItem(
                  value: Body3dPreset.standard,
                  child: Text('Standard'),
                ),
                DropdownMenuItem(
                  value: Body3dPreset.athletic,
                  child: Text(isDe ? 'Athletisch' : 'Athletic'),
                ),
                const DropdownMenuItem(
                  value: Body3dPreset.classic,
                  child: Text('Classic'),
                ),
                const DropdownMenuItem(
                  value: Body3dPreset.max,
                  child: Text('Max'),
                ),
                DropdownMenuItem(
                  value: Body3dPreset.custom,
                  child: Text(isDe ? 'Eigene' : 'Custom'),
                ),
              ],
              onChanged: (value) {
                if (value == null) return;
                if (value == Body3dPreset.custom) {
                  service.setMorphs(settings.morphs);
                } else {
                  service.setPreset(value);
                }
              },
            ),
            if (settings.preset == Body3dPreset.custom) ...[
              const SizedBox(height: DesignConstants.spacingM),
              _LabeledAdaptiveSlider(
                label: isDe ? 'Muskelmasse' : 'Muscle mass',
                valueLabel: '${(settings.morphs.muscle * 100).round()}%',
                value: settings.morphs.muscle,
                min: 0.0,
                max: 1.25,
                onChanged: (v) => service.setMorphs(
                  Body3dMorphValues(
                    muscle: v,
                    shoulders: settings.morphs.shoulders,
                    waist: settings.morphs.waist,
                    hips: settings.morphs.hips,
                  ),
                ),
              ),
              _LabeledAdaptiveSlider(
                label: isDe ? 'Schlüsselbeinbreite' : 'Shoulder width',
                valueLabel: '${(settings.morphs.shoulders * 100).round()}%',
                value: settings.morphs.shoulders,
                min: -1.0,
                max: 1.0,
                onChanged: (v) => service.setMorphs(
                  Body3dMorphValues(
                    muscle: settings.morphs.muscle,
                    shoulders: v,
                    waist: settings.morphs.waist,
                    hips: settings.morphs.hips,
                  ),
                ),
              ),
              _LabeledAdaptiveSlider(
                label: isDe ? 'Taille' : 'Waist',
                valueLabel: '${(settings.morphs.waist * 100).round()}%',
                value: settings.morphs.waist,
                min: -1.0,
                max: 1.0,
                onChanged: (v) => service.setMorphs(
                  Body3dMorphValues(
                    muscle: settings.morphs.muscle,
                    shoulders: settings.morphs.shoulders,
                    waist: v,
                    hips: settings.morphs.hips,
                  ),
                ),
              ),
              _LabeledAdaptiveSlider(
                label: isDe ? 'Hüftbreite' : 'Hip width',
                valueLabel: '${(settings.morphs.hips * 100).round()}%',
                value: settings.morphs.hips,
                min: -1.0,
                max: 1.0,
                onChanged: (v) => service.setMorphs(
                  Body3dMorphValues(
                    muscle: settings.morphs.muscle,
                    shoulders: settings.morphs.shoulders,
                    waist: settings.morphs.waist,
                    hips: v,
                  ),
                ),
              ),
            ],
            const SizedBox(height: DesignConstants.spacingL),

            // ── Haut (einfacher Toggle + Körperfett wenn aktiv) ──────────
            PlatformAdaptiveSwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(isDe ? 'Haut' : 'Skin'),
              value: settings.skinEnabled,
              onChanged: service.setSkinEnabled,
            ),
            if (settings.skinEnabled) ...[
              const SizedBox(height: DesignConstants.spacingXS),
              _LabeledAdaptiveSlider(
                label: isDe ? 'Körperfett' : 'Body fat',
                valueLabel: '${settings.bodyFat.toStringAsFixed(0)}%',
                value: settings.bodyFat,
                min: 0.0,
                max: settings.bodyFatMax,
                onChanged: service.setBodyFat,
              ),
            ],
            const SizedBox(height: DesignConstants.spacingM),

            // ── Darstellung (immer sichtbar) ─────────────────────────────
            AppSectionHeader(title: isDe ? 'Darstellung' : 'Display'),
            const SizedBox(height: DesignConstants.spacingS),
            AppSegmentedControl<Body3dViewMode>(
              children: {
                Body3dViewMode.normal: isDe ? 'Anatomie' : 'Anatomy',
                Body3dViewMode.xray: isDe ? 'Röntgen' : 'X-Ray',
              },
              groupValue: settings.viewMode,
              onValueChanged: service.setViewMode,
            ),
            if (settings.skinEnabled &&
                settings.viewMode == Body3dViewMode.normal) ...[
              const SizedBox(height: DesignConstants.spacingM),
              _LabeledAdaptiveSlider(
                label: isDe ? 'Haut-Deckkraft' : 'Skin opacity',
                valueLabel: '${(settings.skinOpacity * 100).round()}%',
                value: settings.skinOpacity,
                min: 0.0,
                max: 1.0,
                onChanged: service.setSkinOpacity,
              ),
            ],
            if (settings.viewMode == Body3dViewMode.xray) ...[
              const SizedBox(height: DesignConstants.spacingM),
              _LabeledAdaptiveSlider(
                label: isDe ? 'Röntgen-Deckkraft' : 'X-Ray opacity',
                valueLabel: '${(settings.xrayOpacity * 100).round()}%',
                value: settings.xrayOpacity,
                min: 0.0,
                max: 1.0,
                onChanged: service.setXrayOpacity,
              ),
            ],
            const SizedBox(height: DesignConstants.spacingL),

            // ── Statische Pose (Dropdown) ────────────────────────────────
            AppSectionHeader(title: isDe ? 'Statische Pose' : 'Static Pose'),
            const SizedBox(height: DesignConstants.spacingS),
            PlatformAdaptiveDropdownFormField<Body3dStaticPose>(
              value: settings.staticPose,
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(
                    DesignConstants.borderRadiusM,
                  ),
                ),
              ),
              items: [
                for (final pose in Body3dStaticPose.values)
                  DropdownMenuItem(
                    value: pose,
                    child: Text(pose.labelFor(isGerman: isDe)),
                  ),
              ],
              onChanged: (value) {
                if (value != null) service.setStaticPose(value);
              },
            ),
            const SizedBox(height: DesignConstants.spacingL),

            // ── Gewichte & Geräte (Animationen) ──────────────────────────
            AppSectionHeader(
              title: isDe ? 'Gewichte & Geräte' : 'Weights & Equipment',
            ),
            const SizedBox(height: DesignConstants.spacingS),
            Text(
              isDe
                  ? 'Ohne persönlichen Rekord gelten diese Einstellungen. Sonst zeigt die Animation den schwersten abgeschlossenen Arbeitssatz. Bei zwei Kurzhanteln wird das Gesamtgewicht halbiert.'
                  : 'These defaults apply until you have a personal record. Animations then use your heaviest completed working set. Two dumbbells split the total weight equally.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: DesignConstants.spacingS),
            PlatformAdaptiveDropdownFormField<Body3dDumbbellFormat>(
              value: settings.equipment.dumbbellFormat,
              decoration: InputDecoration(
                labelText: isDe ? 'Kurzhantel-Format' : 'Dumbbell format',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(
                    DesignConstants.borderRadiusM,
                  ),
                ),
              ),
              items: [
                for (final format in Body3dDumbbellFormat.values)
                  DropdownMenuItem(
                    value: format,
                    child: Text(format.labelFor(isGerman: isDe)),
                  ),
              ],
              onChanged: (value) {
                if (value != null) service.setDumbbellFormat(value);
              },
            ),
            if (settings.equipment.dumbbellFormat ==
                Body3dDumbbellFormat.custom) ...[
              const SizedBox(height: DesignConstants.spacingM),
              _LabeledAdaptiveSlider(
                label: isDe ? 'Kurzhantel-Durchmesser' : 'Dumbbell diameter',
                valueLabel:
                    '${settings.equipment.effectiveDumbbellDiameterCm.toStringAsFixed(0)} cm',
                value: settings.equipment.effectiveDumbbellDiameterCm,
                min: 12.0,
                max: 32.0,
                divisions: 20,
                onChanged: (v) => service.setCustomDumbbellDimensions(
                  diameterCm: v.roundToDouble(),
                ),
              ),
              _LabeledAdaptiveSlider(
                label: isDe ? 'Kurzhantel-Kopfbreite' : 'Dumbbell head length',
                valueLabel:
                    '${settings.equipment.effectiveDumbbellLengthCm.toStringAsFixed(1)} cm',
                value: settings.equipment.effectiveDumbbellLengthCm,
                min: 4.0,
                max: 18.0,
                divisions: 28,
                onChanged: (v) => service.setCustomDumbbellDimensions(
                  lengthCm: (v * 2).round() / 2,
                ),
              ),
            ],
            const SizedBox(height: DesignConstants.spacingM),
            _LabeledAdaptiveSlider(
              label: isDe
                  ? 'Langhantel-Scheiben je Seite'
                  : 'Barbell plates per side',
              valueLabel:
                  '${settings.equipment.barbellPlates} (${settings.equipment.estimatedBarbellKg} kg)',
              value: settings.equipment.barbellPlates.toDouble(),
              min: 1.0,
              max: 6.0,
              divisions: 5,
              onChanged: (v) => service.setBarbellPlates(v.round()),
            ),
            _LabeledAdaptiveSlider(
              label: isDe ? 'Kabelturm-Steckgewicht' : 'Cable tower stack',
              valueLabel: isDe
                  ? '${settings.equipment.cableStackPlates} Platten'
                  : '${settings.equipment.cableStackPlates} plates',
              value: settings.equipment.cableStackPlates.toDouble(),
              min: 1.0,
              max: 20.0,
              divisions: 19,
              onChanged: (v) => service.setCableStackPlates(v.round()),
            ),
            const BottomContentSpacer(),
          ],
        ),
      ),
    );
  }
}

class _LabeledAdaptiveSlider extends StatelessWidget {
  const _LabeledAdaptiveSlider({
    required this.label,
    required this.valueLabel,
    required this.value,
    required this.min,
    required this.max,
    this.divisions,
    required this.onChanged,
  });

  final String label;
  final String valueLabel;
  final double value;
  final double min;
  final double max;
  final int? divisions;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: DesignConstants.spacingS),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: theme.textTheme.bodyMedium),
              Text(
                valueLabel,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ),
          PlatformAdaptiveSlider(
            value: value.clamp(min, max),
            min: min,
            max: max,
            divisions: divisions,
            semanticLabel: label,
            semanticValue: valueLabel,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
