import 'models/set_log.dart';
import 'models/set_template.dart';

class LogSetResult {
  final SetLog updatedSet;
  final double volumeDelta;

  LogSetResult(this.updatedSet, this.volumeDelta);
}

class LogWorkoutSetUseCase {
  LogSetResult execute({
    required SetLog oldLog,
    SetTemplate? template,
    double? weight,
    bool clearWeight = false,
    int? reps,
    bool clearReps = false,
    bool? isCompleted,
    String? setType,
    int? rir,
    bool clearRir = false,
    double? rpe,
    bool clearRpe = false,
    double? distance,
    bool clearDistance = false,
    int? duration,
    bool clearDuration = false,
  }) {
    bool newlyCompleted = isCompleted == true && oldLog.isCompleted != true;
    double? finalWeight = weight;
    int? finalReps = reps;
    int? finalRir = rir;
    bool valuesAutoFilled = oldLog.valuesAutoFilled;
    final markedFailure =
        setType?.toLowerCase() == 'failure' &&
        oldLog.setType.toLowerCase() != 'failure';

    // Suggest maximum effort when explicitly marking a set as failure. Later
    // edits, including clearing effort, must not silently recreate a value.
    // Recovery still recognises failure independently of the optional rating.
    if (markedFailure && !clearRir) finalRir = 0;

    if (newlyCompleted) {
      final currentWeight = weight ?? oldLog.weightKg;
      final currentReps = reps ?? oldLog.reps;

      if (template != null) {
        bool autoFilledNow = false;
        if (currentWeight == null &&
            !clearWeight &&
            oldLog.progression.loadMode?.name == 'bodyweight') {
          finalWeight = 0;
        } else if (currentWeight == null && !clearWeight) {
          finalWeight = template.targetWeight ?? 0.0;
          autoFilledNow = true;
        }
        if (currentReps == null && !clearReps) {
          final repMin = template.targetRepMin;
          final repMax = template.targetRepMax;
          if (repMin != null && repMax != null && repMin > 0 && repMax >= repMin) {
            finalReps = repMin == repMax ? repMin : ((repMin + repMax) / 2).round();
          } else if (template.targetReps != null &&
              template.targetReps!.isNotEmpty) {
            if (template.targetReps!.contains('-')) {
              final parts = template.targetReps!.split('-');
              final min = int.tryParse(parts[0].trim()) ?? 0;
              final max = int.tryParse(parts[1].trim()) ?? 0;
              finalReps = ((min + max) / 2).round();
            } else {
              finalReps = int.tryParse(template.targetReps!.trim()) ?? 0;
            }
          } else {
            finalReps = 0;
          }
          autoFilledNow = true;
        }
        if (autoFilledNow) {
          valuesAutoFilled = true;
        }
      }
    }

    double volumeDelta = 0.0;
    if (finalWeight != null || finalReps != null || clearWeight || clearReps) {
      final oldVol = (oldLog.weightKg ?? 0) * (oldLog.reps ?? 0);
      final newWeight = clearWeight
          ? 0.0
          : (finalWeight ?? oldLog.weightKg ?? 0.0);
      final newReps = clearReps ? 0 : (finalReps ?? oldLog.reps ?? 0);
      volumeDelta = (newWeight * newReps) - oldVol;
    }

    final newLog = oldLog.copyWith(
      weightKg: finalWeight,
      clearWeight: clearWeight,
      reps: finalReps,
      clearReps: clearReps,
      isCompleted: isCompleted,
      setType: setType,
      rpe: markedFailure && !clearRpe ? 10.0 : rpe,
      clearRpe: clearRpe,
      rir: finalRir,
      clearRir: clearRir,
      distanceKm: distance,
      clearDistance: clearDistance,
      durationSeconds: duration,
      clearDuration: clearDuration,
      valuesAutoFilled: valuesAutoFilled,
    );

    return LogSetResult(newLog, volumeDelta);
  }
}
