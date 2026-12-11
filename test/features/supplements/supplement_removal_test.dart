import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:train_libre/data/drift_database.dart';
import 'package:train_libre/features/diary/domain/calculate_daily_nutrition_use_case.dart';
import 'package:train_libre/features/supplements/data/sources/supplement_local_data_source.dart';
import 'package:train_libre/features/supplements/domain/models/supplement.dart'
    as model;
import 'package:train_libre/features/supplements/domain/models/supplement_log.dart'
    as model;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'removal and restoration keep the same caffeine record and logs',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final source = SupplementLocalDataSource(db);
      final id = await source.insertSupplement(
        model.Supplement(
          code: 'caffeine',
          name: 'Caffeine',
          defaultDose: 80,
          unit: 'mg',
        ),
      );
      final time = DateTime(2026, 12, 4, 12);
      await source.insertSupplementLog(
        model.SupplementLog(
          supplementId: id,
          dose: 80,
          unit: 'mg',
          timestamp: time,
        ),
      );
      final item = (await source.getAllSupplements()).single;
      await source.updateSupplement(item.withOverview(false));
      await source.ensureStandardSupplements();
      final hidden = (await source.getAllSupplements()).firstWhere(
        (s) => s.code == 'caffeine',
      );
      expect(hidden.id, id);
      expect(hidden.isInOverview, isFalse);
      expect(hidden.isTracked, isTrue);
      expect(model.Supplement.fromMap(hidden.toMap()).isInOverview, isFalse);
      final historical = await source.getSupplementLogsForDate(time);
      expect(historical.single.supplementId, id);
      expect(historical.single.dose, 80);
      final day = await source.getSupplementsForDate(time);
      expect(day.firstWhere((s) => s.id == id).isTracked, isTrue);
      final currentDay = await source.getSupplementsForDate(DateTime.now());
      expect(currentDay.firstWhere((s) => s.id == id).isTracked, isFalse);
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
        supplementsForDate: day,
        allSupplements: await source.getAllSupplements(),
        todaysSupplementLogs: historical,
      );
      expect(state.summary.caffeine, 80);
      expect(
        state.trackedSupplements
            .singleWhere((entry) => entry.supplement.id == id)
            .totalDosedToday,
        80,
      );
      await source.updateSupplement(hidden.withOverview(true));
      final restored = (await source.getAllSupplements()).firstWhere(
        (s) => s.code == 'caffeine',
      );
      expect(restored.id, id);
      expect(restored.isInOverview, isTrue);
      expect(restored.isTracked, isTrue);
      expect((await source.getSupplementLogsForDate(time)).single.dose, 80);
    },
  );

  test('version 54 database upgrades with existing entries visible', () async {
    final directory = await Directory.systemTemp.createTemp(
      'supplement-migration-',
    );
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/db.sqlite');
    final before = AppDatabase(NativeDatabase(file));
    final source = SupplementLocalDataSource(before);
    final id = await source.insertSupplement(
      model.Supplement(name: 'Existing', defaultDose: 1, unit: 'g'),
    );
    await before.customStatement(
      'ALTER TABLE supplements DROP COLUMN is_in_overview',
    );
    await before.customStatement('PRAGMA user_version = 54');
    await before.close();
    final after = AppDatabase(NativeDatabase(file));
    addTearDown(after.close);
    final migrated = (await SupplementLocalDataSource(
      after,
    ).getAllSupplements()).single;
    expect(migrated.id, id);
    expect(migrated.isInOverview, isTrue);
  });

  test('version 56 migration preserves the existing log unit', () async {
    final directory = await Directory.systemTemp.createTemp(
      'supplement-unit-migration-',
    );
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/db.sqlite');
    final before = AppDatabase(NativeDatabase(file));
    final source = SupplementLocalDataSource(before);
    final id = await source.insertSupplement(
      model.Supplement(name: 'Test', defaultDose: 2, unit: 'g'),
    );
    final time = DateTime.now();
    await source.insertSupplementLog(
      model.SupplementLog(
        supplementId: id,
        dose: 2,
        unit: 'g',
        timestamp: time,
      ),
    );
    await before.customStatement(
      'ALTER TABLE supplement_logs DROP COLUMN unit',
    );
    await before.customStatement(
      'ALTER TABLE supplement_settings_history DROP COLUMN unit',
    );
    await before.customStatement('PRAGMA user_version = 56');
    await before.close();
    final after = AppDatabase(NativeDatabase(file));
    addTearDown(after.close);
    final log = (await SupplementLocalDataSource(
      after,
    ).getSupplementLogsForDate(time)).single;
    expect(log.dose, 2);
    expect(log.unit, 'g');
  });
}
