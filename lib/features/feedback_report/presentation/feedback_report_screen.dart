import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import 'dart:async';

import '../../../services/telemetry/telemetry_service.dart';
import '../../../generated/app_localizations.dart';
import '../../../util/design_constants.dart';
import '../../../widgets/common/common.dart';
import '../../../widgets/common/global_app_bar.dart';
import '../../app/presentation/widgets/glass_bottom_menu.dart';
import '../application/feedback_report_actions.dart';
import '../data/adaptive_nutrition_diagnostics_provider.dart';
import '../data/backup_restore_diagnostics_provider.dart';
import '../data/performance_diagnostics_provider.dart';
import '../../../core/performance/device_label.dart';
import '../../../core/performance/jank_recorder.dart';
import '../../../core/performance/performance_telemetry.dart';
import '../domain/feedback_report_builder.dart';
import '../domain/feedback_report_models.dart';
import '../domain/feedback_report_properties.dart';

import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../widgets/common/app_button.dart';

class FeedbackReportScreen extends StatefulWidget {
  final FeedbackReportBuilder? reportBuilder;
  final FeedbackReportActions? actions;

  const FeedbackReportScreen({super.key, this.reportBuilder, this.actions});

  @override
  State<FeedbackReportScreen> createState() => _FeedbackReportScreenState();
}

class _FeedbackReportScreenState extends State<FeedbackReportScreen>
    with WidgetsBindingObserver {
  late final FeedbackReportBuilder _reportBuilder;
  late final FeedbackReportActions _actions;
  final TextEditingController _noteController = TextEditingController();

  bool _includeAdaptiveDiagnostics = true;
  bool _includeBackupRestoreDiagnostics = true;
  bool _includePerformanceDiagnostics = true;
  bool _includeUserNote = true;

  bool _isGeneratingPreview = false;
  bool _isCopying = false;
  bool _isSaving = false;
  bool _isSharing = false;
  bool _isEmailing = false;
  bool _isSendingDirect = false;
  bool _telemetryEnabled = false;
  bool _showPreview = false;
  bool _previewGenerationFailed = false;
  int _previewRevision = 0;
  int _builtPreviewRevision = -1;
  int? _lastDirectSubmittedRevision;
  Locale? _previewLocale;
  Timer? _previewDebounce;
  Future<bool>? _previewFuture;

  String? _previewText;
  String? _savedFilePath;
  Map<String, dynamic> _previewDiagnostics = {};
  Map<String, dynamic> _previewReportProperties = {};
  List<String> _previewSections = [];
  String _previewNote = '';
  bool _previewIncludesPerformance = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _reportBuilder =
        widget.reportBuilder ??
        FeedbackReportBuilder(
          adaptiveDiagnosticsProvider: AdaptiveNutritionDiagnosticsProvider(),
          backupRestoreDiagnosticsProvider: BackupRestoreDiagnosticsProvider(),
          performanceDiagnosticsProvider: PerformanceDiagnosticsProvider(),
        );
    _actions = widget.actions ?? FeedbackReportActions();
    unawaited(_refreshTelemetryState());
    unawaited(
      TelemetryService.instance.trackScreenView(
        screenName: ScreenName.feedbackReport,
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _previewDebounce?.cancel();
    _noteController.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final locale = Localizations.localeOf(context);
    if (_previewLocale != locale) {
      _previewLocale = locale;
      _invalidatePreview();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(_refreshTelemetryState());
  }

  Future<void> _refreshTelemetryState() async {
    final enabled = await TelemetryService.instance.isOptedIn();
    if (mounted && enabled != _telemetryEnabled) {
      setState(() => _telemetryEnabled = enabled);
    }
  }

  FeedbackReportLocalizedCopy _copy(AppLocalizations l10n) {
    return FeedbackReportLocalizedCopy(
      title: l10n.feedbackReportReportTitle,
      generatedLabel: l10n.feedbackReportReportGeneratedAt,
      appVersionLabel: l10n.feedbackReportReportAppVersion,
      buildNumberLabel: l10n.feedbackReportReportBuildNumber,
      platformLabel: l10n.feedbackReportReportPlatform,
      osVersionLabel: l10n.feedbackReportReportOsVersion,
      unavailableValue: l10n.feedbackReportUnavailable,
      userNoteSectionTitle: l10n.feedbackReportSectionUserNote,
      adaptiveSectionTitle: l10n.feedbackReportSectionAdaptiveNutrition,
      backupRestoreSectionTitle: l10n.feedbackReportSectionBackupRestore,
    );
  }

  Future<bool> _buildPreview() async {
    setState(() {
      _isGeneratingPreview = true;
      _previewGenerationFailed = false;
    });

    final revision = _previewRevision;
    final note = _includeUserNote ? _noteController.text.trim() : '';
    final sections = _activeIncludedSections;
    final includePerformance = _includePerformanceDiagnostics;

    final l10n = AppLocalizations.of(context)!;
    final copy = _copy(l10n);
    try {
      final report = await _reportBuilder.build(
        options: FeedbackReportOptions(
          includeAdaptiveNutritionDiagnostics: _includeAdaptiveDiagnostics,
          includeBackupRestoreDiagnostics: _includeBackupRestoreDiagnostics,
          includePerformanceDiagnostics: _includePerformanceDiagnostics,
          includeUserNote: _includeUserNote,
        ),
        copy: copy,
        userNote: note,
      );

      final previewText = FeedbackReportSerializer.toPlainText(
        report: report,
        copy: copy,
      );

      if (!mounted) {
        return false;
      }

      setState(() {
        _isGeneratingPreview = false;
        if (revision != _previewRevision) return;
        _builtPreviewRevision = revision;
        _previewText = previewText;
        _savedFilePath = null;
        _previewSections = sections;
        _previewNote = note;
        _previewIncludesPerformance = includePerformance;
        _previewReportProperties = FeedbackReportProperties.fromDocument(
          report,
        );
        _previewDiagnostics = _buildDiagnosticsSummary(
          report.sections
              .where(
                (section) => section.kind != FeedbackReportSectionKind.userNote,
              )
              .expand((section) => section.lines)
              .join('\n'),
        );
      });
      return true;
    } catch (_) {
      if (!mounted) return false;
      setState(() {
        _isGeneratingPreview = false;
        _previewGenerationFailed = revision == _previewRevision;
      });
      return revision != _previewRevision;
    }
  }

  Future<bool> _ensureCurrentPreview() async {
    _previewDebounce?.cancel();
    while (mounted && _builtPreviewRevision != _previewRevision) {
      final future = _previewFuture ??= _buildPreview();
      final success = await future;
      if (identical(_previewFuture, future)) _previewFuture = null;
      if (!success) return false;
    }
    return mounted && _previewText != null;
  }

  Future<bool> _ensurePreviewForAction() async {
    final ready = await _ensureCurrentPreview();
    if (!ready && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppLocalizations.of(context)!.error)),
      );
    }
    return ready;
  }

  void _invalidatePreview() {
    _previewRevision++;
    _savedFilePath = null;
    _previewGenerationFailed = false;
    _previewDebounce?.cancel();
    _previewDebounce = Timer(const Duration(milliseconds: 250), () {
      if (mounted) unawaited(_ensureCurrentPreview());
    });
  }

  Future<void> _copyReport() async {
    if (_isCopying || !await _ensurePreviewForAction() || !mounted) return;
    final previewText = _previewText!;

    setState(() => _isCopying = true);
    try {
      await _actions.copyReport(previewText);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${AppLocalizations.of(context)!.error}: $error'),
        ),
      );
      return;
    } finally {
      if (mounted) {
        setState(() => _isCopying = false);
      }
    }

    _trackReportSubmission('copied');
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context)!.feedbackReportCopied),
      ),
    );
  }

  Future<void> _saveReportFile() async {
    if (_isSaving || !await _ensurePreviewForAction() || !mounted) return;
    final previewText = _previewText!;
    final revision = _builtPreviewRevision;

    setState(() => _isSaving = true);
    String? savedPath;
    try {
      final file = await _actions.saveReportToTemporaryFile(
        reportText: previewText,
      );
      savedPath = file.path;
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${AppLocalizations.of(context)!.error}: $error'),
        ),
      );
      return;
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }

    _trackReportSubmission('saved_file');
    if (!mounted) return;
    if (revision == _previewRevision) {
      setState(() => _savedFilePath = savedPath);
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          AppLocalizations.of(context)!.feedbackReportSavedToTemporaryFile,
        ),
      ),
    );
  }

  Future<void> _shareReport() async {
    if (_isSharing || !await _ensurePreviewForAction() || !mounted) return;
    final previewText = _previewText!;

    setState(() => _isSharing = true);
    final l10n = AppLocalizations.of(context)!;
    ShareResultStatus? status;
    try {
      status = await _actions.shareReport(
        reportText: previewText,
        existingFilePath: _savedFilePath,
        subject: l10n.feedbackReportEmailSubject,
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('${l10n.error}: $error')));
      return;
    } finally {
      if (mounted) {
        setState(() => _isSharing = false);
      }
    }

    _trackReportSubmission('shared');
    if (!mounted) return;
    final wasShared = status == ShareResultStatus.success;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          wasShared
              ? l10n.feedbackReportShareCompleted
              : l10n.feedbackReportShareCanceled,
        ),
      ),
    );
  }

  Future<void> _openEmailDraft() async {
    if (_isEmailing || !await _ensurePreviewForAction() || !mounted) return;
    final previewText = _previewText!;

    setState(() => _isEmailing = true);
    final includeNote = _previewNote;
    final l10n = AppLocalizations.of(context)!;
    var opened = false;
    try {
      opened = await _actions.openFeedbackEmailDraft(
        reportText: previewText,
        userNote: includeNote,
        subject: l10n.feedbackReportEmailSubject,
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('${l10n.error}: $error')));
      return;
    } finally {
      if (mounted) {
        setState(() => _isEmailing = false);
      }
    }

    _trackReportSubmission('email');
    if (!mounted) return;
    if (!opened) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.feedbackReportEmailOpenFailed)),
      );
    }
  }

  List<String> get _activeIncludedSections => [
    if (_includeAdaptiveDiagnostics) 'adaptive_nutrition',
    if (_includeBackupRestoreDiagnostics) 'backup_restore',
    if (_includePerformanceDiagnostics) 'performance',
    if (_includeUserNote && _noteController.text.trim().isNotEmpty) 'user_note',
  ];

  /// Diagnostic keys whose values are body measurements or nutrition
  /// quantities. They are excluded from ordinary share-action metadata.
  ///
  /// The report the user sends through email, share or file export still
  /// contains the full detail — those channels are under the user's own control
  /// and go to the developer directly. The separately confirmed PostHog report
  /// can contain the full preview; metadata for the other actions cannot.
  static bool _isSensitiveDiagnosticKey(String key) {
    // Pure counters keep their signal without revealing a measured value.
    if (key.endsWith('_count') || key.endsWith('_days')) return false;
    return key.contains('weight') ||
        key.contains('_kg') ||
        key.contains('kcal') ||
        key.contains('calorie') ||
        key.contains('protein') ||
        key.contains('carbs') ||
        key.contains('fat') ||
        key.contains('maintenance');
  }

  Map<String, dynamic> _buildDiagnosticsSummary(String? reportText) {
    if (reportText == null || reportText.isEmpty) return {};
    final summary = <String, dynamic>{};
    // Called with structured diagnostic sections only, never the note.
    final lines = reportText.split('\n');
    for (final rawLine in lines) {
      var line = rawLine.trim();
      if (line.startsWith('- ')) {
        line = line.substring(2).trim();
      }
      final colonIndex = line.indexOf(':');
      if (colonIndex > 0) {
        final key = line.substring(0, colonIndex).trim();
        final valueStr = line.substring(colonIndex + 1).trim();

        final isDiagnosticKey =
            key.startsWith('feature_') ||
            key.contains('goal_') ||
            key.contains('target_') ||
            key.contains('due_') ||
            key.contains('recommendation') ||
            key.contains('calories') ||
            key.contains('protein') ||
            key.contains('carbs') ||
            key.contains('fat') ||
            key.contains('weight') ||
            key.contains('maintenance') ||
            key.contains('confidence') ||
            key.contains('warning') ||
            key.contains('input_') ||
            key.contains('posterior_') ||
            key.contains('prior_') ||
            key.contains('phase_') ||
            key.contains('backup_') ||
            key.contains('estimator_');

        if (isDiagnosticKey && !_isSensitiveDiagnosticKey(key)) {
          final safeKey =
              'diag_${key.replaceAll(RegExp(r'[^a-zA-Z0-9_]'), '_')}';
          final numValue = double.tryParse(valueStr);
          if (numValue != null) {
            summary[safeKey] = numValue;
          } else if (valueStr == 'yes' || valueStr == 'true') {
            summary[safeKey] = true;
          } else if (valueStr == 'no' || valueStr == 'false') {
            summary[safeKey] = false;
          } else {
            summary[safeKey] = valueStr;
          }
        }
      }
    }
    return summary;
  }

  void _trackReportSubmission(String submissionMethod) {
    final noteText = _previewNote;
    final summary = Map<String, dynamic>.from(_previewDiagnostics);

    // Every submission says which platform it came from: the same screen can
    // be smooth on one and drop frames on the other.
    summary['platform'] = PerformanceTelemetry.platformLabel;

    unawaited(
      _submitReport(
        submissionMethod: submissionMethod,
        noteText: noteText,
        summary: summary,
        sections: List.of(_previewSections),
        includePerformance: _previewIncludesPerformance,
      ),
    );
  }

  /// The performance section is a table rather than `key: value` lines, so
  /// `_buildDiagnosticsSummary` cannot parse it out of the preview text. Its
  /// numbers are taken from the recorder itself — otherwise the section would
  /// show up in `included_sections` while carrying no data at all.
  Future<void> _submitReport({
    required String submissionMethod,
    required String noteText,
    required Map<String, dynamic> summary,
    required List<String> sections,
    required bool includePerformance,
  }) async {
    if (includePerformance) {
      try {
        summary.addAll(
          PerformanceTelemetry.feedbackProperties(
            snapshot: JankRecorder.instance.snapshot(),
            deviceLabel: await DeviceLabel.load(),
          ),
        );
      } catch (error) {
        debugPrint('[perf] attaching performance properties failed: $error');
      }
    }

    await TelemetryService.instance.trackFeedbackReportSubmitted(
      includedSections: sections,
      hasUserNote: noteText.isNotEmpty,
      userNoteLength: noteText.length,
      submissionMethod: submissionMethod,
      diagnosticsSummary: summary,
    );
  }

  bool get _alreadySentCurrentPreview =>
      _lastDirectSubmittedRevision != null &&
      _lastDirectSubmittedRevision == _previewRevision;

  Future<void> _sendReportToPostHog() async {
    if (_isSendingDirect || _alreadySentCurrentPreview) return;

    setState(() => _isSendingDirect = true);
    try {
      if (!await _ensurePreviewForAction() || !mounted) return;
      final previewText = _previewText!;
      final previewRevision = _previewRevision;
      // Direct submission is available only while telemetry is opted in.
      final canSubmit = await TelemetryService.instance.isOptedIn();

      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;

      if (!canSubmit) {
        setState(() => _telemetryEnabled = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.feedbackReportDirectRequiresTelemetry)),
        );
        return;
      }

      final approved = await showGlassBottomMenu<bool>(
        context: context,
        title: l10n.feedbackReportConfirmTitle,
        contentBuilder: (ctx, close) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: DesignConstants.spacingS,
              ),
              child: Text(
                l10n.feedbackReportConfirmBody,
                textAlign: TextAlign.center,
              ),
            ),
            const SizedBox(height: DesignConstants.spacingXL),
            AppButton.primary(
              key: const Key('feedback_report_confirm_send'),
              label: l10n.feedbackReportConfirmSend,
              onPressed: () => Navigator.of(ctx).pop(true),
            ),
            const SizedBox(height: DesignConstants.spacingS),
            AppButton.secondary(
              key: const Key('feedback_report_cancel_send'),
              label: l10n.cancel,
              onPressed: () => Navigator.of(ctx).pop(false),
            ),
          ],
        ),
      );
      if (!mounted ||
          approved != true ||
          _previewRevision != previewRevision ||
          _previewText != previewText) {
        return;
      }
      final accepted = await TelemetryService.instance.sendFeedbackReport(
        reportText: previewText,
        includedSections: List.of(_previewSections),
        userNoteLength: _previewNote.length,
        reportProperties: Map.of(_previewReportProperties),
      );
      if (!mounted) return;
      if (accepted) {
        setState(() => _lastDirectSubmittedRevision = previewRevision);
      }
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            accepted
                ? l10n.feedbackReportDirectSent
                : l10n.feedbackReportDirectFailed,
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _isSendingDirect = false);
    }
  }

  Widget _sectionSwitch({
    required Key key,
    required String title,
    required IconData icon,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) => AppSettingsRow.switchTile(
    key: key,
    title: title,
    leading: Icon(icon, size: 24, color: Theme.of(context).colorScheme.primary),
    value: value,
    onChanged: (value) => setState(() {
      onChanged(value);
      _invalidatePreview();
    }),
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final topPadding = MediaQuery.of(context).padding.top + kToolbarHeight;

    return Scaffold(
      key: const Key('feedback_report_screen'),
      extendBodyBehindAppBar: true,
      appBar: GlobalAppBar(title: l10n.feedbackReportScreenTitle),
      body: ListView(
        key: const Key('feedback_report_scroll_view'),
        padding: DesignConstants.cardPadding.copyWith(
          top: DesignConstants.cardPadding.top + topPadding,
        ),
        children: [
          AppInfoRow(
            title: l10n.feedbackReportPrivacyTitle,
            subtitle: l10n.feedbackReportPrivacyBody,
          ),
          const SizedBox(height: DesignConstants.spacingXL),
          AppSectionHeader(title: l10n.feedbackReportOptionalNoteTitle),
          TextField(
            key: const Key('feedback_report_note_field'),
            controller: _noteController,
            onChanged: (_) => setState(_invalidatePreview),
            minLines: 3,
            maxLines: null,
            decoration: InputDecoration(
              labelText: l10n.feedbackReportOptionalNoteLabel,
              hintText: l10n.feedbackReportOptionalNoteHint,
              border: const OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: DesignConstants.spacingXL),
          AppSectionHeader(title: l10n.feedbackReportIncludeSectionTitle),
          _sectionSwitch(
            key: const Key('feedback_report_toggle_adaptive'),
            title: l10n.feedbackReportIncludeAdaptiveNutrition,
            icon: LucideIcons.activity,
            value: _includeAdaptiveDiagnostics,
            onChanged: (value) => _includeAdaptiveDiagnostics = value,
          ),
          _sectionSwitch(
            key: const Key('feedback_report_toggle_backup'),
            title: l10n.feedbackReportIncludeBackupRestore,
            icon: LucideIcons.cloud_upload,
            value: _includeBackupRestoreDiagnostics,
            onChanged: (value) => _includeBackupRestoreDiagnostics = value,
          ),
          _sectionSwitch(
            key: const Key('feedback_report_toggle_performance'),
            title: l10n.feedbackReportIncludePerformance,
            icon: LucideIcons.gauge,
            value: _includePerformanceDiagnostics,
            onChanged: (value) => _includePerformanceDiagnostics = value,
          ),
          _sectionSwitch(
            key: const Key('feedback_report_toggle_note'),
            title: l10n.feedbackReportIncludeUserNote,
            icon: LucideIcons.sticky_note,
            value: _includeUserNote,
            onChanged: (value) => _includeUserNote = value,
          ),
          const SizedBox(height: DesignConstants.spacingL),
          SizedBox(
            width: double.infinity,
            child: AppButton.secondary(
              key: const Key('feedback_report_generate_preview_button'),
              onPressed: () => setState(() => _showPreview = !_showPreview),
              label: _showPreview
                  ? l10n.feedbackReportHidePreview
                  : l10n.feedbackReportGeneratePreview,
            ),
          ),
          if (_showPreview) ...[
            const SizedBox(height: DesignConstants.spacingL),
            if (_previewGenerationFailed)
              AppInfoRow(
                title: l10n.feedbackReportPreviewTitle,
                subtitle: l10n.error,
              )
            else if (_previewText == null ||
                _builtPreviewRevision != _previewRevision ||
                _isGeneratingPreview)
              const Center(child: CircularProgressIndicator())
            else
              AppInfoRow(
                key: const Key('feedback_report_preview_text'),
                title: l10n.feedbackReportPreviewTitle,
                subtitle: _previewText,
              ),
          ],
          const SizedBox(height: DesignConstants.spacingL),
          if (_telemetryEnabled) ...[
            SizedBox(
              width: double.infinity,
              child: AppButton.primary(
                key: const Key('feedback_report_action_send_posthog'),
                onPressed: (_isSendingDirect || _alreadySentCurrentPreview)
                    ? null
                    : _sendReportToPostHog,
                label: _alreadySentCurrentPreview
                    ? l10n.feedbackReportDirectAlreadySent
                    : l10n.feedbackReportDirectSend,
                tooltip: _alreadySentCurrentPreview
                    ? l10n.feedbackReportDirectAlreadySent
                    : l10n.feedbackReportDirectSend,
                icon: _alreadySentCurrentPreview
                    ? LucideIcons.check
                    : LucideIcons.send,
              ),
            ),
            const SizedBox(height: DesignConstants.spacingM),
          ],
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              AppButton.secondary(
                key: const Key('feedback_report_action_copy'),
                onPressed: _isCopying ? null : _copyReport,
                label: l10n.feedbackReportActionCopy,
                tooltip: l10n.feedbackReportActionCopy,
                icon: LucideIcons.copy,
              ),
              AppButton.secondary(
                key: const Key('feedback_report_action_save'),
                onPressed: _isSaving ? null : _saveReportFile,
                label: l10n.feedbackReportActionSave,
                tooltip: l10n.feedbackReportActionSave,
                icon: LucideIcons.download,
              ),
              AppButton.secondary(
                key: const Key('feedback_report_action_share'),
                onPressed: _isSharing ? null : _shareReport,
                label: l10n.feedbackReportActionShare,
                tooltip: l10n.feedbackReportActionShare,
                icon: DesignConstants.adaptiveShareIcon,
              ),
              AppButton.secondary(
                key: const Key('feedback_report_action_email'),
                onPressed: _isEmailing ? null : _openEmailDraft,
                label: l10n.feedbackReportActionEmail,
                tooltip: l10n.feedbackReportActionEmail,
                icon: LucideIcons.mail,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
