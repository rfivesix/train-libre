import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:train_libre/features/analytics/presentation/statistics_hub_view_model.dart';
import 'package:train_libre/features/analytics/presentation/widgets/recovery_section_card.dart';
import 'package:train_libre/features/statistics/domain/recovery_load_engine.dart';
import 'package:train_libre/features/statistics/domain/recovery_payload_models.dart';
import 'package:train_libre/generated/app_localizations.dart';
import 'package:train_libre/l10n/app_localization_delegates.dart';

void main() {
  Future<void> pumpCard(WidgetTester tester, Map<String, dynamic> data) async {
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: appLocalizationDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: RecoverySectionCard(
            state: SectionLoadState(
              data: RecoveryAnalyticsPayload.fromMap(data),
            ),
            onRetry: () {},
            onTap: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows only the header and three readiness tiles with data', (
    tester,
  ) async {
    await pumpCard(tester, {
      'hasData': true,
      'overallState': 'severalRecovering',
      'totals': {'recovering': 6, 'ready': 3, 'fresh': 4, 'tracked': 13},
    });

    expect(tester.widgetList<Text>(find.byType(Text)).map((t) => t.data), [
      'Muscle Readiness',
      'Currently',
      '6',
      'Recovering',
      '46%',
      '3',
      'Ready',
      '23%',
      '4',
      'Fresh',
      '31%',
    ]);
  });

  testWidgets('shows all 13 muscles fresh before the first workout', (
    tester,
  ) async {
    final analysis = const RecoveryLoadEngine().analyze(
      inputs: const [],
      now: DateTime.utc(2026),
    );
    await pumpCard(tester, analysis.toMap());
    expect(find.text('13'), findsOneWidget);
    expect(find.text('100%'), findsOneWidget);
    expect(find.text('Fresh'), findsOneWidget);
    expect(find.text('0'), findsNWidgets(2));
  });

  testWidgets('does not imply freshness for an unavailable result', (
    tester,
  ) async {
    await pumpCard(tester, {'hasData': false});

    final l10n = AppLocalizations.of(
      tester.element(find.byType(RecoverySectionCard)),
    )!;
    expect(find.text(l10n.recoveryHubNoDataSummary), findsOneWidget);
    expect(find.text(l10n.recoveryStateRecovering), findsNothing);
  });
}
