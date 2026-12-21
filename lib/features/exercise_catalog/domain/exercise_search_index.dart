// lib/features/exercise_catalog/domain/exercise_search_index.dart
import 'dart:convert';

import 'package:drift/drift.dart' as drift;
import 'package:flutter/foundation.dart';

import '../../../data/drift_database.dart' as db;
import '../../statistics/domain/recovery_domain_service.dart';
import 'exercise_search_concepts.dart';
import 'models/exercise.dart';

/// Aggregated workout history statistics for a single exercise.
@immutable
class ExerciseHistoryStats {
  final int totalLoggedSets;
  final int joinedWorkoutSets;
  final int recentWorkoutSets;
  final DateTime? lastPerformedAt;

  const ExerciseHistoryStats({
    this.totalLoggedSets = 0,
    this.joinedWorkoutSets = 0,
    this.recentWorkoutSets = 0,
    this.lastPerformedAt,
  });

  static const ExerciseHistoryStats empty = ExerciseHistoryStats();

  int get priorityScore =>
      (joinedWorkoutSets > 0 ? 25 : 0) + (recentWorkoutSets * 15);

  bool get hasHistory => totalLoggedSets > 0 || lastPerformedAt != null;
}

class _HistoryBucket {
  final String? exerciseId;
  final String lowerSnapshotName;
  final int totalSets;
  final int joinedSets;
  final int recentSets;
  final DateTime? lastPerformedAt;

  const _HistoryBucket({
    required this.exerciseId,
    required this.lowerSnapshotName,
    required this.totalSets,
    required this.joinedSets,
    required this.recentSets,
    required this.lastPerformedAt,
  });
}

/// Aggregated dynamic overlay loaded per search call in two tiny queries
/// (workout history + pinned notes), eliminating correlated SQL subqueries.
class ExerciseDynamicOverlay {
  final Map<String, List<_HistoryBucket>> _byExerciseId;
  final Map<String, List<_HistoryBucket>> _byLowerName;
  final Map<String, String> pinnedNotesByExerciseId;

  const ExerciseDynamicOverlay._(
    this._byExerciseId,
    this._byLowerName, {
    required this.pinnedNotesByExerciseId,
  });

  static const ExerciseDynamicOverlay empty = ExerciseDynamicOverlay._(
    {},
    {},
    pinnedNotesByExerciseId: {},
  );

  ExerciseHistoryStats historyFor(
    ExerciseSearchEntry entry,
    String displayName,
  ) {
    final lowerName = displayName.toLowerCase();
    final b1 = _byExerciseId[entry.uuid];
    final b2 = entry.replacesExerciseId != null
        ? _byExerciseId[entry.replacesExerciseId!]
        : null;
    final b3 = lowerName.isNotEmpty ? _byLowerName[lowerName] : null;

    if (b1 == null && b2 == null && b3 == null) {
      return ExerciseHistoryStats.empty;
    }

    final seen = <_HistoryBucket>{};
    if (b1 != null) seen.addAll(b1);
    if (b2 != null) seen.addAll(b2);
    if (b3 != null) seen.addAll(b3);

    var totalSets = 0;
    var joinedSets = 0;
    var recentSets = 0;
    DateTime? latest;

    for (final bucket in seen) {
      totalSets += bucket.totalSets;
      joinedSets += bucket.joinedSets;
      recentSets += bucket.recentSets;
      final candidate = bucket.lastPerformedAt;
      if (candidate != null && (latest == null || candidate.isAfter(latest))) {
        latest = candidate;
      }
    }

    return ExerciseHistoryStats(
      totalLoggedSets: totalSets,
      joinedWorkoutSets: joinedSets,
      recentWorkoutSets: recentSets,
      lastPerformedAt: latest,
    );
  }

  String? pinnedNoteFor(String exerciseUuid) =>
      pinnedNotesByExerciseId[exerciseUuid];
}

/// Pre-indexed representation of an active exercise across all languages,
/// muscles, equipment, classifications, and usage tags.
@immutable
class ExerciseSearchEntry {
  final int localId;
  final String uuid;
  final String source;
  final String? replacesExerciseId;
  final bool isCustom;

  final String categoryName;
  final String normalizedCategory;
  final String? imagePath;

  final List<String> primaryMuscles;
  final List<String> secondaryMuscles;
  final List<String> primaryMuscleIds;
  final List<String> secondaryMuscleIds;
  final Set<String> primaryMuscleGroups;
  final Set<String> secondaryMuscleGroups;
  final Set<String> primaryMuscleTerms;
  final Set<String> secondaryMuscleTerms;

  final Set<String> primaryEquipmentIds;
  final Set<String> allEquipmentIds;
  final Set<String> equipmentTerms;

  final Set<String> usageTags;
  final String? trackingType;
  final String? loadMode;
  final String? primaryEquipment;
  final bool supportsAddedWeight;
  final String? mechanic;
  final String? laterality;
  final String? difficulty;
  final String? movementPattern;
  final String? forceVector;
  final String? modality;

  /// Per-language raw name and description.
  final Map<String, ExerciseText> texts;

  /// Pre-normalized names, compact names, and word tokens keyed by language code.
  final Map<String, String> normalizedNamesByLang;
  final Map<String, String> compactNamesByLang;
  final Map<String, List<String>> nameTokensByLang;

  /// Flattened sets across all languages for fast matching.
  final Set<String> allNormalizedNames;
  final Set<String> allCompactNames;
  final Set<String> allNameTokens;
  final Set<String> allNormalizedSearchTerms;
  final Set<String> allCompactSearchTerms;
  final Set<String> allSearchTermTokens;

  const ExerciseSearchEntry({
    required this.localId,
    required this.uuid,
    required this.source,
    required this.replacesExerciseId,
    required this.isCustom,
    required this.categoryName,
    required this.normalizedCategory,
    required this.imagePath,
    required this.primaryMuscles,
    required this.secondaryMuscles,
    required this.primaryMuscleIds,
    required this.secondaryMuscleIds,
    required this.primaryMuscleGroups,
    required this.secondaryMuscleGroups,
    required this.primaryMuscleTerms,
    required this.secondaryMuscleTerms,
    required this.primaryEquipmentIds,
    required this.allEquipmentIds,
    required this.equipmentTerms,
    required this.usageTags,
    required this.trackingType,
    required this.loadMode,
    required this.primaryEquipment,
    required this.supportsAddedWeight,
    required this.mechanic,
    required this.laterality,
    required this.difficulty,
    required this.movementPattern,
    required this.forceVector,
    required this.modality,
    required this.texts,
    required this.normalizedNamesByLang,
    required this.compactNamesByLang,
    required this.nameTokensByLang,
    required this.allNormalizedNames,
    required this.allCompactNames,
    required this.allNameTokens,
    required this.allNormalizedSearchTerms,
    required this.allCompactSearchTerms,
    required this.allSearchTermTokens,
  });

  /// Resolves the best display `(languageCode, text)` for [localeChain],
  /// matching the SQL `CASE language_code WHEN ... ELSE 99 END` preference.
  MapEntry<String, ExerciseText>? resolveBestText(List<String> localeChain) {
    for (final code in localeChain) {
      final text = texts[code];
      if (text != null && text.name.trim().isNotEmpty) {
        return MapEntry(code, text);
      }
    }
    for (final entry in texts.entries) {
      if (entry.value.name.trim().isNotEmpty) {
        return entry;
      }
    }
    return null;
  }

  /// Converts this entry into an [Exercise] carrying only the resolved
  /// display translation, keeping list row payloads lightweight.
  Exercise toExercise(
    List<String> localeChain, {
    String? pinnedNote,
    ExerciseHistoryStats history = ExerciseHistoryStats.empty,
  }) {
    final best = resolveBestText(localeChain);
    return Exercise(
      id: localId,
      uuid: uuid,
      source: source,
      replacesExerciseId: replacesExerciseId,
      texts: best == null
          ? const {}
          : {
              best.key: best.value,
            },
      categoryName: categoryName,
      imagePath: imagePath,
      primaryMuscles: primaryMuscles,
      secondaryMuscles: secondaryMuscles,
      trackingType: trackingType,
      loadMode: loadMode,
      primaryEquipment: primaryEquipment,
      supportsAddedWeight: supportsAddedWeight,
      mechanic: mechanic,
      laterality: laterality,
      difficulty: difficulty,
      movementPattern: movementPattern,
      forceVector: forceVector,
      pinnedNote: pinnedNote,
      lastPerformedAt: history.lastPerformedAt,
      totalLoggedSets: history.totalLoggedSets,
    );
  }
}

class _CachedIndexBox {
  int globalEpoch;
  String fingerprint;
  ExerciseSearchIndex index;

  _CachedIndexBox({
    required this.globalEpoch,
    required this.fingerprint,
    required this.index,
  });
}

/// In-memory search index for active exercises, scoped per [db.AppDatabase].
///
/// Replaces thousands of correlated SQL subqueries and leading-wildcard scans
/// with a one-time bulk load validated via a <0.3 ms database fingerprint.
class ExerciseSearchIndex {
  final List<ExerciseSearchEntry> entries;

  const ExerciseSearchIndex._(this.entries);

  static final Expando<_CachedIndexBox> _cacheByDb =
      Expando<_CachedIndexBox>('exercise_search_index');
  static int _globalEpoch = 0;

  /// Invalidates the cached index for a specific [database] instance.
  static void invalidate(db.AppDatabase database) {
    _cacheByDb[database] = null;
  }

  /// Invalidates all cached indexes (e.g., after a catalog update or restore).
  static void invalidateAll() {
    _globalEpoch++;
  }

  static Future<ExerciseSearchIndex> load(db.AppDatabase database) async {
    final fingerprint = await _readFingerprint(database);
    final cached = _cacheByDb[database];
    if (cached != null &&
        cached.globalEpoch == _globalEpoch &&
        cached.fingerprint == fingerprint) {
      return cached.index;
    }

    final built = await _build(database);
    _cacheByDb[database] = _CachedIndexBox(
      globalEpoch: _globalEpoch,
      fingerprint: fingerprint,
      index: built,
    );
    return built;
  }

  static Future<String> _readFingerprint(db.AppDatabase database) async {
    final row = await database.customSelect('''
      SELECT
        (SELECT COUNT(*) FROM exercises) AS ex_count,
        (SELECT IFNULL(MAX(local_id), 0) FROM exercises) AS ex_max_id,
        (SELECT IFNULL(MAX(updated_at), 0) FROM exercises) AS ex_max_upd,
        (SELECT COUNT(*) FROM exercise_translations) AS tr_count,
        (SELECT IFNULL(MAX(updated_at), 0) FROM exercise_translations) AS tr_max_upd
    ''').getSingle();

    return '${row.data['ex_count']}|'
        '${row.data['ex_max_id']}|'
        '${row.data['ex_max_upd']}|'
        '${row.data['tr_count']}|'
        '${row.data['tr_max_upd']}';
  }

  static Future<ExerciseSearchIndex> _build(db.AppDatabase database) async {
    final exerciseRows = await database.customSelect('''
      SELECT e.*
      FROM exercises e
      WHERE (e.status IS NULL OR e.status = 'active')
        AND NOT (
          e.source = 'wger' AND EXISTS (
            SELECT 1 FROM exercises o WHERE o.replaces_exercise_id = e.id
          )
        )
    ''').get();

    if (exerciseRows.isEmpty) {
      return const ExerciseSearchIndex._([]);
    }

    final translationRows = await database.customSelect('''
      SELECT exercise_id, language_code, name, description, search_terms
      FROM exercise_translations
    ''').get();

    final translationsByEx = <String, List<drift.QueryRow>>{};
    for (final row in translationRows) {
      final exId = row.readNullable<String>('exercise_id');
      if (exId == null || exId.isEmpty) continue;
      translationsByEx.putIfAbsent(exId, () => []).add(row);
    }

    // Optional v2 vocabulary tables — gracefully tolerate pre-v2 or minimal test DBs.
    final muscleGroupById = <String, String>{};
    final muscleTermsById = <String, Set<String>>{};
    try {
      final muscleRows = await database
          .customSelect('SELECT id, group_id, legacy_group FROM muscles')
          .get();
      for (final row in muscleRows) {
        final id = row.read<String>('id').trim();
        final group =
            (row.readNullable<String>('legacy_group') ??
                    row.read<String>('group_id'))
                .trim()
                .toLowerCase();
        if (id.isNotEmpty && group.isNotEmpty) {
          muscleGroupById[id] = group;
        }
      }
      final muscleTransRows = await database
          .customSelect(
            'SELECT muscle_id, name FROM muscle_translations',
          )
          .get();
      for (final row in muscleTransRows) {
        final mId = row.read<String>('muscle_id').trim();
        final name = row.read<String>('name');
        final tokens = ExerciseSearchNormalization.tokenize(name);
        if (mId.isNotEmpty && tokens.isNotEmpty) {
          muscleTermsById.putIfAbsent(mId, () => <String>{}).addAll(tokens);
          final norm = ExerciseSearchNormalization.normalize(name);
          if (norm.isNotEmpty) muscleTermsById[mId]!.add(norm);
        }
      }
    } catch (e) {
      debugPrint('[ExerciseSearchIndex] muscles metadata skipped: $e');
    }

    final primaryMuscleIdsByEx = <String, List<String>>{};
    final secondaryMuscleIdsByEx = <String, List<String>>{};
    try {
      final exMusclesRows = await database
          .customSelect(
            'SELECT exercise_id, muscle_id, role FROM exercise_muscles',
          )
          .get();
      for (final row in exMusclesRows) {
        final exId = row.read<String>('exercise_id');
        final mId = row.read<String>('muscle_id').trim();
        final role = row.read<String>('role').trim().toLowerCase();
        if (exId.isEmpty || mId.isEmpty) continue;
        if (role == 'primary') {
          primaryMuscleIdsByEx.putIfAbsent(exId, () => []).add(mId);
        } else {
          secondaryMuscleIdsByEx.putIfAbsent(exId, () => []).add(mId);
        }
      }
    } catch (e) {
      debugPrint('[ExerciseSearchIndex] exercise_muscles skipped: $e');
    }

    final equipmentTermsById = <String, Set<String>>{};
    try {
      final eqTransRows = await database
          .customSelect(
            'SELECT equipment_id, name FROM equipment_translations',
          )
          .get();
      for (final row in eqTransRows) {
        final eqId = row.read<String>('equipment_id').trim();
        final name = row.read<String>('name');
        final tokens = ExerciseSearchNormalization.tokenize(name);
        if (eqId.isNotEmpty && tokens.isNotEmpty) {
          equipmentTermsById.putIfAbsent(eqId, () => <String>{}).addAll(tokens);
          final norm = ExerciseSearchNormalization.normalize(name);
          if (norm.isNotEmpty) equipmentTermsById[eqId]!.add(norm);
        }
      }
    } catch (e) {
      debugPrint('[ExerciseSearchIndex] equipment_translations skipped: $e');
    }

    final primaryEqIdsByEx = <String, Set<String>>{};
    final allEqIdsByEx = <String, Set<String>>{};
    try {
      final exEqRows = await database
          .customSelect(
            'SELECT exercise_id, equipment_id, kind FROM exercise_equipment',
          )
          .get();
      for (final row in exEqRows) {
        final exId = row.read<String>('exercise_id');
        final eqId = row.read<String>('equipment_id').trim();
        final kind = row.read<String>('kind').trim().toLowerCase();
        if (exId.isEmpty || eqId.isEmpty) continue;
        allEqIdsByEx.putIfAbsent(exId, () => <String>{}).add(eqId);
        if (kind == 'primary') {
          primaryEqIdsByEx.putIfAbsent(exId, () => <String>{}).add(eqId);
        }
      }
    } catch (e) {
      debugPrint('[ExerciseSearchIndex] exercise_equipment skipped: $e');
    }

    final tagsByEx = <String, Set<String>>{};
    try {
      final tagRows = await database
          .customSelect('SELECT exercise_id, tag FROM exercise_tags')
          .get();
      for (final row in tagRows) {
        final exId = row.read<String>('exercise_id');
        final tag = row.read<String>('tag').trim().toLowerCase();
        if (exId.isNotEmpty && tag.isNotEmpty) {
          tagsByEx.putIfAbsent(exId, () => <String>{}).add(tag);
        }
      }
    } catch (e) {
      debugPrint('[ExerciseSearchIndex] exercise_tags skipped: $e');
    }

    final entries = <ExerciseSearchEntry>[];
    for (final row in exerciseRows) {
      final raw = database.exercises.map(row.data);
      final uuid = raw.id;
      final categoryName = raw.categoryName ?? 'Other';
      final normalizedCategory = ExerciseSearchNormalization.normalize(
        categoryName,
      );

      final primaryMuscles = _parseList(raw.musclesPrimary);
      final secondaryMuscles = _parseList(raw.musclesSecondary);
      final primaryMuscleIds = primaryMuscleIdsByEx[uuid] ?? const <String>[];
      final secondaryMuscleIds =
          secondaryMuscleIdsByEx[uuid] ?? const <String>[];

      final primaryMuscleGroups = <String>{};
      final primaryMuscleTerms = <String>{};
      final secondaryMuscleGroups = <String>{};
      final secondaryMuscleTerms = <String>{};

      void addMuscleContext({
        required List<String> ids,
        required List<String> legacyNames,
        required Set<String> targetGroups,
        required Set<String> targetTerms,
      }) {
        for (final id in ids) {
          final normId = ExerciseSearchNormalization.normalize(id);
          if (normId.isNotEmpty) {
            targetTerms.add(normId);
            targetTerms.addAll(ExerciseSearchNormalization.tokenize(id));
          }
          final grp = muscleGroupById[id];
          if (grp != null && grp.isNotEmpty) {
            targetGroups.add(grp);
            final mappedGrp =
                RecoveryDomainService.majorMuscleGroupFor(grp) ?? grp;
            targetGroups.add(_canonicalGroupKey(mappedGrp));
          }
          final mTerms = muscleTermsById[id];
          if (mTerms != null) {
            targetTerms.addAll(mTerms);
          }
        }
        for (final legacy in legacyNames) {
          final normLegacy = ExerciseSearchNormalization.normalize(legacy);
          if (normLegacy.isNotEmpty) {
            targetTerms.add(normLegacy);
            targetTerms.addAll(ExerciseSearchNormalization.tokenize(legacy));
          }
          final major = RecoveryDomainService.majorMuscleGroupFor(legacy);
          if (major != null && major.isNotEmpty) {
            targetGroups.add(_canonicalGroupKey(major));
          } else if (normLegacy.isNotEmpty) {
            targetGroups.add(_canonicalGroupKey(normLegacy));
          }
        }
      }

      addMuscleContext(
        ids: primaryMuscleIds,
        legacyNames: primaryMuscles,
        targetGroups: primaryMuscleGroups,
        targetTerms: primaryMuscleTerms,
      );
      addMuscleContext(
        ids: secondaryMuscleIds,
        legacyNames: secondaryMuscles,
        targetGroups: secondaryMuscleGroups,
        targetTerms: secondaryMuscleTerms,
      );

      if (normalizedCategory.isNotEmpty && normalizedCategory != 'other') {
        primaryMuscleGroups.add(_canonicalGroupKey(normalizedCategory));
        final catMajor = RecoveryDomainService.majorMuscleGroupFor(categoryName);
        if (catMajor != null && catMajor.isNotEmpty) {
          primaryMuscleGroups.add(_canonicalGroupKey(catMajor));
        }
      }

      final primaryEqIds = <String>{...?primaryEqIdsByEx[uuid]};
      final allEqIds = <String>{...?allEqIdsByEx[uuid]};
      if (raw.primaryEquipment != null &&
          raw.primaryEquipment!.trim().isNotEmpty) {
        final peq = raw.primaryEquipment!.trim().toLowerCase();
        primaryEqIds.add(peq);
        allEqIds.add(peq);
      }

      final equipmentTerms = <String>{};
      for (final eqId in allEqIds) {
        equipmentTerms.addAll(ExerciseSearchNormalization.tokenize(eqId));
        final eqTerms = equipmentTermsById[eqId];
        if (eqTerms != null) {
          equipmentTerms.addAll(eqTerms);
        }
      }

      final texts = <String, ExerciseText>{};
      final normalizedNamesByLang = <String, String>{};
      final compactNamesByLang = <String, String>{};
      final nameTokensByLang = <String, List<String>>{};
      final allNormalizedNames = <String>{};
      final allCompactNames = <String>{};
      final allNameTokens = <String>{};
      final allNormalizedSearchTerms = <String>{};
      final allCompactSearchTerms = <String>{};
      final allSearchTermTokens = <String>{};

      for (final tRow in translationsByEx[uuid] ?? const []) {
        final lang = (tRow.readNullable<String>('language_code') ?? '')
            .trim()
            .toLowerCase();
        final name = (tRow.readNullable<String>('name') ?? '').trim();
        final desc = tRow.readNullable<String>('description') ?? '';
        final rawSearchTerms = tRow.readNullable<String>('search_terms');

        if (lang.isNotEmpty && name.isNotEmpty) {
          texts[lang] = ExerciseText(name: name, description: desc);
          final normName = ExerciseSearchNormalization.normalize(name);
          final compName = ExerciseSearchNormalization.compact(name);
          final tokens = ExerciseSearchNormalization.tokenize(name);
          if (normName.isNotEmpty) {
            normalizedNamesByLang[lang] = normName;
            allNormalizedNames.add(normName);
          }
          if (compName.isNotEmpty) {
            compactNamesByLang[lang] = compName;
            allCompactNames.add(compName);
          }
          if (tokens.isNotEmpty) {
            nameTokensByLang[lang] = tokens;
            allNameTokens.addAll(tokens);
          }
        }

        if (rawSearchTerms != null && rawSearchTerms.trim().isNotEmpty) {
          for (final term in _parseList(rawSearchTerms)) {
            final normTerm = ExerciseSearchNormalization.normalize(term);
            final compTerm = ExerciseSearchNormalization.compact(term);
            if (normTerm.isNotEmpty) {
              allNormalizedSearchTerms.add(normTerm);
            }
            if (compTerm.isNotEmpty) {
              allCompactSearchTerms.add(compTerm);
            }
            allSearchTermTokens.addAll(
              ExerciseSearchNormalization.tokenize(term),
            );
          }
        }
      }

      entries.add(
        ExerciseSearchEntry(
          localId: raw.localId,
          uuid: uuid,
          source: raw.source,
          replacesExerciseId: raw.replacesExerciseId,
          isCustom: raw.isCustom || raw.source == 'user',
          categoryName: categoryName,
          normalizedCategory: normalizedCategory,
          imagePath: raw.imagePath,
          primaryMuscles: primaryMuscles,
          secondaryMuscles: secondaryMuscles,
          primaryMuscleIds: primaryMuscleIds,
          secondaryMuscleIds: secondaryMuscleIds,
          primaryMuscleGroups: primaryMuscleGroups,
          secondaryMuscleGroups: secondaryMuscleGroups,
          primaryMuscleTerms: primaryMuscleTerms,
          secondaryMuscleTerms: secondaryMuscleTerms,
          primaryEquipmentIds: primaryEqIds,
          allEquipmentIds: allEqIds,
          equipmentTerms: equipmentTerms,
          usageTags: tagsByEx[uuid] ?? const <String>{},
          trackingType: raw.trackingType,
          loadMode: raw.loadMode,
          primaryEquipment: raw.primaryEquipment,
          supportsAddedWeight: raw.supportsAddedWeight,
          mechanic: raw.mechanic?.trim().toLowerCase(),
          laterality: raw.laterality?.trim().toLowerCase(),
          difficulty: raw.difficulty?.trim().toLowerCase(),
          movementPattern: raw.movementPattern?.trim().toLowerCase(),
          forceVector: raw.forceVector?.trim().toLowerCase(),
          modality: raw.modality?.trim().toLowerCase(),
          texts: texts,
          normalizedNamesByLang: normalizedNamesByLang,
          compactNamesByLang: compactNamesByLang,
          nameTokensByLang: nameTokensByLang,
          allNormalizedNames: allNormalizedNames,
          allCompactNames: allCompactNames,
          allNameTokens: allNameTokens,
          allNormalizedSearchTerms: allNormalizedSearchTerms,
          allCompactSearchTerms: allCompactSearchTerms,
          allSearchTermTokens: allSearchTermTokens,
        ),
      );
    }

    return ExerciseSearchIndex._(entries);
  }

  /// Loads aggregated workout history and pinned notes in two fast bulk
  /// queries instead of 3 correlated subqueries per exercise row.
  static Future<ExerciseDynamicOverlay> loadDynamicOverlay(
    db.AppDatabase database,
  ) async {
    final ninetyDaysAgo = DateTime.now().subtract(const Duration(days: 90));

    final historyRows = await database.customSelect(
      '''
      SELECT s.exercise_id AS ex_id,
             LOWER(IFNULL(s.exercise_name_snapshot, '')) AS snap_name,
             COUNT(*) AS total_sets,
             SUM(CASE WHEN w.id IS NOT NULL THEN 1 ELSE 0 END) AS joined_sets,
             SUM(CASE WHEN w.start_time >= ? THEN 1 ELSE 0 END) AS recent_sets,
             MAX(w.start_time) AS last_logged
      FROM set_logs s
      LEFT JOIN workout_logs w ON s.workout_log_id = w.id
      GROUP BY s.exercise_id, LOWER(IFNULL(s.exercise_name_snapshot, ''))
      ''',
      variables: [drift.Variable.withDateTime(ninetyDaysAgo)],
    ).get();

    final byExerciseId = <String, List<_HistoryBucket>>{};
    final byLowerName = <String, List<_HistoryBucket>>{};

    for (final row in historyRows) {
      final exId = row.readNullable<String>('ex_id');
      final snapName = row.readNullable<String>('snap_name') ?? '';
      final totalSets = row.readNullable<int>('total_sets') ?? 0;
      final joinedSets = row.readNullable<int>('joined_sets') ?? 0;
      final recentSets = row.readNullable<int>('recent_sets') ?? 0;
      final lastLogged = _parseTimestamp(row.data['last_logged']);

      final bucket = _HistoryBucket(
        exerciseId: exId,
        lowerSnapshotName: snapName,
        totalSets: totalSets,
        joinedSets: joinedSets,
        recentSets: recentSets,
        lastPerformedAt: lastLogged,
      );

      if (exId != null && exId.isNotEmpty) {
        byExerciseId.putIfAbsent(exId, () => []).add(bucket);
      }
      if (snapName.isNotEmpty) {
        byLowerName.putIfAbsent(snapName, () => []).add(bucket);
      }
    }

    final noteRows = await database
        .customSelect('SELECT exercise_id, notes FROM pinned_exercise_notes')
        .get();
    final pinnedNotes = <String, String>{};
    for (final row in noteRows) {
      final exId = row.readNullable<String>('exercise_id');
      final notes = row.readNullable<String>('notes');
      if (exId != null && exId.isNotEmpty && notes != null) {
        pinnedNotes[exId] = notes;
      }
    }

    return ExerciseDynamicOverlay._(
      byExerciseId,
      byLowerName,
      pinnedNotesByExerciseId: pinnedNotes,
    );
  }

  static String _canonicalGroupKey(String value) {
    final norm = value.trim().toLowerCase().replaceAll(' ', '_');
    if (norm == 'trapezius' || norm == 'traps') return 'traps';
    if (norm == 'lower_back' || norm == 'lower back') return 'lower_back';
    return norm;
  }

  static DateTime? _parseTimestamp(Object? raw) {
    return switch (raw) {
      int s when s > 10000000000 => DateTime.fromMillisecondsSinceEpoch(s),
      int s => DateTime.fromMillisecondsSinceEpoch(s * 1000),
      DateTime d => d,
      String str => DateTime.tryParse(str),
      _ => null,
    };
  }

  static List<String> _parseList(String? raw) {
    if (raw == null) return const [];
    final s = raw.trim();
    if (s.isEmpty) return const [];
    if (s.startsWith('[')) {
      try {
        final decoded = jsonDecode(s);
        if (decoded is List) {
          return decoded
              .map((e) => (e ?? '').toString().trim())
              .where((e) => e.isNotEmpty)
              .toList(growable: false);
        }
      } catch (_) {
        // Fall through to CSV/plain-text handling.
      }
    }
    if (s.contains(',')) {
      return s
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList(growable: false);
    }
    return [s];
  }
}
