import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:train_libre/features/analytics/presentation/any_chart_screen.dart';
import 'package:train_libre/features/analytics/presentation/widgets/any_chart_section_card.dart';
import 'package:train_libre/features/statistics/data/any_chart/any_chart_metric_catalog.dart';
import 'package:train_libre/features/statistics/domain/any_chart/any_chart_analytics_engine.dart';
import 'package:train_libre/features/statistics/domain/any_chart/any_chart_models.dart';
import 'package:train_libre/features/statistics/domain/any_chart/any_chart_profile_repository.dart';
import 'package:train_libre/features/statistics/domain/body_nutrition_analytics_models.dart';
import 'package:train_libre/features/statistics/presentation/any_chart/any_chart_canvas.dart';
import 'package:train_libre/features/statistics/presentation/any_chart/any_chart_l10n.dart';
import 'package:train_libre/generated/app_localizations.dart';
import 'package:train_libre/widgets/common/summary_card.dart';
import 'package:train_libre/l10n/app_localization_delegates.dart';
import 'package:train_libre/services/unit_service.dart';

Widget _wrapApp(Widget child, {Locale locale = const Locale('de')}) {
  return ChangeNotifierProvider<UnitService>(
    create: (_) => UnitService(),
    child: MaterialApp(
      locale: locale,
      localizationsDelegates: appLocalizationDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    ),
  );
}

AnyChartComparisonResult _sampleComparison({
  required AnyChartProfile profile,
  required DateTimeRange range,
  bool empty = false,
  bool incompleteNutritionDay = false,
}) {
  final primaryDesc =
      AnyChartMetricCatalog.builtInById(profile.primaryMetricId) ??
      AnyChartMetricDescriptor.fallback(profile.primaryMetricId);
  final secondaryDesc = profile.secondaryMetricId == null
      ? null
      : (AnyChartMetricCatalog.builtInById(profile.secondaryMetricId!) ??
            AnyChartMetricDescriptor.fallback(profile.secondaryMetricId!));

  if (empty) {
    return AnyChartAnalyticsEngine.buildComparison(
      range: range,
      primaryDescriptor: primaryDesc,
      primaryRawPoints: const [],
      secondaryDescriptor: secondaryDesc,
      secondaryRawPoints: const [],
      smoothingEnabled: profile.smoothingEnabled,
      secondaryLagDays: profile.secondaryLagDays,
    );
  }

  final start = DateTime(range.start.year, range.start.month, range.start.day);
  final primaryPoints = List.generate(
    14,
    (i) => DailyValuePoint(
      day: DateTime(start.year, start.month, start.day + i),
      value: 68.0 + (i % 7) * 4.0 + i * 0.5,
    ),
  );
  final secondaryPoints = secondaryDesc == null
      ? const <DailyValuePoint>[]
      : List.generate(
          14,
          (i) => DailyValuePoint(
            day: DateTime(start.year, start.month, start.day + i),
            value: 52.0 + (i % 5) * 2.5 + i * 0.3,
          ),
        );

  return AnyChartAnalyticsEngine.buildComparison(
    range: range,
    primaryDescriptor: primaryDesc,
    primaryRawPoints: primaryPoints,
    primaryIncompleteDays: incompleteNutritionDay
        ? {DateTime(start.year, start.month, start.day + 4)}
        : const {},
    secondaryDescriptor: secondaryDesc,
    secondaryRawPoints: secondaryPoints,
    smoothingEnabled: profile.smoothingEnabled,
    secondaryLagDays: profile.secondaryLagDays,
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('AnyChartSectionCard', () {
    testWidgets('renders active comparison data and triggers onTap', (
      tester,
    ) async {
      var tapped = false;
      final profile = AnyChartProfileRepository.defaultProfiles().first;
      final comparison = _sampleComparison(
        profile: profile,
        range: DateTimeRange(
          start: DateTime(2026, 3, 1),
          end: DateTime(2026, 3, 30),
        ),
      );

      await tester.pumpWidget(
        _wrapApp(
          Scaffold(
            body: AnyChartSectionCard(
              rangeLabel: '30 Tage',
              initialProfile: profile,
              initialComparison: comparison,
              onTap: () => tapped = true,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Any-Chart'), findsOneWidget);
      expect(find.textContaining('Erholung'), findsOneWidget);
      expect(find.text('Schlafscore'), findsWidgets);
      expect(find.text('Ruhepuls'), findsWidgets);

      await tester.tap(find.byKey(const Key('statistics_any_chart_card')));
      await tester.pumpAndSettle();
      expect(tapped, isTrue);
    });

    testWidgets('renders clean empty state overlay when no data exists', (
      tester,
    ) async {
      final profile = AnyChartProfileRepository.defaultProfiles().first;
      final emptyComparison = _sampleComparison(
        profile: profile,
        range: DateTimeRange(
          start: DateTime(2026, 3, 1),
          end: DateTime(2026, 3, 30),
        ),
        empty: true,
      );

      await tester.pumpWidget(
        _wrapApp(
          Scaffold(
            body: AnyChartSectionCard(
              initialProfile: profile,
              initialComparison: emptyComparison,
              onTap: () {},
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Any-Chart'), findsOneWidget);
      expect(
        find.text(
          'Tracke Daten für die gewählten Metriken, um sie hier zu vergleichen.',
        ),
        findsOneWidget,
      );
    });
  });

  group('AnyChartScreen interactions', () {
    testWidgets(
      'displays chart, correlation, summary, and supports swap + options + profiles',
      (tester) async {
        final profileRepo = AnyChartProfileRepository();
        await tester.pumpWidget(
          _wrapApp(
            AnyChartScreen(
              profileRepository: profileRepo,
              catalogLoader: (_) async => AnyChartMetricCatalog.builtInMetrics,
              comparisonLoader: ({
                required profile,
                required range,
                required languageCode,
              }) async => _sampleComparison(profile: profile, range: range),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Starter profile 1 ("Erholung": Schlafscore vs Ruhepuls)
        expect(find.text('Erholung'), findsOneWidget);
        expect(find.text('Schlafscore'), findsWidgets);
        expect(find.text('Ruhepuls'), findsWidgets);
        expect(find.text('ZUSAMMENHANG'), findsOneWidget);
        expect(find.text('ZUSAMMENFASSUNG'), findsOneWidget);

        final chart = find.byType(AnyChartCanvas).first;
        expect(
          tester.getSize(chart).width,
          tester.view.physicalSize.width / tester.view.devicePixelRatio,
        );

        // Swap metrics
        await tester.tap(
          find.byKey(const Key('any_chart_swap_metrics_button')),
        );
        await tester.pumpAndSettle();
        final afterSwap = await profileRepo.load();
        expect(afterSwap.activeProfile.primaryMetricId, 'pulse.resting');
        expect(afterSwap.activeProfile.secondaryMetricId, 'sleep.score');

        // Switching to scatter pauses timeline smoothing.
        await tester.tap(find.byKey(const Key('any_chart_options_button')));
        await tester.pumpAndSettle();
        expect(find.text('Chart-Optionen'), findsOneWidget);

        await tester.tap(find.text('Balken').first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Fläche').last);
        await tester.pumpAndSettle();
        expect(find.textContaining('unter der Linie'), findsOneWidget);
        await tester.tap(find.text('Trend glätten'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Korrelation'));
        await tester.pumpAndSettle();
        expect(find.text('Trend glätten'), findsNothing);
        await tester.tap(find.text('Fertig'));
        await tester.pumpAndSettle();

        expect(find.text('Korrelation'), findsOneWidget);
        expect(find.text('Geglättet'), findsNothing);
        expect(
          find.ancestor(
            of: find.textContaining('r = '),
            matching: find.byType(SummaryCard),
          ),
          findsOneWidget,
        );
        final scatter = tester.widget<AnyChartCanvas>(chart);
        final colors = AnyChartL10n.resolveSeriesColors(
          tester.element(chart),
          scatter.comparison.primary.descriptor,
          scatter.comparison.secondary!.descriptor,
        );
        // After the swap, pulse is on X and sleep score is on Y.
        for (final (unit, color) in [
          ('bpm', colors.primary),
          ('pts', colors.secondary),
        ]) {
          final ticks = find.descendant(
            of: chart,
            matching: find.textContaining(unit),
          );
          expect(ticks, findsNWidgets(3));
          for (final tick in tester.widgetList<Text>(ticks)) {
            expect(tick.style?.color, color);
          }
        }

        final afterOptions = await profileRepo.load();
        expect(afterOptions.activeProfile.viewMode, AnyChartViewMode.scatter);
        expect(afterOptions.activeProfile.smoothingEnabled, isFalse);
        expect(
          afterOptions.activeProfile.primaryStyle,
          AnyChartSeriesStyle.bar,
        );
        expect(
          afterOptions.activeProfile.secondaryStyle,
          AnyChartSeriesStyle.area,
        );

        await tester.tap(find.byKey(const Key('any_chart_modifier_chip')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Verlauf'));
        await tester.pumpAndSettle();
        await tester.ensureVisible(find.text('Fertig'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Fertig'));
        await tester.pumpAndSettle();
        expect(
          (await profileRepo.load()).activeProfile.smoothingEnabled,
          isTrue,
        );
        expect(find.text('Geglättet'), findsOneWidget);
        expect(find.text('ZUSAMMENHANG'), findsNothing);

        final modifier = find.byKey(const Key('any_chart_modifier_chip'));
        final metric = find.byKey(const Key('any_chart_primary_metric_pill'));
        expect(tester.getSize(modifier).height, tester.getSize(metric).height);
        expect(tester.getTopLeft(modifier).dx, tester.getTopLeft(metric).dx);
        expect(
          tester.getTopLeft(modifier).dy - tester.getBottomLeft(metric).dy,
          12,
        );
        expect(
          find.descendant(
            of: modifier,
            matching: find.byIcon(LucideIcons.trending_up),
          ),
          findsNothing,
        );
        await tester.tap(find.text('Geglättet'));
        await tester.pumpAndSettle();
        expect(find.text('Chart-Optionen'), findsOneWidget);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();

        // Open profile sheet -> create a new profile with default name (Profil 1)
        await tester.tap(find.byKey(const Key('any_chart_profile_selector')));
        await tester.pumpAndSettle();
        expect(find.text('Profile'), findsOneWidget);
        expect(find.text('Körper & Ernährung'), findsOneWidget);
        expect(find.text('Aktivität & Schlaf'), findsOneWidget);

        await tester.tap(find.text('Neues Profil'));
        await tester.pumpAndSettle();
        // Leave blank -> auto-names to "Profil 1"
        await tester.tap(find.text('Speichern'));
        await tester.pumpAndSettle();

        final afterCreate = await profileRepo.load();
        expect(afterCreate.profiles.length, 4);
        expect(afterCreate.activeProfile.name, 'Profil 1');
        expect(find.text('Profil 1'), findsOneWidget);

        // Rename newly created profile -> "Mein Fokus"
        await tester.tap(find.byKey(const Key('any_chart_profile_selector')));
        await tester.pumpAndSettle();
        await tester.tap(
          find.byKey(
            Key('any_chart_rename_profile_${afterCreate.activeProfile.id}'),
          ),
        );
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), 'Mein Fokus');
        await tester.tap(find.text('Speichern'));
        await tester.pumpAndSettle();

        final afterRename = await profileRepo.load();
        expect(afterRename.activeProfile.name, 'Mein Fokus');
        expect(find.text('Mein Fokus'), findsOneWidget);

        // Delete renamed profile
        await tester.tap(find.byKey(const Key('any_chart_profile_selector')));
        await tester.pumpAndSettle();
        await tester.drag(
          find.byKey(
            Key('any_chart_profile_row_${afterRename.activeProfile.id}'),
          ),
          const Offset(-500, 0),
        );
        await tester.pumpAndSettle();

        final afterDelete = await profileRepo.load();
        expect(afterDelete.profiles.length, 3);
      },
    );

    testWidgets(
      'supports metric picker search, clearing 2nd metric, and empty state',
      (tester) async {
        final profileRepo = AnyChartProfileRepository();
        await tester.pumpWidget(
          _wrapApp(
            AnyChartScreen(
              profileRepository: profileRepo,
              catalogLoader: (_) async => AnyChartMetricCatalog.builtInMetrics,
              comparisonLoader:
                  ({
                    required profile,
                    required range,
                    required languageCode,
                  }) async => _sampleComparison(
                    profile: profile,
                    range: range,
                    empty: true,
                  ),
            ),
          ),
        );
        // Empty state uses Skeletonizer shimmer behind ActiveGapOverlay, so
        // pump bounded frames instead of pumpAndSettle.
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 300));

        // Empty state overlay renders without crashing
        expect(
          find.text(
            'Tracke Daten für die gewählten Metriken, um sie hier zu vergleichen.',
          ),
          findsOneWidget,
        );

        // Pick Metric 1 via search ("Koffein")
        await tester.tap(
          find.byKey(const Key('any_chart_primary_metric_pill')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        await tester.enterText(find.byType(TextField), 'Koffein');
        await tester.pump(const Duration(milliseconds: 200));
        await tester.tap(
          find.byKey(const Key('any_chart_metric_row_nutrition.caffeine')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));

        final afterPick = await profileRepo.load();
        expect(afterPick.activeProfile.primaryMetricId, 'nutrition.caffeine');

        // Pick Metric 2 -> choose "Nur 1 Metrik anzeigen"
        await tester.tap(
          find.byKey(const Key('any_chart_secondary_metric_pill')),
        );
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
        await tester.tap(find.text('Nur 1 Metrik anzeigen'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pump(const Duration(milliseconds: 200));

        final state = await profileRepo.load();
        expect(state.activeProfile.secondaryMetricId, isNull);
        expect(
          find.byKey(const Key('any_chart_add_secondary_pill')),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'displays incomplete nutrition days notice and renders all chart modes',
      (tester) async {
        final profileRepo = AnyChartProfileRepository();
        await profileRepo.saveProfile(
          const AnyChartProfile(
            id: 'starter_recovery',
            name: 'Nutrition Test',
            primaryMetricId: 'nutrition.protein',
            secondaryMetricId: 'sleep.score',
            viewMode: AnyChartViewMode.bar,
          ),
        );

        await tester.pumpWidget(
          _wrapApp(
            AnyChartScreen(
              profileRepository: profileRepo,
              catalogLoader: (_) async => AnyChartMetricCatalog.builtInMetrics,
              comparisonLoader:
                  ({
                    required profile,
                    required range,
                    required languageCode,
                  }) async => _sampleComparison(
                    profile: profile,
                    range: range,
                    incompleteNutritionDay: true,
                  ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.text('1 unvollständiger Ernährungstag ausgeblendet'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('scrubbing canvas displays tooltip without overflow', (
      tester,
    ) async {
      final profile = AnyChartProfileRepository.defaultProfiles()[1];
      final comparison = _sampleComparison(
        profile: profile,
        range: DateTimeRange(
          start: DateTime(2026, 3, 1),
          end: DateTime(2026, 3, 14),
        ),
      );

      await tester.pumpWidget(
        _wrapApp(
          Scaffold(
            body: Center(
              child: SizedBox(
                width: 390,
                child: AnyChartCanvas(
                  comparison: comparison,
                  viewMode: AnyChartViewMode.auto,
                  edgeToEdge: false,
                  height: 256,
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final canvasFinder = find.byType(AnyChartCanvas);
      final gesture = await tester.startGesture(tester.getCenter(canvasFinder));
      await tester.pump();
      await gesture.moveBy(const Offset(40, 0));
      await tester.pump();
      await gesture.up();
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  });
}
