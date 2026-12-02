import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:train_libre/data/drift_database.dart';
import 'package:train_libre/data/food_search_index.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'schema 52 adds Swedish catalog columns and upgrades food search index',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'schema_v51_swedish_catalog_test_',
      );
      addTearDown(() async {
        if (await directory.exists()) await directory.delete(recursive: true);
      });
      final file = File(p.join(directory.path, 'v51.sqlite'));

      var database = AppDatabase(NativeDatabase(file));
      await database.customSelect('SELECT 1').get();
      await database.customStatement('PRAGMA foreign_keys = OFF');
      await database.customStatement(
        'DROP TRIGGER IF EXISTS food_search_override_delete_v2',
      );
      await database.customStatement(
        'DROP TRIGGER IF EXISTS food_search_override_update_v2',
      );
      await database.customStatement(
        'DROP TRIGGER IF EXISTS food_search_override_insert_v2',
      );
      await database.customStatement(
        'DROP TRIGGER IF EXISTS food_search_delete_v2',
      );
      await database.customStatement(
        'DROP TRIGGER IF EXISTS food_search_update_v2',
      );
      await database.customStatement(
        'DROP TRIGGER IF EXISTS food_search_insert_v2',
      );
      await database.customStatement(
        'DROP VIEW IF EXISTS food_search_content_v2',
      );
      await database.customStatement(
        'DROP TABLE IF EXISTS ${FoodSearchIndex.products}',
      );
      await database.customStatement(
        'CREATE VIRTUAL TABLE food_search_v1 USING fts5(name, brand, compact)',
      );
      await database.customStatement('ALTER TABLE products DROP COLUMN name_sv');
      await database.customStatement(
        'ALTER TABLE products DROP COLUMN category_sv',
      );
      await database.customStatement(
        'ALTER TABLE food_categories DROP COLUMN name_sv',
      );
      await database.customStatement('PRAGMA user_version = 51');
      await database.close();

      database = AppDatabase(NativeDatabase(file));
      await database.customSelect('SELECT 1').get();
      final productColumns = await database
          .customSelect('PRAGMA table_info(products)')
          .get();
      final categoryColumns = await database
          .customSelect('PRAGMA table_info(food_categories)')
          .get();
      final tables = await database
          .customSelect("SELECT name FROM sqlite_master WHERE type = 'table'")
          .get();
      final tableNames = tables.map((row) => row.read<String>('name')).toSet();

      expect(database.schemaVersion, 52);
      expect(
        productColumns.map((row) => row.read<String>('name')),
        containsAll(['name_sv', 'category_sv']),
      );
      expect(
        categoryColumns.map((row) => row.read<String>('name')),
        contains('name_sv'),
      );
      expect(tableNames, contains(FoodSearchIndex.products));
      expect(tableNames, isNot(contains('food_search_v1')));
      await database.close();
    },
  );
}
