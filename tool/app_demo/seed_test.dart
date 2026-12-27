@TestOn('vm')
library;

import 'dart:io';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart' as sqflite;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:train_libre/core/infrastructure/basis_data_manager.dart';
import 'package:train_libre/data/database_helper.dart';
import 'package:train_libre/data/drift_database.dart';
import 'package:train_libre/features/settings/presentation/developer_lab/statistics_sample_data_seeder.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('Build clean web demo from bundled catalogs only', () async {
    sqfliteFfiInit();
    sqflite.databaseFactory = databaseFactoryFfi;
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({});
    final date = DateTime(2026,6,1,20,15);
    expect(date.timeZoneOffset,Duration.zero,reason:'Run with TZ=UTC');
    final file = File('build/app_demo/seed.sqlite');
    file.parent.createSync(recursive:true);
    if(file.existsSync()) file.deleteSync();
    final db = AppDatabase(NativeDatabase(file));
    DatabaseHelper.setDriftDb(db);
    addTearDown(db.close);
    // ignore: invalid_use_of_visible_for_testing_member
    await BasisDataManager.instance.importExerciseCatalogFromFileForTesting(File('assets/db/train_libre_training.db').absolute.path);
    await StatisticsSampleDataSeeder.seedAll(demoDate:date);
    expect((await db.customSelect('select count(*) as n from sleep_nightly_analyses').getSingle()).read<int>('n'),30);
  },timeout:const Timeout(Duration(minutes:3)));
}
