// lib/features/workout/data/workout_repository.dart
import '../../exercise_catalog/domain/models/exercise.dart';
import '../domain/models/routine.dart';
import '../domain/models/routine_folder.dart';
import '../domain/models/set_log.dart';
import '../domain/models/workout_log.dart';
import 'sources/workout_local_data_source.dart';
import '../domain/repositories/workout_repository.dart';
import '../domain/classification/set_load.dart';

/// Concrete implementation of [IWorkoutRepository] implementing workout database transactions.
class WorkoutRepository
    implements
        IWorkoutRepository,
        WorkoutExerciseReplacementRepository,
        WorkoutExerciseBlockNotesRepository,
        WorkoutPinnedExerciseNotesRepository,
        ProgressionHistoryRepository,
        ProgressionPrescriptionRepository,
        WorkoutFinalizationRepository,
        RoutineFolderRepository {
  @override
  Future<BodyweightHistory> getBodyweightHistory() =>
      _localDataSource.getBodyweightHistory();

  final WorkoutLocalDataSource _localDataSource;

  WorkoutRepository({required this._localDataSource});

  @override
  Future<WorkoutLog?> getOngoingWorkout() =>
      _localDataSource.getOngoingWorkout();

  @override
  Future<int> insertSetLog(SetLog log) => _localDataSource.insertSetLog(log);

  @override
  Future<List<SetLog>> getSetLogsForWorkout(int workoutLogId) =>
      _localDataSource.getSetLogsForWorkout(workoutLogId);

  @override
  Stream<List<SetLog>> watchSetLogsForWorkout(int workoutLogId) =>
      _localDataSource.watchSetLogsForWorkout(workoutLogId);

  @override
  Future<Routine?> getRoutineByName(String name) =>
      _localDataSource.getRoutineByName(name);

  @override
  Future<Exercise?> resolveExerciseForSetLog(SetLog log) =>
      _localDataSource.resolveExerciseForSetLog(log);

  @override
  Future<Exercise?> getExerciseByName(String name) =>
      _localDataSource.getExerciseByName(name);

  @override
  Future<String?> getExerciseUuidByLocalId(int localId) =>
      _localDataSource.getExerciseUuidByLocalId(localId);

  @override
  Future<Map<String, double>> getExerciseBests(
    String exerciseName, {
    String? altName,
    String? exerciseUuid,
  }) => _localDataSource.getExerciseBests(
    exerciseName,
    altName: altName,
    exerciseUuid: exerciseUuid,
  );

  @override
  Future<void> replaceExerciseBlock(List<SetLog> sets) =>
      _localDataSource.replaceExerciseBlock(sets);

  @override
  Future<void> updateSetLogs(List<SetLog> logs) =>
      _localDataSource.updateSetLogs(logs);

  @override
  Future<void> deleteSetLogs(List<int> ids) =>
      _localDataSource.deleteSetLogs(ids);

  @override
  Future<void> finishWorkout(int logId, {String? title, String? notes}) =>
      _localDataSource.finishWorkout(logId, title: title, notes: notes);

  @override
  Future<List<SetLog>> finalizeWorkout({
    required int workoutLogId,
    required List<SetLog> sets,
    required List<int> discardSetIds,
    String? title,
    String? notes,
  }) => _localDataSource.finalizeWorkout(
    workoutLogId: workoutLogId,
    sets: sets,
    discardSetIds: discardSetIds,
    title: title,
    notes: notes,
  );

  @override
  Future<void> updatePauseTime(int routineExerciseId, int? seconds) =>
      _localDataSource.updatePauseTime(routineExerciseId, seconds);

  @override
  Future<void> updateRoutineExerciseNotes(
    int routineExerciseId,
    String? notes,
  ) => _localDataSource.updateRoutineExerciseNotes(routineExerciseId, notes);

  @override
  Future<void> saveWorkoutExerciseNote({
    required int workoutLogId,
    required String exerciseName,
    required String? notes,
  }) => _localDataSource.saveWorkoutExerciseNote(
    workoutLogId: workoutLogId,
    exerciseName: exerciseName,
    notes: notes,
  );

  @override
  Future<Map<String, String>> getWorkoutExerciseNotes(int workoutLogId) =>
      _localDataSource.getWorkoutExerciseNotes(workoutLogId);

  @override
  Future<Map<int, String>> getWorkoutExerciseNotesByBlock(int workoutLogId) =>
      _localDataSource.getWorkoutExerciseNotesByBlock(workoutLogId);

  @override
  Future<void> saveWorkoutExerciseNoteByBlock({
    required int workoutLogId,
    required int exerciseBlock,
    required String exerciseName,
    required String? notes,
  }) => _localDataSource.saveWorkoutExerciseNote(
    workoutLogId: workoutLogId,
    exerciseBlock: exerciseBlock,
    exerciseName: exerciseName,
    notes: notes,
  );

  @override
  Future<void> savePinnedExerciseNote({
    required String exerciseUuid,
    required String? notes,
  }) => _localDataSource.savePinnedExerciseNote(
    exerciseUuid: exerciseUuid,
    notes: notes,
  );

  @override
  Future<void> saveProgressionConfig(
    String prescriptionKey,
    String data, {
    bool equipmentOnly = false,
  }) => _localDataSource.saveProgressionConfig(
    prescriptionKey,
    data,
    equipmentOnly: equipmentOnly,
  );

  @override
  Future<void> initializeProgressionConfig(
    int routineExerciseId,
    String data,
  ) => _localDataSource.initializeProgressionConfig(routineExerciseId, data);

  @override
  Future<List<SetLog>> getProgressionHistory({
    required String exerciseId,
    required String exerciseNameSnapshot,
  }) => _localDataSource.getProgressionHistory(
    exerciseId: exerciseId,
    exerciseNameSnapshot: exerciseNameSnapshot,
  );

  @override
  Future<List<SetLog>> getLastSetsForExercise({
    required String? exerciseId,
    required String exerciseNameSnapshot,
  }) => _localDataSource.getLastSetsForExercise(
    exerciseId: exerciseId,
    exerciseNameSnapshot: exerciseNameSnapshot,
  );

  @override
  Future<List<WorkoutLog>> getWorkoutLogsForDateRange(
    DateTime start,
    DateTime end,
  ) => _localDataSource.getWorkoutLogsForDateRange(start, end);

  @override
  Stream<List<WorkoutLog>> watchFullWorkoutLogs() =>
      _localDataSource.watchFullWorkoutLogs();

  @override
  Stream<List<Routine>> watchAllRoutines() =>
      _localDataSource.watchAllRoutines();

  @override
  Stream<List<Routine>> watchAllRoutinesWithDetails() =>
      _localDataSource.watchAllRoutinesWithDetails();

  @override
  Future<void> touchRoutineLastUsed(int routineId, [DateTime? time]) =>
      _localDataSource.touchRoutineLastUsed(routineId, time);

  @override
  Stream<List<WorkoutLog>> watchWorkoutLogsForDateRange(
    DateTime start,
    DateTime end,
  ) => _localDataSource.watchWorkoutLogsForDateRange(start, end);

  @override
  Future<Routine?> getRoutineByUuid(String uuid) =>
      _localDataSource.getRoutineByUuid(uuid);

  @override
  Future<void> syncRoutineWithWorkout({
    required String routineUuid,
    required int workoutLogId,
  }) => _localDataSource.syncRoutineWithWorkout(
    routineUuid: routineUuid,
    workoutLogId: workoutLogId,
  );

  @override
  Future<Routine> createRoutineFromWorkout({
    required int workoutLogId,
    required String name,
  }) => _localDataSource.createRoutineFromWorkout(
    workoutLogId: workoutLogId,
    name: name,
  );

  @override
  Future<void> updateWorkoutLogPhotos(int logId, List<String> paths) =>
      _localDataSource.updateWorkoutLogPhotos(logId, paths);

  @override
  Stream<List<RoutineFolder>> watchRoutineFolders() =>
      _localDataSource.watchRoutineFolders();

  @override
  Future<RoutineFolder> createRoutineFolder(String name) =>
      _localDataSource.createRoutineFolder(name);

  @override
  Future<void> renameRoutineFolder(String folderUuid, String newName) =>
      _localDataSource.renameRoutineFolder(folderUuid, newName);

  @override
  Future<void> deleteRoutineFolder(String folderUuid) =>
      _localDataSource.deleteRoutineFolder(folderUuid);

  @override
  Future<void> moveRoutineToFolder({
    required int routineId,
    required String? targetFolderId,
    required int targetIndex,
  }) => _localDataSource.moveRoutineToFolder(
    routineId: routineId,
    targetFolderId: targetFolderId,
    targetIndex: targetIndex,
  );
}
