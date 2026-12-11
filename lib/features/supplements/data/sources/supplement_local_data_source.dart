import '../../domain/models/supplement_schedule.dart';

import 'dart:async';

import 'package:drift/drift.dart' as drift;

import '../../../../services/telemetry/telemetry_service.dart';
import '../../../../data/drift_database.dart' as db;
import '../../../../data/database_helper.dart';
import '../../domain/models/supplement.dart';
import '../../domain/models/supplement_log.dart';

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

  Future<List<SupplementLog>> getSupplementLogsForDate(DateTime date) async {
    final start = DateTime(date.year, date.month, date.day),
        end = DateTime(date.year, date.month, date.day, 23, 59, 59);
    final query = dbInstance.select(dbInstance.supplementLogs).join([
      drift.innerJoin(
        dbInstance.supplements,
        dbInstance.supplements.id.equalsExp(
          dbInstance.supplementLogs.supplementId,
        ),
      ),
      drift.leftOuterJoin(
        dbInstance.nutritionLogs,
        dbInstance.nutritionLogs.id.equalsExp(
          dbInstance.supplementLogs.sourceNutritionLogId,
        ),
      ),
      drift.leftOuterJoin(
        dbInstance.fluidLogs,
        dbInstance.fluidLogs.linkedNutritionLogId.equalsExp(
          dbInstance.supplementLogs.sourceNutritionLogId,
        ),
      ),
    ])..where(dbInstance.supplementLogs.takenAt.isBetweenValues(start, end));

    final rows = await query.get();
    return rows.map((row) {
      final log = row.readTable(dbInstance.supplementLogs);
      final s = row.readTable(dbInstance.supplements);
      final n = row.readTableOrNull(dbInstance.nutritionLogs);
      final f = row.readTableOrNull(dbInstance.fluidLogs);
      return SupplementLog(
        id: log.localId,
        supplementId: s.localId,
        dose: log.amount,
        unit: log.unit ?? s.unit,
        timestamp: log.takenAt,
        sourceFoodEntryId: n?.localId,
        sourceFluidEntryId: f?.localId,
      );
    }).toList();
  }

  Stream<List<SupplementLog>> watchSupplementLogsForDate(DateTime date) {
    final start = DateTime(date.year, date.month, date.day),
        end = DateTime(date.year, date.month, date.day, 23, 59, 59);
    final query = dbInstance.select(dbInstance.supplementLogs).join([
      drift.innerJoin(
        dbInstance.supplements,
        dbInstance.supplements.id.equalsExp(
          dbInstance.supplementLogs.supplementId,
        ),
      ),
      drift.leftOuterJoin(
        dbInstance.nutritionLogs,
        dbInstance.nutritionLogs.id.equalsExp(
          dbInstance.supplementLogs.sourceNutritionLogId,
        ),
      ),
      drift.leftOuterJoin(
        dbInstance.fluidLogs,
        dbInstance.fluidLogs.linkedNutritionLogId.equalsExp(
          dbInstance.supplementLogs.sourceNutritionLogId,
        ),
      ),
    ])..where(dbInstance.supplementLogs.takenAt.isBetweenValues(start, end));

    return query.watch().map((rows) {
      return rows.map((row) {
        final log = row.readTable(dbInstance.supplementLogs);
        final s = row.readTable(dbInstance.supplements);
        final n = row.readTableOrNull(dbInstance.nutritionLogs);
        final f = row.readTableOrNull(dbInstance.fluidLogs);
        return SupplementLog(
          id: log.localId,
          supplementId: s.localId,
          dose: log.amount,
          unit: log.unit ?? s.unit,
          timestamp: log.takenAt,
          sourceFoodEntryId: n?.localId,
          sourceFluidEntryId: f?.localId,
        );
      }).toList();
    });
  }

  Future<List<Supplement>> getSupplementsForDate(DateTime date) async {
    final end = DateTime(date.year, date.month, date.day, 23, 59, 59);

    final query = dbInstance.select(dbInstance.supplements).join([
      drift.leftOuterJoin(
        dbInstance.supplementSettingsHistory,
        dbInstance.supplementSettingsHistory.supplementId.equalsExp(
          dbInstance.supplements.id,
        ),
      ),
    ]);

    final rows = await query.get();
    final Map<String, Supplement> latestMap = {};
    final Map<String, DateTime?> latestDateMap = {};

    for (final row in rows) {
      final s = row.readTable(dbInstance.supplements);
      final h = row.readTableOrNull(dbInstance.supplementSettingsHistory);

      final currentBestDate = latestDateMap[s.id];

      if (h == null) {
        if (!latestMap.containsKey(s.id)) {
          latestMap[s.id] = Supplement(
            id: s.localId,
            name: s.name,
            defaultDose: s.dose,
            unit: s.unit,
            dailyGoal: s.dailyGoal,
            dailyLimit: s.dailyLimit,
            notes: s.notes,
            isBuiltin: s.isBuiltin,
            isTracked: s.isTracked && s.isInOverview,
            isInOverview: s.isInOverview,
            schedule: SupplementSchedule.fromJsonString(s.schedule),
            code: s.code,
          );
        }
      } else if (h.createdAt.isBefore(end) ||
          h.createdAt.isAtSameMomentAs(end)) {
        if (currentBestDate == null || h.createdAt.isAfter(currentBestDate)) {
          latestDateMap[s.id] = h.createdAt;
          latestMap[s.id] = Supplement(
            id: s.localId,
            name: s.name,
            defaultDose: h.dose,
            unit: h.unit ?? s.unit,
            dailyGoal: h.dailyGoal,
            dailyLimit: h.dailyLimit,
            code: s.code,
            notes: s.notes,
            isBuiltin: s.isBuiltin,
            isTracked: h.isTracked && h.isInOverview,
            isInOverview: h.isInOverview,
            schedule: SupplementSchedule.fromJsonString(h.schedule),
          );
        }
      } else {
        if (!latestMap.containsKey(s.id)) {
          latestMap[s.id] = Supplement(
            id: s.localId,
            name: s.name,
            defaultDose: s.dose,
            unit: s.unit,
            dailyGoal: s.dailyGoal,
            dailyLimit: s.dailyLimit,
            notes: s.notes,
            isBuiltin: s.isBuiltin,
            isTracked: s.isTracked && s.isInOverview,
            isInOverview: s.isInOverview,
            schedule: SupplementSchedule.fromJsonString(s.schedule),
            code: s.code,
          );
        }
      }
    }
    return latestMap.values.map((s) => s.forDate(date)).toList();
  }

  Stream<List<Supplement>> watchSupplementsForDate(DateTime date) {
    final end = DateTime(date.year, date.month, date.day, 23, 59, 59);

    final query = dbInstance.select(dbInstance.supplements).join([
      drift.leftOuterJoin(
        dbInstance.supplementSettingsHistory,
        dbInstance.supplementSettingsHistory.supplementId.equalsExp(
          dbInstance.supplements.id,
        ),
      ),
    ]);

    return query.watch().map((rows) {
      final Map<String, Supplement> latestMap = {};
      final Map<String, DateTime?> latestDateMap = {};

      for (final row in rows) {
        final s = row.readTable(dbInstance.supplements);
        final h = row.readTableOrNull(dbInstance.supplementSettingsHistory);

        final currentBestDate = latestDateMap[s.id];

        if (h == null) {
          if (!latestMap.containsKey(s.id)) {
            latestMap[s.id] = Supplement(
              id: s.localId,
              name: s.name,
              defaultDose: s.dose,
              unit: s.unit,
              dailyGoal: s.dailyGoal,
              dailyLimit: s.dailyLimit,
              notes: s.notes,
              isBuiltin: s.isBuiltin,
              isTracked: s.isTracked && s.isInOverview,
              isInOverview: s.isInOverview,
              schedule: SupplementSchedule.fromJsonString(s.schedule),
              code: s.code,
            );
          }
        } else if (h.createdAt.isBefore(end) ||
            h.createdAt.isAtSameMomentAs(end)) {
          if (currentBestDate == null || h.createdAt.isAfter(currentBestDate)) {
            latestDateMap[s.id] = h.createdAt;
            latestMap[s.id] = Supplement(
              id: s.localId,
              name: s.name,
              defaultDose: h.dose,
              unit: h.unit ?? s.unit,
              dailyGoal: h.dailyGoal,
              dailyLimit: h.dailyLimit,
              code: s.code,
              notes: s.notes,
              isBuiltin: s.isBuiltin,
              isTracked: h.isTracked && h.isInOverview,
              isInOverview: h.isInOverview,
              schedule: SupplementSchedule.fromJsonString(h.schedule),
            );
          }
        } else {
          if (!latestMap.containsKey(s.id)) {
            latestMap[s.id] = Supplement(
              id: s.localId,
              name: s.name,
              defaultDose: s.dose,
              unit: s.unit,
              dailyGoal: s.dailyGoal,
              dailyLimit: s.dailyLimit,
              notes: s.notes,
              isBuiltin: s.isBuiltin,
              isTracked: s.isTracked && s.isInOverview,
              isInOverview: s.isInOverview,
              schedule: SupplementSchedule.fromJsonString(s.schedule),
              code: s.code,
            );
          }
        }
      }
      return latestMap.values.map((s) => s.forDate(date)).toList();
    });
  }

  Future<void> logSupplement({
    required int supplementId,
    required double dose,
    DateTime? takenAt,
    String? sourceNutritionLogId,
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
      if (fluidRow != null && fluidRow.linkedNutritionLogId != null) {
        sourceNutritionLogUuid = fluidRow.linkedNutritionLogId;
      }
    }

    await logSupplement(
      supplementId: log.supplementId,
      dose: log.dose,
      unit: log.unit,
      takenAt: log.timestamp,
      sourceNutritionLogId: sourceNutritionLogUuid,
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
        )..where((tbl) => tbl.takenAt.equals(fluidLog.consumedAt))).go();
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

  Future<List<SupplementLog>> getAllSupplementLogsForBackup() async {
    final query = dbInstance.select(dbInstance.supplementLogs).join([
      drift.innerJoin(
        dbInstance.supplements,
        dbInstance.supplements.id.equalsExp(
          dbInstance.supplementLogs.supplementId,
        ),
      ),
    ]);
    final rows = await query.get();
    return rows.map((row) {
      final log = row.readTable(dbInstance.supplementLogs);
      final s = row.readTable(dbInstance.supplements);
      return SupplementLog(
        id: log.localId,
        supplementId: s.localId,
        dose: log.amount,
        unit: log.unit ?? s.unit,
        timestamp: log.takenAt,
      );
    }).toList();
  }
}
