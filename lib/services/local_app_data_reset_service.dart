import 'dart:io';

import 'package:flutter/painting.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/infrastructure/icloud_sync_service.dart';
import '../core/media/app_media_store.dart';
import '../data/database_helper.dart';
import '../features/home_widgets/application/home_widget_sync_service.dart';
import '../features/workout/data/sources/workout_local_data_source.dart';
import 'ai_service.dart';
import 'diary_reminder_service.dart';
import 'local_notification_service.dart';
import 'telemetry/telemetry_service.dart';

typedef SharedPreferencesLoader = Future<SharedPreferences> Function();

abstract class LocalAppDataResetter {
  Future<LocalAppDataResetReport> deleteAllLocalAppData();
}

class LocalAppDataResetReport {
  const LocalAppDataResetReport({
    required this.clearedStores,
    required this.preservedStores,
  });

  final List<String> clearedStores;
  final List<String> preservedStores;
}

class LocalAppDataResetService implements LocalAppDataResetter {
  LocalAppDataResetService({
    DatabaseHelper? databaseHelper,
    WorkoutLocalDataSource? workoutDatabaseHelper,
    SharedPreferencesLoader? prefsLoader,
    FlutterSecureStorage? secureStorage,
    this.reminders,
    this.widgets,
    Future<void> Function()? cancelNotifications,
  }) : _cancelNotifications =
           cancelNotifications ??
           LocalNotificationService.instance.cancelForLocalReset,
       _databaseHelper = databaseHelper ?? DatabaseHelper.instance,
       _workoutDatabaseHelper =
           workoutDatabaseHelper ?? WorkoutLocalDataSource.instance,
       _prefsLoader = prefsLoader ?? SharedPreferences.getInstance,
       // Must match AiService's options so lookups target the same items.
       _secureStorage = secureStorage ?? AiService.deviceOnlySecureStorage;

  final DiaryReminderService? reminders;
  final HomeWidgetSyncService? widgets;
  final Future<void> Function() _cancelNotifications;
  final DatabaseHelper _databaseHelper;
  final WorkoutLocalDataSource _workoutDatabaseHelper;
  final SharedPreferencesLoader _prefsLoader;
  final FlutterSecureStorage _secureStorage;

  Future<void> _clearLocalFiles() async {
    final support = await getApplicationSupportDirectory();
    final documents = await getApplicationDocumentsDirectory();
    final temp = await getTemporaryDirectory();
    // Only app-owned paths. Never follow paths supplied by an imported backup.
    for (final dir in [
      for (final domain in MediaDomain.values)
        Directory(p.join(support.path, domain.folder)),
      Directory(p.join(support.path, AppMediaStore.legacyMealFolder)),
      Directory(p.join(support.path, 'assistant_attachments')),
      Directory(p.join(temp.path, 'ai_analysis')),
    ]) {
      if (await dir.exists()) await dir.delete(recursive: true);
    }
    final profile = File(p.join(documents.path, 'profile_image.jpg'));
    if (await profile.exists()) await profile.delete();
    await ICloudSyncService.instance.clearLocalStagingFiles();
    const exports = {
      'nutrition_history.csv',
      'workout_history.csv',
      'measurements.csv',
      'sleep_history.csv',
      'steps_history.csv',
      'heart_rate_history.csv',
    };
    const prefixes = [
      'train-libre-',
      'auto-backup-',
      'train_libre_complete_export_',
      'depth_map_',
    ];
    await for (final file in temp.list(followLinks: false)) {
      if (file is! File) continue;
      final name = p.basename(file.path);
      if (exports.contains(name) || prefixes.any(name.startsWith)) {
        await file.delete();
      }
    }
    PaintingBinding.instance.imageCache
      ..clear()
      ..clearLiveImages();
  }

  @override
  Future<LocalAppDataResetReport> deleteAllLocalAppData() async {
    final prefs = await _prefsLoader();
    await reminders?.stopForReset();
    await widgets?.stopForReset();
    await TelemetryService.instance.forgetLocalIdentity();
    await ICloudSyncService.instance.waitForPendingBackup();
    if (!await prefs.clear()) {
      throw StateError('Could not clear local settings');
    }
    await _cancelNotifications();
    await _databaseHelper.clearAllUserData();
    await _workoutDatabaseHelper.clearAllWorkoutData();
    for (final key in AiService.allStorageKeys) {
      await _secureStorage.delete(key: key);
    }
    await _clearLocalFiles();

    return const LocalAppDataResetReport(
      clearedStores: [
        'SharedPreferences settings/state',
        'notifications, widget snapshots, personal media and temporary exports',
        'workout logs, routines, set logs, and custom exercises',
        'nutrition logs, meals, hydration, favorites, and custom foods',
        'measurements, supplements, supplement logs, and goals/history',
        'Health step imports and health export status cache',
        'sleep imports/canonical data/derived analyses',
        'pulse aggregate cache',
        'AI provider keys and model selections stored in secure storage',
      ],
      preservedStores: [
        'bundled app assets',
        'bundled/default exercise catalog rows',
        'bundled/base and remote public food catalog sources',
        'data already exported to Apple Health or Health Connect',
        'external provider data and remote public catalog sources',
      ],
    );
  }
}

class CallbackLocalAppDataResetter implements LocalAppDataResetter {
  CallbackLocalAppDataResetter(this.onDelete);

  final Future<LocalAppDataResetReport> Function() onDelete;

  @override
  Future<LocalAppDataResetReport> deleteAllLocalAppData() => onDelete();
}
