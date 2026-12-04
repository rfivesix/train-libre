import 'package:flutter_test/flutter_test.dart';
import 'package:train_libre/features/feedback_report/domain/feedback_report_models.dart';
import 'package:train_libre/features/feedback_report/domain/feedback_report_properties.dart';

void main() {
  test('preserves selected lines and disambiguates repeated section keys', () {
    final report = FeedbackReportDocument(
      title: 'Report',
      metadata: FeedbackReportMetadata(
        generatedAt: DateTime.utc(2026),
        appVersion: '1',
        buildNumber: '2',
        platform: 'ios',
        osVersion: '27',
      ),
      sections: const [
        FeedbackReportSection(
          kind: FeedbackReportSectionKind.adaptiveNutrition,
          title: 'Adaptive',
          lines: [
            'feature_available: yes',
            'target_calories_kcal: 1800',
            'unparsed line',
            'value: NaN',
          ],
        ),
        FeedbackReportSection(
          kind: FeedbackReportSectionKind.backupRestore,
          title: 'Backup',
          lines: ['feature_available: no', 'status: unavailable'],
        ),
        FeedbackReportSection(
          kind: FeedbackReportSectionKind.performance,
          title: 'Performance',
          lines: [
            'startup[cold]: to_first_frame=42ms',
            'startup[cold]: to_first_frame=43ms',
            'janky_frames: 0 (0.0%)',
          ],
        ),
      ],
    );
    final fields = FeedbackReportProperties.fromDocument(report);
    expect(fields['diag_adaptive_nutrition_feature_available'], true);
    expect(fields['diag_backup_restore_feature_available'], false);
    expect(fields['diag_target_calories_kcal'], 1800);
    expect(fields['diag_value'], 'NaN');
    expect(fields['diag_adaptive_nutrition_lines'], contains('unparsed line'));
    expect(fields['perf_startup_runs'], hasLength(2));
    expect(fields['perf_jank_frames'], 0);
    expect(fields, isNot(contains('user_note')));
  });
}
