import "../../services/unit_service.dart";

import 'package:intl/intl.dart';

import '../exercise_catalog/domain/models/exercise.dart';
import '../workout/domain/models/set_log.dart';
import '../workout/domain/models/exercise_block_key.dart';
import '../workout/domain/models/workout_log.dart';
import '../workout/domain/models/workout_exercise_notes.dart';
import '../../util/time_util.dart';
import 'share_labels.dart';
import 'share_set_type.dart';

class WorkoutShareFormatter {
  const WorkoutShareFormatter(
    this.labels, {
    this.locale,
    this.exerciseDetails = const {},
    required this.unitService,
  });

  final ShareLabels labels;
  final String? locale;
  final Map<String, Exercise> exerciseDetails;
  final UnitService unitService;

  String _exerciseName(String rawName) {
    final exercise = exerciseDetails[rawName];
    if (exercise == null) return rawName;
    final name = exercise.localizedNameFor(
      (locale ?? 'en').toLowerCase().split(RegExp('[-_]')).first,
    );
    return name.trim().isNotEmpty ? name : rawName;
  }

  String format(WorkoutLog workout) {
    final completedSets = _completedSets(workout);
    final exerciseGroups = _groupByExercise(completedSets);
    final buffer = StringBuffer()
      ..writeln(_workoutName(workout))
      ..writeln(_dateDurationLine(workout));

    if (workout.notes?.trim().isNotEmpty == true) {
      buffer
        ..writeln()
        ..writeln('${labels.notes}: ${workout.notes!.trim()}');
    }

    final volume = totalVolume(workout);
    if (volume > 0) {
      buffer.writeln('${labels.volume}: ${_formatWeight(volume)}');
    }

    final stats = <String>[];
    if (exerciseGroups.isNotEmpty) {
      stats.add('${exerciseGroups.length} ${labels.exercises}');
    }
    if (completedSets.isNotEmpty) {
      stats.add('${completedSets.length} ${labels.sets}');
    }
    if (stats.isNotEmpty) {
      buffer.writeln(stats.join(' · '));
    }
    buffer.writeln();

    final entries = exerciseGroups.entries.toList();
    for (var entryIndex = 0; entryIndex < entries.length; entryIndex++) {
      final entry = entries[entryIndex];
      final label = _supersetLabelAt(entries, entryIndex);
      final prefix = label == null ? '' : '$label · ';
      buffer.writeln('$prefix${_exerciseName(entry.key.exerciseName)}');
      final workoutNote = entry.key.exerciseBlock == null
          ? null
          : workout.exerciseNotesByBlock[entry.key.exerciseBlock!];
      if (workoutNote?.trim().isNotEmpty == true) {
        buffer.writeln('${labels.notes}: ${WorkoutExerciseNotes.display(workoutNote!).trim()}');
      }
      final pauseTimes =
          entry.value
              .map((set) => set.restTimeSeconds)
              .whereType<int>()
              .toSet()
              .toList()
            ..sort();
      if (pauseTimes.isNotEmpty) {
        final formattedPauseTimes = pauseTimes
            .map(
              (seconds) =>
                  seconds > 0 ? formatPauseDuration(seconds) : labels.timerOff,
            )
            .join(' / ');
        buffer.writeln('${labels.pauseTimer}: $formattedPauseTimes');
      }
      for (var index = 0; index < entry.value.length; index += 1) {
        buffer.writeln(
          '${labels.setNumber(index + 1)}: ${_formatSetLine(entry.value[index])}',
        );
      }
      buffer.writeln();
    }

    buffer
      ..writeln(labels.sharedWithTrainLibre)
      ..write(labels.githubUrl);
    return buffer.toString();
  }

  WorkoutShareStats stats(WorkoutLog workout) {
    final completedSets = _completedSets(workout);
    return WorkoutShareStats(
      title: _workoutName(workout),
      date: workoutDate(workout),
      duration: _formatWorkoutDuration(workout),
      volume: totalVolume(workout) > 0
          ? _formatWeight(totalVolume(workout))
          : null,
      exerciseCount: _groupByExercise(completedSets).length,
      setCount: completedSets.length,
    );
  }

  List<WorkoutShareExerciseSummary> imageExerciseSummaries(
    WorkoutLog workout, {
    int visibleExerciseLimit = 6,
  }) {
    final groups = _groupByExercise(_completedSets(workout));
    return groups.entries
        .take(visibleExerciseLimit)
        .map((entry) {
          return WorkoutShareExerciseSummary(
            name: _exerciseName(entry.key.exerciseName),
            detail: '${entry.value.length}x',
          );
        })
        .toList(growable: false);
  }

  List<WorkoutShareExerciseSummary> topVolumeSummaries(
    WorkoutLog workout, {
    int visibleExerciseLimit = 4,
  }) {
    final groups = _groupByExercise(_completedSets(workout));
    final summaries =
        groups.entries.map((entry) {
          final volume = entry.value.fold<double>(
            0,
            (sum, set) => sum + ((set.weightKg ?? 0) * (set.reps ?? 0)),
          );
          return WorkoutShareExerciseSummary(
            name: _exerciseName(entry.key.exerciseName),
            detail: volume > 0
                ? _formatWeight(volume)
                : '${entry.value.length}x',
          );
        }).toList()..sort((a, b) {
          final av = _parseFormattedWeight(a.detail);
          final bv = _parseFormattedWeight(b.detail);
          return bv.compareTo(av);
        });
    return summaries.take(visibleExerciseLimit).toList(growable: false);
  }

  List<MuscleVolumeSummary> muscleVolumeSummaries(
    WorkoutLog workout,
    Map<String, Exercise> exerciseDetails, {
    int visibleMuscleLimit = 6,
  }) {
    final volumeByMuscle = <String, double>{};
    for (final set in _completedSets(workout)) {
      final volume = (set.weightKg ?? 0) * (set.reps ?? 0);
      if (volume <= 0) continue;

      final exercise = exerciseDetails[set.exerciseName];
      final muscles =
          exercise?.primaryMuscles
              .map((muscle) => muscle.trim())
              .where((muscle) => muscle.isNotEmpty)
              .toList(growable: false) ??
          const <String>[];

      if (muscles.isEmpty) {
        volumeByMuscle.update(
          'Other',
          (value) => value + volume,
          ifAbsent: () => volume,
        );
      } else {
        for (final muscle in muscles) {
          volumeByMuscle.update(
            muscle,
            (value) => value + volume,
            ifAbsent: () => volume,
          );
        }
      }
    }

    final summaries =
        volumeByMuscle.entries
            .map(
              (entry) => MuscleVolumeSummary(
                name: entry.key,
                volume: entry.value,
                formattedVolume: _formatWeight(entry.value),
              ),
            )
            .toList()
          ..sort((a, b) => b.volume.compareTo(a.volume));

    return summaries.take(visibleMuscleLimit).toList(growable: false);
  }

  String imageSummaryLine(WorkoutLog workout) {
    final workoutStats = stats(workout);
    return [
      if (workoutStats.duration != null) workoutStats.duration,
      if (workoutStats.volume != null) workoutStats.volume,
      if (workoutStats.setCount > 0) '${workoutStats.setCount} ${labels.sets}',
    ].join(' · ');
  }

  String workoutTitle(WorkoutLog workout) => _workoutName(workout);

  String workoutDate(WorkoutLog workout) {
    return DateFormat.yMMMd(locale).format(workout.startTime);
  }

  int remainingExerciseCount(WorkoutLog workout, int visibleExerciseLimit) {
    final count = _groupByExercise(_completedSets(workout)).length;
    final remaining = count - visibleExerciseLimit;
    return remaining > 0 ? remaining : 0;
  }

  double totalVolume(WorkoutLog workout) {
    return _completedSets(workout).fold<double>(
      0,
      (sum, set) => sum + ((set.weightKg ?? 0) * (set.reps ?? 0)),
    );
  }

  List<SetLog> _completedSets(WorkoutLog workout) {
    return workout.sets
        .where((set) => set.isCompleted != false)
        .toList(growable: false);
  }

  String _workoutName(WorkoutLog workout) {
    final name = workout.routineName?.trim();
    return name == null || name.isEmpty ? labels.freeWorkoutTitle : name;
  }

  String _dateDurationLine(WorkoutLog workout) {
    final date = DateFormat.yMMMEd(locale).add_Hm().format(workout.startTime);
    final duration = _formatWorkoutDuration(workout);
    return duration == null ? date : '$date · $duration';
  }

  String? _formatWorkoutDuration(WorkoutLog workout) {
    final duration = workout.endTime?.difference(workout.startTime);
    if (duration == null || duration.inSeconds <= 0) return null;
    return _formatMinutes(duration);
  }

  Map<ExerciseBlockKey, List<SetLog>> _groupByExercise(List<SetLog> sets) {
    final groups = <ExerciseBlockKey, List<SetLog>>{};
    final sorted = [...sets]
      ..sort((a, b) {
        final order = (a.logOrder ?? 0).compareTo(b.logOrder ?? 0);
        return order != 0 ? order : a.exerciseName.compareTo(b.exerciseName);
      });
    for (final set in sorted) {
      final exerciseName = set.exerciseName.trim();
      if (exerciseName.isEmpty) continue;
      final key = ExerciseBlockKey(
        exerciseBlock: set.exerciseBlock,
        exerciseName: exerciseName,
      );
      groups.putIfAbsent(key, () => <SetLog>[]).add(set);
    }
    return groups;
  }

  String? _supersetLabelAt(
    List<MapEntry<ExerciseBlockKey, List<SetLog>>> entries,
    int index,
  ) {
    final groups = [
      for (final entry in entries) entry.value.first.supersetGroup,
    ];
    final group = groups[index];
    if (group == null) return null;
    final memberIndices = <int>[
      for (var i = 0; i < groups.length; i++)
        if (groups[i] == group) i,
    ];
    if (memberIndices.length < 2 ||
        memberIndices.last - memberIndices.first + 1 != memberIndices.length) {
      return null;
    }
    final groupOrder = <int>[];
    for (final value in groups.whereType<int>()) {
      if (!groupOrder.contains(value)) groupOrder.add(value);
    }
    final groupIndex = groupOrder.indexOf(group);
    return '${_supersetLetter(groupIndex)}${index - memberIndices.first + 1}';
  }

  String _supersetLetter(int index) {
    var value = index + 1;
    final codes = <int>[];
    while (value > 0) {
      value--;
      codes.add(65 + value % 26);
      value ~/= 26;
    }
    return String.fromCharCodes(codes.reversed);
  }

  String _formatSetLine(SetLog set) {
    final parts = <String>[];
    final hasWeight = set.weightKg != null && set.weightKg! > 0;
    final hasReps = set.reps != null && set.reps! > 0;
    final hasDistance = set.distanceKm != null && set.distanceKm! > 0;
    final hasDuration = set.durationSeconds != null && set.durationSeconds! > 0;

    if (hasWeight && hasReps) {
      final dispW = unitService.convertDisplayValue(
        set.weightKg!,
        UnitDimension.weight,
      );
      parts.add('${_formatNumber(dispW)} ${labels.kg} x ${set.reps}');
    } else if (hasReps) {
      parts.add('${set.reps} ${labels.reps}');
    } else if (hasWeight) {
      final dispW = unitService.convertDisplayValue(
        set.weightKg!,
        UnitDimension.weight,
      );
      parts.add('${_formatNumber(dispW)} ${labels.kg}');
    }

    if (hasDistance) {
      final dispD = unitService.convertDisplayValue(
        set.distanceKm!,
        UnitDimension.distance,
      );
      parts.add('${_formatNumber(dispD)} ${labels.km}');
    }
    if (hasDuration) {
      parts.add(_formatMinutes(Duration(seconds: set.durationSeconds!)));
    }
    final rpe = set.rpe ?? (set.rir == null ? null : 10.0 - set.rir!);
    if (rpe != null) parts.add('RPE ${_formatNumber(rpe)}');

    final line = parts.isEmpty ? labels.set : parts.join(' · ');
    final suffix = _specialSetTypeSuffix(set);
    return suffix == null ? line : '$line [$suffix]';
  }

  String? _specialSetTypeSuffix(SetLog set) {
    final type = set.supersetId != null
        ? ShareSetType.superset
        : shareSetTypeFromRaw(set.setType);
    return switch (type) {
      ShareSetType.work => null,
      ShareSetType.warmup => labels.warmupSuffix,
      ShareSetType.failure => labels.failureSuffix,
      ShareSetType.dropset => labels.dropsetSuffix,
      ShareSetType.superset => labels.supersetSuffix,
      ShareSetType.other => labels.otherSuffix,
    };
  }

  String _formatMinutes(Duration duration) {
    final minutes = duration.inMinutes;
    if (minutes <= 0) return '<1 ${labels.min}';
    return '$minutes ${labels.min}';
  }

  String _formatWeight(double value) => '${_formatNumber(value)} ${labels.kg}';

  String _formatNumber(double value) {
    return NumberFormat.decimalPattern(locale)
        .format(value == value.roundToDouble() ? value.round() : value);
  }

  double _parseFormattedWeight(String value) {
    final normalized = value
        .replaceAll(labels.kg, '')
        .replaceAll('.', '')
        .replaceAll(',', '.')
        .trim();
    return double.tryParse(normalized) ?? 0;
  }
}

class WorkoutShareStats {
  const WorkoutShareStats({
    required this.title,
    required this.date,
    required this.duration,
    required this.volume,
    required this.exerciseCount,
    required this.setCount,
  });

  final String title;
  final String date;
  final String? duration;
  final String? volume;
  final int exerciseCount;
  final int setCount;
}

class WorkoutShareExerciseSummary {
  const WorkoutShareExerciseSummary({required this.name, required this.detail});

  final String name;
  final String detail;
}

class MuscleVolumeSummary {
  const MuscleVolumeSummary({
    required this.name,
    required this.volume,
    required this.formattedVolume,
  });

  final String name;
  final double volume;
  final String formattedVolume;
}
