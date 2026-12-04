import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:train_libre/core/infrastructure/backup_manager.dart';
import 'package:train_libre/core/media/app_media_store.dart';
import 'package:train_libre/data/database_helper.dart';
import 'package:train_libre/data/drift_database.dart';
import 'package:train_libre/features/diary/data/sources/product_local_data_source.dart';
import 'package:train_libre/features/workout/data/sources/workout_local_data_source.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Routine folders persistence & backup', () {
    late AppDatabase db;
    late WorkoutLocalDataSource dataSource;

    setUp(() async {
      db = AppDatabase(NativeDatabase.memory());
      dataSource = WorkoutLocalDataSource.forTesting(db);
    });

    tearDown(() async {
      await db.close();
    });

    test('createRoutineFolder orders newest first and rejects empty/duplicate names', () async {
      final first = await dataSource.createRoutineFolder('Push Pull');
      final second = await dataSource.createRoutineFolder('  Upper Lower  ');

      expect(second.name, 'Upper Lower');
      final folders = await dataSource.getAllRoutineFolders();
      expect(folders.map((f) => f.name).toList(), ['Upper Lower', 'Push Pull']);

      await expectLater(
        () => dataSource.createRoutineFolder('   '),
        throwsArgumentError,
      );
      await expectLater(
        () => dataSource.createRoutineFolder('push pull'),
        throwsArgumentError,
      );
      expect(first.uuid, isNotEmpty);
    });

    test('renameRoutineFolder allows same-folder case change and rejects collisions', () async {
      final f1 = await dataSource.createRoutineFolder('Alpha');
      await dataSource.createRoutineFolder('Beta');

      await dataSource.renameRoutineFolder(f1.uuid, 'ALPHA');
      var folders = await dataSource.getAllRoutineFolders();
      expect(folders.firstWhere((f) => f.uuid == f1.uuid).name, 'ALPHA');

      await expectLater(
        () => dataSource.renameRoutineFolder(f1.uuid, 'beta'),
        throwsArgumentError,
      );
      await expectLater(
        () => dataSource.renameRoutineFolder(f1.uuid, '  '),
        throwsArgumentError,
      );
    });

    test('moveRoutineToFolder reorders within/across folders and densifies sortOrder', () async {
      final folderA = await dataSource.createRoutineFolder('Folder A');
      final folderB = await dataSource.createRoutineFolder('Folder B');

      final r1 = await dataSource.createRoutine('R1');
      final r2 = await dataSource.createRoutine('R2');
      final r3 = await dataSource.createRoutine('R3', folderId: folderA.uuid);
      expect(r3.folderId, folderA.uuid);

      await dataSource.moveRoutineToFolder(
        routineId: r1.id!,
        targetFolderId: folderA.uuid,
        targetIndex: 0,
      );
      await dataSource.moveRoutineToFolder(
        routineId: r2.id!,
        targetFolderId: folderB.uuid,
        targetIndex: 0,
      );

      final detailed = await dataSource.watchAllRoutinesWithDetails().first;
      final folderARoutines =
          detailed.where((r) => r.folderId == folderA.uuid).toList();
      final folderBRoutines =
          detailed.where((r) => r.folderId == folderB.uuid).toList();

      expect(folderARoutines.map((r) => r.name).toList(), ['R1', 'R3']);
      expect(folderARoutines.map((r) => r.sortOrder).toList(), [0, 1]);
      expect(folderBRoutines.map((r) => r.name).toList(), ['R2']);

      // Move R1 from Folder A to Folder B at index 0 -> Folder A re-densifies R3 to 0.
      await dataSource.moveRoutineToFolder(
        routineId: r1.id!,
        targetFolderId: folderB.uuid,
        targetIndex: 0,
      );

      final updated = await dataSource.watchAllRoutinesWithDetails().first;
      final updatedA =
          updated.where((r) => r.folderId == folderA.uuid).toList();
      final updatedB =
          updated.where((r) => r.folderId == folderB.uuid).toList();

      expect(updatedA.map((r) => r.name).toList(), ['R3']);
      expect(updatedA.map((r) => r.sortOrder).toList(), [0]);
      expect(updatedB.map((r) => r.name).toList(), ['R1', 'R2']);
      expect(updatedB.map((r) => r.sortOrder).toList(), [0, 1]);
    });

    test('createRoutine places new routine at top even with manual sortOrder and duplicateRoutine keeps folder', () async {
      final folder = await dataSource.createRoutineFolder('Strength');
      final r1 = await dataSource.createRoutine('Squat', folderId: folder.uuid);
      final r2 = await dataSource.createRoutine('Bench', folderId: folder.uuid);

      // Establish manual order: Squat (0), Bench (1).
      await dataSource.moveRoutineToFolder(
        routineId: r1.id!,
        targetFolderId: folder.uuid,
        targetIndex: 0,
      );

      // New routine in the same folder should be inserted at the top.
      final r3 = await dataSource.createRoutine(
        'Deadlift',
        folderId: folder.uuid,
      );
      expect(r3.folderId, folder.uuid);
      expect(r3.sortOrder, lessThan(0));

      final list = (await dataSource.watchAllRoutinesWithDetails().first)
          .where((r) => r.folderId == folder.uuid)
          .toList();
      expect(list.first.name, 'Deadlift');
      expect(list.map((r) => r.name).toList(), ['Deadlift', 'Squat', 'Bench']);

      // Duplicating Bench keeps it in the same folder and places it on top.
      await dataSource.duplicateRoutine(r2.id!);
      final afterDup = (await dataSource.watchAllRoutinesWithDetails().first)
          .where((r) => r.folderId == folder.uuid)
          .toList();
      expect(afterDup.first.name, 'Bench (Kopie)');
      expect(afterDup.first.folderId, folder.uuid);
    });

    test('deleteRoutineFolder moves its routines to My Routines and deletes the folder', () async {
      final folder = await dataSource.createRoutineFolder('Temp');
      final inFolder1 =
          await dataSource.createRoutine('InFolder1', folderId: folder.uuid);
      final inFolder2 =
          await dataSource.createRoutine('InFolder2', folderId: folder.uuid);
      final myRoutine = await dataSource.createRoutine('ExistingMy');

      // Give My Routines an explicit manual order first.
      await dataSource.moveRoutineToFolder(
        routineId: myRoutine.id!,
        targetFolderId: null,
        targetIndex: 0,
      );
      await dataSource.moveRoutineToFolder(
        routineId: inFolder1.id!,
        targetFolderId: folder.uuid,
        targetIndex: 0,
      );
      await dataSource.moveRoutineToFolder(
        routineId: inFolder2.id!,
        targetFolderId: folder.uuid,
        targetIndex: 1,
      );

      await dataSource.deleteRoutineFolder(folder.uuid);

      final folders = await dataSource.getAllRoutineFolders();
      expect(folders, isEmpty);

      final routines = await dataSource.watchAllRoutinesWithDetails().first;
      expect(routines.every((r) => r.folderId == null), isTrue);
      expect(
        routines.map((r) => r.name).toList(),
        ['ExistingMy', 'InFolder1', 'InFolder2'],
      );
    });

    test('backup and restore preserves routine folders and routine folder assignments', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final tempSupportDir = await Directory.systemTemp.createTemp(
        'routine_folder_backup_test_',
      );
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            (call) async => tempSupportDir.path,
          );
      addTearDown(() async {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(
              const MethodChannel('plugins.flutter.io/path_provider'),
              null,
            );
        AppMediaStore.instance.resetForTesting();
        if (await tempSupportDir.exists()) {
          await tempSupportDir.delete(recursive: true);
        }
      });

      AppMediaStore.instance.resetForTesting();
      final dbHelper = DatabaseHelper.forTesting(db);
      DatabaseHelper.setDriftDb(db);
      final productDb = ProductLocalDataSource.forTesting(db);
      final backupManager = BackupManager(
        userDb: dbHelper,
        workoutDb: dataSource,
        productDb: productDb,
      );

      final folder = await dataSource.createRoutineFolder('Hypertrophy');
      final rInFolder =
          await dataSource.createRoutine('Upper A', folderId: folder.uuid);
      final rInMy = await dataSource.createRoutine('Full Body');
      await dataSource.moveRoutineToFolder(
        routineId: rInFolder.id!,
        targetFolderId: folder.uuid,
        targetIndex: 0,
      );
      await dataSource.moveRoutineToFolder(
        routineId: rInMy.id!,
        targetFolderId: null,
        targetIndex: 0,
      );

      final payload = await backupManager.generateBackupPayloadForTesting();
      expect(payload['routine_folders'], isA<List>());
      expect((payload['routine_folders'] as List).length, 1);

      // Wipe and restore.
      await dataSource.clearAllWorkoutData();
      expect(await dataSource.getAllRoutineFolders(), isEmpty);
      expect(await dataSource.getAllRoutines(), isEmpty);

      final ok = await backupManager.importBackupPayloadForTesting(payload);
      expect(ok, isTrue);

      final restoredFolders = await dataSource.getAllRoutineFolders();
      final restoredRoutines =
          await dataSource.watchAllRoutinesWithDetails().first;
      expect(restoredFolders.length, 1);
      expect(restoredFolders.single.name, 'Hypertrophy');
      expect(
        restoredRoutines.firstWhere((r) => r.name == 'Upper A').folderId,
        restoredFolders.single.uuid,
      );
      expect(
        restoredRoutines.firstWhere((r) => r.name == 'Full Body').folderId,
        isNull,
      );
    });
  });
}
