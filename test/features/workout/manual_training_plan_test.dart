import 'package:drift/native.dart';
import 'package:drift/drift.dart' as drift;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:train_libre/data/drift_database.dart';
import 'package:train_libre/features/workout/data/manual_training_plan_repository.dart';
import 'package:train_libre/features/workout/data/sources/workout_local_data_source.dart';
import 'package:train_libre/features/workout/domain/models/manual_training_plan.dart';

void main() {
  late AppDatabase database;
  late ManualTrainingPlanRepository repository;
  const workout = TrainingPlanDay(
    routineSnapshot: {'id': 1, 'name': 'A', 'exercises': []},
  );
  const rest = TrainingPlanDay();

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repository = ManualTrainingPlanRepository(database: database);
  });

  tearDown(() async => database.close());

  test('weekly slots stay on weekdays after a missed day', () async {
    final id = await repository.createPlan(
      name: 'Week',
      kind: TrainingPlanKind.week,
      days: List.filled(7, workout),
    );
    final today = DateTime.now();
    final tomorrow = DateTime(today.year, today.month, today.day + 1);
    final days = await repository.calendar(id, today, tomorrow);
    expect(days, hasLength(2));
    expect(days.first.slotIndex, today.weekday - 1);
    expect(days.last.slotIndex, tomorrow.weekday - 1);
    expect(days.last.status, PlannedDayStatus.planned);
  });

  test(
    'calendar does not project plan days before the first activation',
    () async {
      final id = await repository.createPlan(
        name: 'Week',
        kind: TrainingPlanKind.week,
        days: List.filled(7, workout),
      );
      final today = DateTime.now();
      final yesterday = DateTime(today.year, today.month, today.day - 1);

      final days = await repository.calendar(id, yesterday, today);

      expect(days, hasLength(1));
      expect(DateUtils.isSameDay(days.single.date, today), isTrue);
    },
  );

  test('sequence holds a missed workout until explicit skip', () async {
    final id = await repository.createPlan(
      name: 'Sequence',
      kind: TrainingPlanKind.sequence,
      days: [workout, rest],
    );
    final today = DateTime.now();
    final yesterday = DateTime(today.year, today.month, today.day - 1);
    final activation = await database
        .select(database.trainingPlanActivations)
        .getSingle();
    await (database.update(
      database.trainingPlanActivations,
    )..where((row) => row.id.equals(activation.id))).write(
      TrainingPlanActivationsCompanion(startedOn: drift.Value(yesterday)),
    );
    final plan = (await repository.activePlan())!;
    var days = await repository.calendar(id, yesterday, today);
    expect(days.map((day) => day.slotIndex), [0, 0]);
    await repository.skip(plan, days.first);
    days = await repository.calendar(id, yesterday, today);
    expect(days.first.status, PlannedDayStatus.skipped);
    expect(days.last.slotIndex, 1);
    expect(days.last.status, PlannedDayStatus.rest);
  });

  test(
    'edits append revisions without changing earlier calendar days',
    () async {
      final today = DateTime.now();
      final id = await repository.createPlan(
        name: 'Week',
        kind: TrainingPlanKind.week,
        days: List.filled(7, workout),
      );
      await repository.revisePlan(
        planId: id,
        name: 'Week edited',
        kind: TrainingPlanKind.week,
        days: [rest, workout, workout, workout, workout, workout, workout],
        nextCycle: true,
      );
      expect(await repository.revisions(id), hasLength(2));
      final days = await repository.calendar(id, today, today);
      expect(days.single.day.isRest, false);
    },
  );

  test('only the linked workout resolves a plan occurrence', () async {
    const prescribed = TrainingPlanDay(
      routineSnapshot: {
        'name': 'Push',
        'exercises': [
          {
            'exercise': {
              'id': 1,
              'uuid': 'exercise-1',
              'source': 'user',
              'texts': {
                'en': {'name': 'Press', 'description': ''},
              },
              'category_name': '',
              'primaryMuscles': <String>[],
              'secondaryMuscles': <String>[],
            },
            'setTemplates': [
              {'id': 1, 'set_type': 'normal', 'target_reps': '8-12'},
            ],
          },
        ],
      },
    );
    final id = await repository.createPlan(
      name: 'Linked',
      kind: TrainingPlanKind.sequence,
      days: const [prescribed],
    );
    final plan = (await repository.activePlan())!;
    final today = DateTime.now();

    await database
        .into(database.workoutLogs)
        .insert(
          WorkoutLogsCompanion.insert(
            startTime: today,
            status: const drift.Value('completed'),
          ),
        );
    expect(
      (await repository.calendar(id, today, today)).single.status,
      PlannedDayStatus.planned,
    );

    final day = (await repository.calendar(id, today, today)).single;
    final started = await repository.start(plan, day);
    for (var index = 0; index < 2; index++) {
      await database
          .into(database.setLogs)
          .insert(
            SetLogsCompanion.insert(
              workoutLogId: started.log.id,
              exerciseNameSnapshot: const drift.Value('Press'),
              isCompleted: const drift.Value(true),
              exerciseBlock: const drift.Value(0),
              logOrder: drift.Value(index),
            ),
          );
    }
    await (database.update(database.workoutLogs)
          ..where((row) => row.id.equals(started.log.id)))
        .write(const WorkoutLogsCompanion(status: drift.Value('completed')));
    await repository.reconcileWorkout(started.log.localId);

    expect(
      (await repository.calendar(id, today, today)).single.status,
      PlannedDayStatus.completed,
    );
  });

  test('deleting a started workout reopens its planned day', () async {
    final id = await repository.createPlan(
      name: 'Delete regression',
      kind: TrainingPlanKind.sequence,
      days: const [workout],
    );
    final plan = (await repository.activePlan())!;
    final today = DateTime.now();
    final day = (await repository.calendar(id, today, today)).single;
    final started = await repository.start(plan, day);

    expect(
      (await repository.calendar(id, today, today)).single.status,
      PlannedDayStatus.ongoing,
    );

    await WorkoutLocalDataSource.forTesting(database)
        .deleteWorkoutLog(started.log.localId);

    final reopened = (await repository.calendar(id, today, today)).single;
    expect(reopened.status, PlannedDayStatus.planned);
    expect(reopened.workoutLogId, isNull);
    expect(
      await database.select(database.trainingPlanOccurrences).get(),
      isEmpty,
    );
  });

  test('calendar repairs an orphaned non-skip occurrence', () async {
    final id = await repository.createPlan(
      name: 'Orphan regression',
      kind: TrainingPlanKind.sequence,
      days: const [workout],
    );
    final plan = (await repository.activePlan())!;
    final today = DateTime.now();
    final day = (await repository.calendar(id, today, today)).single;
    final started = await repository.start(plan, day);
    await database.customUpdate(
      'UPDATE training_plan_occurrences SET workout_log_id = NULL '
      'WHERE workout_log_id = ?',
      variables: [drift.Variable.withString(started.log.id)],
      updates: {database.trainingPlanOccurrences},
    );

    final repaired = (await repository.calendar(id, today, today)).single;
    expect(repaired.status, PlannedDayStatus.planned);
    expect(
      await database.select(database.trainingPlanOccurrences).get(),
      isEmpty,
    );
  });

  test('deletePlan removes plan data while optionally keeping routines', () async {
    final routineA = await database
        .into(database.routines)
        .insertReturning(const RoutinesCompanion(name: drift.Value('Push')));
    final routineShared = await database
        .into(database.routines)
        .insertReturning(const RoutinesCompanion(name: drift.Value('Legs')));

    final planId = await repository.createPlan(
      name: 'To Delete',
      kind: TrainingPlanKind.sequence,
      days: [
        TrainingPlanDay(
          routineUuid: routineA.id,
          routineSnapshot: {'id': routineA.localId, 'name': 'Push', 'exercises': []},
        ),
        TrainingPlanDay(
          routineUuid: routineShared.id,
          routineSnapshot: {
            'id': routineShared.localId,
            'name': 'Legs',
            'exercises': [],
          },
        ),
      ],
    );
    await repository.createPlan(
      name: 'Keeper Plan',
      kind: TrainingPlanKind.sequence,
      days: [
        TrainingPlanDay(
          routineUuid: routineShared.id,
          routineSnapshot: {
            'id': routineShared.localId,
            'name': 'Legs',
            'exercises': [],
          },
        ),
      ],
      activate: false,
    );

    await database.customStatement(
      'INSERT INTO curated_template_imports '
      '(template_id, template_version, entity_type, entity_id, author_id, imported_at) '
      'VALUES (?, ?, ?, ?, ?, ?)',
      ['t1', 1, 'plan', planId, 'r56', 1000],
    );
    await database.customStatement(
      'INSERT INTO curated_template_imports '
      '(template_id, template_version, entity_type, entity_id, author_id, imported_at) '
      'VALUES (?, ?, ?, ?, ?, ?)',
      ['t2', 1, 'routine', routineA.id, 'r56', 1000],
    );

    final log = await database
        .into(database.workoutLogs)
        .insertReturning(
          WorkoutLogsCompanion(
            startTime: drift.Value(DateTime.now()),
            routineId: drift.Value(routineA.id),
            routineNameSnapshot: const drift.Value('Push'),
          ),
        );

    final associated = await repository.associatedRoutines(planId);
    expect(associated.exclusive.map((r) => r.localId), [routineA.localId]);
    expect(associated.sharedWithOtherPlans.map((r) => r.localId), [
      routineShared.localId,
    ]);

    await repository.deletePlan(planId);
    expect(await repository.loadPlan(planId), isNull);
    expect(await database.select(database.routines).get(), hasLength(2));
    expect(
      await (database.select(database.curatedTemplateImports)
            ..where((t) => t.entityType.equals('plan')))
          .get(),
      isEmpty,
    );

    final secondPlanId = await repository.createPlan(
      name: 'Delete With Routine',
      kind: TrainingPlanKind.sequence,
      days: [
        TrainingPlanDay(
          routineUuid: routineA.id,
          routineSnapshot: {'id': routineA.localId, 'name': 'Push', 'exercises': []},
        ),
      ],
    );
    await repository.deletePlan(
      secondPlanId,
      deleteRoutineLocalIds: {routineA.localId},
    );

    final remainingRoutines = await database.select(database.routines).get();
    expect(remainingRoutines.map((r) => r.localId), [routineShared.localId]);
    expect(
      await (database.select(database.curatedTemplateImports)
            ..where((t) => t.entityType.equals('routine')))
          .get(),
      isEmpty,
    );
    final updatedLog = await (database.select(database.workoutLogs)
          ..where((t) => t.localId.equals(log.localId)))
        .getSingle();
    expect(updatedLog.routineId, isNull);
    expect(updatedLog.routineNameSnapshot, 'Push');
  });
  test('diary retains recorded plan day after deactivation, switching and deletion', () async {
    final now = DateTime.now();
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final id = await repository.createPlan(
      name: 'Original',
      kind: TrainingPlanKind.week,
      days: List.filled(7, workout),
    );
    final activation = await database
        .select(database.trainingPlanActivations)
        .getSingle();
    await (database.update(
      database.trainingPlanActivations,
    )..where((t) => t.id.equals(activation.id))).write(
      TrainingPlanActivationsCompanion(startedOn: drift.Value(yesterday)),
    );
    final plan = (await repository.activePlan())!;
    final day = (await repository.calendar(id, yesterday, yesterday)).single;
    final started = await repository.start(plan, day);
    await (database.update(
      database.workoutLogs,
    )..where((t) => t.id.equals(started.log.id))).write(
      WorkoutLogsCompanion(
        status: const drift.Value('completed'),
        endTime: drift.Value(now),
      ),
    );
    await repository.reconcileWorkout(started.log.localId);
    await repository.deactivate(id);
    expect(
      (await repository.diaryDay(yesterday))?.$2.workoutLogId,
      started.log.localId,
    );
    expect(await repository.diaryDay(now), isNull);
    await repository.createPlan(
      name: 'New',
      kind: TrainingPlanKind.week,
      days: List.filled(7, rest)..[0] = workout,
    );
    expect((await repository.diaryDay(yesterday))?.$1.id, id);
    await repository.deletePlan(id);
    expect(await repository.loadPlan(id), isNull);
    expect((await repository.allPlans()).any((plan) => plan.id == id), isFalse);
    final archived = (await repository.diaryDay(yesterday))!;
    expect(archived.$3, isTrue);
    expect(archived.$2.workoutLogId, started.log.localId);
    expect(archived.$2.status, PlannedDayStatus.partial);
  });

  test('recorded workout wins when plans change on the same day', () async {
    final id = await repository.createPlan(
      name: 'First',
      kind: TrainingPlanKind.sequence,
      days: [workout],
    );
    final plan = (await repository.activePlan())!;
    final day = (await repository.calendar(
      id,
      DateTime.now(),
      DateTime.now(),
    )).single;
    final started = await repository.start(plan, day);
    await (database.update(
      database.workoutLogs,
    )..where((t) => t.id.equals(started.log.id))).write(
      WorkoutLogsCompanion(
        status: const drift.Value('completed'),
        endTime: drift.Value(DateTime.now()),
      ),
    );
    await repository.createPlan(
      name: 'Second',
      kind: TrainingPlanKind.sequence,
      days: [workout],
    );
    final result = (await repository.diaryDay(DateTime.now()))!;
    expect(result.$1.id, id);
    expect(result.$2.workoutLogId, started.log.localId);
  });
}
