import 'package:drift/drift.dart';

import '../../../data/database_helper.dart';
import '../../../data/drift_database.dart';

/// Local access to wellbeing events shared by the diary and its history.
class WellbeingRepository {
  WellbeingRepository([AppDatabase? database])
    : _database = database ?? DatabaseHelper.instance.dbInstance;

  final AppDatabase _database;

  Stream<List<WellbeingEntry>> watchAll() {
    return (_database.select(_database.wellbeingEntries)
          ..where((entry) => entry.deletedAt.isNull())
          ..orderBy([(entry) => OrderingTerm.desc(entry.occurredAt)]))
        .watch();
  }

  Stream<List<WellbeingEntry>> watchActive() {
    return (_database.select(_database.wellbeingEntries)
          ..where(
            (entry) => entry.deletedAt.isNull() & entry.status.equals('active'),
          )
          ..orderBy([(entry) => OrderingTerm.desc(entry.occurredAt)]))
        .watch();
  }

  Stream<List<WellbeingEntry>> watchDay(DateTime date) {
    final start = DateTime(date.year, date.month, date.day);
    final end = DateTime(date.year, date.month, date.day + 1);
    return (_database.select(_database.wellbeingEntries)
          ..where(
            (entry) =>
                entry.deletedAt.isNull() &
                entry.occurredAt.isBiggerOrEqualValue(start) &
                entry.occurredAt.isSmallerThanValue(end),
          )
          ..orderBy([(entry) => OrderingTerm.desc(entry.occurredAt)]))
        .watch();
  }

  Future<bool> save(WellbeingEntriesCompanion entry) async {
    return _database.transaction(() async {
      if (!await _sleepDayAvailable(entry)) return false;
      if (entry.id.present) {
        final current =
            await (_database.select(_database.wellbeingEntries)..where(
                  (row) =>
                      row.id.equals(entry.id.value) & row.deletedAt.isNull(),
                ))
                .getSingleOrNull();
        if (current == null) return false;
        return await (_database.update(
              _database.wellbeingEntries,
            )..where((row) => row.id.equals(entry.id.value))).write(
              entry.copyWith(
                updatedAt: Value(_nextRevision(current.updatedAt)),
              ),
            ) ==
            1;
      }
      await _database.into(_database.wellbeingEntries).insert(entry);
      return true;
    });
  }

  Future<bool> updateIfUnchanged(
    WellbeingEntriesCompanion entry,
    DateTime expectedUpdatedAt, {
    required String? expectedStatus,
  }) async {
    if (!entry.id.present) return false;
    return _database.transaction(() async {
      if (!await _sleepDayAvailable(entry)) return false;
      final changedAt = _nextRevision(expectedUpdatedAt);
      final count =
          await (_database.update(_database.wellbeingEntries)..where(
                (row) =>
                    row.id.equals(entry.id.value) &
                    row.updatedAt.equals(expectedUpdatedAt) &
                    (expectedStatus == null
                        ? row.status.isNull()
                        : row.status.equals(expectedStatus)) &
                    row.deletedAt.isNull(),
              ))
              .write(entry.copyWith(updatedAt: Value(changedAt)));
      return count == 1;
    });
  }

  Future<bool> _sleepDayAvailable(WellbeingEntriesCompanion entry) async {
    if (!entry.kind.present ||
        entry.kind.value != 'sleep' ||
        !entry.occurredAt.present) {
      return true;
    }
    final date = entry.occurredAt.value;
    final start = DateTime(date.year, date.month, date.day);
    final end = DateTime(date.year, date.month, date.day + 1);
    final query = _database.select(_database.wellbeingEntries)
      ..where(
        (row) =>
            row.kind.equals('sleep') &
            row.deletedAt.isNull() &
            row.occurredAt.isBiggerOrEqualValue(start) &
            row.occurredAt.isSmallerThanValue(end),
      );
    if (entry.id.present) {
      query.where((row) => row.id.isNotValue(entry.id.value));
    }
    return (await query.get()).isEmpty;
  }

  Future<void> delete(String id) async {
    await (_database.delete(
      _database.wellbeingEntries,
    )..where((entry) => entry.id.equals(id))).go();
  }

  Future<bool> deleteIfUnchanged(
    String id,
    DateTime expectedUpdatedAt, {
    required String? expectedStatus,
  }) async {
    final count =
        await (_database.delete(_database.wellbeingEntries)..where(
              (entry) =>
                  entry.id.equals(id) &
                  entry.updatedAt.equals(expectedUpdatedAt) &
                  (expectedStatus == null
                      ? entry.status.isNull()
                      : entry.status.equals(expectedStatus)) &
                  entry.deletedAt.isNull(),
            ))
            .go();
    return count == 1;
  }

  // Drift stores these timestamps in whole seconds. A strictly increasing
  // value prevents an earlier editor from matching after a rapid finish/undo.
  DateTime _nextRevision(DateTime previous) {
    final now = DateTime.now();
    final minimum = previous.add(const Duration(seconds: 1));
    return now.isAfter(minimum) ? now : minimum;
  }

  /// Returns the revision identifying this finish, or null if it failed.
  Future<DateTime?> finish(String id, DateTime endedAt) async {
    return _database.transaction(() async {
      final current =
          await (_database.select(_database.wellbeingEntries)..where(
                (entry) =>
                    entry.id.equals(id) &
                    entry.status.equals('active') &
                    entry.occurredAt.isSmallerOrEqualValue(endedAt) &
                    entry.deletedAt.isNull(),
              ))
              .getSingleOrNull();
      if (current == null) return null;
      final revision = _nextRevision(current.updatedAt);
      final count =
          await (_database.update(_database.wellbeingEntries)..where(
                (entry) =>
                    entry.id.equals(id) &
                    entry.status.equals('active') &
                    entry.updatedAt.equals(current.updatedAt) &
                    entry.deletedAt.isNull(),
              ))
              .write(
                WellbeingEntriesCompanion(
                  status: const Value('ended'),
                  endedAt: Value(endedAt),
                  endPrecision: const Value('exact'),
                  updatedAt: Value(revision),
                ),
              );
      return count == 1 ? revision : null;
    });
  }

  Future<bool> undoFinish(
    String id,
    DateTime endedAt,
    DateTime revision,
  ) async {
    final count =
        await (_database.update(_database.wellbeingEntries)..where(
              (entry) =>
                  entry.id.equals(id) &
                  entry.status.equals('ended') &
                  entry.endedAt.equals(endedAt) &
                  entry.updatedAt.equals(revision) &
                  entry.endPrecision.equals('exact') &
                  entry.deletedAt.isNull(),
            ))
            .write(
              WellbeingEntriesCompanion(
                status: const Value('active'),
                endedAt: const Value(null),
                endPrecision: const Value(null),
                updatedAt: Value(_nextRevision(revision)),
              ),
            );
    return count == 1;
  }
}
