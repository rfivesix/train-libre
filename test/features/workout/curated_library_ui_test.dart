import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:train_libre/services/unit_service.dart';
import 'package:train_libre/services/experience_level_service.dart';
import 'package:train_libre/data/database_helper.dart';
import 'package:train_libre/data/drift_database.dart';
import 'package:train_libre/features/workout/presentation/curated_discovery_screen.dart';
import 'package:train_libre/features/workout/presentation/curated_library_screen.dart';
import 'package:train_libre/features/workout/data/curated_library.dart';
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
    for (final id
        in CuratedLibrary.templates
            .where((t) => t.type == 'routine')
            .expand((t) => t.payload.data['exercises'] as List)
            .map((e) => e['uuid'] as String)
            .toSet()) {
      await database
          .into(database.exercises)
          .insert(
            ExercisesCompanion(
              id: drift.Value(id),
              status: const drift.Value('active'),
              primaryEquipment: drift.Value(id == '371' ? 'test_bench' : null),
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
            exerciseId: drift.Value('371'),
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
    await tester.tap(find.text('Full Body Foundations · 3 days'));
    await tester.pumpAndSettle();
    expect(find.text('@rfivesix'), findsOneWidget);
    expect(
      find.text(
        'Dieser Plan wird inaktiv gespeichert. Du kannst ihn in deinen Plänen bearbeiten und aktivieren.',
      ),
      findsNothing,
    );
    expect(find.byType(PlanOverviewCard), findsOneWidget);
    expect(find.byType(PlanDayDetailCard), findsNWidgets(3));
    expect(find.text('ÜBUNGEN'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('ÜBUNGEN')).dy,
      greaterThan(tester.getBottomLeft(find.byType(PlanOverviewCard)).dy),
    );
    expect(
      tester.getTopLeft(find.text('ÜBUNGEN')).dy,
      lessThan(tester.getTopLeft(find.byType(PlanDayDetailCard).first).dy),
    );
    expect(find.byType(PlanStatusIndicator), findsNothing);
    expect(find.byType(EditRoutineExerciseCard), findsNothing);
    expect(find.text('6 Übungen • 18 Sätze'), findsWidgets);
    await tester.tap(find.byType(PlanDayDetailCard).first);
    await tester.pumpAndSettle();
    expect(find.byType(EditRoutineExerciseCard), findsNWidgets(6));
    expect(find.text('ÜBUNGEN'), findsNothing);
    expect(find.text('8-12'), findsWidgets);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.byType(PlanDayDetailCard), findsNWidgets(3));
    expect(find.byType(EditRoutineExerciseCard), findsNothing);
    await tester.tap(find.byType(PlanDayDetailCard).at(1));
    await tester.pumpAndSettle();
    expect(find.text('Full Body · Hinge & Pull'), findsOneWidget);
    expect(find.byType(EditRoutineExerciseCard), findsNWidgets(6));
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Plan übernehmen'), findsOneWidget);
    await tester.tap(find.text('Plan übernehmen'));
    await tester.pumpAndSettle();
    expect(find.text('Trainingsplan aktivieren?'), findsOneWidget);
    await tester.tap(find.text('Später'));
    await tester.pumpAndSettle();
    expect(find.text('Gespeicherten Plan öffnen'), findsOneWidget);
    var plans = await database.select(database.trainingPlans).get();
    expect(plans, hasLength(1));
    expect(plans.single.isActive, isFalse);
    await tester.scrollUntilVisible(
      find.text('Weitere Kopie speichern'),
      600,
      scrollable: find
          .descendant(
            of: find.byType(CuratedTemplateScreen),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.drag(find.byType(ListView).last, const Offset(0, -300));
    await tester.pumpAndSettle();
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
    expect(find.text('Full Body Foundations · 3 days'), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
