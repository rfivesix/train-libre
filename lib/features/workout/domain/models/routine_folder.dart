/// Represents a user-created folder for organizing workout [Routine]s.
class RoutineFolder {
  /// Internal database local ID.
  final int? id;

  /// Stable UUID used for foreign keys and backup/restore.
  final String uuid;

  /// Display name of the folder.
  final String name;

  /// Explicit ascending display order across folders.
  final int orderIndex;

  /// Creation timestamp.
  final DateTime? createdAt;

  const RoutineFolder({
    this.id,
    required this.uuid,
    required this.name,
    this.orderIndex = 0,
    this.createdAt,
  });

  RoutineFolder copyWith({
    int? id,
    String? uuid,
    String? name,
    int? orderIndex,
    DateTime? createdAt,
  }) {
    return RoutineFolder(
      id: id ?? this.id,
      uuid: uuid ?? this.uuid,
      name: name ?? this.name,
      orderIndex: orderIndex ?? this.orderIndex,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'uuid': uuid,
      'name': name,
      'order_index': orderIndex,
      if (createdAt != null) 'created_at': createdAt!.toIso8601String(),
    };
  }
}

/// Shared ordering comparator for routines inside a single folder (or "My Routines").
///
/// Routines with an explicit [Routine.sortOrder] appear before unsorted routines
/// and are ordered ascending by `sortOrder`. Ties or unsorted routines fall back
/// to `COALESCE(lastUsedAt, createdAt)` descending, then `id` descending, then
/// `name` ascending.
int compareRoutinesInFolder<T>({
  required int? Function(T) idOf,
  required String Function(T) nameOf,
  required int? Function(T) sortOrderOf,
  required DateTime? Function(T) lastUsedAtOf,
  required DateTime? Function(T) createdAtOf,
  required T a,
  required T b,
}) {
  final aOrder = sortOrderOf(a);
  final bOrder = sortOrderOf(b);
  if (aOrder != null && bOrder != null) {
    final cmp = aOrder.compareTo(bOrder);
    if (cmp != 0) return cmp;
  } else if (aOrder != null) {
    return -1;
  } else if (bOrder != null) {
    return 1;
  }

  final aTime =
      lastUsedAtOf(a) ??
      createdAtOf(a) ??
      DateTime.fromMillisecondsSinceEpoch(0);
  final bTime =
      lastUsedAtOf(b) ??
      createdAtOf(b) ??
      DateTime.fromMillisecondsSinceEpoch(0);
  final cmp = bTime.compareTo(aTime);
  if (cmp != 0) return cmp;
  final idCmp = (idOf(b) ?? 0).compareTo(idOf(a) ?? 0);
  if (idCmp != 0) return idCmp;
  return nameOf(a).compareTo(nameOf(b));
}
