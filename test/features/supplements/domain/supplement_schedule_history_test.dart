import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:train_libre/data/drift_database.dart'
    hide Supplement, SupplementLog;
import 'package:train_libre/features/supplements/data/sources/supplement_local_data_source.dart';
import 'package:train_libre/features/supplements/domain/models/supplement.dart';
import 'package:train_libre/features/supplements/domain/models/supplement_schedule.dart';
import 'package:train_libre/features/supplements/domain/models/supplement_log.dart';
import 'package:train_libre/features/diary/domain/calculate_daily_nutrition_use_case.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'same-second changes use the last edit in queries and streams',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final source = SupplementLocalDataSource(db);
      final id = await source.insertSupplement(
        Supplement(name: 'Test', defaultDose: 1, unit: 'g'),
      );
      for (final dose in [2.0, 3.0]) {
        await source.updateSupplement(
          Supplement(id: id, name: 'Test', defaultDose: dose, unit: 'g'),
        );
      }
      await db.customStatement(
        'UPDATE supplement_settings_history SET created_at = 100000 WHERE created_at > 0',
      );
      final date = DateTime(2026);
      expect((await source.getSupplementsForDate(date)).single.defaultDose, 3);
      expect(
        (await source.watchSupplementsForDate(date).first).single.defaultDose,
        3,
      );
    },
  );
  test('incompatible units keep unscheduled log details accessible', () {
    final item = Supplement(
      id: 1,
      name: 'Sample',
      unit: 'IU',
      defaultDose: 1,
      isTracked: false,
    );
    final state = CalculateDailyNutritionUseCase().execute(
      goals: null,
      targetSugar: 0,
      targetFiber: 0,
      targetSalt: 0,
      targetCaffeine: 400,
      foodEntries: [],
      fluidEntries: [],
      foodProductsByBarcode: {},
      foodProductsByArchiveLocalId: {},
      workoutLogs: [],
      supplementsForDate: [item],
      allSupplements: [item],
      todaysSupplementLogs: [
        SupplementLog(
          supplementId: 1,
          dose: 10,
          unit: 'mcg',
          timestamp: DateTime(2026),
        ),
      ],
    );
    expect(state.trackedSupplements.single.supplement.id, 1);
    expect(state.trackedSupplements.single.totalDosedToday, 0);
  });

  test('plan and overview changes do not rewrite previous days', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final source = SupplementLocalDataSource(db);
    await source.insertSupplement(
      Supplement(name: 'Test', defaultDose: 5, unit: 'g'),
    );
    final initial = (await source.getAllSupplements()).single;
    await source.updateSupplement(
      Supplement(
        id: initial.id,
        name: initial.name,
        defaultDose: 7,
        unit: 'g',
        isInOverview: false,
        schedule: const SupplementSchedule(kind: 'as_needed'),
      ),
    );
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    final old = (await source.getSupplementsForDate(yesterday)).single;
    expect(old.isTracked, isTrue);
    expect(old.defaultDose, 5);
    expect(old.isInOverview, isTrue);
    final current =
        (await source.watchSupplementsForDate(DateTime.now()).first).single;
    expect(current.isTracked, isFalse);
    expect(current.isInOverview, isFalse);
    expect(current.defaultDose, 7);
  });
  test(
    'unit changes preserve logs, historical targets and daily totals',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final source = SupplementLocalDataSource(db);
      final id = await source.insertSupplement(
        Supplement(name: 'Test', defaultDose: 1, unit: 'g', dailyGoal: 2),
      );
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      await source.insertSupplementLog(
        SupplementLog(
          supplementId: id,
          dose: 1,
          unit: 'g',
          timestamp: yesterday,
        ),
      );
      await source.insertSupplementLog(
        SupplementLog(
          supplementId: id,
          dose: 1,
          unit: 'g',
          timestamp: DateTime.now(),
        ),
      );
      await source.updateSupplement(
        Supplement(
          id: id,
          name: 'Test',
          defaultDose: 1000,
          unit: 'mg',
          dailyGoal: 2000,
        ),
      );
      await source.insertSupplementLog(
        SupplementLog(
          supplementId: id,
          dose: 500,
          unit: 'mg',
          timestamp: DateTime.now(),
        ),
      );
      final oldLog = (await source.getSupplementLogsForDate(yesterday)).single;
      expect(oldLog.dose, 1);
      expect(oldLog.unit, 'g');
      final old = (await source.getSupplementsForDate(yesterday)).single;
      expect(old.unit, 'g');
      expect(old.dailyGoal, 2);
      final today = DateTime.now();
      final logs = await source.getSupplementLogsForDate(today);
      final supplements = await source.getSupplementsForDate(today);
      final state = CalculateDailyNutritionUseCase().execute(
        goals: null,
        targetSugar: 0,
        targetFiber: 0,
        targetSalt: 0,
        targetCaffeine: 400,
        foodEntries: [],
        fluidEntries: [],
        foodProductsByBarcode: {},
        foodProductsByArchiveLocalId: {},
        workoutLogs: [],
        supplementsForDate: supplements,
        allSupplements: await source.getAllSupplements(),
        todaysSupplementLogs: logs,
      );
      expect(state.trackedSupplements.single.totalDosedToday, 1500);
      expect(logs.map((e) => e.unit), containsAll(['g', 'mg']));
      expect(
        (await source.getAllSupplementLogsForBackup()).map((e) => e.unit),
        containsAll(['g', 'mg']),
      );
    },
  );
}
