// lib/models/routine.dart
import 'routine_exercise.dart';
import 'routine_folder.dart';

/// Represents a structured workout plan or routine.
///
/// A routine consists of a name and a sequence of exercises to be performed.
class Routine {
  /// Unique identifier for the routine.
  final int? id;

  /// The name of the routine (e.g., "Leg Day", "Push A").
  final String name;

  /// The list of exercises included in this routine.
  final List<RoutineExercise> exercises;

  /// Timestamp when the routine was last used (created, saved, or started).
  final DateTime? lastUsedAt;

  /// Timestamp when the routine was originally created.
  final DateTime? createdAt;

  /// UUID of the [RoutineFolder] this routine belongs to, or `null` for "My Routines".
  final String? folderId;

  /// Explicit manual sort index inside its folder (or "My Routines"), or `null`
  /// when using default recency ordering.
  final int? sortOrder;

  /// Creates a new [Routine] instance.
  Routine({
    this.id,
    required this.name,
    this.exercises = const [],
    this.lastUsedAt,
    this.createdAt,
    this.folderId,
    this.sortOrder,
  });

  Routine copyWith({
    int? id,
    String? name,
    List<RoutineExercise>? exercises,
    DateTime? lastUsedAt,
    DateTime? createdAt,
    String? folderId,
    bool clearFolderId = false,
    int? sortOrder,
    bool clearSortOrder = false,
  }) {
    return Routine(
      id: id ?? this.id,
      name: name ?? this.name,
      exercises: exercises ?? this.exercises,
      lastUsedAt: lastUsedAt ?? this.lastUsedAt,
      createdAt: createdAt ?? this.createdAt,
      folderId: clearFolderId ? null : (folderId ?? this.folderId),
      sortOrder: clearSortOrder ? null : (sortOrder ?? this.sortOrder),
    );
  }

  /// Converts the [Routine] instance to a Map for database storage.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'exercises': exercises.map((re) => re.toMap()).toList(),
      if (lastUsedAt != null) 'last_used_at': lastUsedAt!.toIso8601String(),
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
      if (folderId != null) 'folder_id': folderId,
      if (sortOrder != null) 'sort_order': sortOrder,
    };
  }
}

/// Compares two [Routine] instances within the same folder container.
int compareRoutinesByFolderOrder(Routine a, Routine b) =>
    compareRoutinesInFolder<Routine>(
      idOf: (r) => r.id,
      nameOf: (r) => r.name,
      sortOrderOf: (r) => r.sortOrder,
      lastUsedAtOf: (r) => r.lastUsedAt,
      createdAtOf: (r) => r.createdAt,
      a: a,
      b: b,
    );
