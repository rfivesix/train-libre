import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:train_libre/features/analytics/presentation/statistics_hub_view_model.dart';
import 'package:train_libre/features/analytics/presentation/widgets/recovery_section_card.dart';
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

  testWidgets('keeps the logging hint when there are no workouts', (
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
