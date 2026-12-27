import '../../../supplements/domain/models/supplement_schedule.dart';

// lib/features/diary/data/sources/diary_local_data_source.dart
import 'dart:async';

import '../meal_photo_store.dart';

import 'package:uuid/uuid.dart';

import '../../../../data/drift_database.dart'
    as drift_db
    hide Supplement, SupplementLog, WorkoutLog;

import 'package:drift/drift.dart' as drift;

import '../../../../data/database_helper.dart';
import '../../../../util/date_util.dart';
import '../../domain/models/food_entry.dart';
import '../../domain/models/meal_entry.dart';
import '../../domain/models/meal_capture_meta.dart';
import '../../domain/models/fluid_entry.dart';
import '../../domain/models/macro_entry.dart';
import '../../../supplements/domain/models/supplement.dart' as domain;
import '../../../supplements/data/sources/supplement_local_data_source.dart';
import '../../../../services/app_review_service.dart';
import '../../../../services/telemetry/telemetry_service.dart';

class DiaryLocalDataSource {
  final drift_db.AppDatabase _db;
  drift_db.AppDatabase get db => _db;
  final SupplementLocalDataSource _supplementDbHelper;
  SupplementLocalDataSource get supplementDbHelper => _supplementDbHelper;

  static DiaryLocalDataSource get instance =>
      DatabaseHelper.instance.diaryLocalDataSource;

  DiaryLocalDataSource(
    this._db, {
    SupplementLocalDataSource? supplementDbHelper,
  }) : _supplementDbHelper =
           supplementDbHelper ?? SupplementLocalDataSource(_db);

  Stream<drift_db.DailyGoalsHistoryData?> watchGoalsForDate(DateTime date) {
    final historyStream = _db.select(_db.dailyGoalsHistory).watch();
    final settingsStream = _db.select(_db.appSettings).watch();

    final controller = StreamController<drift_db.DailyGoalsHistoryData?>();
    StreamSubscription? sub1;
    StreamSubscription? sub2;

    void runQuery() async {
      try {
        final result = await getGoalsForDate(date);
        if (!controller.isClosed) {
          controller.add(result);
        }
      } catch (e) {
        if (!controller.isClosed) {
          controller.addError(e);
        }
      }
    }

    controller.onListen = () {
      runQuery();
      sub1 = historyStream.listen((_) => runQuery());
      sub2 = settingsStream.listen((_) => runQuery());
    };

    controller.onCancel = () {
      sub1?.cancel();
      sub2?.cancel();
    };

    return controller.stream;
  }

  Stream<List<FoodEntry>> watchEntriesForDate(DateTime date) {
    final start = DateTime(date.year, date.month, date.day);
    final end = DateTime(date.year, date.month, date.day, 23, 59, 59);

    final query = _db.select(_db.nutritionLogs)
      ..where((tbl) => tbl.consumedAt.isBetweenValues(start, end));

    return query.watch().map((rows) {
      return rows
          .map(
            (row) => FoodEntry(
              id: row.localId,
              barcode: row.legacyBarcode ?? 'UNKNOWN',
              timestamp: row.consumedAt,
              quantityInGrams: row.amount.toInt(),
              mealType: row.mealType,
              updatedAt: row.updatedAt,
              archiveLocalId: row.archiveLocalId,
              mealEntryId: row.mealEntryId,
            ),
          )
          .toList();
    });
  }

  Stream<List<MacroEntry>> watchMacroEntriesForDate(DateTime date) {
    final start = DateTime(date.year, date.month, date.day);
    final end = DateTime(date.year, date.month, date.day, 23, 59, 59);
    return (_db.select(_db.macroEntries)
          ..where((row) => row.consumedAt.isBetweenValues(start, end)))
        .watch()
        .map((rows) => rows.map(_toMacroEntry).toList());
  }

  MacroEntry _toMacroEntry(drift_db.MacroEntry row) => MacroEntry(
    id: row.id,
    mealEntryId: row.mealEntryId,
    timestamp: row.consumedAt,
    mealType: row.mealType,
    name: row.name,
    amount: row.amount,
    amountUnit: row.amountUnit,
    isFluid: row.isFluid,
    calories: row.calories,
    protein: row.protein,
    carbs: row.carbs,
    fat: row.fat,
    sugar: row.sugar,
    fiber: row.fiber,
    salt: row.salt,
    caffeine: row.caffeine,
    calculatedNutrient: row.calculatedNutrient,
  );

  Stream<List<FluidEntry>> watchFluidEntriesForDate(DateTime date) {
    final start = DateTime(date.year, date.month, date.day);
    final end = DateTime(date.year, date.month, date.day, 23, 59, 59);

    final query = _db.select(_db.fluidLogs).join([
      drift.leftOuterJoin(
        _db.nutritionLogs,
        _db.nutritionLogs.id.equalsExp(_db.fluidLogs.linkedNutritionLogId),
      ),
    ])..where(_db.fluidLogs.consumedAt.isBetweenValues(start, end));

    return query.watch().map((rows) {
      return rows.map((row) {
        final fluidRow = row.readTable(_db.fluidLogs);
        final nutritionRow = row.readTableOrNull(_db.nutritionLogs);
        return FluidEntry(
          id: fluidRow.localId,
          name: fluidRow.name,
          quantityInMl: fluidRow.amountMl,
          timestamp: fluidRow.consumedAt,
          kcal: fluidRow.kcal,
          sugarPer100ml: fluidRow.sugarPer100ml,
          carbsPer100ml: fluidRow.carbsPer100ml,
          caffeinePer100ml: fluidRow.caffeinePer100ml,
          linkedFoodEntryId: nutritionRow?.localId,
          linkedMacroEntryId: fluidRow.linkedMacroEntryId,
        );
      }).toList();
    });
  }

  Future<drift_db.DailyGoalsHistoryData?> getGoalsForDate(DateTime date) async {
    final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);

    final query = _db.select(_db.dailyGoalsHistory)
      ..where((t) => t.createdAt.isSmallerOrEqualValue(endOfDay))
      ..orderBy([
        (t) => drift.OrderingTerm(
          expression: t.createdAt,
          mode: drift.OrderingMode.desc,
        ),
        (t) => drift.OrderingTerm(
          expression: t.localId,
          mode: drift.OrderingMode.desc,
        ),
      ])
      ..limit(1);

    final historyGoal = await query.getSingleOrNull();
    if (historyGoal != null) return historyGoal;

    final oldestHistory =
        await (_db.select(_db.dailyGoalsHistory)
              ..orderBy([
                (t) => drift.OrderingTerm(
                  expression: t.createdAt,
                  mode: drift.OrderingMode.asc,
                ),
              ])
              ..limit(1))
            .getSingleOrNull();

    if (oldestHistory != null) return oldestHistory;

    final settings = await _db.select(_db.appSettings).getSingleOrNull();
    if (settings != null) {
      return drift_db.DailyGoalsHistoryData(
        id: 'fallback',
        localId: 0,
        createdAt: settings.createdAt,
        updatedAt: settings.updatedAt,
        deletedAt: settings.deletedAt,
        targetCalories: settings.targetCalories,
        targetProtein: settings.targetProtein,
        targetCarbs: settings.targetCarbs,
        targetFat: settings.targetFat,
        targetWater: settings.targetWater,
        targetSteps: settings.targetSteps,
      );
    }
    return null;
  }

  Future<List<FoodEntry>> getEntriesForDate(DateTime date) async {
    final start = DateTime(date.year, date.month, date.day);
    final end = DateTime(date.year, date.month, date.day, 23, 59, 59);

    final query = _db.select(_db.nutritionLogs)
      ..where((tbl) => tbl.consumedAt.isBetweenValues(start, end));

    final rows = await query.get();
    return rows
        .map(
          (row) => FoodEntry(
            id: row.localId,
            barcode: row.legacyBarcode ?? 'UNKNOWN',
            timestamp: row.consumedAt,
            quantityInGrams: row.amount.toInt(),
            mealType: row.mealType,
            updatedAt: row.updatedAt,
            archiveLocalId: row.archiveLocalId,
          ),
        )
        .toList();
  }

  Future<List<MacroEntry>> getMacroEntriesForDate(DateTime date) async {
    final start = DateTime(date.year, date.month, date.day);
    final end = DateTime(date.year, date.month, date.day, 23, 59, 59);
    final rows = await (_db.select(
      _db.macroEntries,
    )..where((row) => row.consumedAt.isBetweenValues(start, end))).get();
    return rows.map(_toMacroEntry).toList();
  }

  Future<List<MacroEntry>> getMacroEntriesForDateRange(
    DateTime start,
    DateTime end,
  ) async {
    final rows = await (_db.select(
      _db.macroEntries,
    )..where((row) => row.consumedAt.isBetweenValues(start, end))).get();
    return rows.map(_toMacroEntry).toList();
  }

  Future<DateTime?> getEarliestMacroEntryDate() async {
    final row =
        await (_db.select(_db.macroEntries)
              ..orderBy([(entry) => drift.OrderingTerm.asc(entry.consumedAt)])
              ..limit(1))
            .getSingleOrNull();
    return row?.consumedAt;
  }

  Future<List<FluidEntry>> getFluidEntriesForDate(DateTime date) async {
    final start = DateTime(date.year, date.month, date.day);
    final end = DateTime(date.year, date.month, date.day, 23, 59, 59);

    final query = _db.select(_db.fluidLogs).join([
      drift.leftOuterJoin(
        _db.nutritionLogs,
        _db.nutritionLogs.id.equalsExp(_db.fluidLogs.linkedNutritionLogId),
      ),
    ])..where(_db.fluidLogs.consumedAt.isBetweenValues(start, end));

    final rows = await query.get();
    return rows.map((row) {
      final fluidRow = row.readTable(_db.fluidLogs);
      final nutritionRow = row.readTableOrNull(_db.nutritionLogs);
      return FluidEntry(
        id: fluidRow.localId,
        name: fluidRow.name,
        quantityInMl: fluidRow.amountMl,
        timestamp: fluidRow.consumedAt,
        kcal: fluidRow.kcal,
        sugarPer100ml: fluidRow.sugarPer100ml,
        carbsPer100ml: fluidRow.carbsPer100ml,
        caffeinePer100ml: fluidRow.caffeinePer100ml,
        linkedFoodEntryId: nutritionRow?.localId,
        linkedMacroEntryId: fluidRow.linkedMacroEntryId,
      );
    }).toList();
  }

  Future<bool> hasAnyDiaryEntries() async {
    if (await (_db.select(_db.nutritionLogs)..limit(1)).getSingleOrNull() !=
        null) {
      return true;
    }
    if (await (_db.select(_db.macroEntries)..limit(1)).getSingleOrNull() !=
        null) {
      return true;
    }
    if (await (_db.select(_db.fluidLogs)..limit(1)).getSingleOrNull() != null) {
      return true;
    }
    if (await (_db.select(_db.supplementLogs)..limit(1)).getSingleOrNull() !=
        null) {
      return true;
    }
    if (await (_db.select(_db.workoutLogs)..limit(1)).getSingleOrNull() !=
        null) {
      return true;
    }
    if (await (_db.select(
          _db.healthStepSegments,
        )..limit(1)).getSingleOrNull() !=
        null) {
      return true;
    }

    try {
      final sleepRes = await _db
          .customSelect('SELECT 1 FROM sleep_raw_imports LIMIT 1')
          .getSingleOrNull();
      if (sleepRes != null) return true;
    } catch (_) {}

    try {
      final pulseRes = await _db
          .customSelect('SELECT 1 FROM pulse_hourly_aggregates LIMIT 1')
          .getSingleOrNull();
      if (pulseRes != null) return true;
    } catch (_) {}

    try {
      final weightRes = await _db
          .customSelect(
            "SELECT COUNT(*) as count FROM measurements WHERE chart_type = 'weight'",
          )
          .getSingleOrNull();
      if (weightRes != null && weightRes.read<int>('count') > 1) return true;
    } catch (_) {}

    return false;
  }

  Future<bool> hasWeightMeasurementForDate(DateTime date) async {
    final start = DateTime(date.year, date.month, date.day);
    final end = DateTime(date.year, date.month, date.day + 1);
    final query = _db.select(_db.measurements)
      ..where(
        (row) =>
            row.type.equals('weight') &
            row.date.isBiggerOrEqualValue(start) &
            row.date.isSmallerThanValue(end),
      )
      ..limit(1);
    return await query.getSingleOrNull() != null;
  }

  Future<void> updateFluidEntry(FluidEntry entry) async {
    if (entry.id == null) return;
    final old = await (_db.select(
      _db.fluidLogs,
    )..where((t) => t.localId.equals(entry.id!))).getSingleOrNull();

    String? linkedUuid;
    if (entry.linkedFoodEntryId != null) {
      final log =
          await (_db.select(_db.nutritionLogs)
                ..where((t) => t.localId.equals(entry.linkedFoodEntryId!)))
              .getSingleOrNull();
      if (log != null) {
        linkedUuid = log.id;
      }
    }

    await (_db.update(
      _db.fluidLogs,
    )..where((tbl) => tbl.localId.equals(entry.id!))).write(
      drift_db.FluidLogsCompanion(
        name: drift.Value(entry.name),
        amountMl: drift.Value(entry.quantityInMl),
        consumedAt: drift.Value(entry.timestamp),
        kcal: drift.Value(entry.kcal),
        sugarPer100ml: drift.Value(entry.sugarPer100ml),
        carbsPer100ml: drift.Value(entry.carbsPer100ml),
        caffeinePer100ml: drift.Value(entry.caffeinePer100ml),
        linkedNutritionLogId: drift.Value(linkedUuid),
        linkedMacroEntryId: drift.Value(entry.linkedMacroEntryId),
      ),
    );

    if (old != null && old.consumedAt != entry.timestamp) {
      await _supplementDbHelper.deleteCaffeineLogByFluidEntryId(old.localId);
    }
  }

  Future<void> updateFoodEntry(FoodEntry entry) async {
    if (entry.id == null) return;

    final product =
        await (_db.select(_db.products)
              ..where((tbl) => tbl.barcode.equals(entry.barcode))
              ..limit(1))
            .getSingleOrNull();

    int? archiveId = entry.archiveLocalId;

    if (archiveId == null && product != null) {
      final override =
          await (_db.select(_db.userFoodOverrides)
                ..where((tbl) => tbl.barcode.equals(entry.barcode))
                ..limit(1))
              .getSingleOrNull();

      final pName = override?.name ?? product.name;
      final pBrand = override?.brand ?? product.brand;
      final pCalories = override?.calories ?? product.calories;
      final pProtein = override?.protein ?? product.protein;
      final pCarbs = override?.carbs ?? product.carbs;
      final pFat = override?.fat ?? product.fat;
      final pSugar = override?.sugar ?? product.sugar;
      final pFiber = override?.fiber ?? product.fiber;
      final pSalt = override?.salt ?? product.salt;
      final rawCaffeine = override?.caffeine ?? product.caffeine;
      final rawCaffeineMgPer100g =
          override?.caffeineMgPer100g ?? product.caffeineMgPer100g;
      final pCaffeine = rawCaffeine ?? rawCaffeineMgPer100g;
      final pCaffeineMgPer100g = rawCaffeineMgPer100g ?? rawCaffeine;
      final pProductQuantity =
          override?.productQuantity ?? product.productQuantity;
      final pProductQuantityUnit =
          override?.productQuantityUnit ?? product.productQuantityUnit;
      final pIsFluid = override?.isFluid ?? product.isFluid;
      final pIsLiquid = override?.isLiquid ?? product.isLiquid;
      final pCategory = override?.category ?? product.category;

      final hash = drift_db.calculateProductContentHash(
        barcode: product.barcode,
        name: pName,
        brand: pBrand,
        calories: pCalories,
        protein: pProtein,
        carbs: pCarbs,
        fat: pFat,
        sugar: pSugar,
        fiber: pFiber,
        salt: pSalt,
        caffeine: pCaffeine,
        caffeineMgPer100g: pCaffeineMgPer100g,
        productQuantity: pProductQuantity,
        productQuantityUnit: pProductQuantityUnit,
        isFluid: pIsFluid,
        isLiquid: pIsLiquid,
        hadUserOverride: override != null,
      );

      final existingArchive =
          await (_db.select(_db.offProductsArchive)
                ..where((tbl) => tbl.contentHash.equals(hash))
                ..limit(1))
              .getSingleOrNull();

      if (existingArchive != null) {
        archiveId = existingArchive.localId;
      } else {
        archiveId = await _db
            .into(_db.offProductsArchive)
            .insert(
              drift_db.OffProductsArchiveCompanion.insert(
                id: drift.Value(const Uuid().v4()),
                barcode: product.barcode,
                productName: pName,
                brand: drift.Value(pBrand),
                calories: pCalories,
                protein: pProtein,
                carbs: pCarbs,
                fat: pFat,
                sugar: drift.Value(pSugar),
                fiber: drift.Value(pFiber),
                salt: drift.Value(pSalt),
                caffeine: drift.Value(pCaffeine),
                caffeineMgPer100g: drift.Value(pCaffeineMgPer100g),
                productQuantity: drift.Value(pProductQuantity),
                productQuantityUnit: drift.Value(pProductQuantityUnit),
                isFluid: drift.Value(pIsFluid),
                isLiquid: drift.Value(pIsLiquid),
                category: drift.Value(pCategory),
                contentHash: hash,
                source: product.source,
                hadUserOverride: drift.Value(override != null),
              ),
            );
      }
    }

    await (_db.update(
      _db.nutritionLogs,
    )..where((tbl) => tbl.localId.equals(entry.id!))).write(
      drift_db.NutritionLogsCompanion(
        legacyBarcode: drift.Value(entry.barcode),
        consumedAt: drift.Value(entry.timestamp),
        amount: drift.Value(entry.quantityInGrams.toDouble()),
        mealType: drift.Value(entry.mealType),
        updatedAt: drift.Value(DateTime.now()),
        archiveLocalId: drift.Value(archiveId),
      ),
    );
  }

  Future<void> insertMacroEntry(MacroEntry entry) async {
    await _db.transaction(() async {
      await _db
          .into(_db.macroEntries)
          .insert(
            drift_db.MacroEntriesCompanion.insert(
              id: drift.Value(entry.id),
              mealEntryId: drift.Value(entry.mealEntryId),
              consumedAt: entry.timestamp,
              mealType: entry.mealType,
              name: drift.Value(entry.name),
              amount: drift.Value(entry.amount),
              amountUnit: drift.Value(entry.amountUnit),
              isFluid: drift.Value(entry.isFluid),
              calories: entry.calories,
              protein: entry.protein,
              carbs: entry.carbs,
              fat: entry.fat,
              sugar: drift.Value(entry.sugar),
              fiber: drift.Value(entry.fiber),
              salt: drift.Value(entry.salt),
              caffeine: drift.Value(entry.caffeine),
              calculatedNutrient: entry.calculatedNutrient,
            ),
          );
      await _syncMacroFluid(entry);
    });
    unawaited(AppReviewService.instance.record(ReviewTrigger.nutrition));
  }

  Future<void> updateMacroEntry(MacroEntry entry) async {
    await _db.transaction(() async {
      await _db.customStatement(
        '''UPDATE health_nutrition_import_records
           SET sync_state = 'modified'
           WHERE local_macro_entry_id = ? AND sync_state = 'active' ''',
        [entry.id],
      );
      await (_db.update(
        _db.macroEntries,
      )..where((row) => row.id.equals(entry.id))).write(
        drift_db.MacroEntriesCompanion(
          consumedAt: drift.Value(entry.timestamp),
          mealEntryId: drift.Value(entry.mealEntryId),
          mealType: drift.Value(entry.mealType),
          name: drift.Value(entry.name),
          amount: drift.Value(entry.amount),
          amountUnit: drift.Value(entry.amountUnit),
          isFluid: drift.Value(entry.isFluid),
          calories: drift.Value(entry.calories),
          protein: drift.Value(entry.protein),
          carbs: drift.Value(entry.carbs),
          fat: drift.Value(entry.fat),
          sugar: drift.Value(entry.sugar),
          fiber: drift.Value(entry.fiber),
          salt: drift.Value(entry.salt),
          caffeine: drift.Value(entry.caffeine),
          calculatedNutrient: drift.Value(entry.calculatedNutrient),
          updatedAt: drift.Value(DateTime.now()),
        ),
      );
      await _syncMacroFluid(entry);
    });
  }

  Future<void> _syncMacroFluid(MacroEntry entry) async {
    final existing =
        await (_db.select(_db.fluidLogs)
              ..where((row) => row.linkedMacroEntryId.equals(entry.id)))
            .getSingleOrNull();
    if (!entry.isFluid || entry.amount == null || entry.amountUnit != 'ml') {
      if (existing != null) {
        await (_db.delete(
          _db.fluidLogs,
        )..where((row) => row.localId.equals(existing.localId))).go();
      }
      return;
    }

    final companion = drift_db.FluidLogsCompanion(
      name: drift.Value(
        entry.name?.trim().isNotEmpty == true ? entry.name!.trim() : 'Drink',
      ),
      amountMl: drift.Value(entry.amount!.round()),
      consumedAt: drift.Value(entry.timestamp),
      kcal: drift.Value(entry.totalCalories.round()),
      sugarPer100ml: drift.Value(entry.sugar),
      carbsPer100ml: drift.Value(entry.carbs),
      caffeinePer100ml: drift.Value(entry.caffeine),
      linkedMacroEntryId: drift.Value(entry.id),
    );
    if (existing == null) {
      await _db
          .into(_db.fluidLogs)
          .insert(
            drift_db.FluidLogsCompanion.insert(
              id: drift.Value(const Uuid().v4()),
              name: entry.name?.trim().isNotEmpty == true
                  ? entry.name!.trim()
                  : 'Drink',
              amountMl: entry.amount!.round(),
              consumedAt: entry.timestamp,
              kcal: drift.Value(entry.totalCalories.round()),
              sugarPer100ml: drift.Value(entry.sugar),
              carbsPer100ml: drift.Value(entry.carbs),
              caffeinePer100ml: drift.Value(entry.caffeine),
              linkedMacroEntryId: drift.Value(entry.id),
            ),
          );
    } else {
      await (_db.update(
        _db.fluidLogs,
      )..where((row) => row.localId.equals(existing.localId))).write(companion);
    }
  }

  Future<void> deleteMacroEntry(String id) async {
    await _db.transaction(() async {
      await _db.customStatement(
        '''UPDATE health_nutrition_import_records
           SET sync_state = 'deleted'
           WHERE local_macro_entry_id = ?''',
        [id],
      );
      await (_db.delete(
        _db.macroEntries,
      )..where((row) => row.id.equals(id))).go();
    });
  }

  Future<List<MacroEntry>> getAllMacroEntries() async {
    final rows = await _db.select(_db.macroEntries).get();
    return rows.map(_toMacroEntry).toList();
  }

  Future<int> insertFluidEntry(FluidEntry entry) async {
    String? linkedUuid;
    if (entry.linkedFoodEntryId != null) {
      final log =
          await (_db.select(_db.nutritionLogs)
                ..where((t) => t.localId.equals(entry.linkedFoodEntryId!)))
              .getSingleOrNull();
      if (log != null) {
        linkedUuid = log.id;
        final existingFluid =
            await (_db.select(_db.fluidLogs)
                  ..where((t) => t.linkedNutritionLogId.equals(log.id)))
                .getSingleOrNull();
        if (existingFluid != null) {
          await updateFluidEntry(entry.copyWith(id: existingFluid.localId));
          return existingFluid.localId;
        }
      }
    }

    return await _db
        .into(_db.fluidLogs)
        .insert(
          drift_db.FluidLogsCompanion.insert(
            name: entry.name,
            amountMl: entry.quantityInMl,
            consumedAt: entry.timestamp,
            kcal: drift.Value(entry.kcal),
            sugarPer100ml: drift.Value(entry.sugarPer100ml),
            carbsPer100ml: drift.Value(entry.carbsPer100ml),
            caffeinePer100ml: drift.Value(entry.caffeinePer100ml),
            linkedNutritionLogId: drift.Value(linkedUuid),
            linkedMacroEntryId: drift.Value(entry.linkedMacroEntryId),
          ),
        );
  }

  /// Inserts a nutrition log entry.
  ///
  /// [telemetrySource] records which surface the entry came from for the
  /// aggregated `daily_food_logged` event. The counter lives here rather than in
  /// [NutritionRepository] because every logging path in the app funnels through
  /// this method, while only one of them goes through the repository.
  Future<int> insertFoodEntry(
    FoodEntry entry, {
    String telemetrySource = FoodLogSource.manualSearch,
  }) async {
    final id = await _insertFoodEntry(entry, telemetrySource: telemetrySource);
    unawaited(AppReviewService.instance.record(ReviewTrigger.nutrition));
    return id;
  }

  Future<int> _insertFoodEntry(
    FoodEntry entry, {
    required String telemetrySource,
  }) async {
    unawaited(
      TelemetryService.instance.incrementFoodLogCount(
        source: FoodLogSource.sanitize(telemetrySource),
      ),
    );
    final product =
        await (_db.select(_db.products)
              ..where((tbl) => tbl.barcode.equals(entry.barcode))
              ..limit(1))
            .getSingleOrNull();

    int? archiveId = entry.archiveLocalId;

    if (archiveId == null && product != null) {
      final override =
          await (_db.select(_db.userFoodOverrides)
                ..where((tbl) => tbl.barcode.equals(entry.barcode))
                ..limit(1))
              .getSingleOrNull();

      final pName = override?.name ?? product.name;
      final pBrand = override?.brand ?? product.brand;
      final pCalories = override?.calories ?? product.calories;
      final pProtein = override?.protein ?? product.protein;
      final pCarbs = override?.carbs ?? product.carbs;
      final pFat = override?.fat ?? product.fat;
      final pSugar = override?.sugar ?? product.sugar;
      final pFiber = override?.fiber ?? product.fiber;
      final pSalt = override?.salt ?? product.salt;
      final rawCaffeine = override?.caffeine ?? product.caffeine;
      final rawCaffeineMgPer100g =
          override?.caffeineMgPer100g ?? product.caffeineMgPer100g;
      final pCaffeine = rawCaffeine ?? rawCaffeineMgPer100g;
      final pCaffeineMgPer100g = rawCaffeineMgPer100g ?? rawCaffeine;
      final pProductQuantity =
          override?.productQuantity ?? product.productQuantity;
      final pProductQuantityUnit =
          override?.productQuantityUnit ?? product.productQuantityUnit;
      final pIsFluid = override?.isFluid ?? product.isFluid;
      final pIsLiquid = override?.isLiquid ?? product.isLiquid;
      final pCategory = override?.category ?? product.category;

      final hash = drift_db.calculateProductContentHash(
        barcode: product.barcode,
        name: pName,
        brand: pBrand,
        calories: pCalories,
        protein: pProtein,
        carbs: pCarbs,
        fat: pFat,
        sugar: pSugar,
        fiber: pFiber,
        salt: pSalt,
        caffeine: pCaffeine,
        caffeineMgPer100g: pCaffeineMgPer100g,
        productQuantity: pProductQuantity,
        productQuantityUnit: pProductQuantityUnit,
        isFluid: pIsFluid,
        isLiquid: pIsLiquid,
        hadUserOverride: override != null,
      );

      final existingArchive =
          await (_db.select(_db.offProductsArchive)
                ..where((tbl) => tbl.contentHash.equals(hash))
                ..limit(1))
              .getSingleOrNull();

      if (existingArchive != null) {
        archiveId = existingArchive.localId;
      } else {
        archiveId = await _db
            .into(_db.offProductsArchive)
            .insert(
              drift_db.OffProductsArchiveCompanion.insert(
                id: drift.Value(const Uuid().v4()),
                barcode: product.barcode,
                productName: pName,
                brand: drift.Value(pBrand),
                calories: pCalories,
                protein: pProtein,
                carbs: pCarbs,
                fat: pFat,
                sugar: drift.Value(pSugar),
                fiber: drift.Value(pFiber),
                salt: drift.Value(pSalt),
                caffeine: drift.Value(pCaffeine),
                caffeineMgPer100g: drift.Value(pCaffeineMgPer100g),
                productQuantity: drift.Value(pProductQuantity),
                productQuantityUnit: drift.Value(pProductQuantityUnit),
                isFluid: drift.Value(pIsFluid),
                isLiquid: drift.Value(pIsLiquid),
                category: drift.Value(pCategory),
                contentHash: hash,
                source: product.source,
                hadUserOverride: drift.Value(override != null),
              ),
            );
      }
    }

    final companion = drift_db.NutritionLogsCompanion(
      legacyBarcode: drift.Value(entry.barcode),
      consumedAt: drift.Value(entry.timestamp),
      amount: drift.Value(entry.quantityInGrams.toDouble()),
      mealType: drift.Value(entry.mealType),
      archiveLocalId: drift.Value(archiveId),
      mealEntryId: drift.Value(entry.mealEntryId),
    );
    return await _db.into(_db.nutritionLogs).insert(companion);
  }

  Future<void> deleteFluidEntry(int id) async {
    final fluidLog = await (_db.select(
      _db.fluidLogs,
    )..where((t) => t.localId.equals(id))).getSingleOrNull();
    if (fluidLog == null) return;

    await _db.transaction(() async {
      if (fluidLog.linkedNutritionLogId != null) {
        // Nutrition references use SET NULL. Remove the derived dose first.
        await _supplementDbHelper.deleteCaffeineLogByFluidEntryId(id);
        await (_db.delete(
          _db.nutritionLogs,
        )..where((t) => t.id.equals(fluidLog.linkedNutritionLogId!))).go();
      }
      // Standalone drinks cascade only to their own supplement logs.
      await (_db.delete(
        _db.fluidLogs,
      )..where((tbl) => tbl.localId.equals(id))).go();
    });
  }

  Future<void> deleteFoodEntry(int id) async {
    final log = await (_db.select(
      _db.nutritionLogs,
    )..where((t) => t.localId.equals(id))).getSingleOrNull();
    if (log != null) {
      await (_db.delete(
        _db.fluidLogs,
      )..where((t) => t.linkedNutritionLogId.equals(log.id))).go();
      await (_db.delete(
        _db.supplementLogs,
      )..where((t) => t.sourceNutritionLogId.equals(log.id))).go();
    }

    await (_db.delete(
      _db.nutritionLogs,
    )..where((tbl) => tbl.localId.equals(id))).go();
  }

  Future<FoodEntry?> getFoodEntryByLinkedFoodId(int linkedFoodId) async {
    final row = await (_db.select(
      _db.nutritionLogs,
    )..where((tbl) => tbl.localId.equals(linkedFoodId))).getSingleOrNull();
    if (row == null) return null;
    return FoodEntry(
      id: row.localId,
      barcode: row.legacyBarcode ?? 'UNKNOWN',
      timestamp: row.consumedAt,
      quantityInGrams: row.amount.toInt(),
      mealType: row.mealType,
      updatedAt: row.updatedAt,
      archiveLocalId: row.archiveLocalId,
    );
  }

  Future<void> deleteFluidEntryByLinkedFoodId(int id) async {
    final log = await (_db.select(
      _db.nutritionLogs,
    )..where((t) => t.localId.equals(id))).getSingleOrNull();
    if (log != null) {
      await (_db.delete(
        _db.fluidLogs,
      )..where((t) => t.linkedNutritionLogId.equals(log.id))).go();
    }
  }

  Future<Map<String, int>> getRemainingMacrosForDate(DateTime date) async {
    final res = await getFoodCaloriesByDayForDateRange(date, date);
    final kcal = res.caloriesByDay.values.fold(0.0, (a, b) => a + b);

    final goals = await getGoalsForDate(date);
    final targetKcal = goals?.targetCalories ?? 2000;

    return {
      'kcal': (targetKcal - kcal).toInt().clamp(0, 99999),
      'protein': 0,
      'carbs': 0,
      'fat': 0,
    };
  }

  Future<List<FluidEntry>> getAllFluidEntries() async {
    final query = _db.select(_db.fluidLogs).join([
      drift.leftOuterJoin(
        _db.nutritionLogs,
        _db.nutritionLogs.id.equalsExp(_db.fluidLogs.linkedNutritionLogId),
      ),
    ]);
    final rows = await query.get();
    return rows.map((row) {
      final fluidRow = row.readTable(_db.fluidLogs);
      final nutritionRow = row.readTableOrNull(_db.nutritionLogs);
      return FluidEntry(
        id: fluidRow.localId,
        name: fluidRow.name,
        quantityInMl: fluidRow.amountMl,
        timestamp: fluidRow.consumedAt,
        kcal: fluidRow.kcal,
        sugarPer100ml: fluidRow.sugarPer100ml,
        carbsPer100ml: fluidRow.carbsPer100ml,
        caffeinePer100ml: fluidRow.caffeinePer100ml,
        linkedFoodEntryId: nutritionRow?.localId,
        linkedMacroEntryId: fluidRow.linkedMacroEntryId,
      );
    }).toList();
  }

  Future<List<FoodEntry>> getAllFoodEntries() async {
    final rows = await _db.select(_db.nutritionLogs).get();
    return rows
        .map(
          (row) => FoodEntry(
            id: row.localId,
            barcode: row.legacyBarcode ?? 'UNKNOWN',
            timestamp: row.consumedAt,
            quantityInGrams: row.amount.toInt(),
            mealType: row.mealType,
            updatedAt: row.updatedAt,
            archiveLocalId: row.archiveLocalId,
            // Carried so a backup keeps the link to the meal that groups this
            // item; without it a restore returns loose ingredients.
            mealEntryId: row.mealEntryId,
          ),
        )
        .toList();
  }

  Future<List<FoodEntry>> getAllFoodEntriesForBackup() async {
    final logs = await _db.select(_db.nutritionLogs).get();
    final List<FoodEntry> result = [];

    for (final log in logs) {
      String barcode =
          (log.legacyBarcode != null && log.legacyBarcode!.isNotEmpty)
          ? log.legacyBarcode!
          : 'UNKNOWN';

      if (barcode == 'UNKNOWN' && log.productId != null) {
        final productRow = await _db
            .customSelect(
              'SELECT barcode FROM products WHERE id = ?',
              variables: [drift.Variable.withString(log.productId!)],
            )
            .getSingleOrNull();
        if (productRow != null) {
          barcode = productRow.read<String>('barcode');
        }
      }

      result.add(
        FoodEntry(
          id: log.localId,
          barcode: barcode,
          timestamp: log.consumedAt,
          quantityInGrams: log.amount.toInt(),
          mealType: log.mealType,
          updatedAt: log.updatedAt,
          archiveLocalId: log.archiveLocalId,
          mealEntryId: log.mealEntryId,
        ),
      );
    }
    return result;
  }

  Future<List<FoodEntry>> getEntriesForDateRange(
    DateTime start,
    DateTime end, {
    DateTime? updatedSince,
  }) async {
    final startOfDay = start.dateOnly.add(const Duration(hours: 4));
    final endOfDay = end.dateOnly.add(
      const Duration(hours: 27, minutes: 59, seconds: 59),
    );

    final query = _db.select(_db.nutritionLogs)
      ..where((tbl) => tbl.consumedAt.isBetweenValues(startOfDay, endOfDay));

    if (updatedSince != null) {
      query.where((tbl) => tbl.updatedAt.isBiggerOrEqualValue(updatedSince));
    }

    final rows = await query.get();
    return rows
        .map(
          (row) => FoodEntry(
            id: row.localId,
            barcode: row.legacyBarcode ?? 'UNKNOWN',
            timestamp: row.consumedAt,
            quantityInGrams: row.amount.toInt(),
            mealType: row.mealType,
            updatedAt: row.updatedAt,
            archiveLocalId: row.archiveLocalId,
          ),
        )
        .toList();
  }

  Future<List<FluidEntry>> getFluidEntriesForDateRange(
    DateTime start,
    DateTime end, {
    DateTime? updatedSince,
  }) async {
    final startOfDay = start.dateOnly.add(const Duration(hours: 4));
    final endOfDay = end.dateOnly.add(
      const Duration(hours: 27, minutes: 59, seconds: 59),
    );

    final query = _db.select(_db.fluidLogs).join([
      drift.leftOuterJoin(
        _db.nutritionLogs,
        _db.nutritionLogs.id.equalsExp(_db.fluidLogs.linkedNutritionLogId),
      ),
    ])..where(_db.fluidLogs.consumedAt.isBetweenValues(startOfDay, endOfDay));

    if (updatedSince != null) {
      query.where(_db.fluidLogs.updatedAt.isBiggerOrEqualValue(updatedSince));
    }

    final rows = await query.get();
    return rows.map((row) {
      final fluidRow = row.readTable(_db.fluidLogs);
      final nutritionRow = row.readTableOrNull(_db.nutritionLogs);
      return FluidEntry(
        id: fluidRow.localId,
        name: fluidRow.name,
        quantityInMl: fluidRow.amountMl,
        timestamp: fluidRow.consumedAt,
        kcal: fluidRow.kcal,
        sugarPer100ml: fluidRow.sugarPer100ml,
        carbsPer100ml: fluidRow.carbsPer100ml,
        caffeinePer100ml: fluidRow.caffeinePer100ml,
        linkedFoodEntryId: nutritionRow?.localId,
        linkedMacroEntryId: fluidRow.linkedMacroEntryId,
      );
    }).toList();
  }

  Future<domain.Supplement?> getSupplementById(int id) async {
    final row = await (_db.select(
      _db.supplements,
    )..where((t) => t.localId.equals(id))).getSingleOrNull();
    if (row == null) return null;
    return domain.Supplement(
      id: row.localId,
      name: row.name,
      defaultDose: row.dose,
      unit: row.unit,
      dailyGoal: row.dailyGoal,
      dailyLimit: row.dailyLimit,
      notes: row.notes,
      isBuiltin: row.isBuiltin,
      isTracked: row.isTracked,
      isInOverview: row.isInOverview,
      schedule: SupplementSchedule.fromJsonString(row.schedule),
      code: row.code,
    );
  }

  Future<List<domain.Supplement>> getSupplementsForDate(DateTime date) =>
      _supplementDbHelper.getSupplementsForDate(date);

  Future<FoodCaloriesByDayResult> getFoodCaloriesByDayForDateRange(
    DateTime start,
    DateTime end, {
    Set<DateTime> excludedDays = const {},
  }) async {
    final productsByBarcode = _db.products.createAlias('products_by_barcode');

    final query = _db.select(_db.nutritionLogs).join([
      drift.leftOuterJoin(
        _db.offProductsArchive,
        _db.offProductsArchive.localId.equalsExp(
          _db.nutritionLogs.archiveLocalId,
        ),
      ),
      drift.leftOuterJoin(
        _db.products,
        _db.products.id.equalsExp(_db.nutritionLogs.productId),
      ),
      drift.leftOuterJoin(
        productsByBarcode,
        productsByBarcode.barcode.equalsExp(_db.nutritionLogs.legacyBarcode),
      ),
    ])..where(_db.nutritionLogs.consumedAt.isBetweenValues(start, end));

    final rows = await query.get();

    final Map<DateTime, double> caloriesByDay = {};
    int unresolvedCount = 0;

    for (final row in rows) {
      final log = row.readTable(_db.nutritionLogs);
      final day = log.consumedAt.dateOnly;
      if (excludedDays.contains(day)) continue;
      final archivedProduct = row.readTableOrNull(_db.offProductsArchive);
      final productByJoin = row.readTableOrNull(_db.products);
      final productByBarcode = row.readTableOrNull(productsByBarcode);

      if (archivedProduct != null) {
        final ratio = log.amount / 100.0;
        final kcal = archivedProduct.calories * ratio;
        caloriesByDay[day] = (caloriesByDay[day] ?? 0.0) + kcal;
      } else {
        final product = productByJoin ?? productByBarcode;
        if (product != null) {
          final ratio = log.amount / 100.0;
          final kcal = product.calories * ratio;
          caloriesByDay[day] = (caloriesByDay[day] ?? 0.0) + kcal;
        } else {
          unresolvedCount++;
        }
      }
    }

    final macroRows = await (_db.select(
      _db.macroEntries,
    )..where((entry) => entry.consumedAt.isBetweenValues(start, end))).get();
    for (final entry in macroRows) {
      final day = entry.consumedAt.dateOnly;
      if (excludedDays.contains(day)) continue;
      final kcal = entry.amount == null
          ? entry.calories
          : entry.calories * entry.amount! / 100;
      caloriesByDay[day] = (caloriesByDay[day] ?? 0.0) + kcal;
    }

    return FoodCaloriesByDayResult(
      caloriesByDay: caloriesByDay,
      unresolvedEntryCount: unresolvedCount,
    );
  }

  // ---------------------------------------------------------------------------
  // MealEntry Operations
  // ---------------------------------------------------------------------------

  Stream<List<MealEntry>> watchMealEntriesForDate(DateTime date) {
    final start = DateTime(date.year, date.month, date.day);
    final end = DateTime(date.year, date.month, date.day, 23, 59, 59);

    final query = _db.select(_db.mealEntries)
      ..where((tbl) => tbl.consumedAt.isBetweenValues(start, end));

    return query.watch().map((rows) {
      return rows
          .map(
            (row) => MealEntry(
              id: row.id,
              userId: row.userId,
              consumedAt: row.consumedAt,
              mealType: row.mealType,
              title: row.title,
              source: row.source,
              photoPath: row.photoPath,
              photoThumbPath: row.photoThumbPath,
              voiceTranscript: row.voiceTranscript,
              captureMeta: row.captureMeta,
              createdAt: row.createdAt,
              updatedAt: row.updatedAt,
            ),
          )
          .toList();
    });
  }

  Future<MealEntry?> getMealEntryById(String id) async {
    final row = await (_db.select(
      _db.mealEntries,
    )..where((tbl) => tbl.id.equals(id))).getSingleOrNull();
    if (row == null) return null;
    return MealEntry(
      id: row.id,
      userId: row.userId,
      consumedAt: row.consumedAt,
      mealType: row.mealType,
      title: row.title,
      source: row.source,
      photoPath: row.photoPath,
      photoThumbPath: row.photoThumbPath,
      voiceTranscript: row.voiceTranscript,
      captureMeta: row.captureMeta,
      createdAt: row.createdAt,
      updatedAt: row.updatedAt,
    );
  }

  Future<String> insertMealEntry(MealEntry entry) async {
    final now = DateTime.now();
    final companion = drift_db.MealEntriesCompanion(
      id: drift.Value(entry.id.isNotEmpty ? entry.id : const Uuid().v4()),
      userId: drift.Value(entry.userId),
      consumedAt: drift.Value(entry.consumedAt),
      mealType: drift.Value(entry.mealType),
      title: drift.Value(entry.title),
      source: drift.Value(entry.source),
      photoPath: drift.Value(entry.photoPath),
      photoThumbPath: drift.Value(entry.photoThumbPath),
      voiceTranscript: drift.Value(entry.voiceTranscript),
      captureMeta: drift.Value(entry.captureMeta),
      createdAt: drift.Value(entry.createdAt ?? now),
      updatedAt: drift.Value(entry.updatedAt ?? now),
    );
    await _db.into(_db.mealEntries).insert(companion);
    return companion.id.value;
  }

  /// Saves the parent meal and all of its food logs together, so a failed
  /// insert cannot leave a partial group in the diary.
  Future<List<int>> insertMealEntryWithFoodEntries(
    MealEntry mealEntry,
    List<FoodEntry> entries, {
    required String telemetrySource,
  }) async {
    if (entries.isEmpty) throw ArgumentError('A meal must contain food items');
    final inserted = await _db.transaction(() async {
      final mealEntryId = await insertMealEntry(mealEntry);
      final ids = <int>[];
      for (final entry in entries) {
        ids.add(
          await _insertFoodEntry(
            entry.copyWith(mealEntryId: mealEntryId),
            telemetrySource: telemetrySource,
          ),
        );
      }
      return ids;
    });
    unawaited(AppReviewService.instance.record(ReviewTrigger.nutrition));
    return inserted;
  }

  /// Persists a macro-only meal and all its ingredient snapshots atomically.
  /// This is also the shared persistence boundary for other callers that
  /// produce meal-level macro estimates.
  Future<void> insertMealEntryWithMacroEntries(
    MealEntry mealEntry,
    List<MacroEntry> entries,
  ) async {
    if (entries.isEmpty) {
      throw ArgumentError('A meal must contain macro entries');
    }
    await _db.transaction(() async {
      final mealEntryId = await insertMealEntry(mealEntry);
      for (final entry in entries) {
        final linked = entry.copyWith(mealEntryId: mealEntryId);
        await _db
            .into(_db.macroEntries)
            .insert(
              drift_db.MacroEntriesCompanion.insert(
                id: drift.Value(linked.id),
                mealEntryId: drift.Value(mealEntryId),
                consumedAt: linked.timestamp,
                mealType: linked.mealType,
                name: drift.Value(linked.name),
                amount: drift.Value(linked.amount),
                amountUnit: drift.Value(linked.amountUnit),
                isFluid: drift.Value(linked.isFluid),
                calories: linked.calories,
                protein: linked.protein,
                carbs: linked.carbs,
                fat: linked.fat,
                sugar: drift.Value(linked.sugar),
                fiber: drift.Value(linked.fiber),
                salt: drift.Value(linked.salt),
                caffeine: drift.Value(linked.caffeine),
                calculatedNutrient: linked.calculatedNutrient,
              ),
            );
        await _syncMacroFluid(linked);
      }
    });
    unawaited(AppReviewService.instance.record(ReviewTrigger.nutrition));
  }

  Future<void> updateMealEntry(MealEntry entry) async {
    final companion = drift_db.MealEntriesCompanion(
      userId: drift.Value(entry.userId),
      consumedAt: drift.Value(entry.consumedAt),
      mealType: drift.Value(entry.mealType),
      title: drift.Value(entry.title),
      source: drift.Value(entry.source),
      photoPath: drift.Value(entry.photoPath),
      photoThumbPath: drift.Value(entry.photoThumbPath),
      voiceTranscript: drift.Value(entry.voiceTranscript),
      captureMeta: drift.Value(entry.captureMeta),
      updatedAt: drift.Value(DateTime.now()),
    );
    await (_db.update(
      _db.mealEntries,
    )..where((tbl) => tbl.id.equals(entry.id))).write(companion);
  }

  /// Moves a logged meal — and everything hanging off it — to [newConsumedAt].
  ///
  /// There is no day column anywhere in this schema: every diary query buckets
  /// rows by their own timestamp (`consumedAt BETWEEN startOfDay AND
  /// 23:59:59`). So rewriting only `mealEntries.consumedAt` would move the meal
  /// *card* to the new day while its calories stayed behind on the old one —
  /// both days would then read wrong, one short and one over. The nutrition
  /// logs linked by [mealEntryId] have to move with it, and so do the fluid row
  /// a logged drink carries (it feeds the day's hydration total) and the
  /// supplement rows keyed to those logs (caffeine).
  ///
  /// Rows are shifted by the same delta rather than pinned to [newConsumedAt],
  /// so an item logged ten minutes after the meal stays ten minutes after it.
  ///
  /// Everything happens in one transaction: a half-applied move would split a
  /// meal across two days, which is worse than not moving it at all.
  Future<void> moveMealEntryTo(
    String mealEntryId,
    DateTime newConsumedAt,
  ) async {
    await _db.transaction(() async {
      final mealRow = await (_db.select(
        _db.mealEntries,
      )..where((tbl) => tbl.id.equals(mealEntryId))).getSingleOrNull();
      if (mealRow == null) return;

      final delta = newConsumedAt.difference(mealRow.consumedAt);
      if (delta == Duration.zero) return;

      final now = DateTime.now();

      await (_db.update(
        _db.mealEntries,
      )..where((tbl) => tbl.id.equals(mealEntryId))).write(
        drift_db.MealEntriesCompanion(
          consumedAt: drift.Value(newConsumedAt),
          updatedAt: drift.Value(now),
        ),
      );

      final logs = await (_db.select(
        _db.nutritionLogs,
      )..where((tbl) => tbl.mealEntryId.equals(mealEntryId))).get();

      for (final log in logs) {
        final shifted = log.consumedAt.add(delta);

        await (_db.update(
          _db.nutritionLogs,
        )..where((tbl) => tbl.localId.equals(log.localId))).write(
          drift_db.NutritionLogsCompanion(
            consumedAt: drift.Value(shifted),
            updatedAt: drift.Value(now),
          ),
        );

        await (_db.update(
          _db.fluidLogs,
        )..where((tbl) => tbl.linkedNutritionLogId.equals(log.id))).write(
          drift_db.FluidLogsCompanion(
            consumedAt: drift.Value(shifted),
            updatedAt: drift.Value(now),
          ),
        );

        final supplementRows = await (_db.select(
          _db.supplementLogs,
        )..where((tbl) => tbl.sourceNutritionLogId.equals(log.id))).get();
        for (final supplementRow in supplementRows) {
          await (_db.update(
            _db.supplementLogs,
          )..where((tbl) => tbl.localId.equals(supplementRow.localId))).write(
            drift_db.SupplementLogsCompanion(
              takenAt: drift.Value(supplementRow.takenAt.add(delta)),
              updatedAt: drift.Value(now),
            ),
          );
        }
      }

      final macroRows = await (_db.select(
        _db.macroEntries,
      )..where((row) => row.mealEntryId.equals(mealEntryId))).get();
      for (final row in macroRows) {
        await (_db.update(
          _db.macroEntries,
        )..where((macro) => macro.id.equals(row.id))).write(
          drift_db.MacroEntriesCompanion(
            consumedAt: drift.Value(row.consumedAt.add(delta)),
            updatedAt: drift.Value(now),
          ),
        );
        if (row.isFluid) {
          await (_db.update(
            _db.fluidLogs,
          )..where((fluid) => fluid.linkedMacroEntryId.equals(row.id))).write(
            drift_db.FluidLogsCompanion(
              consumedAt: drift.Value(row.consumedAt.add(delta)),
            ),
          );
        }
      }
    });
  }

  Future<void> deleteMealEntry(
    String id, {
    required bool deleteFoodLogs,
  }) async {
    final macroRows = await (_db.select(
      _db.macroEntries,
    )..where((row) => row.mealEntryId.equals(id))).get();
    if (deleteFoodLogs) {
      final logs = await (_db.select(
        _db.nutritionLogs,
      )..where((t) => t.mealEntryId.equals(id))).get();
      for (final log in logs) {
        await deleteFoodEntry(log.localId);
      }
      for (final row in macroRows) {
        await deleteMacroEntry(row.id);
      }
    } else {
      // Unlink entries from meal entry so they remain in diary as individual items
      await (_db.update(
        _db.nutritionLogs,
      )..where((t) => t.mealEntryId.equals(id))).write(
        const drift_db.NutritionLogsCompanion(mealEntryId: drift.Value(null)),
      );
      await (_db.update(
        _db.macroEntries,
      )..where((row) => row.mealEntryId.equals(id))).write(
        const drift_db.MacroEntriesCompanion(mealEntryId: drift.Value(null)),
      );
    }
    // The photo belongs to the meal entry, so it goes with it — otherwise the
    // files accumulate forever with nothing referencing them.
    final entry = await (_db.select(
      _db.mealEntries,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
    if (entry != null) {
      final meta = MealCaptureMeta.tryParse(entry.captureMeta);
      await MealPhotoStore.instance.delete(
        photoPath: entry.photoPath,
        thumbPath: entry.photoThumbPath,
        extraPaths: meta?.extraPhotoPaths ?? const [],
      );
    }

    await (_db.delete(_db.mealEntries)..where((t) => t.id.equals(id))).go();
  }
}
