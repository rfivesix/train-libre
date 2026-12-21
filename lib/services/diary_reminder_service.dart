import 'dart:async';

import 'package:drift/drift.dart' show TableUpdate;
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/drift_database.dart';
import '../features/diary/data/sources/diary_local_data_source.dart';
import '../features/diary/data/sources/product_local_data_source.dart';
import '../features/diary/domain/calculate_daily_nutrition_use_case.dart';
import 'diary_reminder_plan.dart';
import 'local_notification_service.dart';

/// Recompute from the same diary records after imports, edits and deletions,
/// including writes outside the diary UI. Keep only one scheduler in flight.
class DiaryReminderService {
  DiaryReminderService(this.database, {this.replace = _replace});
  final AppDatabase database;
  final Future<void> Function(List<DiaryAlarm>) replace;
  static Future<void> _replace(List<DiaryAlarm> alarms) =>
      LocalNotificationService.instance.replaceDiaryReminders(alarms);

  StreamSubscription<Set<TableUpdate>>? _subscription;
  Timer? _timer;
  Future<void>? _current;
  bool _dirty = false;
  bool _hasScheduled = false;
  bool _stopped = false;

  /// Drain in-flight writes before the operating system cancels all alarms.
  Future<void> stopForReset() async {
    _stopped = true;
    _dirty = false;
    dispose();
    await _current;
  }

  void start() {
    _subscription ??= database.tableUpdates().listen((changes) {
      const tables = {
        'nutrition_logs',
        'fluid_logs',
        'macro_entries',
        'measurements',
        'daily_goals_history',
        'app_settings',
        'user_food_overrides',
        'products',
      };
      if (!changes.any((change) => tables.contains(change.table))) return;
      _timer?.cancel();
      _timer = Timer(const Duration(milliseconds: 200), synchronize);
    });
  }

  void dispose() {
    _timer?.cancel();
    _subscription?.cancel();
    _subscription = null;
  }

  void flush() {
    if (_timer?.isActive == true) unawaited(synchronize());
  }

  Future<void> synchronize() {
    if (_stopped) return Future.value();
    _timer?.cancel();
    _dirty = true;
    return _current ??= _run().whenComplete(() => _current = null);
  }

  Future<void> _run() async {
    while (_dirty) {
      _dirty = false;
      try {
        final prefs = await SharedPreferences.getInstance();
        final plan = DiaryReminderPlan.read(prefs);
        const scheduled = 'notify_diary_scheduled';
        if (plan.times.isEmpty) {
          if (_hasScheduled || prefs.getBool(scheduled) == true) {
            await replace([]);
            _hasScheduled = false;
            await prefs.remove(scheduled);
          }
          continue;
        }
        final alarms = await forecast(plan, DateTime.now());
        if (!_dirty && !_stopped) {
          _hasScheduled = true;
          if (prefs.getBool(scheduled) != true) {
            await prefs.setBool(scheduled, true);
          }
          await replace(alarms);
        }
      } catch (error) {
        debugPrint('Diary reminder scheduling failed: $error');
      }
    }
  }

  /// Reserve room for 29 workout days, 8 weekly reviews, two goal dates
  /// and the active rest timer within the iOS pending notification limit.
  static const budget = 22;
  Future<List<DiaryAlarm>> forecast(
    DiaryReminderPlan plan,
    DateTime now,
  ) async {
    final alarms = <DiaryAlarm>[];
    for (var i = 0; i < 7 && alarms.length < budget; i++) {
      final day = DateTime(now.year, now.month, now.day + i);
      final data = await snapshot(day, plan);
      alarms.addAll(plan.alarmsFor(day, data, now));
    }
    return alarms.take(budget).toList();
  }

  Future<DiarySnapshot> snapshot(DateTime day, DiaryReminderPlan plan) async {
    final diary = DiaryLocalDataSource(database);
    final enabled = plan.times.containsKey;
    final water = enabled(DiaryReminder.water);
    final protein = enabled(DiaryReminder.protein);
    final goals = water || protein ? await diary.getGoalsForDate(day) : null;
    final weighed =
        enabled(DiaryReminder.weight) &&
        await diary.hasWeightMeasurementForDate(day);
    final fluids = water || protein || enabled(DiaryReminder.food)
        ? await diary.getFluidEntriesForDate(day)
        : null;
    final waterMl =
        fluids?.fold<int>(0, (n, entry) => n + entry.quantityInMl) ?? 0;
    var hasFood = false;
    var grams = 0;
    if (enabled(DiaryReminder.food) || protein) {
      final foods = await diary.getEntriesForDate(day);
      final macros = await diary.getMacroEntriesForDate(day);
      final drinkIds = fluids!.map((e) => e.linkedFoodEntryId).nonNulls.toSet();
      hasFood =
          foods.any((e) => !drinkIds.contains(e.id)) ||
          macros.any((e) => !e.isFluid);
      if (hasFood && protein) {
        final products = ProductLocalDataSource(database);
        final current = await products.getProductsByBarcodes(
          foods.map((e) => e.barcode).toSet().toList(),
        );
        final archive = await products.getProductsByArchiveIds(
          foods.map((e) => e.archiveLocalId).nonNulls.toSet().toList(),
        );
        grams = CalculateDailyNutritionUseCase()
            .execute(
              goals: null,
              targetSugar: 0,
              targetFiber: 0,
              targetSalt: 0,
              targetCaffeine: 0,
              foodEntries: foods,
              macroEntries: macros,
              fluidEntries: fluids,
              foodProductsByBarcode: {for (final f in current) f.barcode: f},
              foodProductsByArchiveLocalId: archive,
              workoutLogs: const [],
              supplementsForDate: const [],
              allSupplements: const [],
              todaysSupplementLogs: const [],
            )
            .summary
            .protein;
      }
    }
    return DiarySnapshot(
      hasFood: hasFood,
      weighed: weighed,
      waterMl: waterMl,
      waterGoal: goals?.targetWater ?? 0,
      protein: grams,
      proteinGoal: goals?.targetProtein ?? 0,
    );
  }
}
