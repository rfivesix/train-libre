import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../../generated/app_localizations.dart';
import '../../../services/health/apple_health_weight_import.dart';
import '../../../services/health/health_nutrition_import.dart';
import '../../../services/health/steps_sync_service.dart';
import '../../../widgets/common/app_button.dart';
import '../../../widgets/common/global_app_bar.dart';
import '../../health_export/adapters/apple_health/apple_health_export_adapter.dart';
import '../../health_export/export_service.dart';
import '../../health_export/models/export_models.dart';
import '../../health_export/platform/apple_health_export_platform.dart';
import '../../pulse/application/pulse_tracking_service.dart';
import '../../pulse/data/hrv_repository.dart';
import '../../sleep/platform/sleep_sync_service.dart';

enum AppleHealthFeature { steps, sleep, pulse, measurements, nutrition, export }

/// One visit to onboarding. A completed HealthKit request does not reveal
/// individual read grants. These flags represent the user's feature choices.
class AppleHealthOnboarding {
  final _steps = StepsSyncService();
  final _sleep = SleepSyncService();
  final _pulse = PulseTrackingService();
  final _measurements = AppleHealthWeightImportService();
  final _nutrition = HealthNutritionImportService();
  final _export = HealthExportService(adapters: [AppleHealthExportAdapter()]);
  static const _apple = HealthExportPlatform.appleHealth;

  Future<void> dispose() => _sleep.dispose();

  Future<Set<AppleHealthFeature>> load() async => {
    if (await _steps.isTrackingEnabled()) AppleHealthFeature.steps,
    if (await _sleep.isTrackingEnabled()) AppleHealthFeature.sleep,
    if (await _pulse.isTrackingEnabled()) AppleHealthFeature.pulse,
    if (await _measurements.isEnabled()) AppleHealthFeature.measurements,
    if (await _nutrition.isEnabled()) AppleHealthFeature.nutrition,
    if (await _export.isPlatformEnabled(_apple)) AppleHealthFeature.export,
  };

  Future<bool> apply(
    Set<AppleHealthFeature> initial,
    Set<AppleHealthFeature> selected,
  ) async {
    if (selected.isNotEmpty &&
        !await const AppleHealthExportPlatform().requestOnboardingPermissions(
          selected.map((feature) => feature.name).toList(),
        )) {
      return false;
    }
    // Record the bundled HRV request before enabling any dashboard listeners.
    if (selected.contains(AppleHealthFeature.pulse)) {
      await HealthHrvRepository.markAuthorizationRequested();
    }
    for (final feature in initial.union(selected)) {
      final enabled = selected.contains(feature);
      if (enabled == initial.contains(feature)) continue;
      switch (feature) {
        case AppleHealthFeature.steps:
          await _steps.setTrackingEnabled(enabled);
        case AppleHealthFeature.sleep:
          await _sleep.setTrackingEnabled(enabled);
        case AppleHealthFeature.pulse:
          await _pulse.setTrackingEnabled(enabled);
        case AppleHealthFeature.measurements:
          await _measurements.setEnabled(enabled);
        case AppleHealthFeature.nutrition:
          await _nutrition.setEnabled(enabled);
        case AppleHealthFeature.export:
          await _export.setPlatformEnabled(_apple, enabled);
      }
    }
    if (selected.contains(AppleHealthFeature.measurements)) {
      try {
        await _measurements.importNow();
      } on PlatformException {
        await _measurements.setEnabled(false);
        rethrow;
      }
    }
    if (selected.contains(AppleHealthFeature.nutrition)) {
      await _nutrition.importNow();
    }
    return true;
  }
}

class AppleHealthOnboardingScreen extends StatefulWidget {
  const AppleHealthOnboardingScreen({
    super.key,
    required this.initial,
    required this.onApply,
  });
  final Set<AppleHealthFeature> initial;
  final Future<bool> Function(Set<AppleHealthFeature>) onApply;

  @override
  State<AppleHealthOnboardingScreen> createState() =>
      _AppleHealthOnboardingScreenState();
}

class _AppleHealthOnboardingScreenState
    extends State<AppleHealthOnboardingScreen> {
  late final _selected = {...widget.initial};
  bool _busy = false;

  Future<void> _submit() async {
    if (_busy) return;
    setState(() => _busy = true);
    final l10n = AppLocalizations.of(context)!;
    try {
      final completed = await widget.onApply(Set.unmodifiable(_selected));
      if (!mounted) return;
      if (completed) {
        Navigator.of(context).pop();
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.healthExportPlatformUnavailable)),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.sleepStatusTechnicalError)));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context)!;
    final labels = {
      AppleHealthFeature.steps: (
        t.stepsSettingsEnableTrackingTitle,
        t.stepsSettingsEnableTrackingSubtitle,
      ),
      AppleHealthFeature.sleep: (
        t.sleepEnableTrackingTitle,
        t.sleepNoPermissionSubtitle,
      ),
      AppleHealthFeature.pulse: (
        t.pulseSettingsEnableTitle,
        t.pulseSettingsPermissionSubtitleIos,
      ),
      AppleHealthFeature.measurements: (
        t.appleHealthWeightImportTitle,
        t.appleHealthWeightImportSubtitle,
      ),
      AppleHealthFeature.nutrition: (
        t.healthNutritionImportTitle,
        t.healthNutritionImportSubtitle,
      ),
      AppleHealthFeature.export: (
        t.healthExportAppleHealthTitle,
        t.healthExportAppleHealthSubtitle,
      ),
    };
    return PopScope(
      canPop: !_busy,
      child: Scaffold(
        appBar: GlobalAppBar(
          title: 'Apple Health',
          automaticallyImplyLeading: !_busy,
        ),
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text(t.appleHealthOnboardingPermissions),
                    const SizedBox(height: 12),
                    for (final entry in labels.entries)
                      SwitchListTile.adaptive(
                        key: ValueKey(entry.key),
                        contentPadding: EdgeInsets.zero,
                        title: Text(entry.value.$1),
                        subtitle: Text(entry.value.$2),
                        value: _selected.contains(entry.key),
                        onChanged: _busy
                            ? null
                            : (enabled) => setState(() {
                                if (enabled) {
                                  _selected.add(entry.key);
                                } else {
                                  _selected.remove(entry.key);
                                }
                              }),
                      ),
                    if (_selected.contains(AppleHealthFeature.nutrition))
                      Text(t.healthNutritionImportPolicy),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(16),
                child: AppButton.primary(
                  label: _selected.isEmpty
                      ? t.doneButtonLabel
                      : t.health_permission_continue,
                  isLoading: _busy,
                  onPressed: _busy ? null : _submit,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
