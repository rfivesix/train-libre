import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:train_libre/features/feedback_report/application/feedback_report_actions.dart';
import 'package:train_libre/features/feedback_report/domain/feedback_report_builder.dart';
import 'package:train_libre/features/feedback_report/presentation/feedback_report_screen.dart';
import 'package:train_libre/generated/app_localizations.dart';
import 'package:train_libre/services/telemetry/telemetry_service.dart';
import 'package:train_libre/services/telemetry/telemetry_service_noop.dart';
import 'package:train_libre/widgets/common/app_info_row.dart';
import 'package:train_libre/widgets/common/app_button.dart';

class _Provider implements FeedbackReportDiagnosticsProvider {
  _Provider(this.lines);
  final List<String> lines;
  @override
  Future<List<String>> buildLines({required DateTime now}) async => lines;
}

class _DelayedProvider implements FeedbackReportDiagnosticsProvider {
  final first = Completer<void>();
  int calls = 0;
  @override
  Future<List<String>> buildLines({required DateTime now}) async {
    calls++;
    if (calls == 1) await first.future;
    return ['feature_available: yes'];
  }
}

class _Recorder extends NoOpTelemetryService {
  bool optedIn = true;
  bool accepted = true;
  final reports = <String>[];
  final sections = <List<String>>[];
  final lengths = <int>[];
  final summaries = <Map<String, dynamic>>[];
  final directProperties = <Map<String, dynamic>>[];
  @override
  Future<bool> isOptedIn() async => optedIn;
  @override
  Future<void> trackFeedbackReportSubmitted({
    required List<String> includedSections,
    required bool hasUserNote,
    required int userNoteLength,
    required String submissionMethod,
    Map<String, dynamic>? diagnosticsSummary,
  }) async {
    summaries.add(diagnosticsSummary ?? {});
  }

  @override
  Future<bool> sendFeedbackReport({
    required String reportText,
    required List<String> includedSections,
    required int userNoteLength,
    required Map<String, dynamic> reportProperties,
  }) async {
    reports.add(reportText);
    sections.add(includedSections);
    lengths.add(userNoteLength);
    directProperties.add(reportProperties);
    return accepted;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _Recorder recorder;
  setUp(() {
    recorder = _Recorder();
    TelemetryService.instance = recorder;
  });
  tearDown(() {
    TelemetryService.instance = const NoOpTelemetryService();
  });

  Future<void> start(
    WidgetTester tester, {
    FeedbackReportBuilder? reportBuilder,
  }) async {
    await tester.binding.setSurfaceSize(const Size(900, 20000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final builder = FeedbackReportBuilder(
      adaptiveDiagnosticsProvider: _Provider([
        'weight_kg: 73.2',
        'feature_available: yes',
        'target_rate_kg_per_week: -0.5',
      ]),
      backupRestoreDiagnosticsProvider: _Provider([
        'feature_available: no',
        'backup_schema_version: 52',
      ]),
      performanceDiagnosticsProvider: _Provider([
        'device: iPhone',
        'display_hz: 60.0',
        'frame_budget_ms: 16.7',
        'total_frames: 500',
        'janky_frames: 25 (5.0%)',
        'stalls_recorded: 1',
        'screen[DiaryTab]: frames=100 jank=10.0% severe=2 avg=9.0ms worst=90ms worst_build=30ms worst_raster=90ms cause=raster',
        'stall[1]: 2000ms screen=DiaryTab at=2026-01-01T00:00:00Z',
      ]),
      packageInfoLoader: () async => PackageInfo(
        appName: 'Train Libre',
        packageName: 'test',
        version: '1',
        buildNumber: '1',
        buildSignature: '',
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: FeedbackReportScreen(
          reportBuilder: reportBuilder ?? builder,
          actions: FeedbackReportActions(clipboardWriter: (_) async {}),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, String key) async {
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
  }

  Future<void> preview(WidgetTester tester) async {
    final button = find.byKey(
      const Key('feedback_report_generate_preview_button'),
    );
    if (tester.widget<AppButton>(button).label == 'Show preview') {
      await tester.tap(button);
    }
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();
  }

  String displayed(WidgetTester tester) => tester
      .widget<AppInfoRow>(find.byKey(const Key('feedback_report_preview_text')))
      .subtitle!;

  testWidgets('only confirmed direct sends contain exactly the preview', (
    tester,
  ) async {
    await start(tester);
    final note =
        '${List.filled(300, 'Mehrzeiliges 🏋️ Feedback').join(' ')}\nbackup_private: confidential';
    await tester.enterText(
      find.byKey(const Key('feedback_report_note_field')),
      note,
    );
    await preview(tester);
    final text = displayed(tester);
    expect(text, contains(note));
    expect(text, contains('weight_kg: 73.2'));
    await tap(tester, 'feedback_report_action_send_posthog');
    expect(recorder.reports, isEmpty);
    await tap(tester, 'feedback_report_cancel_send');
    expect(recorder.reports, isEmpty);
    await tap(tester, 'feedback_report_action_send_posthog');
    await tap(tester, 'feedback_report_confirm_send');
    expect(recorder.reports, [text]);
    expect(recorder.lengths, [note.length]);
    expect(recorder.sections.single, contains('user_note'));
    final properties = recorder.directProperties.single;
    expect(properties['user_note'], note);
    expect(properties['diag_weight_kg'], 73.2);
    expect(properties['diag_target_rate_kg_per_week'], -0.5);
    expect(properties['diag_adaptive_nutrition_feature_available'], true);
    expect(properties['diag_backup_restore_feature_available'], false);
    expect(properties['diag_backup_schema_version'], 52);
    expect(properties['perf_frames'], 500);
    expect(properties['perf_jank_frames'], 25);
    expect(properties['perf_jank_pct'], 5.0);
    expect(properties['perf_worst_screen'], 'DiaryTab');
    expect(properties['perf_top_screens'], ['DiaryTab:10.0%:raster']);
    expect(properties['perf_stall_details'], hasLength(1));
    expect(
      find.text('PostHog accepted the report. Thank you!'),
      findsOneWidget,
    );
  });

  testWidgets('changes invalidate the preview and an excluded note stays out', (
    tester,
  ) async {
    await start(tester);
    await tester.enterText(
      find.byKey(const Key('feedback_report_note_field')),
      'Private note',
    );
    await preview(tester);
    await tester.enterText(
      find.byKey(const Key('feedback_report_note_field')),
      'Changed note',
    );
    await tester.pump();
    expect(
      find.byKey(const Key('feedback_report_action_send_posthog')),
      findsOneWidget,
    );
    await tap(tester, 'feedback_report_toggle_note');
    await preview(tester);
    final text = displayed(tester);
    expect(text, isNot(contains('Changed note')));
    await tap(tester, 'feedback_report_action_send_posthog');
    await tap(tester, 'feedback_report_confirm_send');
    expect(recorder.reports.single, text);
    expect(recorder.lengths.single, 0);
    expect(recorder.sections.single, isNot(contains('user_note')));
    expect(recorder.directProperties.single, isNot(contains('user_note')));
  });

  testWidgets('copy metadata never parses note lines as diagnostics', (
    tester,
  ) async {
    await start(tester);
    await tester.enterText(
      find.byKey(const Key('feedback_report_note_field')),
      'backup_private: confidential',
    );
    await preview(tester);
    await tap(tester, 'feedback_report_action_copy');
    expect(recorder.summaries, hasLength(1));
    expect(
      recorder.summaries.single.keys,
      isNot(contains('diag_backup_private')),
    );
    expect(recorder.summaries.single.values, isNot(contains('confidential')));
  });

  testWidgets('unselected diagnostic sections are absent from direct fields', (
    tester,
  ) async {
    await start(tester);
    await tap(tester, 'feedback_report_toggle_adaptive');
    await tap(tester, 'feedback_report_toggle_performance');
    await preview(tester);
    await tap(tester, 'feedback_report_action_send_posthog');
    await tap(tester, 'feedback_report_confirm_send');
    final properties = recorder.directProperties.single;
    expect(properties.keys.where((key) => key.startsWith('perf_')), isEmpty);
    expect(properties, isNot(contains('diag_weight_kg')));
    expect(properties['diag_backup_schema_version'], 52);
  });

  testWidgets('actions work without opening the preview and the note grows', (
    tester,
  ) async {
    await start(tester);
    expect(find.byKey(const Key('feedback_report_preview_text')), findsNothing);
    final noteField = find.byKey(const Key('feedback_report_note_field'));
    final initialHeight = tester.getSize(noteField).height;
    final note = List.filled(15, 'A longer line of feedback').join('\n');
    await tester.enterText(noteField, note);
    await tester.pump();
    expect(tester.getSize(noteField).height, greaterThan(initialHeight));
    await tap(tester, 'feedback_report_action_send_posthog');
    await tap(tester, 'feedback_report_confirm_send');
    expect(recorder.directProperties.single['user_note'], note);
    expect(find.byKey(const Key('feedback_report_preview_text')), findsNothing);
  });

  testWidgets(
    'direct send waits for the newest data after an in-flight build',
    (tester) async {
      final delayed = _DelayedProvider();
      final builder = FeedbackReportBuilder(
        adaptiveDiagnosticsProvider: delayed,
        backupRestoreDiagnosticsProvider: _Provider(['status: ok']),
        packageInfoLoader: () async => PackageInfo(
          appName: 'Train Libre',
          packageName: 'test',
          version: '1',
          buildNumber: '1',
          buildSignature: '',
        ),
      );
      await start(tester, reportBuilder: builder);
      await tester.pump(const Duration(milliseconds: 300));
      expect(delayed.calls, 1);
      await tester.enterText(
        find.byKey(const Key('feedback_report_note_field')),
        'Latest note',
      );
      await tester.tap(
        find.byKey(const Key('feedback_report_action_send_posthog')),
      );
      await tester.pump();
      expect(
        find.byKey(const Key('feedback_report_confirm_send')),
        findsNothing,
      );
      delayed.first.complete();
      await tester.pumpAndSettle();
      expect(
        find.byKey(const Key('feedback_report_confirm_send')),
        findsOneWidget,
      );
      await tap(tester, 'feedback_report_confirm_send');
      expect(recorder.directProperties.single['user_note'], 'Latest note');
      expect(delayed.calls, greaterThanOrEqualTo(2));
    },
  );

  testWidgets('opt out blocks the menu and failure keeps the report', (
    tester,
  ) async {
    await start(tester);
    await preview(tester);
    recorder.optedIn = false;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(recorder.reports, isEmpty);
    expect(
      find.byKey(const Key('feedback_report_action_send_posthog')),
      findsNothing,
    );
    expect(find.byKey(const Key('feedback_report_confirm_send')), findsNothing);
    recorder.optedIn = true;
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    recorder.accepted = false;
    await tap(tester, 'feedback_report_action_send_posthog');
    await tap(tester, 'feedback_report_confirm_send');
    expect(recorder.reports, hasLength(1));
    expect(
      find.textContaining('Delivery could not be confirmed'),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('feedback_report_preview_text')),
      findsOneWidget,
    );
  });

  testWidgets('locks direct send after success until note or sections change', (
    tester,
  ) async {
    await start(tester);
    await preview(tester);
    await tap(tester, 'feedback_report_action_send_posthog');
    await tap(tester, 'feedback_report_confirm_send');
    expect(recorder.reports, hasLength(1));

    // Button is now locked with already-sent label; tapping again does nothing.
    final sendButton = tester.widget<AppButton>(
      find.byKey(const Key('feedback_report_action_send_posthog')),
    );
    expect(sendButton.onPressed, isNull);
    expect(sendButton.label, 'Report sent');

    // Editing the note invalidates the preview revision and unlocks sending.
    await tester.enterText(
      find.byKey(const Key('feedback_report_note_field')),
      'Updated note',
    );
    await tester.pumpAndSettle();
    final unlockedButton = tester.widget<AppButton>(
      find.byKey(const Key('feedback_report_action_send_posthog')),
    );
    expect(unlockedButton.onPressed, isNotNull);
    expect(unlockedButton.label, 'Send directly to the developer');
  });
}
