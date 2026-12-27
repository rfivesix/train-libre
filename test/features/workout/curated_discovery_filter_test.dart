import 'package:liquid_glass_widgets/liquid_glass_widgets.dart'
    show GlassMenuItem;
import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:train_libre/data/database_helper.dart';
import 'package:train_libre/data/drift_database.dart';
import 'package:train_libre/features/workout/data/curated_library.dart';
import 'package:train_libre/features/workout/presentation/curated_discovery_screen.dart';
import 'package:train_libre/generated/app_localizations.dart';
import 'package:train_libre/l10n/app_localization_delegates.dart';
import 'package:train_libre/widgets/common/global_app_bar.dart';
import 'package:train_libre/widgets/common/platform_adaptive_dropdown.dart';

void main() {
  late AppDatabase database;
  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    DatabaseHelper.setDriftDb(database);
    for (final id in ['1551', '1312', '475', '81']) {
      await database
          .into(database.exercises)
          .insert(
            ExercisesCompanion(
              id: drift.Value(id),
              status: const drift.Value('active'),
              primaryEquipment: drift.Value(
                id == '81' ? 'dumbbell' : 'bodyweight',
              ),
            ),
          );
    }
  });
  tearDown(() async => DatabaseHelper.closeAndResetDriftDb());

  testWidgets('difficulty and type filters narrow the catalog together', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: appLocalizationDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const CuratedDiscoveryScreen(),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byType(GlobalAppBar),
        matching: find.byType(PlatformAdaptiveChipDropdown<String>),
      ),
      findsNWidgets(4),
    );
    expect(
      tester.widget<ChoiceChip>(find.byType(ChoiceChip).at(1)).selected,
      isFalse,
    );
    expect(find.text('Full Body Foundations · 3 days'), findsOneWidget);
    expect(find.text('Full Body · Squat & Bench'), findsOneWidget);
    await tester.tap(find.byType(PlatformAdaptiveChipDropdown<String>).at(1));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Beginner').last);
    await tester.pumpAndSettle();
    expect(
      tester.widget<ChoiceChip>(find.byType(ChoiceChip).at(1)).selected,
      isTrue,
    );
    expect(find.text('Full Body Foundations · 3 days'), findsOneWidget);
    expect(find.text('Full Body · Squat & Bench'), findsOneWidget);
    expect(find.text('Upper · Bench & Rows'), findsNothing);
    await tester.tap(find.byType(PlatformAdaptiveChipDropdown<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Training plans').last);
    await tester.pumpAndSettle();
    expect(
      tester.widget<ChoiceChip>(find.byType(ChoiceChip).first).selected,
      isTrue,
    );
    expect(find.text('Full Body Foundations · 3 days'), findsOneWidget);
    expect(find.text('Full Body · Squat & Bench'), findsNothing);
  });

  testWidgets('frequency filters plans, equipment requires every setup item', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1200, 3600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    for (final id in ['371', '75', '1117', '366', '348', '173']) {
      await database
          .into(database.exercises)
          .insert(
            ExercisesCompanion(
              id: drift.Value(id),
              status: const drift.Value('active'),
              primaryEquipment: const drift.Value('dumbbell'),
            ),
          );
    }
    await database
        .into(database.exerciseEquipment)
        .insert(
          ExerciseEquipmentCompanion.insert(
            exerciseId: '75',
            equipmentId: 'flat_bench',
            kind: 'setup',
          ),
        );
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: appLocalizationDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const CuratedDiscoveryScreen(),
      ),
    );
    await tester.pumpAndSettle();
    final weekly = find.byType(PlatformAdaptiveChipDropdown<String>).last;
    expect(
      tester
          .widget<PlatformAdaptiveChipDropdown<String>>(weekly)
          .items
          .map((i) => i.value),
      ['0', '1', '2', '3', '4', '5', '6', '7'],
    );
    await tester.tap(weekly);
    await tester.pumpAndSettle();
    await tester.tap(find.text('2').last);
    await tester.pumpAndSettle();
    expect(find.text('Full Body Foundations · 3 days'), findsNothing);
    final routine = find.text('Full Body · Squat & Bench');
    expect(routine, findsOneWidget);
    final chip = find.byType(PlatformAdaptiveChipDropdown<String>).at(2);
    await tester.tap(chip);
    await tester.pumpAndSettle();
    Finder item(String label) => find.widgetWithText(GlassMenuItem, label);
    bool checked(String label) =>
        tester.widget<GlassMenuItem>(item(label)).trailing != null;
    Future<void> select(String label) async {
      await tester.tap(item(label));
      await tester.pumpAndSettle();
    }

    expect(checked('All'), isTrue);
    expect(checked('flat bench'), isTrue);
    await select('flat bench');
    expect(checked('All'), isFalse);
    expect(checked('flat bench'), isFalse);
    expect(checked('dumbbell'), isTrue);
    await select('All');
    expect(checked('All'), isTrue);
    await select('All');
    expect(checked('dumbbell'), isFalse);
    expect(routine, findsNothing);
    await select('dumbbell');
    expect(routine, findsNothing);
    await select('flat bench');
    expect(routine, findsOneWidget);
    await select('dumbbell');
    expect(routine, findsNothing);
    await select('All');
    expect(routine, findsOneWidget);
  });

  testWidgets('catalog builds cards as they are scrolled into view', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(400, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: appLocalizationDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const CuratedDiscoveryScreen(),
      ),
    );
    await tester.pumpAndSettle();

    final first = find.text(CuratedLibrary.templates.first.title('en'));
    final last = find.text(CuratedLibrary.templates.last.title('en'));
    expect(first, findsOneWidget);
    expect(last, findsNothing);

    final scrollable = find.descendant(
      of: find.byType(ListView),
      matching: find.byType(Scrollable),
    );
    await tester.scrollUntilVisible(last, 500, scrollable: scrollable);
    expect(last, findsOneWidget);
    await tester.scrollUntilVisible(first, -500, scrollable: scrollable);
    expect(first, findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
