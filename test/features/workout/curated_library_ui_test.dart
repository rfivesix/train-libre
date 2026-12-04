import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:train_libre/services/unit_service.dart';
import 'package:train_libre/services/experience_level_service.dart';
import 'package:train_libre/data/database_helper.dart';
import 'package:train_libre/data/drift_database.dart';
import 'package:train_libre/features/workout/presentation/curated_discovery_screen.dart';
import 'package:train_libre/features/workout/presentation/widgets/edit_routine_exercise_card.dart';
import 'package:train_libre/features/workout/presentation/widgets/manual_plan_ui.dart';
import 'package:train_libre/generated/app_localizations.dart';
import 'package:train_libre/l10n/app_localization_delegates.dart';

void main() {
  late AppDatabase database;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    database = AppDatabase(NativeDatabase.memory());
    DatabaseHelper.setDriftDb(database);
    for (final id in ['1551', '1312', '475', '81']) {
      await database
          .into(database.exercises)
          .insert(
            ExercisesCompanion(
              id: drift.Value(id),
              status: const drift.Value('active'),
              primaryEquipment: drift.Value(id == '1551' ? 'test_bench' : null),
            ),
          );
    }
    await database
        .into(database.equipment)
        .insert(
          const EquipmentCompanion(
            id: drift.Value('test_bench'),
            kind: drift.Value('equipment'),
          ),
        );
    await database
        .into(database.equipmentTranslations)
        .insert(
          const EquipmentTranslationsCompanion(
            equipmentId: drift.Value('test_bench'),
            languageCode: drift.Value('de'),
            name: drift.Value('Testbank'),
          ),
        );
    await database
        .into(database.exerciseEquipment)
        .insert(
          const ExerciseEquipmentCompanion(
            exerciseId: drift.Value('1551'),
            equipmentId: drift.Value('test_bench'),
            kind: drift.Value('primary'),
          ),
        );
  });
  tearDown(() async => DatabaseHelper.closeAndResetDriftDb());

  testWidgets('browse, preview, save and open the plan', (tester) async {
    tester.view.physicalSize = const Size(1200, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => UnitService()),
          ChangeNotifierProvider(create: (_) => ExperienceLevelService()),
        ],
        child: MaterialApp(
          locale: const Locale('de'),
          localizationsDelegates: appLocalizationDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const CuratedDiscoveryScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('TRAININGSPLÄNE'), findsOneWidget);
    expect(find.text('ROUTINEN'), findsOneWidget);
    await tester.tap(find.text('Testplan'));
    await tester.pumpAndSettle();
    expect(find.text('@rfivesix'), findsOneWidget);
    expect(
      find.text(
        'Dieser Plan wird inaktiv gespeichert. Du kannst ihn in deinen Plänen bearbeiten und aktivieren.',
      ),
      findsNothing,
    );
    expect(find.byType(PlanOverviewCard), findsOneWidget);
    expect(find.byType(EditRoutineExerciseCard), findsNWidgets(4));
    expect(
      tester.getTopLeft(find.byType(EditRoutineExerciseCard).first).dx,
      0.0,
    );
    expect(find.text('Plan übernehmen'), findsOneWidget);
    expect(find.text('8-12'), findsWidgets);
    await tester.tap(find.byIcon(LucideIcons.chevron_down).first);
    await tester.pumpAndSettle();
    expect(find.byType(EditRoutineExerciseCard), findsNWidgets(2));
    await tester.tap(find.byIcon(LucideIcons.chevron_down).first);
    await tester.pumpAndSettle();
    expect(find.byType(EditRoutineExerciseCard), findsNWidgets(4));
    await tester.tap(find.text('Plan übernehmen'));
    await tester.pumpAndSettle();
    expect(find.text('Trainingsplan aktivieren?'), findsOneWidget);
    await tester.tap(find.text('Später'));
    await tester.pumpAndSettle();
    expect(find.text('Gespeicherten Plan öffnen'), findsOneWidget);
    var plans = await database.select(database.trainingPlans).get();
    expect(plans, hasLength(1));
    expect(plans.single.isActive, isFalse);
    await tester.tap(find.text('Weitere Kopie speichern'));
    await tester.pumpAndSettle();
    expect(find.text('Trainingsplan aktivieren?'), findsOneWidget);
    await tester.tap(find.text('Jetzt aktivieren'));
    await tester.pumpAndSettle();
    plans = await database.select(database.trainingPlans).get();
    expect(plans, hasLength(2));
    expect(plans.where((p) => p.isActive), hasLength(1));
    await tester.tap(find.text('Gespeicherten Plan öffnen'));
    await tester.pumpAndSettle();
    expect(find.text('Testplan'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
