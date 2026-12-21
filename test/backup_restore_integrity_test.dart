import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:train_libre/core/infrastructure/backup_manager.dart';
import 'package:train_libre/core/infrastructure/backup_preferences.dart';
import 'package:train_libre/core/media/app_media_store.dart';
import 'package:train_libre/data/database_helper.dart';
import 'package:train_libre/data/drift_database.dart'
    show
        AppDatabase,
        ProductsCompanion,
        ExercisesCompanion,
        WorkoutLogsCompanion,
        WellbeingEntriesCompanion;
import 'package:train_libre/features/diary/data/meal_photo_store.dart';
import 'package:train_libre/features/diary/data/sources/product_local_data_source.dart';
import 'package:train_libre/features/diary/data/wellbeing_repository.dart';
import 'package:train_libre/features/diary/domain/models/fluid_entry.dart';
import 'package:train_libre/features/diary/domain/models/food_entry.dart';
import 'package:train_libre/features/diary/domain/models/meal_entry.dart';
import 'package:train_libre/features/profile/data/goal_repository_impl.dart';
import 'package:train_libre/features/profile/domain/models/goal_model.dart';
import 'package:train_libre/features/profile/domain/models/measurement.dart';
import 'package:train_libre/features/profile/domain/models/measurement_session.dart';
import 'package:train_libre/features/supplements/domain/models/supplement.dart';
import 'package:train_libre/features/supplements/domain/models/supplement_log.dart';
import 'package:train_libre/features/workout/data/manual_training_plan_repository.dart';
import 'package:train_libre/features/workout/data/sources/workout_local_data_source.dart';
import 'package:train_libre/features/workout/data/workout_photo_store.dart';
import 'package:train_libre/features/workout/domain/models/manual_training_plan.dart';
import 'package:train_libre/features/workout/domain/models/set_log.dart';
import 'package:train_libre/features/workout/domain/models/workout_log.dart';
import 'package:train_libre/services/ai_service.dart';
import 'package:train_libre/services/local_app_data_reset_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Backup/restore integrity', () {
    late AppDatabase db;
    late DatabaseHelper dbHelper;
    late WorkoutLocalDataSource workoutDb;
    late ProductLocalDataSource productDb;
    late BackupManager backupManager;
    late Directory tempSupportDir;

    setUp(() async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      tempSupportDir = await Directory.systemTemp.createTemp(
        'backup_restore_test',
      );
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            (call) async => tempSupportDir.path,
          );
      AppMediaStore.instance.resetForTesting();
      db = AppDatabase(NativeDatabase.memory());
      dbHelper = DatabaseHelper.forTesting(db);
      DatabaseHelper.setDriftDb(db);
      workoutDb = WorkoutLocalDataSource.forTesting(db);
      productDb = ProductLocalDataSource.forTesting(db);
      backupManager = BackupManager(
        userDb: dbHelper,
        workoutDb: workoutDb,
        productDb: productDb,
      );
    });

    tearDown(() async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            null,
          );
      AppMediaStore.instance.resetForTesting();
      if (await tempSupportDir.exists()) {
        await tempSupportDir.delete(recursive: true);
      }
      await db.close();
    });

    test('reset with private records', () async {
      await db.customStatement(
        "INSERT INTO meal_entries(id,consumed_at,meal_type,title,source,voice_transcript) VALUES ('m',1,'Lunch','Meal','aiVoice','private')",
      );
      await db.customStatement(
        "INSERT INTO exercises(id,is_custom) VALUES ('a',0)",
      );
      await db.customStatement(
        "INSERT INTO pinned_exercise_notes(id,exercise_id,notes) VALUES ('p','a','private')",
      );
      await db.customStatement(
        "CREATE TABLE system_preferences (key TEXT PRIMARY KEY, value TEXT)",
      );
      await db.customStatement(
        "INSERT INTO system_preferences VALUES ('unit_system','s:imperial')",
      );
      await db.customStatement(
        "INSERT INTO assistant_conversations VALUES ('a','title','1','1')",
      );
      await db.customStatement(
        "INSERT INTO assistant_messages(id,conversation_id,role,content,created_at,status) VALUES ('m','a','user','example','1','ok')",
      );
      await db.customStatement(
        "INSERT INTO assistant_message_attachments(id,message_id,file_path,mime_type,created_at) VALUES ('p','m','fake.png','image/png','1')",
      );
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('unit_system', 'imperial');
      FlutterSecureStorage.setMockInitialValues({
        for (final key in AiService.allStorageKeys) key: 'test',
      });
      final privateFiles = [
        'profile_image.jpg',
        'media/meals/meal.jpg',
        'media/workouts/photo.jpg',
        'media/assistant_chats/chat.jpg',
        'meal_photos/old.jpg',
        'assistant_attachments/old.jpg',
        'ai_analysis/scaled.jpg',
        'backups/icloud_backup.zip',
        'nutrition_history.csv',
      ].map((name) => File(p.join(tempSupportDir.path, name))).toList();
      for (final file in privateFiles) {
        await file.create(recursive: true);
      }
      final savedBackup = File(
        p.join(tempSupportDir.path, 'backups', 'saved.zip'),
      );
      await savedBackup.create();
      var cancelled = false;
      await LocalAppDataResetService(
        databaseHelper: dbHelper,
        workoutDatabaseHelper: workoutDb,
        cancelNotifications: () async {
          cancelled = true;
        },
      ).deleteAllLocalAppData();
      expect(cancelled, isTrue);
      expect(prefs.getKeys(), isEmpty);
      expect(await AiService.deviceOnlySecureStorage.readAll(), isEmpty);
      for (final file in privateFiles) {
        expect(file.existsSync(), isFalse, reason: file.path);
      }
      expect(savedBackup.existsSync(), isTrue);
      expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
      final remaining = <String, int>{};
      for (final name in [
        'meal_entries',
        'pinned_exercise_notes',
        'assistant_message_attachments',
        'system_preferences',
        'assistant_messages',
      ]) {
        if ((await db
                .customSelect(
                  "SELECT name FROM sqlite_master WHERE type='table' AND name='$name'",
                )
                .get())
            .isEmpty) {
          continue;
        }
        final n =
            (await db
                    .customSelect('SELECT COUNT(*) AS n FROM $name')
                    .getSingle())
                .read<int>('n');
        if (n > 0) remaining[name] = n;
      }
      expect(remaining, isEmpty);
    });
    test('restore clears stale translations and retains catalog translations', () async {
      final payload = await backupManager.generateBackupPayloadForTesting();
      await db.customStatement('PRAGMA foreign_keys = OFF');
      await db.customStatement(
        "INSERT INTO exercises(id,is_custom) VALUES ('catalog',0),('custom',1)",
      );
      await db.customStatement('''
        INSERT INTO exercise_translations(id,exercise_id,language_code,name)
        VALUES ('1','catalog','de','A'),('2','custom','de','B'),('3','missing','de','C')
      ''');
      await db.customStatement('PRAGMA foreign_keys = ON');

      expect(
        await backupManager.importBackupPayloadForTesting(payload),
        isTrue,
      );
      final translations = await db
          .customSelect('SELECT exercise_id FROM exercise_translations')
          .get();
      expect(translations.single.read<String>('exercise_id'), 'catalog');
      expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
    });

    test('legacy restore removes attachments without a message', () async {
      final payload = await backupManager.generateBackupPayloadForTesting();
      payload.remove('assistant_conversations');
      await db.customStatement('PRAGMA foreign_keys = OFF');
      await db.customStatement('''
        INSERT INTO assistant_message_attachments(id,message_id,file_path,mime_type,created_at)
        VALUES ('a','missing','a.jpg','image/jpeg','2026-01-01')
      ''');
      await db.customStatement('PRAGMA foreign_keys = ON');
      expect(
        await backupManager.importBackupPayloadForTesting(payload),
        isTrue,
      );
      expect(await db.customSelect('PRAGMA foreign_key_check').get(), isEmpty);
    });

    test('only encrypted backups request a password', () async {
      final file = File(p.join(tempSupportDir.path, 'backup.json'));
      var prompts = 0;
      Future<bool> restore() => backupManager.importFullBackupAuto(
        file.path,
        onPassphraseRequired: () => prompts++,
      );
      await file.writeAsString('invalid JSON');
      expect(await restore(), isFalse);
      expect(prompts, 0);
      await file.writeAsString(jsonEncode({'enc': 'encrypted'}));
      expect(await restore(), isFalse);
      expect(prompts, 1);
    });

    test('restore different backup with workout notes on device', () async {
      final payload = await backupManager.generateBackupPayloadForTesting();
      await db.customStatement(
        "INSERT INTO workout_logs (id,start_time,status) VALUES ('a',1,'completed')",
      );
      await db.customStatement(
        "INSERT INTO workout_exercise_logs(id, workout_log_id, exercise_block, notes) VALUES ('p','a',1,'private')",
      );
      expect(
        await backupManager.importBackupPayloadForTesting(payload),
        isTrue,
      );
      expect(
        (await db.customSelect("PRAGMA foreign_key_check").get()).map(
          (e) => e.data,
        ),
        isEmpty,
      );
    });
    test('backup preference transfer', () async {
      final p = await SharedPreferences.getInstance();
      await p.setBool('telemetry_opt_in', true);
      await p.setBool('is_icloud_sync_enabled', true);
      final payload = await backupManager.generateBackupPayloadForTesting();
      final exported = payload['userPreferences'] as Map<String, dynamic>;
      expect(exported.keys, isNot(contains('telemetry_opt_in')));
      expect(exported.keys, isNot(contains('is_icloud_sync_enabled')));
      // Older backup versions did carry these keys.
      exported.addAll({
        'telemetry_opt_in': true,
        'is_icloud_sync_enabled': true,
        'telemetry_persistent_device_id': 'old-device',
      });
      await p.setBool('telemetry_opt_in', false);
      await p.setBool('is_icloud_sync_enabled', false);
      expect(
        await backupManager.importBackupPayloadForTesting(payload),
        isTrue,
      );
      expect(p.getString('telemetry_persistent_device_id'), isNull);
      expect(p.getBool(BackupPreferences.pendingTelemetryChoice), isTrue);
      expect(
        [
          p.getBool('telemetry_opt_in'),
          p.getBool('is_icloud_sync_enabled') ?? false,
        ],
        [false, false],
      );
    });
    test('custom food backup', () async {
      await db.customStatement(
        "INSERT INTO products(id, barcode, name,name_sv, calories,protein,carbs,fat,caffeine_mg_per_100g,source) VALUES ('user_1','user_1','Energy Bar','Energibar',70,10,5,1,55,'user')",
      );
      final payload = await backupManager.generateBackupPayloadForTesting();
      expect(
        await backupManager.importBackupPayloadForTesting(payload),
        isTrue,
      );
      final restored = await db
          .customSelect(
            "SELECT name_sv, caffeine_mg_per_100g FROM products WHERE barcode='user_1'",
          )
          .getSingle();
      expect(restored.data, {
        'name_sv': 'Energibar',
        'caffeine_mg_per_100g': 55.0,
      });
    });
    test('HRV measurements survive a backup restore', () async {
      await db.customStatement(
        "INSERT INTO pulse_hrv_samples (native_id, source_id, start_ms, end_ms, sdnn_ms) VALUES ('sample', 'watch', 1, 2, 42.5)",
      );
      final payload = await backupManager.generateBackupPayloadForTesting();
      expect(payload['pulse_hrv_samples'], hasLength(1));
      expect(
        await backupManager.importBackupPayloadForTesting(payload),
        isTrue,
      );
      final restored = await db
          .customSelect('SELECT * FROM pulse_hrv_samples')
          .getSingle();
      expect(restored.read<String>('native_id'), 'sample');
      expect(restored.read<double>('sdnn_ms'), 42.5);
    });

    test(
      'curated origins follow restored plans and remapped routines',
      () async {
        final routine = await workoutDb.createRoutine('Example');
        final routineRow = await (db.select(
          db.routines,
        )..where((row) => row.localId.equals(routine.id!))).getSingle();
        final planId = await ManualTrainingPlanRepository(database: db)
            .createPlan(
              name: 'Example plan',
              kind: TrainingPlanKind.sequence,
              days: const [
                TrainingPlanDay(
                  routineSnapshot: {'name': 'Example', 'exercises': []},
                ),
              ],
              activate: false,
            );
        await db.customStatement(
          "INSERT INTO curated_template_imports VALUES (?, ?, ?, ?, ?, ?)",
          ['routine-template', 2, 'routine', routineRow.id, 'r56', 1000],
        );
        await db.customStatement(
          "INSERT INTO curated_template_imports VALUES (?, ?, ?, ?, ?, ?)",
          ['plan-template', 1, 'plan', planId, 'r56', 1000],
        );

        final payload = await backupManager.generateBackupPayloadForTesting();
        expect(
          await backupManager.importBackupPayloadForTesting(payload),
          isTrue,
        );
        final restoredRoutine = await db.select(db.routines).getSingle();
        final origins = await db.select(db.curatedTemplateImports).get();
        expect(origins, hasLength(2));
        expect(
          origins.singleWhere((row) => row.entityType == 'routine').entityId,
          restoredRoutine.id,
        );
        expect(
          origins.singleWhere((row) => row.entityType == 'plan').entityId,
          planId,
        );
        expect(
          origins
              .singleWhere((row) => row.entityType == 'routine')
              .templateVersion,
          2,
        );

        await (db.delete(
          db.routines,
        )..where((row) => row.id.equals(restoredRoutine.id))).go();
        await (db.delete(
          db.trainingPlanRevisions,
        )..where((row) => row.planId.equals(planId))).go();
        await (db.delete(
          db.trainingPlans,
        )..where((row) => row.id.equals(planId))).go();
        expect(await db.select(db.curatedTemplateImports).get(), isEmpty);
      },
    );

    test(
      'a standalone curated routine keeps its origin without any plans',
      () async {
        final routine = await workoutDb.createRoutine('Standalone');
        final row = await (db.select(
          db.routines,
        )..where((row) => row.localId.equals(routine.id!))).getSingle();
        await db.customStatement(
          "INSERT INTO curated_template_imports VALUES (?, ?, ?, ?, ?, ?)",
          ['routine-template', 1, 'routine', row.id, 'r56', 1000],
        );

        final payload = await backupManager.generateBackupPayloadForTesting();
        expect(
          await backupManager.importBackupPayloadForTesting(payload),
          isTrue,
        );
        final restoredRoutine = await db.select(db.routines).getSingle();
        final origin = await db.select(db.curatedTemplateImports).getSingle();
        expect(origin.entityId, restoredRoutine.id);
        expect(origin.templateId, 'routine-template');
      },
    );

    test(
      'wellbeing entries and active state survive backup and restore',
      () async {
        final repository = WellbeingRepository(db);
        final start = DateTime(2026, 11, 26, 14, 30);
        await repository.save(
          WellbeingEntriesCompanion.insert(
            kind: 'complaint',
            occurredAt: start,
            timePrecision: 'approx',
            symptom: const drift.Value('custom symptom'),
            severity: const drift.Value(2),
            status: const drift.Value('active'),
            note: const drift.Value('personal note'),
          ),
        );
        final original = (await repository.watchAll().first).single;
        final payload = await backupManager.generateBackupPayloadForTesting();
        expect(payload['wellbeing_entries'], hasLength(1));
        expect(
          await backupManager.importBackupPayloadForTesting(payload),
          isTrue,
        );
        final restored = (await repository.watchActive().first).single;
        expect(restored.id, original.id);
        expect(restored.symptom, 'custom symptom');
        expect(restored.occurredAt, start);
        expect(restored.timePrecision, 'approx');
        expect(restored.severity, 2);
        expect(restored.note, 'personal note');
        final end = DateTime(2026, 11, 27, 15);
        final revision = await repository.finish(restored.id, end);
        expect(revision, isNotNull);
        expect(await repository.finish(restored.id, end), isNull);
        expect(
          await repository.undoFinish(restored.id, end, revision!),
          isTrue,
        );
        expect((await repository.watchActive().first).single.id, original.id);
      },
    );

    test(
      'wellbeing time precision, end and duration survive a backup',
      () async {
        final repo = WellbeingRepository(db);
        final day = DateTime(2025, 3, 12);
        await repo.save(
          WellbeingEntriesCompanion.insert(
            kind: 'complaint',
            symptom: const drift.Value('headache'),
            occurredAt: day,
            timePrecision: 'part',
            dayPart: const drift.Value('morning'),
            status: const drift.Value('ended'),
            endedAt: drift.Value(DateTime(2025, 3, 12, 15)),
            endPrecision: const drift.Value('part'),
          ),
        );
        await repo.save(
          WellbeingEntriesCompanion.insert(
            kind: 'complaint',
            symptom: const drift.Value('nausea'),
            occurredAt: day,
            timePrecision: 'day',
            status: const drift.Value('ended'),
            durationMinutes: const drift.Value(35),
          ),
        );
        final before = await repo.watchAll().first;
        final payload = await backupManager.generateBackupPayloadForTesting();
        expect(
          await backupManager.importBackupPayloadForTesting(payload),
          isTrue,
        );
        final after = await repo.watchAll().first;
        expect(after.toSet(), before.toSet());
      },
    );

    test('older backups without wellbeing restore successfully', () async {
      final repo = WellbeingRepository(db);
      await repo.save(
        WellbeingEntriesCompanion.insert(
          kind: 'hunger',
          occurredAt: DateTime(2025, 3, 12),
          timePrecision: 'day',
          value: const drift.Value(3),
        ),
      );
      final payload = await backupManager.generateBackupPayloadForTesting();
      payload.remove('wellbeing_entries');
      expect(
        await backupManager.importBackupPayloadForTesting(payload),
        isTrue,
      );
      expect(await repo.watchAll().first, isEmpty);
    });

    test(
      'manual plan revisions and occurrence history survive restore',
      () async {
        const workout = TrainingPlanDay(
          routineSnapshot: {'name': 'Push', 'exercises': <Object>[]},
        );
        final plans = ManualTrainingPlanRepository(database: db);
        final planId = await plans.createPlan(
          name: 'My sequence',
          kind: TrainingPlanKind.sequence,
          days: const [workout, TrainingPlanDay()],
        );
        final plan = (await plans.activePlan())!;
        final today = DateTime.now();
        final day = (await plans.calendar(planId, today, today)).single;
        await plans.skip(plan, day);

        final payload = await backupManager.generateBackupPayloadForTesting();
        expect(payload['training_plans'], hasLength(1));
        expect(payload['training_plan_revisions'], hasLength(1));
        expect(payload['training_plan_occurrences'], hasLength(1));

        expect(
          await backupManager.importBackupPayloadForTesting(payload),
          isTrue,
        );
        final restored = await plans.activePlan();
        expect(restored?.name, 'My sequence');
        expect(await plans.revisions(restored!.id), hasLength(1));
        final restoredDay = (await plans.calendar(
          restored.id,
          today,
          today,
        )).single;
        expect(restoredDay.status, PlannedDayStatus.skipped);
      },
    );

    test(
      'deleted plan and its linked workout survive backup restore',
      () async {
        final plans = ManualTrainingPlanRepository(database: db);
        final planId = await plans.createPlan(
          name: 'Archived plan',
          kind: TrainingPlanKind.sequence,
          days: const [
            TrainingPlanDay(
              routineSnapshot: {'name': 'Push', 'exercises': <Object>[]},
            ),
          ],
        );
        final today = DateTime.now();
        final plan = (await plans.activePlan())!;
        final day = (await plans.calendar(planId, today, today)).single;
        final started = await plans.start(plan, day);
        await (db.update(
          db.workoutLogs,
        )..where((t) => t.id.equals(started.log.id))).write(
          WorkoutLogsCompanion(
            status: const drift.Value('completed'),
            endTime: drift.Value(today),
          ),
        );
        await plans.reconcileWorkout(started.log.localId);
        await plans.deletePlan(planId);
        final payload = await backupManager.generateBackupPayloadForTesting();
        expect(
          await backupManager.importBackupPayloadForTesting(payload),
          isTrue,
        );
        expect(await plans.allPlans(), isEmpty);
        final restored = (await plans.diaryDay(today))!;
        expect(restored.$3, isTrue);
        expect(restored.$2.status, PlannedDayStatus.partial);
        expect(restored.$2.workoutLogId, isNotNull);
        final log =
            await (db.select(db.workoutLogs)
                  ..where((t) => t.localId.equals(restored.$2.workoutLogId!)))
                .getSingle();
        expect(log.routineNameSnapshot, 'Push');
      },
    );

    test('meal templates, nutrition entries and incomplete days survive backup restore', () async {
      final day = DateTime(2026, 4, 1);
      await db
          .into(db.products)
          .insert(
            const ProductsCompanion(
              barcode: drift.Value('base-apple'),
              name: drift.Value('Apple'),
              calories: drift.Value(52),
              protein: drift.Value(0.3),
              carbs: drift.Value(14),
              fat: drift.Value(0.2),
              source: drift.Value('base'),
            ),
          );
      await dbHelper.insertFoodEntry(
        FoodEntry(
          barcode: 'base-apple',
          timestamp: DateTime(2026, 4, 1, 12, 0),
          quantityInGrams: 180,
          mealType: 'mealtypeLunch',
        ),
      );
      final mealId = await dbHelper.insertMeal(
        name: 'Lunch Bowl',
        notes: 'High-carb pre-workout',
        servingCount: 2,
        cookedWeightInGrams: 320,
      );
      await dbHelper.addMealItem(
        mealId: mealId,
        barcode: 'base-apple',
        amount: 180.0,
      );
      await dbHelper.setIncompleteNutritionDay(day, true);

      final payload = await backupManager.generateBackupPayloadForTesting();
      await dbHelper.setIncompleteNutritionDay(day, false);
      final otherDay = DateTime(2026, 4, 2);
      await dbHelper.setIncompleteNutritionDay(otherDay, true);

      final imported = await backupManager.importBackupPayloadForTesting(
        payload,
      );
      expect(imported, isTrue);

      final restoredMeals = await dbHelper.getMeals();
      expect(restoredMeals.length, 1);
      expect(restoredMeals.first['name'], 'Lunch Bowl');
      expect(restoredMeals.first['notes'], 'High-carb pre-workout');
      expect(restoredMeals.first['serving_count'], 2);
      expect(restoredMeals.first['cooked_weight_in_grams'], 320);

      final restoredItems = await dbHelper.getMealItems(
        restoredMeals.first['id'] as int,
      );
      expect(restoredItems.length, 1);
      expect(restoredItems.first['barcode'], 'base-apple');
      expect(restoredItems.first['quantity_in_grams'], 180);

      final restoredEntries = await dbHelper.getEntriesForDate(day);
      expect(restoredEntries.length, 1);
      expect(restoredEntries.first.barcode, 'base-apple');
      expect(restoredEntries.first.quantityInGrams, 180);
      expect(restoredEntries.first.mealType, 'mealtypeLunch');
      expect(await dbHelper.getIncompleteNutritionDays(day, otherDay), {day});
    });

    test('AI meal entries and their grouping survive backup restore', () async {
      await db
          .into(db.products)
          .insert(
            const ProductsCompanion(
              barcode: drift.Value('base-rice'),
              name: drift.Value('Rice'),
              calories: drift.Value(130),
              protein: drift.Value(2.7),
              carbs: drift.Value(28),
              fat: drift.Value(0.3),
              source: drift.Value('base'),
            ),
          );

      const mealEntryId = 'meal-entry-1';
      final diaryDb = dbHelper.diaryLocalDataSource;
      await diaryDb.insertMealEntry(
        MealEntry(
          id: mealEntryId,
          consumedAt: DateTime(2026, 4, 2, 13, 0),
          mealType: 'mealtypeLunch',
          title: 'Chicken with rice',
          source: 'aiPhoto',
          photoPath: 'meal_photos/abc.jpg',
          photoThumbPath: 'meal_photos/abc_thumb.jpg',
          voiceTranscript: 'a bowl of rice',
          captureMeta: '{"provider":"openai"}',
        ),
      );
      await dbHelper.insertFoodEntry(
        FoodEntry(
          barcode: 'base-rice',
          timestamp: DateTime(2026, 4, 2, 13, 0),
          quantityInGrams: 150,
          mealType: 'mealtypeLunch',
          mealEntryId: mealEntryId,
        ),
      );

      final payload = await backupManager.generateBackupPayloadForTesting();
      expect(
        await backupManager.importBackupPayloadForTesting(payload),
        isTrue,
      );

      final restored = await diaryDb.getMealEntryById(mealEntryId);
      expect(restored, isNotNull);
      expect(restored!.title, 'Chicken with rice');
      expect(restored.source, 'aiPhoto');
      expect(restored.photoPath, 'meal_photos/abc.jpg');
      expect(restored.photoThumbPath, 'meal_photos/abc_thumb.jpg');
      expect(restored.voiceTranscript, 'a bowl of rice');
      expect(restored.captureMeta, '{"provider":"openai"}');

      // The link back from the logged item is what turns those rows into one
      // meal again; without it a restore leaves loose ingredients behind.
      final logs = await db.select(db.nutritionLogs).get();
      expect(logs, hasLength(1));
      expect(logs.first.mealEntryId, mealEntryId);
    });

    test('a backup archive carries the meal previews to a fresh device', () async {
      // path_provider has no implementation under `flutter test`, so the photo
      // folder is pointed at a real temporary directory instead.
      final supportDir = await Directory.systemTemp.createTemp(
        'meal_photos_test',
      );
      addTearDown(() async {
        if (await supportDir.exists()) await supportDir.delete(recursive: true);
      });
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            (call) async => supportDir.path,
          );

      AppMediaStore.instance.resetForTesting();
      addTearDown(AppMediaStore.instance.resetForTesting);

      final photoDir = Directory(
        p.join(supportDir.path, MealPhotoStore.folderName),
      )..createSync(recursive: true);
      final fullPhoto = File(p.join(photoDir.path, 'abc.jpg'))
        ..writeAsBytesSync(List<int>.filled(4096, 7));
      final preview = File(p.join(photoDir.path, 'abc_thumb.jpg'))
        ..writeAsBytesSync(List<int>.filled(64, 3));

      const mealEntryId = 'meal-entry-photo';
      final diaryDb = dbHelper.diaryLocalDataSource;
      await diaryDb.insertMealEntry(
        MealEntry(
          id: mealEntryId,
          consumedAt: DateTime(2026, 4, 3, 8, 0),
          mealType: 'mealtypeBreakfast',
          title: 'Porridge',
          source: 'aiPhoto',
          photoPath: '${MealPhotoStore.folderName}/abc.jpg',
          photoThumbPath: '${MealPhotoStore.folderName}/abc_thumb.jpg',
        ),
      );

      final archive = await backupManager.buildBackupArchive(
        targetPath: p.join(supportDir.path, 'backup.zip'),
      );

      // Stand in for a fresh device: the rows and every photo file are gone.
      fullPhoto.deleteSync();
      preview.deleteSync();
      await db.delete(db.mealEntries).go();

      expect(await backupManager.importFullBackupAuto(archive.path), isTrue);

      final restored = await diaryDb.getMealEntryById(mealEntryId);
      expect(restored, isNotNull);
      expect(restored!.title, 'Porridge');

      // The preview comes back; the full-size photo deliberately does not.
      expect(File(p.join(photoDir.path, 'abc_thumb.jpg')).existsSync(), isTrue);
      expect(File(p.join(photoDir.path, 'abc.jpg')).existsSync(), isFalse);
    });

    test('workout logs with up to 4 photos survive backup restore and previews extract properly', () async {
      final supportDir = await Directory.systemTemp.createTemp(
        'workout_photos_test',
      );
      addTearDown(() async {
        if (await supportDir.exists()) await supportDir.delete(recursive: true);
      });
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            (call) async => supportDir.path,
          );

      AppMediaStore.instance.resetForTesting();
      addTearDown(AppMediaStore.instance.resetForTesting);

      final photoDir = Directory(
        p.join(supportDir.path, WorkoutPhotoStore.folderName),
      )..createSync(recursive: true);

      final full1 = File(p.join(photoDir.path, 'w1.jpg'))
        ..writeAsBytesSync(List<int>.filled(4096, 1));
      final thumb1 = File(p.join(photoDir.path, 'w1_thumb.jpg'))
        ..writeAsBytesSync(List<int>.filled(64, 1));
      final full2 = File(p.join(photoDir.path, 'w2.jpg'))
        ..writeAsBytesSync(List<int>.filled(4096, 2));
      final thumb2 = File(p.join(photoDir.path, 'w2_thumb.jpg'))
        ..writeAsBytesSync(List<int>.filled(64, 2));
      final full3 = File(p.join(photoDir.path, 'w3.jpg'))
        ..writeAsBytesSync(List<int>.filled(4096, 3));
      final thumb3 = File(p.join(photoDir.path, 'w3_thumb.jpg'))
        ..writeAsBytesSync(List<int>.filled(64, 3));
      final full4 = File(p.join(photoDir.path, 'w4.jpg'))
        ..writeAsBytesSync(List<int>.filled(4096, 4));
      final thumb4 = File(p.join(photoDir.path, 'w4_thumb.jpg'))
        ..writeAsBytesSync(List<int>.filled(64, 4));

      final ongoing = await workoutDb.startWorkout(routineName: 'Push Day');
      await workoutDb.finishWorkout(
        ongoing.id!,
        title: 'Push Day',
        notes: 'Great pump',
      );

      final photoPaths = [
        '${WorkoutPhotoStore.folderName}/w1.jpg',
        '${WorkoutPhotoStore.folderName}/w2.jpg',
        '${WorkoutPhotoStore.folderName}/w3.jpg',
        '${WorkoutPhotoStore.folderName}/w4.jpg',
      ];
      await workoutDb.updateWorkoutLogPhotos(ongoing.id!, photoPaths);

      final archive = await backupManager.buildBackupArchive(
        targetPath: p.join(supportDir.path, 'workout_backup.zip'),
      );

      // Simulate restore on fresh device
      full1.deleteSync();
      thumb1.deleteSync();
      full2.deleteSync();
      thumb2.deleteSync();
      full3.deleteSync();
      thumb3.deleteSync();
      full4.deleteSync();
      thumb4.deleteSync();
      await db.delete(db.workoutLogs).go();

      expect(await backupManager.importFullBackupAuto(archive.path), isTrue);

      final restoredLogs = await workoutDb.getWorkoutLogs();
      expect(restoredLogs.length, 1);
      final restored = restoredLogs.first;
      expect(restored.routineName, 'Push Day');
      expect(restored.notes, 'Great pump');
      expect(restored.photoPaths, photoPaths);

      // Previews are extracted, full-size files are not in archive
      expect(File(p.join(photoDir.path, 'w1_thumb.jpg')).existsSync(), isTrue);
      expect(File(p.join(photoDir.path, 'w2_thumb.jpg')).existsSync(), isTrue);
      expect(File(p.join(photoDir.path, 'w3_thumb.jpg')).existsSync(), isTrue);
      expect(File(p.join(photoDir.path, 'w4_thumb.jpg')).existsSync(), isTrue);
      expect(File(p.join(photoDir.path, 'w1.jpg')).existsSync(), isFalse);
    });

    test(
      'changed goals/settings and target prefs survive backup restore',
      () async {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('targetSugar', 37);
        await prefs.setInt('targetFiber', 31);
        await prefs.setInt('targetSalt', 5);

        await dbHelper.saveUserProfile(
          name: 'Alex',
          birthday: DateTime(1995, 3, 10),
          height: 182,
          gender: 'male',
        );
        await dbHelper.saveUserGoals(
          calories: 2500,
          protein: 180,
          carbs: 260,
          fat: 80,
          water: 3200,
          steps: 8500,
        );
        await dbHelper.saveUserGoals(
          calories: 2200,
          protein: 170,
          carbs: 210,
          fat: 70,
          water: 2800,
          steps: 9500,
        );

        final payload = await backupManager.generateBackupPayloadForTesting();

        await dbHelper.saveUserGoals(
          calories: 1800,
          protein: 120,
          carbs: 140,
          fat: 55,
          water: 2200,
          steps: 6000,
        );
        await prefs.setInt('targetSugar', 99);

        final imported = await backupManager.importBackupPayloadForTesting(
          payload,
        );
        expect(imported, isTrue);

        final restoredSettings = await dbHelper.getAppSettings();
        expect(restoredSettings, isNotNull);
        expect(restoredSettings!.targetCalories, 2200);
        expect(restoredSettings.targetProtein, 170);
        expect(restoredSettings.targetCarbs, 210);
        expect(restoredSettings.targetFat, 70);
        expect(restoredSettings.targetWater, 2800);
        expect(restoredSettings.targetSteps, 9500);

        final historyRows = await db.select(db.dailyGoalsHistory).get();
        expect(
          historyRows.any(
            (row) => row.targetCalories == 2200 && row.targetSteps == 9500,
          ),
          isTrue,
        );

        final restoredPrefs = await SharedPreferences.getInstance();
        expect(restoredPrefs.getInt('targetSugar'), 37);
        expect(restoredPrefs.getInt('targetFiber'), 31);
        expect(restoredPrefs.getInt('targetSalt'), 5);
      },
    );

    test(
      'adaptive recommendation shared-preference state survives restore',
      () async {
        final prefs = await SharedPreferences.getInstance();
        const goalKey = 'adaptive_nutrition_recommendation.goal_direction';
        const rateKey =
            'adaptive_nutrition_recommendation.target_rate_kg_per_week';
        const priorActivityLevelKey =
            'adaptive_nutrition_recommendation.prior_activity_level';
        const extraCardioHoursKey =
            'adaptive_nutrition_recommendation.extra_cardio_hours';
        const latestSnapshotKey =
            'adaptive_nutrition_recommendation.latest_snapshot';
        const latestRecursiveStateKey =
            'adaptive_nutrition_recommendation.latest_recursive_state';
        const latestAppliedKey =
            'adaptive_nutrition_recommendation.latest_applied';
        const dueWeekKey =
            'adaptive_nutrition_recommendation.last_generated_due_week_key';
        const dueNotificationWeekKey =
            'adaptive_nutrition_recommendation.last_due_notification_week_key';
        const dietPhaseTrackingStateKey =
            'adaptive_nutrition_recommendation.diet_phase_tracking_state';
        const legacyGeneratedKey =
            'adaptive_nutrition_recommendation.latest_generated';

        await prefs.setString(goalKey, 'loseWeight');
        await prefs.setDouble(rateKey, -0.5);
        await prefs.setString(priorActivityLevelKey, 'veryHigh');
        await prefs.setString(extraCardioHoursKey, 'h5');
        await prefs.setString(
          latestSnapshotKey,
          jsonEncode(<String, dynamic>{
            'dueWeekKey': '2026-03-30',
            'algorithmVersion':
                'tdee_adaptive_recommendation_1_0_bayesian_recursive',
          }),
        );
        await prefs.setString(
          latestRecursiveStateKey,
          jsonEncode(<String, dynamic>{
            'lastDueWeekKey': '2026-03-30',
            'posteriorMeanCalories': 2450.0,
            'posteriorVarianceCalories2': 160000.0,
          }),
        );
        await prefs.setString(
          latestAppliedKey,
          jsonEncode(<String, dynamic>{
            'recommendedCalories': 2100,
            'goal': 'loseWeight',
            'targetRateKgPerWeek': -0.5,
          }),
        );
        await prefs.setString(dueWeekKey, '2026-03-30');
        await prefs.setString(dueNotificationWeekKey, '2026-03-30');
        await prefs.setString(
          dietPhaseTrackingStateKey,
          jsonEncode(<String, dynamic>{
            'confirmedPhase': 'cut',
            'confirmedPhaseStartDay': '2026-03-30',
          }),
        );
        await prefs.setString(legacyGeneratedKey, '{"legacy":true}');

        final payload = await backupManager.generateBackupPayloadForTesting();
        final userPreferences =
            payload['userPreferences'] as Map<String, dynamic>;
        expect(userPreferences[priorActivityLevelKey], 'veryHigh');
        expect(userPreferences[extraCardioHoursKey], 'h5');
        expect(userPreferences[latestSnapshotKey], isNotNull);
        expect(userPreferences[latestRecursiveStateKey], isNotNull);
        expect(userPreferences[latestAppliedKey], isNotNull);
        expect(userPreferences[dueNotificationWeekKey], '2026-03-30');
        expect(userPreferences[dietPhaseTrackingStateKey], isNotNull);
        expect(userPreferences[legacyGeneratedKey], '{"legacy":true}');

        await prefs.setString(goalKey, 'gainWeight');
        await prefs.setDouble(rateKey, 0.5);
        await prefs.setString(priorActivityLevelKey, 'low');
        await prefs.setString(extraCardioHoursKey, 'h0');
        await prefs.setString(latestSnapshotKey, '{}');
        await prefs.setString(latestRecursiveStateKey, '{}');
        await prefs.setString(latestAppliedKey, '{}');
        await prefs.setString(dueWeekKey, '2026-04-06');
        await prefs.setString(dueNotificationWeekKey, '2026-04-06');
        await prefs.setString(dietPhaseTrackingStateKey, '{}');
        await prefs.setString(legacyGeneratedKey, '{}');

        final imported = await backupManager.importBackupPayloadForTesting(
          payload,
        );
        expect(imported, isTrue);

        final restoredPrefs = await SharedPreferences.getInstance();
        expect(restoredPrefs.getString(goalKey), 'loseWeight');
        expect(restoredPrefs.getDouble(rateKey), -0.5);
        expect(restoredPrefs.getString(priorActivityLevelKey), 'veryHigh');
        expect(restoredPrefs.getString(extraCardioHoursKey), 'h5');
        expect(
          restoredPrefs.getString(latestAppliedKey),
          jsonEncode(<String, dynamic>{
            'recommendedCalories': 2100,
            'goal': 'loseWeight',
            'targetRateKgPerWeek': -0.5,
          }),
        );
        expect(
          restoredPrefs.getString(latestSnapshotKey),
          jsonEncode(<String, dynamic>{
            'dueWeekKey': '2026-03-30',
            'algorithmVersion':
                'tdee_adaptive_recommendation_1_0_bayesian_recursive',
          }),
        );
        expect(
          restoredPrefs.getString(latestRecursiveStateKey),
          jsonEncode(<String, dynamic>{
            'lastDueWeekKey': '2026-03-30',
            'posteriorMeanCalories': 2450.0,
            'posteriorVarianceCalories2': 160000.0,
          }),
        );
        expect(restoredPrefs.getString(dueWeekKey), '2026-03-30');
        expect(restoredPrefs.getString(dueNotificationWeekKey), '2026-03-30');
        expect(
          restoredPrefs.getString(dietPhaseTrackingStateKey),
          jsonEncode(<String, dynamic>{
            'confirmedPhase': 'cut',
            'confirmedPhaseStartDay': '2026-03-30',
          }),
        );
        expect(restoredPrefs.getString(legacyGeneratedKey), '{"legacy":true}');
      },
    );

    test('app settings restore even when profile payload is missing', () async {
      final payload = <String, dynamic>{
        'schemaVersion': BackupManager.currentSchemaVersion,
        'foodEntries': const <dynamic>[],
        'mealTemplates': const <dynamic>[],
        'fluidEntries': const <dynamic>[],
        'favoriteBarcodes': const <dynamic>[],
        'customFoodItems': const <dynamic>[],
        'measurementSessions': const <dynamic>[],
        'routines': const <dynamic>[],
        'workoutLogs': const <dynamic>[],
        'userPreferences': const <String, dynamic>{},
        'supplements': const <dynamic>[],
        'supplementLogs': const <dynamic>[],
        'customExercises': const <dynamic>[],
        'dailyGoalsHistory': const <dynamic>[],
        'supplementSettingsHistory': const <dynamic>[],
        'appSettings': <String, dynamic>{
          'userId': 'restored-user-1',
          'themeMode': 'system',
          'unitSystem': 'metric',
          'targetCalories': 2050,
          'targetProtein': 160,
          'targetCarbs': 200,
          'targetFat': 65,
          'targetWater': 2700,
          'targetSteps': 9000,
        },
        'profile': null,
        'healthStepSegments': const <dynamic>[],
      };

      final imported = await backupManager.importBackupPayloadForTesting(
        payload,
      );
      expect(imported, isTrue);

      final restoredSettings = await dbHelper.getAppSettings();
      expect(restoredSettings, isNotNull);
      expect(restoredSettings!.userId, 'restored-user-1');
      expect(restoredSettings.targetCalories, 2050);
      expect(restoredSettings.targetSteps, 9000);

      final restoredProfile = await dbHelper.getUserProfile();
      expect(restoredProfile, isNotNull);
      expect(restoredProfile!.id, 'restored-user-1');
    });

    test('workout set metadata is preserved during restore import', () async {
      await db
          .into(db.exercises)
          .insert(
            const ExercisesCompanion(
              source: drift.Value('base'),
              isCustom: drift.Value(false),
            ),
          );

      await workoutDb.importWorkoutData(
        routines: const [],
        workoutLogs: [
          WorkoutLog(
            routineName: 'Leg Day',
            startTime: DateTime(2026, 4, 2, 8, 0),
            endTime: DateTime(2026, 4, 2, 9, 0),
            notes: 'Felt strong',
            sets: [
              SetLog(
                workoutLogId: 1,
                exerciseName: 'Kniebeuge',
                setType: 'normal',
                weightKg: 120,
                reps: 5,
                restTimeSeconds: 180,
                isCompleted: false,
                logOrder: 2,
                exerciseBlock: 4,
                supersetGroup: 3,
                notes: 'paused reps',
                distanceKm: 0.1,
                durationSeconds: 75,
                rpe: 9,
                rir: 1,
              ),
            ],
          ),
        ],
      );

      final setRows = await db.select(db.setLogs).get();
      expect(setRows.length, 1);
      final set = setRows.first;
      expect(set.restTimeSeconds, 180);
      expect(set.isCompleted, isFalse);
      expect(set.logOrder, 2);
      expect(set.exerciseBlock, 4);
      expect(set.supersetGroup, 3);
      expect(set.notes, 'paused reps');
      expect(set.distance, closeTo(0.1, 0.0001));
      expect(set.durationSeconds, 75);
      expect(set.rpe, 9);
      expect(set.rir, 1);
    });

    test(
      'backup round-trip preserves exercise blocks and superset snapshots',
      () async {
        await workoutDb.importWorkoutData(
          routines: const [],
          workoutLogs: [
            WorkoutLog(
              routineName: 'Upper',
              startTime: DateTime(2026, 4, 3, 8),
              endTime: DateTime(2026, 4, 3, 9),
              sets: [
                SetLog(
                  workoutLogId: 1,
                  exerciseName: 'Bench Press',
                  setType: 'normal',
                  exerciseBlock: 0,
                  supersetGroup: 9,
                  logOrder: 0,
                ),
                SetLog(
                  workoutLogId: 1,
                  exerciseName: 'Row',
                  setType: 'normal',
                  exerciseBlock: 1,
                  supersetGroup: 9,
                  logOrder: 1,
                ),
              ],
            ),
          ],
        );

        final payload = await backupManager.generateBackupPayloadForTesting();
        final imported = await backupManager.importBackupPayloadForTesting(
          payload,
        );

        expect(imported, isTrue);
        final restored = await db.select(db.setLogs).get();
        expect(restored.map((set) => set.exerciseBlock), [0, 1]);
        expect(restored.map((set) => set.supersetGroup), [9, 9]);
      },
    );

    test(
      'backup payload contains critical persistence domains and changed values',
      () async {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('targetSugar', 42);
        await prefs.setInt('targetFiber', 28);
        await prefs.setInt('targetSalt', 6);
        await prefs.setBool('ai_enabled', true);
        await prefs.setString('ai_selected_provider', 'openai');
        await prefs.setString('ai_selected_model_openai', 'gpt-5.4');

        await dbHelper.saveUserProfile(
          name: 'Taylor',
          birthday: DateTime(1994, 8, 12),
          height: 176,
          gender: 'female',
        );
        await dbHelper.saveUserGoals(
          calories: 2300,
          protein: 165,
          carbs: 240,
          fat: 72,
          water: 2900,
          steps: 9200,
        );
        await dbHelper.insertMeasurementSession(
          MeasurementSession(
            timestamp: DateTime(2026, 4, 3, 7, 45),
            measurements: [
              Measurement(
                sessionId: 0,
                type: 'weight',
                value: 78.4,
                unit: 'kg',
              ),
            ],
          ),
        );

        final payload = await backupManager.generateBackupPayloadForTesting();

        expect(payload['schemaVersion'], BackupManager.currentSchemaVersion);
        expect(payload['foodEntries'], isA<List<dynamic>>());
        expect(payload['mealTemplates'], isA<List<dynamic>>());
        expect(payload['fluidEntries'], isA<List<dynamic>>());
        expect(payload['favoriteBarcodes'], isA<List<dynamic>>());
        expect(payload['customFoodItems'], isA<List<dynamic>>());
        expect(payload['measurementSessions'], isA<List<dynamic>>());
        expect(payload['dailyGoalsHistory'], isA<List<dynamic>>());
        expect(payload['appSettings'], isA<Map<String, dynamic>>());
        expect(payload['profile'], isA<Map<String, dynamic>>());
        expect(payload['userPreferences'], isA<Map<String, dynamic>>());
        expect(payload['healthStepSegments'], isA<List<dynamic>>());

        final appSettings = payload['appSettings'] as Map<String, dynamic>;
        expect(appSettings['targetCalories'], 2300);
        expect(appSettings['targetProtein'], 165);
        expect(appSettings['targetCarbs'], 240);
        expect(appSettings['targetFat'], 72);
        expect(appSettings['targetWater'], 2900);
        expect(appSettings['targetSteps'], 9200);

        final userPreferences =
            payload['userPreferences'] as Map<String, dynamic>;
        expect(userPreferences['targetSugar'], 42);
        expect(userPreferences['targetFiber'], 28);
        expect(userPreferences['targetSalt'], 6);
        expect(userPreferences['ai_enabled'], isTrue);
        expect(userPreferences['ai_selected_provider'], 'openai');
        expect(userPreferences['ai_selected_model_openai'], 'gpt-5.4');
      },
    );

    test(
      'new backup payload uses Train Libre metadata and file prefix',
      () async {
        final payload = await backupManager.generateBackupPayloadForTesting();

        expect(payload['appName'], BackupManager.currentBackupAppName);
        expect(payload['applicationId'], BackupManager.currentApplicationId);
        expect(
          payload['backupFilePrefix'],
          BackupManager.currentBackupFilePrefix,
        );
        expect(payload['generatedAtUtc'], isA<String>());
      },
    );

    test('restore accepts legacy Hypertrack backup metadata', () async {
      final payload = await backupManager.generateBackupPayloadForTesting();
      payload['appName'] = BackupManager.legacyBackupAppNames.first;
      payload['applicationId'] = BackupManager.legacyApplicationIds.first;
      payload['backupFilePrefix'] =
          BackupManager.legacyBackupFilePrefixes.first;

      final imported = await backupManager.importBackupPayloadForTesting(
        payload,
      );
      expect(imported, isTrue);
    });

    test('restore accepts Train Libre backup metadata', () async {
      final payload = await backupManager.generateBackupPayloadForTesting();
      payload['appName'] = BackupManager.currentBackupAppName;
      payload['applicationId'] = BackupManager.currentApplicationId;
      payload['backupFilePrefix'] = BackupManager.currentBackupFilePrefix;

      final imported = await backupManager.importBackupPayloadForTesting(
        payload,
      );
      expect(imported, isTrue);
    });

    test(
      'restore preserves daily goals history timestamps and target values',
      () async {
        final payload = <String, dynamic>{
          'schemaVersion': BackupManager.currentSchemaVersion,
          'foodEntries': const <dynamic>[],
          'mealTemplates': const <dynamic>[],
          'fluidEntries': const <dynamic>[],
          'favoriteBarcodes': const <dynamic>[],
          'customFoodItems': const <dynamic>[],
          'measurementSessions': const <dynamic>[],
          'routines': const <dynamic>[],
          'workoutLogs': const <dynamic>[],
          'userPreferences': const <String, dynamic>{},
          'supplements': const <dynamic>[],
          'supplementLogs': const <dynamic>[],
          'customExercises': const <dynamic>[],
          'supplementSettingsHistory': const <dynamic>[],
          'dailyGoalsHistory': <Map<String, dynamic>>[
            <String, dynamic>{
              'targetCalories': 2100,
              'targetProtein': 155,
              'targetCarbs': 210,
              'targetFat': 68,
              'targetWater': 2600,
              'targetSteps': 7000,
              'createdAt': '2026-01-10T08:30:00.000Z',
            },
            <String, dynamic>{
              'targetCalories': 2400,
              'targetProtein': 175,
              'targetCarbs': 250,
              'targetFat': 78,
              'targetWater': 3100,
              'targetSteps': 9500,
              'createdAt': '2026-03-05T18:15:00.000Z',
            },
          ],
          'appSettings': <String, dynamic>{
            'userId': 'hist-user-1',
            'themeMode': 'system',
            'unitSystem': 'metric',
            'targetCalories': 2400,
            'targetProtein': 175,
            'targetCarbs': 250,
            'targetFat': 78,
            'targetWater': 3100,
            'targetSteps': 9500,
          },
          'profile': null,
          'healthStepSegments': const <dynamic>[],
        };

        final imported = await backupManager.importBackupPayloadForTesting(
          payload,
        );
        expect(imported, isTrue);

        final historyRows = await (db.select(
          db.dailyGoalsHistory,
        )..orderBy([(t) => drift.OrderingTerm.asc(t.createdAt)])).get();

        expect(historyRows.length, 2);
        expect(historyRows[0].targetCalories, 2100);
        expect(historyRows[0].targetSteps, 7000);
        expect(
          historyRows[0].createdAt.toUtc(),
          DateTime.parse('2026-01-10T08:30:00.000Z').toUtc(),
        );

        expect(historyRows[1].targetCalories, 2400);
        expect(historyRows[1].targetSteps, 9500);
        expect(
          historyRows[1].createdAt.toUtc(),
          DateTime.parse('2026-03-05T18:15:00.000Z').toUtc(),
        );
      },
    );

    test('restore skips malformed daily goals history rows instead of failing import', () async {
      final payload = <String, dynamic>{
        'schemaVersion': BackupManager.currentSchemaVersion,
        'foodEntries': const <dynamic>[],
        'mealTemplates': const <dynamic>[],
        'fluidEntries': const <dynamic>[],
        'favoriteBarcodes': const <dynamic>[],
        'customFoodItems': const <dynamic>[],
        'measurementSessions': const <dynamic>[],
        'routines': const <dynamic>[],
        'workoutLogs': const <dynamic>[],
        'userPreferences': const <String, dynamic>{},
        'supplements': const <dynamic>[],
        'supplementLogs': const <dynamic>[],
        'customExercises': const <dynamic>[],
        'supplementSettingsHistory': const <dynamic>[],
        'dailyGoalsHistory': <Map<String, dynamic>>[
          <String, dynamic>{
            'targetCalories': 'invalid',
            'targetProtein': 155,
            'targetCarbs': 210,
            'targetFat': 68,
            'targetWater': 2600,
            'targetSteps': 7000,
            'createdAt': '2026-01-10T08:30:00.000Z',
          },
          <String, dynamic>{
            'targetCalories': '2400',
            'targetProtein': '175',
            'targetCarbs': 250,
            'targetFat': '78',
            'targetWater': 3100,
            'targetSteps': '9500',
            'createdAt': '2026-03-05T18:15:00.000Z',
          },
        ],
        'appSettings': <String, dynamic>{
          'userId': 'hist-user-2',
          'themeMode': 'system',
          'unitSystem': 'metric',
          'targetCalories': 2400,
          'targetProtein': 175,
          'targetCarbs': 250,
          'targetFat': 78,
          'targetWater': 3100,
          'targetSteps': 9500,
        },
        'profile': null,
        'healthStepSegments': const <dynamic>[],
      };

      final imported = await backupManager.importBackupPayloadForTesting(
        payload,
      );
      expect(imported, isTrue);

      final historyRows = await db.select(db.dailyGoalsHistory).get();
      expect(historyRows.length, 1);
      expect(historyRows.first.targetCalories, 2400);
      expect(historyRows.first.targetProtein, 175);
      expect(historyRows.first.targetSteps, 9500);
    });

    test(
      'restored drinks retain their own supplement log references',
      () async {
        await dbHelper.ensureStandardSupplements();
        final caffeine = (await dbHelper.getAllSupplements()).firstWhere(
          (s) => s.isCaffeine,
        );
        final timestamp = DateTime(2026, 12, 12, 12);
        final drink = await dbHelper.insertFluidEntry(
          FluidEntry(
            timestamp: timestamp,
            quantityInMl: 250,
            name: 'Coffee',
            kcal: null,
            sugarPer100ml: null,
            carbsPer100ml: null,
            caffeinePer100ml: 32,
          ),
        );
        for (final source in [drink, null]) {
          await dbHelper.insertSupplementLog(
            SupplementLog(
              supplementId: caffeine.id!,
              dose: 80,
              unit: 'mg',
              timestamp: timestamp,
              sourceFluidEntryId: source,
            ),
          );
        }
        final payload = await backupManager.generateBackupPayloadForTesting();
        expect(
          await backupManager.importBackupPayloadForTesting(payload),
          isTrue,
        );
        final restored = await db.select(db.fluidLogs).getSingle();
        final logs = await dbHelper.supplementLocalDataSource
            .getSupplementLogsForDate(timestamp);
        expect(
          logs.map((log) => log.sourceFluidEntryId),
          unorderedEquals([restored.localId, null]),
        );
        await dbHelper.deleteFluidEntry(restored.localId);
        expect(
          (await db.select(db.supplementLogs).getSingle()).sourceFluidLogId,
          isNull,
        );
      },
    );

    test('restore maps supplement settings history via legacy local id and tolerates string-typed values', () async {
      final payload = <String, dynamic>{
        'schemaVersion': BackupManager.currentSchemaVersion,
        'foodEntries': const <dynamic>[],
        'mealTemplates': const <dynamic>[],
        'fluidEntries': const <dynamic>[],
        'favoriteBarcodes': const <dynamic>[],
        'customFoodItems': const <dynamic>[],
        'measurementSessions': const <dynamic>[],
        'routines': const <dynamic>[],
        'workoutLogs': const <dynamic>[],
        'userPreferences': const <String, dynamic>{},
        'supplements': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 1,
            'code': 'creatine',
            'name': 'Creatine',
            'default_dose': 5,
            'unit': 'g',
            'daily_goal': 5,
            'daily_limit': 10,
            'notes': null,
            'is_builtin': 0,
            'is_tracked': 1,
          },
        ],
        'supplementLogs': const <dynamic>[],
        'customExercises': const <dynamic>[],
        'dailyGoalsHistory': const <dynamic>[],
        'supplementSettingsHistory': <Map<String, dynamic>>[
          <String, dynamic>{
            'supplementId': 'legacy-uuid-not-present-anymore',
            'supplementLegacyLocalId': '1',
            'isTracked': 'true',
            'isInOverview': false,
            'dose': '5.5',
            'dailyGoal': '4.0',
            'dailyLimit': '9.5',
            'schedule': '{"kind":"daily"}',
            'unit': 'g',
            'createdAt': '2026-03-06T10:00:00.000Z',
          },
        ],
        'appSettings': <String, dynamic>{
          'userId': 'supp-user-1',
          'themeMode': 'system',
          'unitSystem': 'metric',
          'targetCalories': 2500,
          'targetProtein': 180,
          'targetCarbs': 250,
          'targetFat': 80,
          'targetWater': 3000,
          'targetSteps': 8000,
        },
        'profile': null,
        'healthStepSegments': const <dynamic>[],
      };

      final imported = await backupManager.importBackupPayloadForTesting(
        payload,
      );
      expect(imported, isTrue);

      final rows = await db.select(db.supplementSettingsHistory).get();
      expect(rows.length, 1);
      expect(rows.first.supplementId, '1');
      expect(rows.first.isTracked, isTrue);
      expect(rows.first.isInOverview, isFalse);
      expect(rows.first.dose, closeTo(5.5, 0.0001));
      expect(rows.first.dailyGoal, closeTo(4.0, 0.0001));
      expect(rows.first.dailyLimit, closeTo(9.5, 0.0001));
      expect(rows.first.schedule, '{"kind":"daily"}');
      expect(rows.first.unit, 'g');
    });

    test('malformed health segments are skipped during restore', () async {
      final payload = <String, dynamic>{
        'schemaVersion': BackupManager.currentSchemaVersion,
        'foodEntries': const <dynamic>[],
        'mealTemplates': const <dynamic>[],
        'fluidEntries': const <dynamic>[],
        'favoriteBarcodes': const <dynamic>[],
        'customFoodItems': const <dynamic>[],
        'measurementSessions': const <dynamic>[],
        'routines': const <dynamic>[],
        'workoutLogs': const <dynamic>[],
        'userPreferences': const <String, dynamic>{},
        'supplements': const <dynamic>[],
        'supplementLogs': const <dynamic>[],
        'customExercises': const <dynamic>[],
        'dailyGoalsHistory': const <dynamic>[],
        'supplementSettingsHistory': const <dynamic>[],
        'appSettings': null,
        'profile': null,
        'healthStepSegments': <Map<String, dynamic>>[
          {
            'provider': 'apple',
            'externalKey': 'valid-1',
            'startAt': '2026-04-01T10:00:00Z',
            'endAt': '2026-04-01T11:00:00Z',
            'stepCount': 500,
          },
          {
            'provider': '', // Empty provider
            'externalKey': 'invalid-1',
            'startAt': '2026-04-01T10:00:00Z',
            'endAt': '2026-04-01T11:00:00Z',
            'stepCount': 500,
          },
          {
            'provider': 'apple',
            'externalKey': 'invalid-2',
            'startAt': '2026-04-01T11:00:00Z', // start == end
            'endAt': '2026-04-01T11:00:00Z',
            'stepCount': 500,
          },
          {
            'provider': 'apple',
            'externalKey': 'invalid-3',
            'startAt': '2026-04-01T10:00:00Z',
            'endAt': '2026-04-01T11:00:00Z',
            'stepCount': -1, // Negative step count
          },
        ],
      };

      final imported = await backupManager.importBackupPayloadForTesting(
        payload,
      );
      expect(imported, isTrue);

      final segments = await db.select(db.healthStepSegments).get();
      expect(segments.length, 1);
      expect(segments.first.externalKey, 'valid-1');
    });

    test(
      'supplements is_tracked states (true/false) survive backup and restore',
      () async {
        // 1. Insert initial supplements with mixed isTracked states
        await dbHelper.insertSupplement('Creatine Gold', 5.0, 'g', 10.0);
        // Wait, let's insert using domain model
        final customSupplement = Supplement(
          id: 101,
          name: 'Untracked Beta-Alanine',
          defaultDose: 3.2,
          unit: 'g',
          isTracked: false,
          isInOverview: false,
        );
        final customTrackedSupplement = Supplement(
          id: 102,
          name: 'Tracked Citrulline',
          defaultDose: 8.0,
          unit: 'g',
          isTracked: true,
        );

        await dbHelper.importUserData(
          foodEntries: [],
          fluidEntries: [],
          favoriteBarcodes: [],
          measurementSessions: [],
          supplements: [customSupplement, customTrackedSupplement],
          supplementLogs: [],
        );

        // Verify they are initially stored correctly
        var currentSupps = await dbHelper.getAllSupplements();
        final untrackedInDb = currentSupps.firstWhere(
          (s) => s.name == 'Untracked Beta-Alanine',
        );
        final trackedInDb = currentSupps.firstWhere(
          (s) => s.name == 'Tracked Citrulline',
        );
        expect(untrackedInDb.isTracked, isFalse);
        expect(untrackedInDb.isInOverview, isFalse);
        expect(trackedInDb.isTracked, isTrue);

        // 2. Generate backup
        final payload = await backupManager.generateBackupPayloadForTesting();

        // Verify the JSON backup payload contains the correct attributes
        final suppList = payload['supplements'] as List<dynamic>;
        final rawUntracked = suppList.firstWhere(
          (s) => s['name'] == 'Untracked Beta-Alanine',
        );
        final rawTracked = suppList.firstWhere(
          (s) => s['name'] == 'Tracked Citrulline',
        );
        expect(rawUntracked['is_tracked'], 0);
        expect(rawUntracked['is_in_overview'], 0);
        expect(rawTracked['is_tracked'], 1);

        // 3. Clear database and restore
        await dbHelper.clearAllUserData();
        final imported = await backupManager.importBackupPayloadForTesting(
          payload,
        );
        expect(imported, isTrue);

        // 4. Verify post-restoration states match original values
        final restoredSupps = await dbHelper.getAllSupplements();
        final restoredUntracked = restoredSupps.firstWhere(
          (s) => s.name == 'Untracked Beta-Alanine',
        );
        final restoredTracked = restoredSupps.firstWhere(
          (s) => s.name == 'Tracked Citrulline',
        );
        expect(restoredUntracked.isTracked, isFalse);
        expect(restoredUntracked.isInOverview, isFalse);
        expect(restoredTracked.isTracked, isTrue);

        // 5. Test compatibility with legacy/boolean/null formats
        final compatPayload = <String, dynamic>{
          'schemaVersion': BackupManager.currentSchemaVersion,
          'foodEntries': const <dynamic>[],
          'mealTemplates': const <dynamic>[],
          'fluidEntries': const <dynamic>[],
          'favoriteBarcodes': const <dynamic>[],
          'customFoodItems': const <dynamic>[],
          'measurementSessions': const <dynamic>[],
          'routines': const <dynamic>[],
          'workoutLogs': const <dynamic>[],
          'userPreferences': const <String, dynamic>{},
          'supplements': <Map<String, dynamic>>[
            <String, dynamic>{
              'id': 201,
              'name': 'Legacy Int Tracked',
              'default_dose': 1.0,
              'unit': 'pill',
              'is_tracked': 1,
            },
            <String, dynamic>{
              'id': 202,
              'name': 'Legacy Int Untracked',
              'default_dose': 1.0,
              'unit': 'pill',
              'is_tracked': 0,
            },
            <String, dynamic>{
              'id': 203,
              'name': 'Boolean Tracked',
              'default_dose': 1.0,
              'unit': 'pill',
              'is_tracked': true,
            },
            <String, dynamic>{
              'id': 204,
              'name': 'Boolean Untracked',
              'default_dose': 1.0,
              'unit': 'pill',
              'is_tracked': false,
            },
            <String, dynamic>{
              'id': 205,
              'name': 'Null Fallback Tracked',
              'default_dose': 1.0,
              'unit': 'pill',
              'is_tracked': null,
            },
          ],
          'supplementLogs': const <dynamic>[],
          'customExercises': const <dynamic>[],
          'dailyGoalsHistory': const <dynamic>[],
          'supplementSettingsHistory': const <dynamic>[],
          'appSettings': null,
          'profile': null,
          'healthStepSegments': const <dynamic>[],
        };

        await dbHelper.clearAllUserData();
        final compatImported = await backupManager
            .importBackupPayloadForTesting(compatPayload);
        expect(compatImported, isTrue);

        final restoredCompat = await dbHelper.getAllSupplements();
        expect(
          restoredCompat
              .firstWhere((s) => s.name == 'Legacy Int Tracked')
              .isTracked,
          isTrue,
        );
        expect(
          restoredCompat
              .firstWhere((s) => s.name == 'Legacy Int Untracked')
              .isTracked,
          isFalse,
        );
        expect(
          restoredCompat
              .firstWhere((s) => s.name == 'Boolean Tracked')
              .isTracked,
          isTrue,
        );
        expect(
          restoredCompat
              .firstWhere((s) => s.name == 'Boolean Untracked')
              .isTracked,
          isFalse,
        );
        expect(
          restoredCompat
              .firstWhere((s) => s.name == 'Null Fallback Tracked')
              .isTracked,
          isTrue,
        );
      },
    );

    test('backup payload omits device-local catalog state', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'unit_system': 'metric',
        'off_catalog_active_country': 'fr',
        'is_exercise_catalog_initialized': true,
        'installed_training_version': '202601010001',
        'installed_food_version': '202601010001',
        'installed_cats_version': '202601010001',
        'installed_food_enrichment_v1': true,
        'installed_bls_food_version': '202601010001',
        'bls_food_catalog_last_remote_version': '202601010001',
        'installed_off_version': '202601010001',
        'installed_off_version_de': '202601010001',
        'last_db_sync_app_version': '80013',
        'exercise_catalog_last_remote_version': '202601010001',
        'off_catalog_last_remote_version_de': '202601010001',
        'last_prompted_wger_version': '202601010001',
        'last_prompted_off_version': '202601010001',
        'db_update_snoozed_until': '2026-09-01T00:00:00.000',
      });

      final payload = await backupManager.generateBackupPayloadForTesting();
      final exported = payload['userPreferences'] as Map<String, dynamic>;

      // Real user preferences still travel …
      expect(exported['unit_system'], 'metric');
      expect(exported['off_catalog_active_country'], 'fr');

      // … but nothing describing which catalog DBs sit on the source device.
      for (final key in const [
        'is_exercise_catalog_initialized',
        'installed_training_version',
        'installed_food_version',
        'installed_cats_version',
        'installed_food_enrichment_v1',
        'installed_bls_food_version',
        'bls_food_catalog_last_remote_version',
        'installed_off_version',
        'installed_off_version_de',
        'last_db_sync_app_version',
        'exercise_catalog_last_remote_version',
        'off_catalog_last_remote_version_de',
        'last_prompted_wger_version',
        'last_prompted_off_version',
        'db_update_snoozed_until',
      ]) {
        expect(exported.containsKey(key), isFalse, reason: 'leaked $key');
      }
    });

    test(
      'restore keeps this device catalog state instead of the backup one',
      () async {
        // A payload from an older build that still carries the catalog keys,
        // taken on a device where every catalog was installed.
        final payload = await backupManager.generateBackupPayloadForTesting();
        (payload['userPreferences'] as Map<String, dynamic>).addAll({
          'unit_system': 'imperial',
          'is_exercise_catalog_initialized': true,
          'installed_training_version': '202601010001',
          'installed_bls_food_version': '202601010001',
          'bls_food_catalog_last_remote_version': '202601010001',
          'installed_off_version_de': '202601010001',
          'last_db_sync_app_version': '80013',
        });

        // This device is a fresh install: no catalogs yet.
        SharedPreferences.setMockInitialValues(<String, Object>{
          'unit_system': 'metric',
        });

        expect(
          await backupManager.importBackupPayloadForTesting(payload),
          isTrue,
        );

        final prefs = await SharedPreferences.getInstance();
        expect(
          prefs.getString('unit_system'),
          'imperial',
          reason: 'ordinary preferences must still be restored',
        );
        expect(prefs.getBool('is_exercise_catalog_initialized'), isNull);
        expect(prefs.getString('installed_training_version'), isNull);
        expect(prefs.getString('installed_bls_food_version'), isNull);
        expect(prefs.getString('bls_food_catalog_last_remote_version'), isNull);
        expect(prefs.getString('installed_off_version_de'), isNull);
        expect(prefs.getString('last_db_sync_app_version'), isNull);
      },
    );

    test(
      'restore does not wipe catalog state the device already has',
      () async {
        final payload = await backupManager.generateBackupPayloadForTesting();
        (payload['userPreferences'] as Map<String, dynamic>)['unit_system'] =
            'imperial';

        SharedPreferences.setMockInitialValues(<String, Object>{
          'unit_system': 'metric',
          'is_exercise_catalog_initialized': true,
          'installed_training_version': '202512310001',
          'installed_bls_food_version': '202512310001',
          'bls_food_catalog_last_remote_version': '202512310001',
          'installed_off_version_de': '202512310001',
        });

        expect(
          await backupManager.importBackupPayloadForTesting(payload),
          isTrue,
        );

        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getString('unit_system'), 'imperial');
        expect(prefs.getBool('is_exercise_catalog_initialized'), isTrue);
        expect(prefs.getString('installed_training_version'), '202512310001');
        expect(prefs.getString('installed_bls_food_version'), '202512310001');
        expect(
          prefs.getString('bls_food_catalog_last_remote_version'),
          '202512310001',
        );
        expect(prefs.getString('installed_off_version_de'), '202512310001');
      },
    );

    test('user goals and baseline measurements survive backup restore without FK failure', () async {
      final goalRepo = GoalRepositoryImpl(database: db);
      final date = DateTime(2026, 3, 15, 8, 30);
      final goal = await goalRepo.createGoal(
        preset: GoalPreset.loseWeight,
        title: 'Spring Cut',
        startDate: date,
        baselineValueKg: 85.0,
        baselineDate: date,
        trackingMode: GoalTrackingMode.weeklyRate,
        desiredWeeklyRateKg: 0.5,
        targetMetric: 'weight',
        targetUnit: 'kg',
        isNutritionDriver: true,
      );

      final measurementsBefore = await db.select(db.measurements).get();
      expect(measurementsBefore, hasLength(1));
      expect(goal.baselineMeasurementId, measurementsBefore.single.id);

      final payload = await backupManager.generateBackupPayloadForTesting();
      expect(payload['user_goals'], isNotEmpty);
      expect(payload['measurements'], isNotEmpty);

      // Restore into the database
      final success = await backupManager.importBackupPayloadForTesting(
        payload,
      );
      expect(success, isTrue);

      final restoredGoals = await goalRepo.getActiveGoal();
      expect(restoredGoals, isNotNull);
      expect(restoredGoals!.title, 'Spring Cut');
      expect(restoredGoals.baselineValueKg, 85.0);

      final measurementsAfter = await db.select(db.measurements).get();
      expect(measurementsAfter, hasLength(1));
      expect(measurementsAfter.single.id, measurementsBefore.single.id);
      expect(restoredGoals.baselineMeasurementId, measurementsAfter.single.id);
    });

    test('restore sanitizes orphan goal baseline measurement references instead of throwing FK error', () async {
      final payload = await backupManager.generateBackupPayloadForTesting();
      // Simulate an old backup where user_goals has an unknown UUID and measurements is empty or different
      payload['user_goals'] = [
        {
          'id': 'goal-orphan-1',
          'preset': 'loseWeight',
          'title': 'Orphan Goal',
          'status': 'active',
          'start_date': DateTime(2026, 1, 1).toIso8601String(),
          'tracking_mode': 'weeklyRate',
          'baseline_measurement_id': 'non-existent-measurement-uuid',
          'baseline_value_kg': 80.0,
          'baseline_date': DateTime(2026, 1, 1).toIso8601String(),
          'created_at': DateTime.now().toIso8601String(),
          'updated_at': DateTime.now().toIso8601String(),
        },
      ];
      payload['measurements'] = <Map<String, dynamic>>[];

      final success = await backupManager.importBackupPayloadForTesting(
        payload,
      );
      expect(success, isTrue);

      final goals = await db.select(db.userGoals).get();
      expect(goals, hasLength(1));
      expect(goals.single.id, 'goal-orphan-1');
      // Should have been sanitized to null because no measurement existed with that UUID or matching date
      expect(goals.single.baselineMeasurementId, isNull);
    });
  });
}
