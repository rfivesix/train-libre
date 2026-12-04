import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:train_libre/data/drift_database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('schema 52 upgrades and installs curated import cleanup', () async {
    final directory = await Directory.systemTemp.createTemp(
      'curated_migration_',
    );
    addTearDown(() => directory.delete(recursive: true));
    final file = File(p.join(directory.path, 'database.sqlite'));
    var database = AppDatabase(NativeDatabase(file));
    await database.customSelect('SELECT 1').get();
    await database.customStatement('DROP TRIGGER curated_import_plan_deleted');
    await database.customStatement(
      'DROP TRIGGER curated_import_routine_deleted',
    );
    await database.customStatement('DROP TABLE curated_template_imports');
    await database.customStatement('PRAGMA user_version = 52');
    await database.close();

    database = AppDatabase(NativeDatabase(file));
    await database.customSelect('SELECT 1').get();
    final names = await database
        .customSelect(
          "SELECT name FROM sqlite_master WHERE name LIKE 'curated_%'",
        )
        .get();
    expect(
      names.map((row) => row.read<String>('name')),
      containsAll([
        'curated_template_imports',
        'curated_import_plan_deleted',
        'curated_import_routine_deleted',
      ]),
    );
    await database.close();
  });
}
