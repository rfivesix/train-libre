import 'dart:io';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:train_libre/data/drift_database.dart';
import 'package:train_libre/features/diary/data/wellbeing_repository.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'migration from version 50 preserves data and creates wellbeing table',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'wellbeing_migration',
      );
      addTearDown(() => directory.delete(recursive: true));
      final file = File('${directory.path}/db.sqlite');
      final previous = AppDatabase(NativeDatabase(file));
      final date = DateTime(2026, 11, 26, 10);
      await previous
          .into(previous.nutritionLogs)
          .insert(NutritionLogsCompanion.insert(consumedAt: date, amount: 100));
      await previous.customStatement('DROP TABLE wellbeing_entries');
      await previous.customStatement('PRAGMA user_version = 50');
      await previous.close();

      final migrated = AppDatabase(NativeDatabase(file));
      addTearDown(migrated.close);
      final repo = WellbeingRepository(migrated);
      final indexes = await migrated
          .customSelect(
            "SELECT name FROM sqlite_master WHERE type = 'index' AND name = 'idx_wellbeing_occurred_at'",
          )
          .get();
      expect(indexes, hasLength(1));
      expect(await migrated.select(migrated.nutritionLogs).get(), hasLength(1));
      expect(
        await repo.save(
          WellbeingEntriesCompanion.insert(
            kind: 'complaint',
            symptom: const Value('bloating'),
            occurredAt: date,
            timePrecision: 'exact',
            status: const Value('active'),
          ),
        ),
        isTrue,
      );
      expect(await repo.watchActive().first, hasLength(1));
    },
  );

  test(
    'active episodes can finish and undo while stale edits are rejected',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = WellbeingRepository(db);
      final start = DateTime(2026, 11, 26, 10);
      await repo.save(
        WellbeingEntriesCompanion.insert(
          kind: 'complaint',
          symptom: const Value('custom symptom'),
          occurredAt: start,
          timePrecision: 'approx',
          status: const Value('active'),
        ),
      );
      final original = (await repo.watchAll().first).single;
      final end = DateTime(2026, 11, 27, 10);
      final revision = await repo.finish(original.id, end);
      expect(revision, isNotNull);
      expect(await repo.finish(original.id, end), isNull);
      expect(
        await repo.updateIfUnchanged(
          WellbeingEntriesCompanion(
            id: Value(original.id),
            note: const Value('stale'),
          ),
          original.updatedAt,
          expectedStatus: original.status,
        ),
        isFalse,
      );
      expect(await repo.undoFinish(original.id, end, revision!), isTrue);
      expect(await repo.undoFinish(original.id, end, revision), isFalse);
      expect((await repo.watchActive().first).single.symptom, 'custom symptom');
    },
  );

  test(
    'finish and undo advance revisions even within the same second',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final repo = WellbeingRepository(db);
      final now = DateTime.now();
      await repo.save(
        WellbeingEntriesCompanion.insert(
          kind: 'complaint',
          symptom: const Value('nausea'),
          occurredAt: now.subtract(const Duration(hours: 1)),
          timePrecision: 'exact',
          status: const Value('active'),
        ),
      );
      final original = (await repo.watchAll().first).single;
      final revision = await repo.finish(original.id, now);
      expect(revision, isNotNull);
      expect(await repo.undoFinish(original.id, now, revision!), isTrue);
      final restored = (await repo.watchAll().first).single;
      expect(restored.updatedAt.isAfter(original.updatedAt), isTrue);
      expect(
        await repo.updateIfUnchanged(
          WellbeingEntriesCompanion(
            id: Value(original.id),
            note: const Value('stale'),
          ),
          original.updatedAt,
          expectedStatus: original.status,
        ),
        isFalse,
      );
      expect(
        await repo.deleteIfUnchanged(
          original.id,
          original.updatedAt,
          expectedStatus: original.status,
        ),
        isFalse,
      );

      final secondRevision = await repo.finish(original.id, now);
      expect(secondRevision, isNotNull);
      final ended = (await repo.watchAll().first).single;
      expect(
        await repo.updateIfUnchanged(
          WellbeingEntriesCompanion(
            id: Value(original.id),
            note: const Value('edited'),
          ),
          ended.updatedAt,
          expectedStatus: ended.status,
        ),
        isTrue,
      );
      expect(await repo.undoFinish(original.id, now, secondRevision!), isFalse);
      expect((await repo.watchAll().first).single.note, 'edited');
    },
  );

  test('sleep entries are unique by local day including edits', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = WellbeingRepository(db);
    final firstDay = DateTime(2026, 11, 26);
    final secondDay = DateTime(2026, 11, 27);
    WellbeingEntriesCompanion sleep(DateTime day) =>
        WellbeingEntriesCompanion.insert(
          kind: 'sleep',
          occurredAt: day,
          timePrecision: 'day',
          value: const Value(3),
        );
    expect(await repo.save(sleep(firstDay)), isTrue);
    expect(await repo.save(sleep(firstDay)), isFalse);
    expect(await repo.save(sleep(secondDay)), isTrue);
    final second = (await repo.watchDay(secondDay).first).single;
    expect(
      await repo.updateIfUnchanged(
        WellbeingEntriesCompanion(
          id: Value(second.id),
          kind: const Value('sleep'),
          occurredAt: Value(firstDay),
        ),
        second.updatedAt,
        expectedStatus: second.status,
      ),
      isFalse,
    );
    expect(await repo.watchAll().first, hasLength(2));
  });
}
