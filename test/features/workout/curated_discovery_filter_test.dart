import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:train_libre/data/database_helper.dart';
import 'package:train_libre/data/drift_database.dart';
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
      findsNWidgets(3),
    );
    expect(
      tester
          .widget<ChoiceChip>(find.byType(ChoiceChip).at(1))
          .selected,
      isFalse,
    );
    expect(find.text('Test plan'), findsOneWidget);
    expect(find.text('Test routine A'), findsOneWidget);
    expect(find.text('Test routine B'), findsOneWidget);
    await tester.tap(find.byType(PlatformAdaptiveChipDropdown<String>).at(1));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Beginner').last);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<ChoiceChip>(find.byType(ChoiceChip).at(1))
          .selected,
      isTrue,
    );
    expect(find.text('Test plan'), findsNothing);
    expect(find.text('Test routine A'), findsOneWidget);
    expect(find.text('Test routine B'), findsNothing);
    await tester.tap(find.byType(PlatformAdaptiveChipDropdown<String>).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Training plans').last);
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<ChoiceChip>(find.byType(ChoiceChip).first)
          .selected,
      isTrue,
    );
    expect(find.text('No templates available.'), findsOneWidget);
  });
}
