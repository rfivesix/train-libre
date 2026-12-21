import 'dart:async';

import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:material_ui/material_ui.dart';

import '../../../generated/app_localizations.dart';
import '../../../services/telemetry/telemetry_service.dart';
import '../../../util/design_constants.dart';
import '../../../widgets/common/app_button.dart';
import '../../../widgets/common/app_scrollbar.dart';
import '../../../widgets/common/global_app_bar.dart';
import '../../app/presentation/widgets/glass_bottom_menu.dart';
import '../data/curated_library.dart';
import '../data/manual_training_plan_repository.dart';
import '../data/sources/workout_local_data_source.dart';
import '../domain/services/workout_plan_notification_orchestrator.dart';
import 'edit_routine_screen.dart';
import 'manual_plan_screen.dart';
import 'widgets/curated_author.dart';
import 'widgets/curated_routine_preview.dart';

class CuratedTemplateScreen extends StatefulWidget {
  const CuratedTemplateScreen({super.key, required this.template});
  final CuratedTemplate template;

  @override
  State<CuratedTemplateScreen> createState() => _CuratedTemplateScreenState();
}

class _CuratedTemplateScreenState extends State<CuratedTemplateScreen> {
  final _repository = CuratedLibraryRepository();
  String? _importedId;
  int? _previousVersion;
  bool _loading = true;
  bool _saving = false;
  bool _loadFailed = false;

  @override
  void initState() {
    super.initState();
    unawaited(
      TelemetryService.instance.trackScreenView(
        screenName: ScreenName.curatedTemplate,
      ),
    );
    _load();
  }

  Future<void> _load() async {
    try {
      final id = await _repository.findImported(widget.template);
      final previous = await _repository.findPreviousImported(widget.template);
      if (mounted) {
        setState(() {
          _importedId = id;
          _previousVersion = previous;
          _loading = false;
          _loadFailed = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _loadFailed = true;
        });
      }
    }
  }

  Future<void> _save({bool anotherCopy = false}) async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      final id = await _repository.importTemplate(
        widget.template,
        languageCode: Localizations.localeOf(context).languageCode,
        createAnotherCopy: anotherCopy,
      );
      unawaited(
        TelemetryService.instance.trackFeatureUsed(
          featureKey: widget.template.type == 'plan'
              ? FeatureKey.curatedPlanSaved
              : FeatureKey.curatedRoutineSaved,
        ),
      );
      if (!mounted) return;
      setState(() {
        _importedId = id;
        _saving = false;
      });
      final l10n = AppLocalizations.of(context)!;
      if (widget.template.type == 'plan') {
        final plans = ManualTrainingPlanRepository();
        final currentActive = await plans.activePlan();
        if (!mounted) return;
        final activateNow = await showGlassBottomMenu<bool>(
          context: context,
          title: l10n.curatedActivatePlanTitle,
          contentBuilder: (ctx, _) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: DesignConstants.spacingS,
                ),
                child: Text(
                  currentActive != null && currentActive.id != id
                      ? l10n.curatedActivatePlanReplaceBody(currentActive.name)
                      : l10n.curatedActivatePlanBody,
                  textAlign: TextAlign.center,
                  style: Theme.of(ctx).textTheme.bodyMedium,
                ),
              ),
              const SizedBox(height: DesignConstants.spacingL),
              AppButton.primary(
                label: l10n.curatedActivateNow,
                icon: LucideIcons.play,
                onPressed: () => Navigator.of(ctx).pop(true),
              ),
              const SizedBox(height: DesignConstants.spacingS),
              AppButton.secondary(
                label: l10n.curatedNotNow,
                onPressed: () => Navigator.of(ctx).pop(false),
              ),
            ],
          ),
        );
        if (!mounted) return;
        if (activateNow == true) {
          await plans.activate(id, resume: false);
          await WorkoutPlanNotificationOrchestrator(repository: plans)
              .synchronize();
          if (!mounted) return;
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(l10n.curatedPlanActivated)));
        } else {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(l10n.curatedPlanSaved)));
        }
      } else {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.curatedRoutineSaved)));
      }
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.curatedSaveError)),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _open() async {
    final id = _importedId;
    if (id == null) return;
    if (widget.template.type == 'plan') {
      await Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => ManualPlanScreen(initialPlanId: id)),
      );
    } else {
      final routine = await WorkoutLocalDataSource.instance.getRoutineByUuid(
        id,
      );
      if (!mounted) return;
      if (routine == null) {
        await _load();
        return;
      }
      await Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => EditRoutineScreen(routine: routine)),
      );
    }
    if (mounted) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final language = Localizations.localeOf(context).languageCode;
    final template = widget.template;
    final payload = template.payload;
    final isPlan = template.type == 'plan';
    final theme = Theme.of(context);
    final topInset = MediaQuery.paddingOf(context).top;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlobalAppBar(
        title: isPlan ? l10n.curatedPlans : l10n.curatedRoutines,
      ),
      body: AppScrollbar(
        builder: (context, scrollController) => ListView(
          controller: scrollController,
          padding: EdgeInsets.fromLTRB(
            0,
            topInset + kToolbarHeight + 16,
            0,
            32,
          ),
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: DesignConstants.screenPaddingHorizontal,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    template.title(language),
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  CuratedAuthor(
                    author: template.author,
                    authorId: template.authorId,
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    template.description(language),
                    style: theme.textTheme.bodyLarge,
                  ),
                  if (template.source != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      '${l10n.curatedSource} · ${template.source}',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                  if (_previousVersion != null && _importedId == null) ...[
                    const SizedBox(height: 12),
                    Text(
                      l10n.curatedUpdateAvailable,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: DesignConstants.listSectionSpacing),
            if (isPlan)
              CuratedPlanPreview(payload: payload)
            else
              CuratedRoutinePreview(
                routine: payload,
                title: l10n.curatedExercises,
              ),
            if (_importedId != null) ...[
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: DesignConstants.screenPaddingHorizontal,
                ),
                child: AppButton.secondary(
                  label: l10n.curatedSaveAnother,
                  onPressed: _saving ? null : () => _save(anotherCopy: true),
                ),
              ),
            ],
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: _loadFailed
              ? AppButton.secondary(
                  label: l10n.shareImportRetry,
                  onPressed: _load,
                )
              : AppButton.primary(
                  label: _importedId == null
                      ? (isPlan
                            ? l10n.curatedSavePlan
                            : l10n.curatedSaveRoutine)
                      : (isPlan
                            ? l10n.curatedOpenPlan
                            : l10n.curatedOpenRoutine),
                  isLoading: _saving || _loading,
                  onPressed: _loading || _saving
                      ? null
                      : (_importedId == null ? _save : _open),
                ),
        ),
      ),
    );
  }
}
