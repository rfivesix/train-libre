import 'dart:async';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:train_libre/data/drift_database.dart' hide MacroEntry;
import 'package:train_libre/features/diary/data/sources/diary_local_data_source.dart';
import 'package:train_libre/features/diary/domain/models/macro_entry.dart';
import 'package:train_libre/features/profile/data/goal_repository_impl.dart';
import 'package:train_libre/services/diary_reminder_plan.dart';
import 'package:train_libre/services/diary_reminder_service.dart';
import 'package:train_libre/services/notification_navigation.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final day = DateTime(2026, 12, 14);
  const all = DiaryReminderPlan(
    times: {
      DiaryReminder.water: 540,
      DiaryReminder.weight: 480,
      DiaryReminder.food: 1200,
      DiaryReminder.protein: 1140,
    },
  );

  test('quiet hours span midnight, with an exclusive end', () {
    const quiet = QuietHours(enabled: true);
    expect(quiet.includes(22 * 60), isTrue);
    expect(quiet.includes(6 * 60 + 59), isTrue);
    expect(quiet.includes(7 * 60), isFalse);
    const lunch = QuietHours(enabled: true, start: 720, end: 780);
    expect(lunch.includes(720), isTrue);
    expect(lunch.includes(780), isFalse);
    const plan = DiaryReminderPlan(
      times: {DiaryReminder.food: 1320, DiaryReminder.weight: 420},
      quiet: quiet,
    );
    expect(
      plan.alarmsFor(day, const DiarySnapshot(), day).single.kind,
      DiaryReminder.weight,
    );
  });

  test('water threshold, goal, time window and no catch-up', () {
    const water = DiaryReminderPlan(times: {DiaryReminder.water: 540});
    List<int> hours(int ml, {int goal = 2000, int now = 8}) => water
        .alarmsFor(
          day,
          DiarySnapshot(waterGoal: goal, waterMl: ml),
          DateTime(2026, 12, 14, now),
        )
        .map((a) => a.time.hour)
        .toList();
    expect(hours(750), [15, 17, 19, 21]);
    expect(hours(751), [17, 19, 21]);
    expect(hours(0, now: 17), [19, 21]);
    expect(hours(2000), isEmpty);
    expect(hours(0, goal: 0), isEmpty);
    const short = DiaryReminderPlan(
      times: {DiaryReminder.water: 540},
      waterEnd: 600,
    );
    expect(
      short
          .alarmsFor(day, const DiarySnapshot(waterGoal: 2000), day)
          .single
          .time
          .hour,
      10,
    );
  });

  test('protein requires food, <80% and at least 15 g missing', () {
    List<DiaryReminder> types(
      int protein, {
      int goal = 100,
      bool food = true,
    }) => all
        .alarmsFor(
          day,
          DiarySnapshot(
            hasFood: food,
            protein: protein,
            proteinGoal: goal,
            weighed: true,
          ),
          day,
        )
        .map((a) => a.kind)
        .toList();
    expect(types(0, food: false), [DiaryReminder.food]);
    expect(types(79), [DiaryReminder.protein]);
    expect(types(80), isEmpty);
    expect(types(36, goal: 50), isEmpty);
    expect(types(35, goal: 50), [DiaryReminder.protein]);
    expect(types(0, goal: 0), isEmpty);
  });

  group('local diary', () {
    late AppDatabase db;
    late DiaryReminderService service;
    late List<List<DiaryAlarm>> writes;
    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      db = AppDatabase(NativeDatabase.memory());
      writes = [];
      service = DiaryReminderService(
        db,
        replace: (alarms) async {
          writes.add(alarms);
        },
      );
      await db
          .into(db.dailyGoalsHistory)
          .insert(
            DailyGoalsHistoryCompanion(
              targetCalories: const Value(2000),
              targetCarbs: const Value(250),
              targetFat: const Value(70),
              targetProtein: const Value(100),
              targetWater: const Value(2000),
              targetSteps: const Value(7000),
              createdAt: Value(day),
            ),
          );
    });
    tearDown(() async {
      service.dispose();
      await db.close();
    });

    test(
      'weight and macro changes clear and restore only the matching day',
      () async {
        final source = DiaryLocalDataSource(db);
        final drink = MacroEntry(
          id: 'milk',
          timestamp: day,
          mealType: 'mealtypeBreakfast',
          calories: 40,
          protein: 4,
          fat: 1,
          carbs: 4,
          calculatedNutrient: 'calories',
          isFluid: true,
          amount: 250,
          amountUnit: 'ml',
        );
        await source.insertMacroEntry(drink);
        final initial = await service.snapshot(day, all);
        expect(initial.hasFood, isFalse);
        expect(initial.waterMl, 250);
        expect(initial.weighed, isFalse);
        await db
            .into(db.measurements)
            .insert(
              MeasurementsCompanion(
                type: const Value('weight'),
                date: Value(DateTime(2026, 12, 14, 7)),
                value: const Value(80),
                unit: const Value('kg'),
              ),
            );
        final meal = drink.copyWith(
          id: 'food',
          isFluid: false,
          amount: 200.0,
          amountUnit: 'g',
          protein: 30,
        );
        await source.insertMacroEntry(meal);
        final logged = await service.snapshot(day, all);
        expect(logged.weighed, isTrue);
        expect(logged.hasFood, isTrue);
        expect(logged.protein, 70);
        expect(logged.proteinGoal, 100);
        expect(
          all.alarmsFor(day, logged, day).map((a) => a.kind),
          contains(DiaryReminder.protein),
        );
        await source.updateMacroEntry(meal.copyWith(protein: 40));
        final updated = await service.snapshot(day, all);
        expect(
          all.alarmsFor(day, updated, day).map((a) => a.kind),
          isNot(contains(DiaryReminder.protein)),
        );
        await source.deleteMacroEntry('food');
        final removed = await service.snapshot(day, all);
        expect(removed.hasFood, isFalse);
        expect(removed.weighed, isTrue);
        final tomorrow = await service.snapshot(DateTime(2026, 12, 15), all);
        expect(tomorrow.weighed, isFalse);
        expect(tomorrow.waterMl, 0);
      },
    );

    test('opt-in, finite queue, stable IDs and cancellation', () async {
      await service.synchronize();
      expect(writes, isEmpty);
      final prefs = await SharedPreferences.getInstance();
      for (final rule in DiaryReminder.values) {
        await prefs.setBool(rule.enabledKey, true);
      }
      await service.synchronize();
      final alarms = writes.single;
      expect(alarms.length, DiaryReminderService.budget);
      final ids = alarms.map((a) => a.id).toSet();
      expect(ids.length, alarms.length);
      expect(ids.every((id) => id >= 500000000 && id < 900000000), isTrue);
      await service.synchronize();
      expect(writes.last.map((a) => a.id).toSet(), ids);
      for (final rule in DiaryReminder.values) {
        await prefs.setBool(rule.enabledKey, false);
      }
      await service.synchronize();
      expect(writes.last, isEmpty);
    });

    test('reset waits for active scheduling and blocks later writes', () async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(DiaryReminder.food.enabledKey, true);
      final started = Completer<void>();
      final finish = Completer<void>();
      final events = <String>[];
      final scheduler = DiaryReminderService(
        db,
        replace: (alarms) async {
          if (!started.isCompleted) started.complete();
          await finish.future;
          events.add('scheduled');
        },
      );
      final work = scheduler.synchronize();
      await started.future;
      final queued = scheduler.synchronize();
      final reset = scheduler.stopForReset().then(
        (_) => events.add('cancelled'),
      );
      await Future<void>.delayed(Duration.zero);
      expect(events, isEmpty);
      finish.complete();
      await Future.wait([work, queued, reset]);
      await scheduler.synchronize();
      expect(events, ['scheduled', 'cancelled']);
    });

    test('clearing preferences cancels scheduled reminders', () async {
      final p = await SharedPreferences.getInstance();
      int pending = 0;
      final svc = DiaryReminderService(
        db,
        replace: (a) async {
          pending = a.length;
        },
      );
      await p.setBool('notify_diary_food', true);
      await svc.synchronize();
      expect(pending, greaterThan(0));
      await p.clear();

      await svc.synchronize();
      svc.dispose();
      expect(pending, 0);
    });
    test('tap opens diary', () async {
      final router = AppNotificationRouter(GoalRepositoryImpl(database: db));
      const payload = AppNotificationPayload(
        type: AppNotificationType.diaryReminder,
      );
      expect(
        await router.resolve(AppNotificationPayload.tryParse(payload.encode())),
        isA<DiaryNotificationDestination>(),
      );
    });
  });
}
