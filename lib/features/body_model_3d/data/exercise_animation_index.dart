import 'animation_repository.dart';

import 'dart:convert';

import 'package:flutter/services.dart';

/// Loads `assets/3d/animations/animations-index.json` once and resolves:
/// 1. Exercise ID → relative motion clip URL (`./animations/clips/...`).
/// 2. Catalog muscle ID → `human-muscle-rig` structure IDs (via `muscle_map.leaves`).
/// 3. Recovery canonical muscle group → `human-muscle-rig` structure IDs.
class ExerciseAnimationIndex {
  ExerciseAnimationIndex._(this._clipsByExerciseId, this._leavesByMuscleId);

  static const _assetPath = 'assets/3d/animations/animations-index.json';
  static ExerciseAnimationIndex? _cached;
  static Future<ExerciseAnimationIndex>? _loading;

  final Map<String, ExerciseClipEntry> _clipsByExerciseId;
  final Map<String, List<String>> _leavesByMuscleId;

  static ExerciseAnimationIndex? get cached => _cached;

  static Future<ExerciseAnimationIndex> load() {
    final current = _cached;
    if (current != null) return Future.value(current);
    return _loading ??= _loadFromBundle();
  }

  static Future<ExerciseAnimationIndex> _loadFromBundle() async {
    try {
      final raw = await rootBundle.loadString(_assetPath);
      final bundled = jsonDecode(raw) as Map<String, dynamic>;
      final pack = await AnimationRepository.instance.restore(bundled);
      final map = pack?.index ?? bundled;
      final exercises = (map['exercises'] as Map<String, dynamic>?) ?? const {};
      final clips = <String, ExerciseClipEntry>{};
      for (final entry in exercises.entries) {
        final value = entry.value;
        if (value is! Map<String, dynamic>) continue;
        final clipFile = value['clip_file'] as String?;
        final clipName = value['clip_name'] as String?;
        if (clipFile == null || clipName == null) continue;
        clips[entry.key] = ExerciseClipEntry(
          exerciseId: entry.key,
          clipFile: clipFile,
          femaleFile: value['female_file'] as String?,
          base: pack == null ? 'animations' : 'updates/${pack.digest}',
          bodies:
              (value['bodies'] as List?)?.cast<String>() ??
              const ['male', 'female'],
          span: (value['camera']?['span'] as num?)?.toDouble(),
          targetY: (value['camera']?['targetY'] as num?)?.toDouble(),
          clipName: clipName,
          setup: value['setup'] as String?,
        );
      }

      final muscleMap =
          (map['muscle_map'] as Map<String, dynamic>?) ?? const {};
      final rawLeaves =
          (muscleMap['leaves'] as Map<String, dynamic>?) ?? const {};
      final leaves = <String, List<String>>{};
      for (final entry in rawLeaves.entries) {
        final list = entry.value;
        if (list is List) {
          leaves[entry.key] = list.whereType<String>().toList(growable: false);
        }
      }

      final index = ExerciseAnimationIndex._(clips, leaves);
      _cached = index;
      return index;
    } catch (_) {
      final empty = ExerciseAnimationIndex._(const {}, const {});
      _cached = empty;
      return empty;
    }
  }

  ExerciseClipEntry? clipForExerciseId(String exerciseId) =>
      _clipsByExerciseId[exerciseId];

  /// Imported catalog ids live in the global text column. Local row ids can collide.
  ExerciseClipEntry? clipForExercise({
    required String source,
    String? uuid,
    required String body,
  }) {
    if (source != 'wger' || uuid == null) return null;
    final entry = _clipsByExerciseId[uuid];
    return entry != null &&
            entry.bodies.contains(body) &&
            (body != "female" || entry.femaleFile != null)
        ? entry
        : null;
  }

  /// Resolves a list of Train Libre / OpenExerciseDB muscle IDs into unique
  /// `human-muscle-rig` structure IDs (bilateral base names).
  List<String> structureIdsForMuscleIds(Iterable<String> muscleIds) {
    final out = <String>{};
    for (final rawId in muscleIds) {
      final key = rawId.trim().toLowerCase();
      final mapped = _leavesByMuscleId[key];
      if (mapped != null) {
        out.addAll(mapped);
      } else {
        final fallback = _canonicalToStructures[key];
        if (fallback != null) {
          out.addAll(fallback);
        } else if (key.isNotEmpty) {
          // Pass through exact structure IDs when already in rig namespace.
          out.add(key);
        }
      }
    }
    return out.toList(growable: false);
  }

  /// Resolves a canonical recovery muscle group name (`chest`, `back`,
  /// `shoulders`, etc.) into `human-muscle-rig` structure IDs.
  List<String> structureIdsForGroup(String groupName) {
    final key = groupName.trim().toLowerCase();
    return _canonicalToStructures[key] ??
        _leavesByMuscleId[key] ??
        const <String>[];
  }

  static const Map<String, List<String>> _canonicalToStructures = {
    'chest': [
      'pectoralis_major_clavicular',
      'pectoralis_major_sternocostal',
      'pectoralis_major_abdominal',
    ],
    'pectoralis_major': [
      'pectoralis_major_clavicular',
      'pectoralis_major_sternocostal',
      'pectoralis_major_abdominal',
    ],
    'back': [
      'latissimus_dorsi',
      'trapezius_upper',
      'trapezius_middle',
      'trapezius_lower',
      'rhomboids',
      'teres_major',
    ],
    'lats': ['latissimus_dorsi', 'teres_major'],
    'traps': ['trapezius_upper', 'trapezius_middle', 'trapezius_lower'],
    'trapezius': ['trapezius_upper', 'trapezius_middle', 'trapezius_lower'],
    'shoulders': ['deltoid_anterior', 'deltoid_lateral', 'deltoid_posterior'],
    'deltoid': ['deltoid_anterior', 'deltoid_lateral', 'deltoid_posterior'],
    'biceps': ['biceps_brachii_long', 'biceps_brachii_short', 'brachialis'],
    'biceps_brachii': ['biceps_brachii_long', 'biceps_brachii_short'],
    'triceps': ['triceps_long', 'triceps_lateral', 'triceps_medial'],
    'triceps_brachii': ['triceps_long', 'triceps_lateral', 'triceps_medial'],
    'quads': [
      'rectus_femoris',
      'vastus_lateralis',
      'vastus_medialis',
      'vastus_intermedius',
    ],
    'quadriceps': [
      'rectus_femoris',
      'vastus_lateralis',
      'vastus_medialis',
      'vastus_intermedius',
    ],
    'hamstrings': [
      'biceps_femoris_long',
      'biceps_femoris_short',
      'semitendinosus',
      'semimembranosus',
    ],
    'hamstring_complex': [
      'biceps_femoris_long',
      'biceps_femoris_short',
      'semitendinosus',
      'semimembranosus',
    ],
    'glutes': ['gluteus_maximus', 'gluteus_medius', 'gluteus_minimus'],
    'calves': ['gastrocnemius_medial', 'gastrocnemius_lateral', 'soleus'],
    'lower back': ['erector_spinae'],
    'lower_back': ['erector_spinae'],
    'neck': ['sternocleidomastoid', 'splenius_capitis', 'trapezius_upper'],
    'abs': ['rectus_abdominis', 'external_oblique', 'internal_oblique'],
    'obliques': ['external_oblique', 'internal_oblique'],
    'adductors': [
      'adductor_longus',
      'adductor_magnus',
      'adductor_brevis',
      'gracilis',
    ],
    'forearms': [
      'brachioradialis',
      'flexor_carpi_radialis',
      'flexor_carpi_ulnaris',
      'extensor_carpi_radialis_longus',
      'extensor_digitorum',
    ],
  };
}

class ExerciseClipEntry {
  const ExerciseClipEntry({
    required this.exerciseId,
    required this.clipFile,
    this.femaleFile,
    required this.clipName,
    this.setup,
    this.span,
    this.targetY,
    this.bodies = const ["male", "female"],
    this.base = "animations",
  });

  final String exerciseId;
  final String clipFile;
  final String? femaleFile;
  final String clipName;
  final String? setup;
  final String base;
  final double? span, targetY;
  final List<String> bodies;

  /// Relative URL inside `assets/3d/`.
  String motionUrl(String sex) =>
      './$base/${sex == "female" ? femaleFile : clipFile}';
}
