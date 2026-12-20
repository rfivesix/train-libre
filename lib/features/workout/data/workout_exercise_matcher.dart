import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../../../data/drift_database.dart' show AppDatabase;
import '../../exercise_catalog/domain/models/exercise.dart';

typedef ReviewWorkoutExercises = Future<Map<String, Exercise>?> Function(
  WorkoutExerciseMatches matches,
);

class WorkoutExerciseMatches {
  final Map<String, Exercise> selected;
  final Map<String, List<Exercise>> suggestions;
  final List<String> unresolved;

  const WorkoutExerciseMatches(
    this.selected,
    this.suggestions,
    this.unresolved,
  );

  /// Dismissing review keeps the automatic links, as for a completed import.
  Future<Map<String, Exercise>> resolve(ReviewWorkoutExercises? review) async {
    if (unresolved.isEmpty || review == null) return selected;
    return await review(this) ?? selected;
  }
}

/// Resolves all distinct names once, before writing any imported sets.
class WorkoutExerciseMatcher {
  static Future<WorkoutExerciseMatches> match(
    AppDatabase database,
    Iterable<String> names,
  ) async {
    final unique = names.toSet();
    if (unique.isEmpty) return const WorkoutExerciseMatches({}, {}, []);
    final lookup = await rootBundle.loadString(
      'assets/db/workout_import_names.json',
    );
    final rows = await database.customSelect('''
      SELECT e.id, e.local_id, e.source, e.replaces_exercise_id, t.language_code, t.name
      FROM exercises e
      JOIN exercise_translations t ON t.exercise_id = e.id
      WHERE e.status IS NULL OR e.status = 'active'
    ''').get();
    return compute(_match, (
      unique,
      lookup,
      [for (final row in rows) row.data],
    ));
  }

  // Mirrors tool/hevy_catalog/build_import_index.py. Retain equipment,
  // qualifiers and combining marks even when punctuation varies.
  static final _separator = RegExp(r'[^\p{L}\p{M}\p{N}]+', unicode: true);
  static String _normalize(String name) => name
      .replaceAll('İ', 'i')
      .toLowerCase()
      .replaceAll('ä', 'ae')
      .replaceAll('ö', 'oe')
      .replaceAll('ü', 'ue')
      .replaceAll('ß', 'ss')
      .replaceAll(_separator, ' ')
      .trim();

  static WorkoutExerciseMatches _match(
    (Set<String>, String, List<Map<String, dynamic>>) input,
  ) {
    final (names, lookup, rows) = input;
    final aliases = jsonDecode(lookup) as Map<String, dynamic>;
    final byId = <String, Exercise>{};
    final replacements = <String, String>{};
    final exact = <String, Set<String>>{};
    for (final row in rows) {
      final id = row['id'] as String;
      final exercise = byId.putIfAbsent(
        id,
        () => Exercise(
          id: row['local_id'] as int,
          uuid: id,
          source: row['source'] as String,
          replacesExerciseId: row['replaces_exercise_id'] as String?,
          texts: {},
          categoryName: '',
          primaryMuscles: const [],
          secondaryMuscles: const [],
        ),
      );
      if (exercise.source == 'user' && exercise.replacesExerciseId != null) {
        replacements[exercise.replacesExerciseId!] = id;
      }
      final name = row['name'] as String;
      exercise.texts[row['language_code'] as String] = ExerciseText(name: name);
      exact.putIfAbsent(_normalize(name), () => {}).add(id);
    }

    final selected = <String, Exercise>{};
    final suggestions = <String, List<Exercise>>{};
    final unresolved = <String>[];
    for (final name in names) {
      final key = _normalize(name);
      final alias =
          aliases[base64Encode(sha256.convert(utf8.encode(key)).bytes)];
      final candidates = <String>{
        if (key.isNotEmpty)
          for (final id in exact[key] ?? const <String>{})
            replacements[id] ?? id,
      };
      final custom = candidates
          .where((id) => byId[id]?.source == 'user')
          .toList();
      // A review-only alias must never fall through to a coincidental catalog
      // name. Likewise a missing/retired target cannot silently change meaning.
      final target = custom.isNotEmpty
          ? custom.singleOrNull
          : alias is String
          ? replacements[alias] ?? alias
          : alias == null
          ? candidates.singleOrNull
          : null;
      final exercise = byId[target];
      if (exercise != null) {
        selected[name] = exercise;
      } else {
        unresolved.add(name);
        final choices = <String>{
          if (alias is List)
            for (final id in alias.cast<String>()) replacements[id] ?? id,
          ...candidates,
        };
        if (choices.isNotEmpty) {
          suggestions[name] = choices.map((id) => byId[id]).nonNulls.toList();
        }
      }
    }
    return WorkoutExerciseMatches(selected, suggestions, unresolved);
  }
}
