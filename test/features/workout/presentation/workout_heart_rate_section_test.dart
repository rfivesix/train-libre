import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:train_libre/features/workout/presentation/widgets/workout_heart_rate_section.dart';
import 'package:train_libre/generated/app_localizations.dart';
import 'package:train_libre/services/health/workout_heart_rate_models.dart';
import 'package:train_libre/widgets/common/value_summary_card.dart';

void main() {
  final start = DateTime(2026, 12, 2, 10);
  final samples = [
    WorkoutHeartRateSamplePoint(sampledAtUtc: start, bpm: 80),
    WorkoutHeartRateSamplePoint(
      sampledAtUtc: start.add(const Duration(minutes: 5)),
      bpm: 110,
    ),
    WorkoutHeartRateSamplePoint(
      sampledAtUtc: start.add(const Duration(minutes: 10)),
      bpm: 140,
    ),
  ];
  final summary = WorkoutHeartRateSummary(
    workoutStartUtc: start,
    workoutEndUtc: start.add(const Duration(minutes: 10)),
    workoutDuration: const Duration(minutes: 10),
    samples: samples,
    chartSamples: samples,
    sampleCount: 3,
    quality: WorkoutHeartRateDataQuality.ready,
    noDataReason: WorkoutHeartRateNoDataReason.none,
    averageBpm: 110,
    minBpm: 80,
    maxBpm: 140,
  );

  Future<void> pumpSection(WidgetTester tester, {double scale = 1}) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(scale)),
          child: child!,
        ),
        home: Scaffold(
          body: SingleChildScrollView(
            child: WorkoutHeartRateSection(
              summary: summary,
              pulseTrackingEnabled: true,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows average at rest and selected sample during touch', (
    tester,
  ) async {
    await pumpSection(tester);
    expect(find.byType(ValueSummaryCard), findsNothing);
    expect(find.text('110 bpm'), findsOneWidget);
    expect(
      find.text('Min: 80 bpm · Avg: 110 bpm · Max: 140 bpm'),
      findsOneWidget,
    );
    final chart = tester.getRect(find.byType(LineChart));
    final gesture = await tester.startGesture(
      chart.centerLeft + const Offset(8, 0),
    );
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('80 bpm'), findsOneWidget);
    await gesture.up();
    await tester.pumpAndSettle();
    expect(find.text('110 bpm'), findsOneWidget);
  });

  testWidgets('large text and narrow screens keep header labels apart', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await pumpSection(tester, scale: 2);
    final value = tester.getRect(find.text('110 bpm'));
    final stats = tester.getRect(
      find.text('Min: 80 bpm · Avg: 110 bpm · Max: 140 bpm'),
    );
    expect(value.overlaps(stats), isFalse);
    expect(stats.right, lessThanOrEqualTo(320));
    expect(tester.takeException(), isNull);
  });
}
