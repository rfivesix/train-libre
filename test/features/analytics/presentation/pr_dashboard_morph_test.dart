import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:train_libre/data/database_helper.dart';
import 'package:train_libre/data/drift_database.dart' show AppDatabase;
import 'package:train_libre/features/analytics/presentation/pr_dashboard_screen.dart';
import 'package:train_libre/features/exercise_catalog/domain/exercise_metrics.dart';
import 'package:train_libre/features/exercise_catalog/domain/models/exercise.dart';
import 'package:train_libre/features/exercise_catalog/domain/repositories/exercise_catalog_repository.dart';
import 'package:train_libre/features/workout/data/sources/workout_local_data_source.dart';
import 'package:train_libre/features/workout/domain/models/set_log.dart';
import 'package:train_libre/features/workout/domain/models/workout_log.dart';
import 'package:train_libre/features/workout/domain/repositories/workout_repository.dart';
import 'package:train_libre/l10n/app_localization_delegates.dart';
import 'package:train_libre/generated/app_localizations.dart';
import 'package:train_libre/services/experience_level_service.dart';
import 'package:train_libre/services/profile_service.dart';
import 'package:train_libre/services/unit_service.dart';
import 'package:train_libre/widgets/common/card_morph_route.dart';
import 'package:train_libre/widgets/common/value_summary_card.dart';

class _Observer extends NavigatorObserver {
  Route<dynamic>? latest;
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      latest = route;
}

class _Catalog implements IExerciseCatalogRepository {
  final exercise = Exercise.single(
    languageCode: 'en',
    name: 'Squats',
    categoryName: 'Legs',
    primaryMuscles: const [],
    secondaryMuscles: const [],
  );
  @override
  Future<Exercise?> getExerciseByName(String name) async => exercise;
  @override
  Future<Exercise?> getExerciseByUuid(String id) async => exercise;
  @override
  Future<Map<String, SetLog?>> getExercisePRs(
    String name, {
    String? altName,
    String? exerciseUuid,
    bool isCardio = false,
  }) async => {};
  @override
  Future<List<Map<String, dynamic>>> getExerciseTimeSeriesData(
    String name, {
    String? altName,
    String? exerciseUuid,
    bool isCardio = false,
  }) async => [];
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _Workouts implements IWorkoutRepository {
  @override
  Stream<List<WorkoutLog>> watchFullWorkoutLogs() => Stream.value([]);
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  sqfliteFfiInit();
  sqflite.databaseFactory = databaseFactoryFfi;
  testWidgets(
    'summary and record cards open exercise detail with morph routes',
    (tester) async {
      SharedPreferences.setMockInitialValues({});
      DatabaseHelper.setDriftDb(AppDatabase(NativeDatabase.memory()));
      addTearDown(DatabaseHelper.closeAndResetDriftDb);
      final observer = _Observer();
      final record = PeriodPersonalRecord(
        metric: ExerciseMetric.maxWeight,
        exerciseName: 'Squats',
        previousValue: 100,
        newValue: 110,
        deltaValue: 10,
        improvementPct: 10,
        achievedAt: DateTime.now(),
        weightKg: 110,
        reps: 3,
      );
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            Provider<IExerciseCatalogRepository>.value(value: _Catalog()),
            Provider<IWorkoutRepository>.value(value: _Workouts()),
            ChangeNotifierProvider(create: (_) => UnitService()),
            ChangeNotifierProvider(create: (_) => ExperienceLevelService()),
            ChangeNotifierProvider(create: (_) => ProfileService()),
          ],
          child: MaterialApp(
            locale: const Locale('en'),
            localizationsDelegates: appLocalizationDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            navigatorObservers: [observer],
            home: PRDashboardScreen(
              loadPeriodRecords: (_, _) async => PeriodPersonalRecordsResult(
                hasAnyCompletedWorkouts: true,
                recordsByMetric: {
                  ExerciseMetric.maxWeight: [record],
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final summary = find.byWidgetPredicate(
        (w) => w is ValueSummaryCard && w.subtitle == 'Squats',
      );
      await tester.tap(summary);
      await tester.pump();
      expect(observer.latest, isA<CardMorphRoute<void>>());
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      final exerciseLabels = find.text('Squats');
    expect(exerciseLabels, findsNWidgets(2));
    await tester.ensureVisible(exerciseLabels.last);
    await tester.pumpAndSettle();
    await tester.tap(exerciseLabels.last);
      await tester.pump();
      expect(observer.latest, isA<CardMorphRoute<void>>());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      ProfileService.resetForTesting();
    },
  );
}
