import 'dart:async';

import 'package:drift/drift.dart' as drift;

import '../../../../services/telemetry/telemetry_service.dart';
import '../../../../data/drift_database.dart' as db;
import '../../../../data/database_helper.dart';
import '../../domain/models/supplement.dart';
import '../../domain/models/supplement_log.dart';
import '../../domain/models/supplement_schedule.dart';

class SupplementLocalDataSource {
  final db.AppDatabase _dbInstance;
  SupplementLocalDataSource(this._dbInstance);
  db.AppDatabase get dbInstance => _dbInstance;
  static SupplementLocalDataSource get instance =>
      DatabaseHelper.instance.supplementLocalDataSource;

  Future<List<Supplement>> getAllSupplements() async {
    final rows = await dbInstance.select(dbInstance.supplements).get();
    return rows
        .map(
          (row) => Supplement(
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
          ),
        )
        .toList();
  }

  Stream<List<Supplement>> watchAllSupplements() {
    return dbInstance.select(dbInstance.supplements).watch().map((rows) {
      return rows
          .map(
            (row) => Supplement(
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
            ),
          )
          .toList();
    });
  }

  Future<int> insertSupplement(Supplement s) async {
    return await dbInstance
        .into(dbInstance.supplements)
        .insert(
          db.SupplementsCompanion.insert(
            name: s.name,
            dose: s.defaultDose,
            unit: s.unit,
            dailyGoal: drift.Value(s.dailyGoal),
            dailyLimit: drift.Value(s.dailyLimit),
            notes: drift.Value(s.notes),
            isBuiltin: drift.Value(s.isBuiltin),
            isTracked: drift.Value(s.isTracked),
            isInOverview: drift.Value(s.isInOverview),
            schedule: drift.Value(s.schedule.toJsonString()),
            code: drift.Value(s.code),
            createdAt: drift.Value(DateTime.now()),
            updatedAt: drift.Value(DateTime.now()),
          ),
        );
  }

  Future<void> updateSupplement(Supplement s) async {
    if (s.id == null) return;
    await dbInstance.transaction(() async {
      final existing = await (dbInstance.select(
        dbInstance.supplements,
      )..where((tbl) => tbl.localId.equals(s.id!))).getSingleOrNull();
      if (existing == null) return;
      final history = await (dbInstance.select(
        dbInstance.supplementSettingsHistory,
      )..where((tbl) => tbl.supplementId.equals(existing.id))).get();
      if (history.isEmpty) {
        await dbInstance
            .into(dbInstance.supplementSettingsHistory)
            .insert(
              db.SupplementSettingsHistoryCompanion.insert(
                supplementId: existing.id,
                dose: existing.dose,
                unit: drift.Value(existing.unit),
                isTracked: drift.Value(existing.isTracked),
                isInOverview: drift.Value(existing.isInOverview),
                dailyGoal: drift.Value(existing.dailyGoal),
                dailyLimit: drift.Value(existing.dailyLimit),
                schedule: drift.Value(existing.schedule),
                createdAt: drift.Value(DateTime.fromMillisecondsSinceEpoch(0)),
              ),
            );
      }
      await (dbInstance.update(
        dbInstance.supplements,
      )..where((tbl) => tbl.localId.equals(s.id!))).write(
        db.SupplementsCompanion(
          name: drift.Value(s.name),
          dose: drift.Value(s.defaultDose),
          unit: drift.Value(s.unit),
          dailyGoal: drift.Value(s.dailyGoal),
          dailyLimit: drift.Value(s.dailyLimit),
          notes: drift.Value(s.notes),
          isBuiltin: drift.Value(s.isBuiltin),
          isTracked: drift.Value(s.isTracked),
          isInOverview: drift.Value(s.isInOverview),
          schedule: drift.Value(s.schedule.toJsonString()),
          code: drift.Value(s.code),
          updatedAt: drift.Value(DateTime.now()),
        ),
      );
      await dbInstance
          .into(dbInstance.supplementSettingsHistory)
          .insert(
            db.SupplementSettingsHistoryCompanion.insert(
              supplementId: existing.id,
              dose: s.defaultDose,
              unit: drift.Value(s.unit),
              isTracked: drift.Value(s.isTracked),
              isInOverview: drift.Value(s.isInOverview),
              dailyGoal: drift.Value(s.dailyGoal),
              dailyLimit: drift.Value(s.dailyLimit),
              schedule: drift.Value(s.schedule.toJsonString()),
              createdAt: drift.Value(DateTime.now()),
            ),
          );
    });
  }

  Future<void> deleteSupplement(int id) async {
    await (dbInstance.delete(
      dbInstance.supplements,
    )..where((tbl) => tbl.localId.equals(id))).go();
  }

  Future<List<SupplementLog>> getSupplementLogsForDate(DateTime date) =>
      _logs(date).get();

  Stream<List<SupplementLog>> watchSupplementLogsForDate(DateTime date) =>
      _logs(date).watch();

  Future<List<SupplementLog>> getAllSupplementLogsForBackup() => _logs().get();

  drift.Selectable<SupplementLog> _logs([DateTime? date]) {
    final logs = dbInstance.supplementLogs;
    final supplements = dbInstance.supplements;
    final nutrition = dbInstance.nutritionLogs;
    final fluids = dbInstance.fluidLogs;
    final query = dbInstance.select(logs).join([
      drift.innerJoin(supplements, supplements.id.equalsExp(logs.supplementId)),
      drift.leftOuterJoin(
        nutrition,
        nutrition.id.equalsExp(logs.sourceNutritionLogId),
      ),
      // A food can have several linked fluids. Join only the actual source
      // so each dose occurs exactly once in totals and backups.
      drift.leftOuterJoin(fluids, fluids.id.equalsExp(logs.sourceFluidLogId)),
    ]);
    if (date != null) {
      query.where(
        logs.takenAt.isBiggerOrEqualValue(
              DateTime(date.year, date.month, date.day),
            ) &
            logs.takenAt.isSmallerThanValue(
              DateTime(date.year, date.month, date.day + 1),
            ),
      );
    }
    return query.map((row) {
      final log = row.readTable(logs);
      final supplement = row.readTable(supplements);
      return SupplementLog(
        id: log.localId,
        supplementId: supplement.localId,
        dose: log.amount,
        unit: log.unit ?? supplement.unit,
        timestamp: log.takenAt,
        sourceFoodEntryId: row.readTableOrNull(nutrition)?.localId,
        sourceFluidEntryId: row.readTableOrNull(fluids)?.localId,
      );
    });
  }

  Future<List<Supplement>> getSupplementsForDate(DateTime date) =>
      _supplementsForDate(date).get();

  Stream<List<Supplement>> watchSupplementsForDate(DateTime date) =>
      _supplementsForDate(date).watch();

  drift.Selectable<Supplement> _supplementsForDate(DateTime date) {
    final nextDay = DateTime(date.year, date.month, date.day + 1);
    final supplements = dbInstance.supplements;
    final history = dbInstance.supplementSettingsHistory;
    // Drift stores timestamps in seconds. Break ties by insertion order.
    final latest = dbInstance.selectOnly(history)
      ..addColumns([history.localId])
      ..where(
        history.supplementId.equalsExp(supplements.id) &
            history.createdAt.isSmallerThanValue(nextDay),
      )
      ..orderBy([
        drift.OrderingTerm.desc(history.createdAt),
        drift.OrderingTerm.desc(history.localId),
      ])
      ..limit(1);
    return dbInstance
        .select(supplements)
        .join([
          drift.leftOuterJoin(
            history,
            history.localId.equalsExp(drift.subqueryExpression<int>(latest)),
          ),
        ])
        .map((row) {
          final s = row.readTable(supplements);
          final h = row.readTableOrNull(history);
          final visible = h?.isInOverview ?? s.isInOverview;
          return Supplement(
            id: s.localId,
            name: s.name,
            defaultDose: h?.dose ?? s.dose,
            unit: h?.unit ?? s.unit,
            dailyGoal: h == null ? s.dailyGoal : h.dailyGoal,
            dailyLimit: h == null ? s.dailyLimit : h.dailyLimit,
            code: s.code,
            notes: s.notes,
            isBuiltin: s.isBuiltin,
            isTracked: (h?.isTracked ?? s.isTracked) && visible,
            isInOverview: visible,
            schedule: SupplementSchedule.fromJsonString(
              h == null ? s.schedule : h.schedule,
            ),
          ).forDate(date);
        });
  }

  Future<void> logSupplement({
    required int supplementId,
    required double dose,
    DateTime? takenAt,
    String? sourceNutritionLogId,
    String? sourceFluidLogId,
    String? unit,
  }) async {
    final s = await (dbInstance.select(
      dbInstance.supplements,
    )..where((tbl) => tbl.localId.equals(supplementId))).getSingleOrNull();
    if (s != null) {
      await dbInstance
          .into(dbInstance.supplementLogs)
          .insert(
            db.SupplementLogsCompanion.insert(
              supplementId: s.id,
              amount: dose,
              unit: drift.Value(unit ?? s.unit),
              takenAt: takenAt ?? DateTime.now(),
              sourceNutritionLogId: drift.Value(sourceNutritionLogId),
              sourceFluidLogId: drift.Value(sourceFluidLogId),
            ),
          );
    }
  }

  Future<void> insertSupplementLog(SupplementLog log) async {
    unawaited(
      TelemetryService.instance.trackFeatureUsed(
        featureKey: FeatureKey.supplementLogged,
      ),
    );
    String? sourceNutritionLogUuid;
    String? sourceFluidLogUuid;
    if (log.sourceFoodEntryId != null) {
      final nutritionRow =
          await (dbInstance.select(dbInstance.nutritionLogs)
                ..where((tbl) => tbl.localId.equals(log.sourceFoodEntryId!)))
              .getSingleOrNull();
      if (nutritionRow != null) {
        sourceNutritionLogUuid = nutritionRow.id;
      }
    } else if (log.sourceFluidEntryId != null) {
      final fluidRow =
          await (dbInstance.select(dbInstance.fluidLogs)
                ..where((tbl) => tbl.localId.equals(log.sourceFluidEntryId!)))
              .getSingleOrNull();
      sourceNutritionLogUuid = fluidRow?.linkedNutritionLogId;
      if (sourceNutritionLogUuid == null) sourceFluidLogUuid = fluidRow?.id;
    }

    await logSupplement(
      supplementId: log.supplementId,
      dose: log.dose,
      unit: log.unit,
      takenAt: log.timestamp,
      sourceNutritionLogId: sourceNutritionLogUuid,
      sourceFluidLogId: sourceFluidLogUuid,
    );
  }

  Future<void> deleteCaffeineLogByFoodEntryId(int foodEntryId) async {
    final log = await (dbInstance.select(
      dbInstance.nutritionLogs,
    )..where((tbl) => tbl.localId.equals(foodEntryId))).getSingleOrNull();
    if (log != null) {
      await (dbInstance.delete(
        dbInstance.supplementLogs,
      )..where((tbl) => tbl.sourceNutritionLogId.equals(log.id))).go();
    }
  }

  Future<void> deleteCaffeineLogByFluidEntryId(int fluidEntryId) async {
    final fluidLog = await (dbInstance.select(
      dbInstance.fluidLogs,
    )..where((tbl) => tbl.localId.equals(fluidEntryId))).getSingleOrNull();
    if (fluidLog != null) {
      if (fluidLog.linkedNutritionLogId != null) {
        await (dbInstance.delete(dbInstance.supplementLogs)..where(
              (tbl) => tbl.sourceNutritionLogId.equals(
                fluidLog.linkedNutritionLogId!,
              ),
            ))
            .go();
      } else {
        await (dbInstance.delete(
          dbInstance.supplementLogs,
        )..where((tbl) => tbl.sourceFluidLogId.equals(fluidLog.id))).go();
      }
    }
  }

  Future<void> updateSupplementLog(db.SupplementLogsCompanion entry) async {
    final id = entry.localId.value;
    await (dbInstance.update(
      dbInstance.supplementLogs,
    )..where((tbl) => tbl.localId.equals(id))).write(entry);
  }

  Future<void> deleteSupplementLog(int logId) async {
    await (dbInstance.delete(
      dbInstance.supplementLogs,
    )..where((tbl) => tbl.localId.equals(logId))).go();
  }

  /// Makes sure the built-in supplements exist and carry their canonical code.
  ///
  /// Deliberately per-code rather than "seed once if the table is empty": a
  /// user who created a single supplement of their own would otherwise never
  /// receive the caffeine row, and everything that logs caffeine looks that
  /// row up by code. Rows seeded before the `code` column existed are
  /// back-filled instead of duplicated — `code` is unique, and their dose,
  /// goal and limit may have been edited by the user.
  Future<void> ensureStandardSupplements() async {
    final rows = await dbInstance.select(dbInstance.supplements).get();
    final now = DateTime.now();

    Future<void> ensure({
      required String code,
      required bool Function(String? code, String name) matches,
      required String name,
      required double dose,
      required String unit,
    }) async {
      if (rows.any((r) => r.code == code)) return;

      db.Supplement? legacy;
      for (final r in rows) {
        if (r.code == null && matches(r.code, r.name)) {
          legacy = r;
          break;
        }
      }

      if (legacy != null) {
        await (dbInstance.update(
          dbInstance.supplements,
        )..where((tbl) => tbl.localId.equals(legacy!.localId))).write(
          db.SupplementsCompanion(
            code: drift.Value(code),
            updatedAt: drift.Value(now),
          ),
        );
        return;
      }

      await dbInstance
          .into(dbInstance.supplements)
          .insert(
            db.SupplementsCompanion.insert(
              name: name,
              dose: dose,
              unit: unit,
              code: drift.Value(code),
              createdAt: drift.Value(now),
              updatedAt: drift.Value(now),
            ),
          );
    }

    await ensure(
      code: Supplement.creatineCode,
      matches: (code, name) =>
          Supplement.matchesCreatine(code: code, name: name),
      name: 'Creatine',
      dose: 5.0,
      unit: 'g',
    );
    await ensure(
      code: Supplement.caffeineCode,
      matches: (code, name) =>
          Supplement.matchesCaffeine(code: code, name: name),
      name: 'Caffeine',
      dose: 100.0,
      unit: 'mg',
    );
  }
}
