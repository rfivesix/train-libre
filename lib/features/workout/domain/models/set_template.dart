// lib/models/set_template.dart

/// Represents a template for a workout set in a routine.
///
/// Stores target values for repetitions, weight, and RIR to guide the user during a session.
class SetTemplate {
  /// Unique identifier for the set template.
  final int? id;

  /// The type of set (e.g., "Normal", "Warm-up").
  final String setType;

  /// The target number of repetitions (e.g., "8-12").
  final String? targetReps;

  /// The target weight to use in kilograms.
  final double? targetWeight;

  /// The target Reps in Reserve (RIR).
  final int? targetRir;

  /// Target perceived exertion; supports half steps.
  final double? targetRpe;

  /// The minimum target repetitions parsed from targetReps.
  final int? targetRepMin;

  /// The maximum target repetitions parsed from targetReps.
  final int? targetRepMax;

  /// Creates a new [SetTemplate] instance.
  SetTemplate({
    this.id,
    required this.setType,
    this.targetReps,
    this.targetWeight,
    this.targetRir,
    this.targetRpe,
    this.targetRepMin,
    this.targetRepMax,
  });

  /// Creates a [SetTemplate] instance from a Map, typically from a database row.
  factory SetTemplate.fromMap(Map<String, dynamic> map) {
    return SetTemplate(
      id: map['id'],
      setType: map['set_type'] ?? 'normal',
      targetReps: map['target_reps'],
      targetWeight: (map['target_weight'] as num?)?.toDouble(),
      targetRir: map['target_rir'],
      targetRpe: (map['target_rpe'] as num?)?.toDouble(),
      targetRepMin: map['target_rep_min'],
      targetRepMax: map['target_rep_max'],
    );
  }

  /// Converts the [SetTemplate] instance to a Map for database storage.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'set_type': setType,
      'target_reps': targetReps,
      'target_weight': targetWeight,
      'target_rir': targetRir,
      'target_rpe': targetRpe,
      'target_rep_min': targetRepMin,
      'target_rep_max': targetRepMax,
    };
  }

  /// Creates a copy of this [SetTemplate] with the given fields replaced by the new values.
  SetTemplate copyWith({
    int? id,
    String? setType,
    String? targetReps,
    double? targetWeight,
    int? targetRir,
    double? targetRpe,
    bool clearTargetReps = false,
    bool clearTargetWeight = false,
    bool clearTargetRpe = false,
    bool clearTargetRir = false,
    bool clearTargetRepMin = false,
    bool clearTargetRepMax = false,
    int? targetRepMin,
    int? targetRepMax,
  }) {
    return SetTemplate(
      id: id ?? this.id,
      setType: setType ?? this.setType,
      targetReps: clearTargetReps ? null : (targetReps ?? this.targetReps),
      targetWeight: clearTargetWeight
          ? null
          : (targetWeight ?? this.targetWeight),
      targetRir: clearTargetRir ? null : (targetRir ?? this.targetRir),
      targetRpe: clearTargetRpe ? null : (targetRpe ?? this.targetRpe),
      targetRepMin: clearTargetRepMin
          ? null
          : (targetRepMin ?? this.targetRepMin),
      targetRepMax: clearTargetRepMax
          ? null
          : (targetRepMax ?? this.targetRepMax),
    );
  }
}
