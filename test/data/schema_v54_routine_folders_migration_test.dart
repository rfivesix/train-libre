import 'dart:io';

import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:train_libre/data/drift_database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'schema 54 creates routine_folders, adds routine folder columns on v53 upgrade, and reconciles idempotently',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'schema_v54_routine_folders_test_',
      );
      addTearDown(() async {
        if (await directory.exists()) await directory.delete(recursive: true);
      });
      final file = File(p.join(directory.path, 'v53.sqlite'));

      var database = AppDatabase(NativeDatabase(file));
      await database.customSelect('SELECT 1').get();

      // Seed a routine before simulating a v53 database.
      await database
          .into(database.routines)
          .insert(RoutinesCompanion(name: const drift.Value('Push A')));

      // Simulate v53 schema by removing v54 additions and downgrading user_version.
      await database.customStatement('PRAGMA foreign_keys = OFF');
      await database.customStatement('ALTER TABLE routines DROP COLUMN folder_id');
      await database.customStatement('ALTER TABLE routines DROP COLUMN sort_order');
      await database.customStatement('DROP TABLE IF EXISTS routine_folders');
      await database.customStatement('PRAGMA user_version = 53');
      await database.close();

      // Re-open on v54 to trigger onUpgrade (53 -> 54).
      database = AppDatabase(NativeDatabase(file));
      await database.customSelect('SELECT 1').get();

      final tables = await database
          .customSelect("SELECT name FROM sqlite_master WHERE type = 'table'")
          .get();
      final tableNames = tables.map((row) => row.read<String>('name')).toSet();
      final routineColumns = await database
          .customSelect('PRAGMA table_info(routines)')
          .get();
      final routineColumnNames = routineColumns
          .map((row) => row.read<String>('name'))
          .toSet();
      final migratedRows = await database.select(database.routines).get();

      expect(database.schemaVersion, 54);
      expect(tableNames, contains('routine_folders'));
      expect(routineColumnNames, containsAll(['folder_id', 'sort_order']));
      expect(migratedRows.length, 1);
      expect(migratedRows.single.name, 'Push A');
      expect(migratedRows.single.folderId, isNull);
      expect(migratedRows.single.sortOrder, isNull);

      // Subsequent reconcileSchema call should find nothing to repair.
      expect(await database.reconcileSchema(), isEmpty);
      await database.close();
    },
  );
}
