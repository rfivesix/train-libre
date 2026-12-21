part of '../workout_local_data_source.dart';

/// Which set of personal records an exercise can hold.
///
/// The three stats queries asked one question — cardio or not — and got two
/// answers out of a catalog that distinguishes six shapes. A plank fell
/// between them: not cardio, so it was sent down the rep-bracket branch, where
/// it has no reps and therefore never held a record of any kind.
enum _PrShape {
  /// Distance and duration: a run, a row, a ride.
  distance,

  /// A duration and nothing to count: a plank, a dead hang, a timed carry.
  duration,

  /// Reps, with or without a number in the weight column.
  reps;

  /// [isCardio] is what the caller believed before asking. It still decides
  /// for rows the catalog has not classified — pre-v2 exercises and everything
  /// the user created — where the category name is the only signal there is.
  static _PrShape of(String? trackingType, bool isCardio) {
    switch (trackingType) {
      case 'distance_time':
      case 'distance_only':
        return _PrShape.distance;
      case 'time':
      case 'time_weight':
        return _PrShape.duration;
      case 'weight_reps':
      case 'bodyweight_reps':
        return _PrShape.reps;
    }
    return isCardio ? _PrShape.distance : _PrShape.reps;
  }
}

extension WorkoutStatsQueries on WorkoutLocalDataSource {
  /// Retrieves the UUID (string) for an exercise given its local integer ID.
  Future<String?> getExerciseUuidByLocalId(int localId) async {
    final dbInstance = await database;
    final row =
        await (dbInstance.select(dbInstance.exercises)
              ..where((tbl) => tbl.localId.equals(localId))
              ..limit(1))
            .getSingleOrNull();
    return row?.id;
  }

  /// Builds, for every exercise, the set of tracked muscle groups it loads.
  ///
  /// Two sources, in order of trust:
  ///
  /// 1. `exercise_muscles` — muscle ids, resolved through the catalog's own
  ///    vocabulary. This is what the v2 catalog actually knows, and it is the
  ///    only path that covers the 38 active exercises whose precision the
  ///    fifteen-name legacy vocabulary cannot express: wrist curls, hip
  ///    adduction, hyperextensions, everything with a neck.
  /// 2. The legacy `muscles_primary` / `muscles_secondary` columns, resolved
  ///    through the hard-coded alias map. Still needed for user-created
  ///    exercises and for rows written before v2.
  ///
  /// Resolution to groups happens here rather than in the analytics loops, so
  /// both paths hand the same thing downstream and the isolate does not need
  /// the vocabulary shipped across to it.
  ///
  /// Groups are a set: an exercise annotated on two heads of the same muscle
  /// must credit that group once, not twice.
  Future<_ExerciseMuscleLookup> _loadExerciseMuscleLookup(
    db.AppDatabase dbInstance,
  ) async {
    final exerciseRows = await dbInstance.select(dbInstance.exercises).get();
    final translationRows = await dbInstance
        .select(dbInstance.exerciseTranslations)
        .get();
    final vocabulary = await MuscleVocabulary.load(dbInstance);

    final catalogGroups =
        <
          String,
          ({
            Set<String> primary,
            Set<String> secondary,
            Map<String, double> contributionByGroup,
          })
        >{};
    if (!vocabulary.isEmpty) {
      for (final row
          in await dbInstance.select(dbInstance.exerciseMuscles).get()) {
        final rawGroup = vocabulary.rawGroupFor(row.muscleId);
        if (rawGroup == null) continue;
        final group = RecoveryDomainService.majorMuscleGroupFor(rawGroup);
        if (group == null) continue;

        final entry = catalogGroups.putIfAbsent(
          row.exerciseId,
          () => (
            primary: <String>{},
            secondary: <String>{},
            contributionByGroup: <String, double>{},
          ),
        );
        (row.role == 'primary' ? entry.primary : entry.secondary).add(group);
        final contribution = row.contribution;
        if (contribution != null && contribution.isFinite) {
          // Multiple catalogue muscles can collapse into one tracked group
          // (for example, two quad heads). Preserve the strongest explicit
          // contribution rather than double-counting that group.
          final current = entry.contributionByGroup[group];
          final normalized = contribution.clamp(0.0, 1.0).toDouble();
          if (current == null || normalized > current) {
            entry.contributionByGroup[group] = normalized;
          }
        }
      }
    }

    Set<String> legacyGroups(String? rawMuscles) =>
        _parseMuscles(rawMuscles)
            .map(RecoveryDomainService.majorMuscleGroupFor)
            .whereType<String>()
            .toSet();

    final byId = <String, _ExerciseMuscleProfile>{};
    for (final exerciseRow in exerciseRows) {
      final fromCatalog = catalogGroups[exerciseRow.id];
      final primary = fromCatalog?.primary ?? const <String>{};
      byId[exerciseRow.id] = primary.isNotEmpty
          ? _ExerciseMuscleProfile(
              primary: primary.toList(growable: false),
              secondary: fromCatalog!.secondary
                  .difference(primary)
                  .toList(growable: false),
              movementPattern: exerciseRow.movementPattern,
              muscleContributions: fromCatalog.contributionByGroup,
            )
          : _profileFromLegacy(
              legacyGroups(exerciseRow.musclesPrimary),
              legacyGroups(exerciseRow.musclesSecondary),
              movementPattern: exerciseRow.movementPattern,
            );
    }

    final byName = <String, _ExerciseMuscleProfile>{};
    for (final translationRow in translationRows) {
      final profile = byId[translationRow.exerciseId];
      if (profile == null) continue;

      final normalizedName = _normalizeExerciseName(translationRow.name);
      if (normalizedName.isEmpty) continue;
      byName.putIfAbsent(normalizedName, () => profile);
    }

    return _ExerciseMuscleLookup(byId: byId, byName: byName);
  }

  _ExerciseMuscleProfile? _resolveExerciseMuscleProfile({
    required _ExerciseMuscleLookup lookup,
    db.Exercise? exerciseRow,
    String? exerciseNameSnapshot,
  }) {
    if (exerciseRow != null) {
      final profile = lookup.byId[exerciseRow.id];
      if (profile != null) {
        return profile;
      }

      return null;
    }

    final normalizedSnapshot = _normalizeExerciseName(exerciseNameSnapshot);
    if (normalizedSnapshot.isEmpty) return null;
    return lookup.byName[normalizedSnapshot];
  }

  static _ExerciseMuscleProfile _profileFromLegacy(
    Set<String> primary,
    Set<String> secondary, {
    String? movementPattern,
  }) {
    return _ExerciseMuscleProfile(
      primary: primary.toList(growable: false),
      secondary: secondary.difference(primary).toList(growable: false),
      movementPattern: movementPattern,
    );
  }

  /// The classification of one exercise, for valuing its sets.
  ///
  /// These per-exercise queries match by name or uuid and never joined
  /// `exercises`, so they had no way to know that the number in the weight
  /// column was assistance rather than load. Empty when there is no uuid to
  /// look up, which falls back to reading the number as load — the pre-v2
  /// behaviour.
  Future<({String? trackingType, String? loadMode})> _loadClassification(
    db.AppDatabase dbInstance,
    String? exerciseUuid,
  ) async {
    if (exerciseUuid == null || exerciseUuid.isEmpty) {
      return (trackingType: null, loadMode: null);
    }
    final row =
        await (dbInstance.select(dbInstance.exercises)
              ..where((e) => e.id.equals(exerciseUuid))
              ..limit(1))
            .getSingleOrNull();
    return (trackingType: row?.trackingType, loadMode: row?.loadMode);
  }

  /// Body weight over time, for callers outside this file.
  Future<BodyweightHistory> getBodyweightHistory() async =>
      _loadBodyweightHistory(await database);

  /// Body weight over time, for valuing body-weight and assisted sets.
  ///
  /// Loaded once per query rather than per row. See [BodyweightHistory] for
  /// why historical sets are valued at the weight of their own day.
  Future<BodyweightHistory> _loadBodyweightHistory(
    db.AppDatabase dbInstance,
  ) async {
    try {
      final rows =
          await (dbInstance.select(dbInstance.measurements)
                ..where((m) => m.type.equals('weight'))
                ..orderBy([(m) => drift.OrderingTerm.asc(m.date)]))
              .get();
      return BodyweightHistory.fromRows(
        rows.map((row) => (date: row.date, kg: row.value)),
      );
    } catch (e) {
      debugPrint('[WorkoutStats] bodyweight history unavailable: $e');
      return BodyweightHistory.empty;
    }
  }

  /// Tonnage for one joined set row, in kilograms.
  ///
  /// Routes every "weight times reps" in this file through one place, so that
  /// a pull-up counts as the user's body weight rather than as nothing, and an
  /// assisted dip counts as body weight minus the assistance rather than as
  /// the assistance itself.
  double _rowTonnage(
    db.AppDatabase dbInstance,
    drift.TypedResult row,
    BodyweightHistory bodyweights,
    DateTime performedAt,
  ) {
    final setRow = row.readTable(dbInstance.setLogs);
    final exRow = row.readTableOrNull(dbInstance.exercises);
    return setTonnageKg(
      trackingType: exRow?.trackingType,
      loadMode: exRow?.loadMode,
      loggedWeightKg: setRow.weight,
      reps: setRow.reps,
      bodyweightKg: bodyweights.at(performedAt),
    );
  }

  static List<String> _parseMuscles(String? rawMuscles) {
    return WorkoutLocalDataSource._parseMuscleList(rawMuscles)
        .map((muscle) => muscle.trim())
        .where((muscle) => muscle.isNotEmpty)
        .toList(growable: false);
  }

  static String _normalizeExerciseName(String? value) {
    return value?.trim().toLowerCase() ?? '';
  }

  /// Builds a Drift expression that matches set_logs by exercise name snapshot
  /// (nameDe, optional nameEn) or by exercise UUID.
  drift.Expression<bool> _buildExerciseMatchCondition(
    db.AppDatabase dbInstance,
    String exerciseName, {
    String? altName,
    String? exerciseUuid,
  }) {
    drift.Expression<bool> nameExpr = dbInstance.setLogs.exerciseNameSnapshot
        .equals(exerciseName);

    if (altName != null && altName.isNotEmpty && altName != exerciseName) {
      nameExpr =
          nameExpr | dbInstance.setLogs.exerciseNameSnapshot.equals(altName);
    }

    if (exerciseUuid != null && exerciseUuid.isNotEmpty) {
      return nameExpr | dbInstance.setLogs.exerciseId.equals(exerciseUuid);
    }
    return nameExpr;
  }

  /// Represents a single PR for a specific rep bracket.
  /// (Using a map/record or a specific class here; we will use a raw map structure
  /// for simplicity or a custom class if preferred. We'll use a Record for modern Dart.)
  Future<Map<String, SetLog?>> getExercisePRs(
    String exerciseName, {
    String? altName,
    String? exerciseUuid,
    bool isCardio = false,
  }) async {
    final dbInstance = await database;
    final classification = await _loadClassification(dbInstance, exerciseUuid);
    final bodyweights = await _loadBodyweightHistory(dbInstance);
    final shape = _PrShape.of(classification.trackingType, isCardio);

    final exerciseMatch = _buildExerciseMatchCondition(
      dbInstance,
      exerciseName,
      altName: altName,
      exerciseUuid: exerciseUuid,
    );

    // Qualifying sets for PRs:
    // isCompleted == true, setType != 'warmup', (weight > 0 & reps > 0 OR distance > 0 OR duration > 0)
    final query =
        dbInstance.select(dbInstance.setLogs).join([
          drift.innerJoin(
            dbInstance.workoutLogs,
            dbInstance.workoutLogs.id.equalsExp(
              dbInstance.setLogs.workoutLogId,
            ),
          ),
        ])..where(
          exerciseMatch &
              dbInstance.setLogs.isCompleted.equals(true) &
              dbInstance.setLogs.setType.isNotIn(['warmup']) &
              // Reps, not reps *and* a typed weight. A pull-up at body weight
              // leaves the weight column empty and a set on an assistance
              // machine may legitimately log 0, so requiring a number here
              // meant neither exercise had a personal record of any kind — the
              // sets never even reached the aggregation.
              switch (shape) {
                _PrShape.distance =>
                  dbInstance.setLogs.distance.isBiggerThanValue(0.0) |
                      dbInstance.setLogs.durationSeconds.isBiggerThanValue(0),
                _PrShape.duration =>
                  dbInstance.setLogs.durationSeconds.isBiggerThanValue(0),
                _PrShape.reps => dbInstance.setLogs.reps.isBiggerThanValue(0),
              },
        );

    final rows = await query.get();

    final prMap = <String, SetLog?>{};

    if (shape == _PrShape.duration) {
      // One record, and it is the only one a held position can have.
      prMap['Longest Duration'] = null;
      int longest = 0;

      for (final r in rows) {
        final setRow = r.readTable(dbInstance.setLogs);
        final logRow = r.readTable(dbInstance.workoutLogs);
        final dur = setRow.durationSeconds ?? 0;
        if (dur <= longest) continue;

        longest = dur;
        prMap['Longest Duration'] = SetLog(
          id: setRow.localId,
          workoutLogId: logRow.localId,
          exerciseName: setRow.exerciseNameSnapshot ?? exerciseName,
          setType: setRow.setType,
          weightKg: setRow.weight,
          durationSeconds: dur,
          isCompleted: setRow.isCompleted,
        );
      }
    } else if (shape == _PrShape.distance) {
      prMap['Best Distance'] = null;
      prMap['Longest Duration'] = null;
      prMap['Fastest Pace'] = null;

      double bestDistance = 0.0;
      int longestDuration = 0;
      double fastestPace = double.infinity;

      for (final r in rows) {
        final setRow = r.readTable(dbInstance.setLogs);
        final logRow = r.readTable(dbInstance.workoutLogs);

        final setLog = SetLog(
          id: setRow.localId,
          workoutLogId: logRow.localId,
          exerciseName: setRow.exerciseNameSnapshot ?? exerciseName,
          setType: setRow.setType,
          distanceKm: setRow.distance,
          durationSeconds: setRow.durationSeconds,
          isCompleted: setRow.isCompleted,
        );

        final dist = setLog.distanceKm ?? 0.0;
        final dur = setLog.durationSeconds ?? 0;

        if (dist <= 0 && dur <= 0) continue;

        if (dist > bestDistance) {
          bestDistance = dist;
          prMap['Best Distance'] = setLog;
        }
        if (dur > longestDuration) {
          longestDuration = dur;
          prMap['Longest Duration'] = setLog;
        }
        if (dist > 0 && dur > 0) {
          final pace = dur / dist; // seconds per km
          if (pace < fastestPace) {
            fastestPace = pace;
            prMap['Fastest Pace'] = setLog;
          }
        }
      }
    } else {
      prMap.addAll({
        'Est. 1RM': null,
        '1 RM': null,
        '2-3 RM': null,
        '4-6 RM': null,
        '7-10 RM': null,
        '11-15 RM': null,
      });

      double bestEst1rmValue = 0.0;
      SetLog? bestEst1rmSet;

      /// The effective load behind each bracket's current holder, so the
      /// comparison does not have to reconstruct it from the [SetLog].
      final bracketLoads = <String, double>{};

      String? getBracket(int reps) {
        if (reps == 1) return '1 RM';
        if (reps >= 2 && reps <= 3) return '2-3 RM';
        if (reps >= 4 && reps <= 6) return '4-6 RM';
        if (reps >= 7 && reps <= 10) return '7-10 RM';
        if (reps >= 11 && reps <= 15) return '11-15 RM';
        return null;
      }

      for (final r in rows) {
        final setRow = r.readTable(dbInstance.setLogs);
        final logRow = r.readTable(dbInstance.workoutLogs);

        final setLog = SetLog(
          id: setRow.localId,
          workoutLogId: logRow.localId,
          exerciseName: setRow.exerciseNameSnapshot ?? exerciseName,
          setType: setRow.setType,
          weightKg: setRow.weight,
          reps: setRow.reps,
          isCompleted: setRow.isCompleted,
        );

        final reps = setLog.reps ?? 0;
        if (reps <= 0) continue;

        // What the set was actually worth: body weight for a pull-up, body
        // weight minus the stack for an assisted one, the plates for a
        // barbell. The rep brackets are ranked on this rather than on the
        // typed number, which was 0 for every body-weight set and ran
        // backwards for every assisted one.
        final effectiveLoad =
            effectiveSetLoadKg(
              trackingType: classification.trackingType,
              loadMode: classification.loadMode,
              loggedWeightKg: setLog.weightKg,
              bodyweightKg: bodyweights.at(logRow.startTime),
            ) ??
            0.0;
        if (effectiveLoad <= 0) continue;

        // Not `weight`: on an assistance machine that number is how much help
        // the user got, and feeding it to the formula turns every improvement
        // into a decline. Null means there is nothing honest to estimate.
        final est1rm = estimatedOneRepMaxKg(
          trackingType: classification.trackingType,
          loadMode: classification.loadMode,
          loggedWeightKg: setLog.weightKg,
          reps: reps,
          bodyweightKg: bodyweights.at(logRow.startTime),
        );
        if (est1rm != null && est1rm > bestEst1rmValue) {
          bestEst1rmValue = est1rm;
          bestEst1rmSet = setLog;
        }

        final bracket = getBracket(reps);
        if (bracket != null) {
          final currentBest = bracketLoads[bracket];
          if (currentBest == null || effectiveLoad > currentBest) {
            bracketLoads[bracket] = effectiveLoad;
            prMap[bracket] = setLog;
          } else if (effectiveLoad == currentBest &&
              reps > (prMap[bracket]?.reps ?? 0)) {
            prMap[bracket] = setLog;
          }
        }
      }

      if (bestEst1rmSet != null) {
        prMap['Est. 1RM'] = bestEst1rmSet;
      }
    }

    return prMap;
  }

  /// Retrieves the historical bests (Max Weight, Max Volume, Max Est. 1RM)
  /// for a specific exercise to use as a baseline for real-time PR detection.
  Future<Map<String, double>> getExerciseBests(
    String exerciseName, {
    String? altName,
    String? exerciseUuid,
    int? excludeWorkoutLogId,
    DateTime? beforeTimestamp,
    bool isCardio = false,
  }) async {
    final dbInstance = await database;
    final classification = await _loadClassification(dbInstance, exerciseUuid);
    final bodyweights = await _loadBodyweightHistory(dbInstance);

    final exerciseMatch = _buildExerciseMatchCondition(
      dbInstance,
      exerciseName,
      altName: altName,
      exerciseUuid: exerciseUuid,
    );

    // Get the UUID of the workout to exclude if provided
    String? excludeUuid;
    if (excludeWorkoutLogId != null) {
      excludeUuid = await _getUuidFromLocalId(
        dbInstance.workoutLogs,
        excludeWorkoutLogId,
      );
    }

    // Qualifying sets for PRs:
    // isCompleted == true, setType != 'warmup', weight > 0, reps > 0
    var query =
        dbInstance.select(dbInstance.setLogs).join([
          drift.innerJoin(
            dbInstance.workoutLogs,
            dbInstance.workoutLogs.id.equalsExp(
              dbInstance.setLogs.workoutLogId,
            ),
          ),
        ])..where(
          exerciseMatch &
              dbInstance.setLogs.isCompleted.equals(true) &
              dbInstance.setLogs.setType.isNotIn(['warmup']) &
              // Reps, not reps *and* a typed weight. A pull-up at body weight
              // leaves the weight column empty and a set on an assistance
              // machine may legitimately log 0, so requiring a number here
              // meant neither exercise had a personal record of any kind — the
              // sets never even reached the aggregation.
              (isCardio
                  ? (dbInstance.setLogs.distance.isBiggerThanValue(0.0) |
                        dbInstance.setLogs.durationSeconds.isBiggerThanValue(0))
                  : dbInstance.setLogs.reps.isBiggerThanValue(0)) &
              dbInstance.workoutLogs.status.equals('completed'),
        );

    if (excludeUuid != null) {
      query = query..where(dbInstance.workoutLogs.id.isNotValue(excludeUuid));
    }

    if (beforeTimestamp != null) {
      query = query
        ..where(
          dbInstance.workoutLogs.startTime.isSmallerThanValue(beforeTimestamp),
        );
    }

    final rows = await query.get();

    double maxWeight = 0.0;
    double maxVolume = 0.0;
    double maxEst1rm = 0.0;

    for (final r in rows) {
      final setRow = r.readTable(dbInstance.setLogs);
      final logRow = r.readTable(dbInstance.workoutLogs);
      final weight = setRow.weight ?? 0.0;
      final reps = setRow.reps ?? 0;
      final performedAt = logRow.startTime;

      // "Max weight" stays the number the user typed — it is the one they see
      // in the weight column, and quietly redefining it would be its own
      // surprise. Volume and e1RM are what the set was worth.
      //
      // Except on an assistance machine, where the typed number is a
      // reduction: there is no honest "most kilos" record to keep, so none is
      // kept and the set still competes on volume and e1RM.
      if (classification.loadMode != 'assisted' && weight > maxWeight) {
        maxWeight = weight;
      }

      final volume = setTonnageKg(
        trackingType: classification.trackingType,
        loadMode: classification.loadMode,
        loggedWeightKg: setRow.weight,
        reps: setRow.reps,
        bodyweightKg: bodyweights.at(performedAt),
      );
      if (volume > maxVolume) maxVolume = volume;

      final est1rm = estimatedOneRepMaxKg(
        trackingType: classification.trackingType,
        loadMode: classification.loadMode,
        loggedWeightKg: setRow.weight,
        reps: reps,
        bodyweightKg: bodyweights.at(performedAt),
      );
      if (est1rm != null && est1rm > maxEst1rm) maxEst1rm = est1rm;
    }

    return {
      'maxWeight': maxWeight,
      'maxVolume': maxVolume,
      'maxEst1rm': maxEst1rm,
    };
  }

  /// Calculates Time-Series data points for Weight, Volume, and Sets per session.
  /// Result is a List of Maps containing Date and the metrics.
  Future<List<Map<String, dynamic>>> getExerciseTimeSeriesData(
    String exerciseName, {
    String? altName,
    String? exerciseUuid,
    bool isCardio = false,
  }) async {
    final dbInstance = await database;
    final classification = await _loadClassification(dbInstance, exerciseUuid);
    final bodyweights = await _loadBodyweightHistory(dbInstance);

    final exerciseMatch = _buildExerciseMatchCondition(
      dbInstance,
      exerciseName,
      altName: altName,
      exerciseUuid: exerciseUuid,
    );

    final query =
        dbInstance.select(dbInstance.setLogs).join([
            drift.innerJoin(
              dbInstance.workoutLogs,
              dbInstance.workoutLogs.id.equalsExp(
                dbInstance.setLogs.workoutLogId,
              ),
            ),
          ])
          ..where(
            exerciseMatch &
                dbInstance.setLogs.isCompleted.equals(true) &
                dbInstance.setLogs.setType.isNotIn(['warmup']) &
                dbInstance.workoutLogs.status.equals('completed'),
          )
          ..orderBy([
            drift.OrderingTerm(
              expression: dbInstance.workoutLogs.startTime,
              mode: drift.OrderingMode.asc,
            ),
          ]);

    final rows = await query.get();

    // Group by session (WorkoutLog UUID or LocalID)
    final Map<int, Map<String, dynamic>> sessionAggregates = {};

    for (final r in rows) {
      final setRow = r.readTable(dbInstance.setLogs);
      final logRow = r.readTable(dbInstance.workoutLogs);
      final wLogId = logRow.localId;

      if (!sessionAggregates.containsKey(wLogId)) {
        sessionAggregates[wLogId] = {
          'date': logRow.startTime,
          'maxWeight': 0.0,
          'totalVolume': 0.0,
          'maxEst1rm': 0.0,
          'maxDistance': 0.0,
          'totalDuration': 0.0,
          'maxPace': double.infinity,
          'setCount': 0,
        };
      }

      final agg = sessionAggregates[wLogId]!;
      final weight = setRow.weight ?? 0.0;
      final reps = setRow.reps ?? 0;
      final dist = setRow.distance ?? 0.0;
      final dur = setRow.durationSeconds ?? 0;

      // Update Max Weight. Not on an assistance machine: there the number is
      // how much help the user took, so a rising line would mean the opposite
      // of progress.
      if (classification.loadMode != 'assisted' && weight > agg['maxWeight']) {
        agg['maxWeight'] = weight;
      }

      // Update Volume
      agg['totalVolume'] += setTonnageKg(
        trackingType: classification.trackingType,
        loadMode: classification.loadMode,
        loggedWeightKg: setRow.weight,
        reps: setRow.reps,
        bodyweightKg: bodyweights.at(logRow.startTime),
      );

      // Update Max Est. 1RM
      final est1rm = estimatedOneRepMaxKg(
        trackingType: classification.trackingType,
        loadMode: classification.loadMode,
        loggedWeightKg: setRow.weight,
        reps: reps,
        bodyweightKg: bodyweights.at(logRow.startTime),
      );
      if (est1rm != null && est1rm > (agg['maxEst1rm'] as double)) {
        agg['maxEst1rm'] = est1rm;
      }

      // Cardio
      if (dist > (agg['maxDistance'] as double)) {
        agg['maxDistance'] = dist;
      }
      agg['totalDuration'] = (agg['totalDuration'] as double) + dur;
      if (dist > 0 && dur > 0) {
        final pace = dur / dist;
        if (pace < (agg['maxPace'] as double)) {
          agg['maxPace'] = pace;
        }
      }

      // Update Set Count
      agg['setCount'] += 1;
    }

    // Return as chronologically sorted list
    final resultList = sessionAggregates.values.toList();
    for (var r in resultList) {
      if (r['maxPace'] == double.infinity) {
        r['maxPace'] = 0.0;
      }
    }
    resultList.sort(
      (a, b) => (a['date'] as DateTime).compareTo(b['date'] as DateTime),
    );
    return resultList;
  }

  /// Every completed rep-based set, valued by what it actually loaded.
  ///
  /// The three record queries below each used to ask raw SQL for
  /// `MAX(set_logs.weight)`. That column holds the number the user typed, not
  /// the load: it is empty for the 254 body-weight exercises in the catalog,
  /// and on the 4 assistance machines it counts the wrong way round — so a
  /// pull-up could hold no record at all, while on an assistance machine the
  /// easiest set of the session ranked highest. Neither failure looked like
  /// one on screen.
  ///
  /// Ranking therefore happens on [effectiveSetLoadKg], which needs the
  /// exercise row and the body weight of the day. SQL had neither in hand,
  /// which is why this is a Dart pass over the rows rather than a smarter
  /// query.
  Future<List<({String name, double load, int reps, DateTime achievedAt})>>
  _qualifyingRepSets(db.AppDatabase dbInstance) async {
    final query =
        dbInstance.select(dbInstance.setLogs).join([
          drift.innerJoin(
            dbInstance.workoutLogs,
            dbInstance.workoutLogs.id.equalsExp(
              dbInstance.setLogs.workoutLogId,
            ),
          ),
          drift.leftOuterJoin(
            dbInstance.exercises,
            dbInstance.exercises.id.equalsExp(dbInstance.setLogs.exerciseId),
          ),
        ])..where(
          dbInstance.setLogs.isCompleted.equals(true) &
              dbInstance.setLogs.setType.isNotIn(['warmup']) &
              // Deliberately no `weight > 0`. Whether a set carried load is a
              // question about the exercise, and this predicate cannot see one.
              dbInstance.setLogs.reps.isBiggerThanValue(0) &
              dbInstance.workoutLogs.status.equals('completed'),
        );

    final rows = await query.get();
    final bodyweights = await _loadBodyweightHistory(dbInstance);
    final sets =
        <({String name, double load, int reps, DateTime achievedAt})>[];

    for (final row in rows) {
      final setRow = row.readTable(dbInstance.setLogs);
      final exRow = row.readTableOrNull(dbInstance.exercises);
      final logRow = row.readTable(dbInstance.workoutLogs);

      final name = (setRow.exerciseNameSnapshot ?? '').trim();
      if (name.isEmpty) continue;

      // A run and a plank hold records too, but of a different shape. They are
      // excluded here by what they are, not by a category name that only ever
      // knew the word "cardio".
      final shape = _PrShape.of(
        exRow?.trackingType,
        (exRow?.categoryName ?? '').toLowerCase() == 'cardio',
      );
      if (shape != _PrShape.reps) continue;

      final load = effectiveSetLoadKg(
        trackingType: exRow?.trackingType,
        loadMode: exRow?.loadMode,
        loggedWeightKg: setRow.weight,
        bodyweightKg: bodyweights.at(logRow.startTime),
      );
      // Null is not zero: a body-weight set from before the user ever weighed
      // themselves has no honest load, so it is skipped rather than counted.
      if (load == null || load <= 0) continue;

      sets.add((
        name: name,
        load: load,
        reps: setRow.reps ?? 0,
        achievedAt: logRow.startTime,
      ));
    }

    return sets;
  }

  /// The single heaviest rep-based set per exercise.
  ///
  /// Ties go to the later date. A record matched again is still the same
  /// record, but it is one the user touched today, and "recent records" is a
  /// question about when an exercise last mattered.
  Future<List<({String name, double load, int reps, DateTime achievedAt})>>
  _bestRepSetPerExercise(db.AppDatabase dbInstance) async {
    final best =
        <String, ({String name, double load, int reps, DateTime achievedAt})>{};

    for (final set in await _qualifyingRepSets(dbInstance)) {
      final current = best[set.name];
      if (current == null || set.load > current.load) {
        best[set.name] = set;
      } else if (set.load == current.load &&
          set.achievedAt.isAfter(current.achievedAt)) {
        best[set.name] = (
          name: current.name,
          load: current.load,
          reps: current.reps,
          achievedAt: set.achievedAt,
        );
      }
    }

    return best.values.toList();
  }

  /// The best set per exercise, most recently achieved first.
  ///
  /// Each entry contains 'exerciseName' (String), 'weight' (double) and 'reps'
  /// (int). 'weight' is the *effective* load — body weight for a pull-up, body
  /// weight minus the assistance for an assisted dip — which is the only way
  /// records from different exercises can share one ranking.
  Future<List<Map<String, dynamic>>> getRecentGlobalPRs({int limit = 3}) async {
    final stopwatch = Stopwatch()..start();
    final dbInstance = await database;

    final best = await _bestRepSetPerExercise(dbInstance);
    best.sort((a, b) => b.achievedAt.compareTo(a.achievedAt));

    final result = best
        .take(limit)
        .map(
          (e) => {
            'exerciseName': e.name,
            'weight': e.load,
            'reps': e.reps,
            'achievedAt': e.achievedAt,
          },
        )
        .toList();
    PerfDebugTimer.logDuration(
      area: 'db',
      label: 'getRecentGlobalPRs',
      elapsed: stopwatch.elapsed,
      fields: {'exercises': best.length, 'resultRows': result.length},
    );
    return result;
  }

  /// Weekly tonnage (kg) for the last [weeksBack] weeks.
  /// Each entry: {weekStart: DateTime, weekLabel: String, tonnage: double, setCount: int}
  /// Lifetime completed workout totals, using the same load rules as volume charts.
  Future<
    ({
      int workouts,
      int recentWorkouts,
      int sets,
      int seconds,
      double volume,
      DateTime? firstWorkout,
    })
  >
  getOverviewTotals(DateTime now) async {
    final database = await this.database;
    final workouts = await (database.select(
      database.workoutLogs,
    )..where((w) => w.status.equals('completed'))).get();
    final start = DateTime(now.year, now.month, now.day - 29);
    final end = DateTime(now.year, now.month, now.day + 1);
    final rows =
        await (database.select(database.setLogs).join([
              drift.innerJoin(
                database.workoutLogs,
                database.workoutLogs.id.equalsExp(
                  database.setLogs.workoutLogId,
                ),
              ),
              drift.leftOuterJoin(
                database.exercises,
                database.exercises.id.equalsExp(database.setLogs.exerciseId),
              ),
            ])..where(
              database.workoutLogs.status.equals('completed') &
                  database.setLogs.isCompleted.equals(true),
            ))
            .get();
    final bodyweights = await _loadBodyweightHistory(database);
    var volume = 0.0;
    for (final row in rows) {
      final set = row.readTable(database.setLogs);
      final exercise = row.readTableOrNull(database.exercises);
      if (set.setType != 'warmup' &&
          exercise?.categoryName?.toLowerCase() != 'cardio' &&
          (set.reps ?? 0) > 0) {
        volume += _rowTonnage(
          database,
          row,
          bodyweights,
          row.readTable(database.workoutLogs).startTime,
        );
      }
    }
    var seconds = 0;
    for (final workout in workouts) {
      if (workout.endTime != null) {
        final duration = workout.endTime!
            .difference(workout.startTime)
            .inSeconds;
        if (duration > 0) seconds += duration;
      }
    }
    return (
      workouts: workouts.length,
      firstWorkout: workouts.isEmpty
          ? null
          : workouts
                .map((w) => w.startTime)
                .reduce((a, b) => a.isBefore(b) ? a : b),
      recentWorkouts: workouts
          .where(
            (w) => !w.startTime.isBefore(start) && w.startTime.isBefore(end),
          )
          .length,
      sets: rows.length,
      seconds: seconds,
      volume: volume,
    );
  }

  Future<List<Map<String, dynamic>>> getWeeklyVolumeData({
    int weeksBack = 8,
  }) async {
    final stopwatch = Stopwatch()..start();
    final now = DateTime.now();
    final since = now.subtract(Duration(days: weeksBack * 7));
    final dbInstance = await database;

    final query =
        dbInstance.select(dbInstance.setLogs).join([
            drift.innerJoin(
              dbInstance.workoutLogs,
              dbInstance.workoutLogs.id.equalsExp(
                dbInstance.setLogs.workoutLogId,
              ),
            ),
            drift.leftOuterJoin(
              dbInstance.exercises,
              dbInstance.exercises.id.equalsExp(dbInstance.setLogs.exerciseId),
            ),
          ])
          ..where(
            (dbInstance.exercises.categoryName.isNull() |
                    dbInstance.exercises.categoryName.lower().isNotValue(
                      'cardio',
                    )) &
                dbInstance.setLogs.isCompleted.equals(true) &
                dbInstance.setLogs.setType.isNotIn(['warmup']) &
                // A body-weight set has no weight to be greater than zero. Which
                // sets carry load is decided when the tonnage is computed, not by
                // a predicate that cannot see the exercise.
                dbInstance.setLogs.reps.isBiggerThanValue(0) &
                dbInstance.workoutLogs.status.equals('completed') &
                dbInstance.workoutLogs.startTime.isBetweenValues(
                  since,
                  now.add(const Duration(days: 1)),
                ),
          )
          ..orderBy([
            drift.OrderingTerm(expression: dbInstance.workoutLogs.startTime),
          ]);

    final rows = await query.get();

    final Map<String, Map<String, dynamic>> weekMap = {};

    void ensureWeek(DateTime date) {
      final monday = date.subtract(Duration(days: date.weekday - 1));
      final mondayNorm = DateTime(monday.year, monday.month, monday.day);
      final key =
          '${mondayNorm.year}-${mondayNorm.month.toString().padLeft(2, '0')}-${mondayNorm.day.toString().padLeft(2, '0')}';
      weekMap.putIfAbsent(
        key,
        () => {
          'weekStart': mondayNorm,
          'weekLabel': '${mondayNorm.day}.${mondayNorm.month}.',
          'tonnage': 0.0,
          'setCount': 0,
        },
      );
    }

    // Pre-fill all weeks so missing weeks show as 0
    for (int w = 0; w < weeksBack; w++) {
      ensureWeek(now.subtract(Duration(days: w * 7)));
    }

    final bodyweights = await _loadBodyweightHistory(dbInstance);

    for (final r in rows) {
      final logRow = r.readTable(dbInstance.workoutLogs);
      final date = logRow.startTime;
      final monday = date.subtract(Duration(days: date.weekday - 1));
      final mondayNorm = DateTime(monday.year, monday.month, monday.day);
      final key =
          '${mondayNorm.year}-${mondayNorm.month.toString().padLeft(2, '0')}-${mondayNorm.day.toString().padLeft(2, '0')}';

      ensureWeek(date);

      weekMap[key]!['tonnage'] =
          (weekMap[key]!['tonnage'] as double) +
          _rowTonnage(dbInstance, r, bodyweights, date);
      weekMap[key]!['setCount'] = (weekMap[key]!['setCount'] as int) + 1;
    }

    final result = weekMap.values.toList()
      ..sort(
        (a, b) =>
            (a['weekStart'] as DateTime).compareTo(b['weekStart'] as DateTime),
      );
    PerfDebugTimer.logDuration(
      area: 'db',
      label: 'getWeeklyVolumeData',
      elapsed: stopwatch.elapsed,
      fields: {'rows': rows.length, 'weeks': weeksBack},
    );
    return result;
  }

  /// Volume (tonnage) grouped by primary muscle group for the last [daysBack] days.
  /// Returns list sorted descending by tonnage: {muscleGroup: String, tonnage: double}
  Future<List<Map<String, dynamic>>> getVolumeByMuscleGroup({
    int daysBack = 30,
  }) async {
    final now = DateTime.now();
    final since = now.subtract(Duration(days: daysBack));
    final dbInstance = await database;
    final muscleLookup = await _loadExerciseMuscleLookup(dbInstance);

    final query =
        dbInstance.select(dbInstance.setLogs).join([
          drift.innerJoin(
            dbInstance.workoutLogs,
            dbInstance.workoutLogs.id.equalsExp(
              dbInstance.setLogs.workoutLogId,
            ),
          ),
          drift.leftOuterJoin(
            dbInstance.exercises,
            dbInstance.exercises.id.equalsExp(dbInstance.setLogs.exerciseId),
          ),
        ])..where(
          dbInstance.setLogs.isCompleted.equals(true) &
              dbInstance.setLogs.setType.isIn(['normal', 'failure']) &
              // A body-weight set has no weight to be greater than zero. Which
              // sets carry load is decided when the tonnage is computed, not by
              // a predicate that cannot see the exercise.
              dbInstance.setLogs.reps.isBiggerThanValue(0) &
              dbInstance.workoutLogs.status.equals('completed') &
              dbInstance.workoutLogs.startTime.isBetweenValues(
                since,
                now.add(const Duration(days: 1)),
              ),
        );

    final rows = await query.get();
    final bodyweights = await _loadBodyweightHistory(dbInstance);
    final tonnageByMuscle = <String, double>{};

    for (final row in rows) {
      final setRow = row.readTable(dbInstance.setLogs);
      final exRow = row.readTableOrNull(dbInstance.exercises);
      final logRow = row.readTable(dbInstance.workoutLogs);
      final profile = _resolveExerciseMuscleProfile(
        lookup: muscleLookup,
        exerciseRow: exRow,
        exerciseNameSnapshot: setRow.exerciseNameSnapshot,
      );
      if (!WorkoutClassification.countsTowardsMuscleLoad(
        modality: exRow?.modality,
        setType: setRow.setType,
        categoryName: exRow?.categoryName,
        exerciseNameSnapshot: setRow.exerciseNameSnapshot,
        reps: setRow.reps ?? 0,
        durationSeconds: setRow.durationSeconds ?? 0,
      )) {
        continue;
      }

      final tonnage = _rowTonnage(
        dbInstance,
        row,
        bodyweights,
        logRow.startTime,
      );
      final muscles = profile?.primary ?? const <String>[];

      if (muscles.isEmpty) {
        tonnageByMuscle['Other'] = (tonnageByMuscle['Other'] ?? 0.0) + tonnage;
        continue;
      }

      for (final muscle in muscles) {
        tonnageByMuscle[muscle] = (tonnageByMuscle[muscle] ?? 0.0) + tonnage;
      }
    }

    return tonnageByMuscle.entries
        .map((entry) => {'muscleGroup': entry.key, 'tonnage': entry.value})
        .toList()
      ..sort(
        (a, b) => (b['tonnage'] as double).compareTo(a['tonnage'] as double),
      );
  }

  /// Descriptive working-set coverage for primary muscle groups and movement
  /// patterns. A coverage set is completed normal or failure strength work.
  Future<Map<String, dynamic>> getMuscleGroupAnalytics({
    int daysBack = 30,
    int weeksBack = 8,
    DateTime? startAt,
    DateTime? endAt,
  }) async {
    final stopwatch = Stopwatch()..start();
    final now = endAt ?? DateTime.now();
    final since = startAt ?? now.subtract(Duration(days: daysBack));
    final dbInstance = await database;
    final muscleLookup = await _loadExerciseMuscleLookup(dbInstance);

    final query =
        dbInstance.select(dbInstance.setLogs).join([
          drift.innerJoin(
            dbInstance.workoutLogs,
            dbInstance.workoutLogs.id.equalsExp(
              dbInstance.setLogs.workoutLogId,
            ),
          ),
          drift.leftOuterJoin(
            dbInstance.exercises,
            dbInstance.exercises.id.equalsExp(dbInstance.setLogs.exerciseId),
          ),
        ])..where(
          dbInstance.setLogs.isCompleted.equals(true) &
              dbInstance.setLogs.setType.isIn(['normal', 'failure']) &
              // Was `weight > 0 AND reps > 0`. That held only as long as every
              // exercise was logged with weight and reps; once tracking_type
              // drives the mask, 253 bodyweight exercises have no weight field
              // and 154 have no reps field, and this predicate would delete
              // every pull-up and every plank from the muscle statistics without
              // a trace. What makes a set count is now the exercise's modality,
              // checked below — this only asks whether anything was performed.
              (dbInstance.setLogs.reps.isBiggerThanValue(0) |
                  dbInstance.setLogs.durationSeconds.isBiggerThanValue(0)) &
              dbInstance.workoutLogs.status.equals('completed') &
              dbInstance.workoutLogs.startTime.isBetweenValues(
                since,
                endAt ?? now.add(const Duration(days: 1)),
              ),
        );

    final rows = await query.get();

    // Map QueryRows to simple data objects for Isolate transfer
    final rawData = rows
        .map((row) {
          final logRow = row.readTable(dbInstance.workoutLogs);
          final setRow = row.readTable(dbInstance.setLogs);
          final exRow = row.readTableOrNull(dbInstance.exercises);
          final profile = _resolveExerciseMuscleProfile(
            lookup: muscleLookup,
            exerciseRow: exRow,
            exerciseNameSnapshot: setRow.exerciseNameSnapshot,
          );
          return MuscleContributionRawData(
            startTime: logRow.startTime,
            // Already resolved to tracked groups by _loadExerciseMuscleLookup, so
            // the isolate does not need the catalog vocabulary shipped to it.
            musclesPrimary: jsonEncode(profile?.primary ?? const <String>[]),
            movementPattern: profile?.movementPattern ?? exRow?.movementPattern,
            modality: exRow?.modality,
            categoryName: exRow?.categoryName,
            setType: setRow.setType,
            exerciseNameSnapshot: setRow.exerciseNameSnapshot,
            reps: setRow.reps ?? 0,
            durationSeconds: setRow.durationSeconds ?? 0,
          );
        })
        .toList(growable: false);

    final result = await compute(
      _processMuscleGroupAnalyticsInBackground,
      MuscleAnalyticsBackgroundTaskParams(
        rows: rawData,
        daysBack: daysBack,
        weeksBack: weeksBack,
        now: now,
      ),
    );

    PerfDebugTimer.logDuration(
      area: 'db',
      label: 'getMuscleGroupAnalytics',
      elapsed: stopwatch.elapsed,
      fields: {'rows': rows.length, 'range': '${daysBack}d'},
    );
    return result;
  }

  static Map<String, dynamic> _processMuscleGroupAnalyticsInBackground(
    MuscleAnalyticsBackgroundTaskParams params,
  ) {
    final muscleContributions = <Map<String, dynamic>>[];
    final movementPatternSets = <String, double>{};

    for (final row in params.rows) {
      // Volume had no such filter at all until now. With v2 that stops being
      // survivable: every one of the 122 stretch and mobility exercises now
      // carries a muscle annotation, and 120 of them wear a body region as
      // their category_name, so the old cardio heuristic never saw one.
      if (!WorkoutClassification.countsTowardsMuscleLoad(
        modality: row.modality,
        setType: row.setType,
        categoryName: row.categoryName,
        exerciseNameSnapshot: row.exerciseNameSnapshot,
        reps: row.reps,
        durationSeconds: row.durationSeconds,
      )) {
        continue;
      }

      final primary = <String>{
        ...WorkoutLocalDataSource._parseMuscleList(row.musclesPrimary)
            .map((m) => m.trim())
            .where((m) => m.isNotEmpty),
      };
      for (final group in primary) {
        muscleContributions.add({
          'day': row.startTime,
          'muscleGroup': group,
          'equivalentSets': 1.0,
        });
      }

      final pattern = (row.movementPattern ?? '').trim();
      if (pattern.isNotEmpty) {
        movementPatternSets[pattern] =
            (movementPatternSets[pattern] ?? 0) + 1.0;
      }
    } // end for (final row in params.rows)

    final result = MuscleAnalyticsUtils.buildSummary(
      contributions: muscleContributions,
      daysBack: params.daysBack,
      weeksBack: params.weeksBack,
      now: params.now,
    );
    final movementPatterns =
        movementPatternSets.entries
            .map(
              (entry) => <String, dynamic>{
                'movementPattern': entry.key,
                'setCount': entry.value,
              },
            )
            .toList()
          ..sort(
            (a, b) => ((b['setCount'] as num).toDouble()).compareTo(
              (a['setCount'] as num).toDouble(),
            ),
          );
    return {...result, 'movementPatterns': movementPatterns};
  }

  /// Recovery analytics based on the v2 residual training-load model.
  Future<Map<String, dynamic>> getRecoveryAnalytics({
    int lookbackDays = RecoveryDomainService.recoveryLookbackDays,
    DateTime? asOf,
  }) async {
    final stopwatch = Stopwatch()..start();
    final now = asOf ?? DateTime.now();
    final since = now.subtract(Duration(days: lookbackDays));
    final upperBound = asOf ?? now.add(const Duration(days: 1));
    final dbInstance = await database;
    final muscleLookup = await _loadExerciseMuscleLookup(dbInstance);

    final query =
        dbInstance.select(dbInstance.setLogs).join([
          drift.innerJoin(
            dbInstance.workoutLogs,
            dbInstance.workoutLogs.id.equalsExp(
              dbInstance.setLogs.workoutLogId,
            ),
          ),
          drift.leftOuterJoin(
            dbInstance.exercises,
            dbInstance.exercises.id.equalsExp(dbInstance.setLogs.exerciseId),
          ),
        ])..where(
          dbInstance.setLogs.isCompleted.equals(true) &
              dbInstance.setLogs.setType.isNotIn(['warmup']) &
              // Same reasoning as the volume query: a plank is a set.
              (dbInstance.setLogs.reps.isBiggerThanValue(0) |
                  dbInstance.setLogs.durationSeconds.isBiggerThanValue(0)) &
              dbInstance.workoutLogs.status.equals('completed') &
              dbInstance.workoutLogs.startTime.isBetweenValues(
                since,
                upperBound,
              ),
        );

    final rows = await query.get();
    final inputs = <RecoverySetLoadInput>[];

    for (final row in rows) {
      final logRow = row.readTable(dbInstance.workoutLogs);
      final setRow = row.readTable(dbInstance.setLogs);
      final exRow = row.readTableOrNull(dbInstance.exercises);
      final profile = _resolveExerciseMuscleProfile(
        lookup: muscleLookup,
        exerciseRow: exRow,
        exerciseNameSnapshot: setRow.exerciseNameSnapshot,
      );

      if (!WorkoutLocalDataSource._isRecoveryStrengthWorkSet(
        setRow: setRow,
        exerciseRow: exRow,
      )) {
        continue;
      }

      final primary = profile == null ? <String>{} : profile.primary.toSet();
      final secondary = profile == null ? <String>{} : profile.secondary.toSet()
        ..removeAll(primary);
      final completedAt = logRow.endTime ?? logRow.startTime;

      for (final group in primary) {
        inputs.add(
          RecoverySetLoadInput(
            workoutLogId: logRow.id,
            completedAt: completedAt,
            muscleGroup: group,
            role: RecoveryMuscleRole.primary,
            catalogContribution: profile?.contributionFor(group),
            movementPattern: profile?.movementPattern ?? exRow?.movementPattern,
            reps: setRow.reps ?? 0,
            durationSeconds: setRow.durationSeconds ?? 0,
            rir: setRow.rir,
            rpe: setRow.rpe?.toDouble(),
            setType: setRow.setType,
          ),
        );
      }

      for (final group in secondary) {
        inputs.add(
          RecoverySetLoadInput(
            workoutLogId: logRow.id,
            completedAt: completedAt,
            muscleGroup: group,
            role: RecoveryMuscleRole.secondary,
            catalogContribution: profile?.contributionFor(group),
            movementPattern: profile?.movementPattern ?? exRow?.movementPattern,
            reps: setRow.reps ?? 0,
            durationSeconds: setRow.durationSeconds ?? 0,
            rir: setRow.rir,
            rpe: setRow.rpe?.toDouble(),
            setType: setRow.setType,
          ),
        );
      }
    }

    final analysis = const RecoveryLoadEngine().analyze(
      inputs: inputs,
      now: now,
    );
    final result = analysis.toMap();
    PerfDebugTimer.logDuration(
      area: 'db',
      label: 'getRecoveryAnalytics',
      elapsed: stopwatch.elapsed,
      fields: {
        'rows': rows.length,
        'muscles': analysis.muscles.length,
        'range': '${lookbackDays}d',
      },
    );
    return result;
  }

  /// Top [limit] exercises by tonnage for the last [daysBack] days.
  Future<List<Map<String, dynamic>>> getTopExercisesByVolume({
    int daysBack = 30,
    int limit = 5,
  }) async {
    final now = DateTime.now();
    final since = now.subtract(Duration(days: daysBack));
    final dbInstance = await database;

    final query =
        dbInstance.select(dbInstance.setLogs).join([
          drift.innerJoin(
            dbInstance.workoutLogs,
            dbInstance.workoutLogs.id.equalsExp(
              dbInstance.setLogs.workoutLogId,
            ),
          ),
          // Joined only so the tonnage can tell a pull-up from a curl.
          drift.leftOuterJoin(
            dbInstance.exercises,
            dbInstance.exercises.id.equalsExp(dbInstance.setLogs.exerciseId),
          ),
        ])..where(
          dbInstance.setLogs.isCompleted.equals(true) &
              dbInstance.setLogs.setType.isNotIn(['warmup']) &
              // A body-weight set has no weight to be greater than zero. Which
              // sets carry load is decided when the tonnage is computed, not by
              // a predicate that cannot see the exercise.
              dbInstance.setLogs.reps.isBiggerThanValue(0) &
              dbInstance.workoutLogs.status.equals('completed') &
              dbInstance.workoutLogs.startTime.isBetweenValues(
                since,
                now.add(const Duration(days: 1)),
              ),
        );

    final rows = await query.get();
    final bodyweights = await _loadBodyweightHistory(dbInstance);
    final Map<String, double> exVolume = {};

    for (final r in rows) {
      final setRow = r.readTable(dbInstance.setLogs);
      final logRow = r.readTable(dbInstance.workoutLogs);
      final name = setRow.exerciseNameSnapshot ?? 'Unknown';
      exVolume[name] =
          (exVolume[name] ?? 0.0) +
          _rowTonnage(dbInstance, r, bodyweights, logRow.startTime);
    }

    return (exVolume.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value)))
        .take(limit)
        .map((e) => {'exerciseName': e.key, 'tonnage': e.value})
        .toList();
  }

  /// Workouts logged per week for the last [weeksBack] weeks.
  Future<int> getRecentCompletedWorkoutCount({required int days}) async {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day - days + 1);
    final end = DateTime(now.year, now.month, now.day + 1);
    final database = await this.database;
    final rows =
        await (database.select(database.workoutLogs)..where(
              (w) =>
                  w.status.equals('completed') &
                  w.startTime.isBiggerOrEqualValue(start) &
                  w.startTime.isSmallerThanValue(end),
            ))
            .get();
    return rows.length;
  }

  Future<List<Map<String, dynamic>>> getWorkoutsPerWeek({
    int weeksBack = 12,
  }) async {
    final stopwatch = Stopwatch()..start();
    final now = DateTime.now();
    final since = now.subtract(Duration(days: weeksBack * 7));
    final dbInstance = await database;

    final rows =
        await (dbInstance.select(dbInstance.workoutLogs)
              ..where(
                (tbl) =>
                    tbl.status.equals('completed') &
                    tbl.startTime.isBetweenValues(
                      since,
                      now.add(const Duration(days: 1)),
                    ),
              )
              ..orderBy([(t) => drift.OrderingTerm(expression: t.startTime)]))
            .get();

    final Map<String, Map<String, dynamic>> weekMap = {};

    // Pre-fill all weeks
    for (int w = weeksBack - 1; w >= 0; w--) {
      final day = now.subtract(Duration(days: w * 7));
      final monday = day.subtract(Duration(days: day.weekday - 1));
      final mondayNorm = DateTime(monday.year, monday.month, monday.day);
      final key =
          '${mondayNorm.year}-${mondayNorm.month.toString().padLeft(2, '0')}-${mondayNorm.day.toString().padLeft(2, '0')}';
      weekMap[key] = {
        'weekStart': mondayNorm,
        'weekLabel': '${mondayNorm.day}.${mondayNorm.month}.',
        'count': 0,
      };
    }

    for (final row in rows) {
      final date = row.startTime;
      final monday = date.subtract(Duration(days: date.weekday - 1));
      final mondayNorm = DateTime(monday.year, monday.month, monday.day);
      final key =
          '${mondayNorm.year}-${mondayNorm.month.toString().padLeft(2, '0')}-${mondayNorm.day.toString().padLeft(2, '0')}';
      if (weekMap.containsKey(key)) {
        weekMap[key]!['count'] = (weekMap[key]!['count'] as int) + 1;
      }
    }

    final result = weekMap.values.toList()
      ..sort(
        (a, b) =>
            (a['weekStart'] as DateTime).compareTo(b['weekStart'] as DateTime),
      );
    PerfDebugTimer.logDuration(
      area: 'db',
      label: 'getWorkoutsPerWeek',
      elapsed: stopwatch.elapsed,
      fields: {'rows': rows.length, 'weeks': weeksBack},
    );
    return result;
  }

  /// Returns per-week consistency metrics for the last [weeksBack] weeks.
  Future<List<Map<String, dynamic>>> getWeeklyConsistencyMetrics({
    int weeksBack = 12,
    DateTime? untilDate,
  }) async {
    final stopwatch = Stopwatch()..start();
    final effectiveUntil = untilDate ?? DateTime.now();
    final since = effectiveUntil.subtract(Duration(days: weeksBack * 7));
    final dbInstance = await database;

    final weekMap = <String, Map<String, dynamic>>{};

    void ensureWeek(DateTime date) {
      final monday = date.subtract(Duration(days: date.weekday - 1));
      final mondayNorm = DateTime(monday.year, monday.month, monday.day);
      final key =
          '${mondayNorm.year}-${mondayNorm.month.toString().padLeft(2, '0')}-${mondayNorm.day.toString().padLeft(2, '0')}';
      weekMap.putIfAbsent(
        key,
        () => {
          'weekStart': mondayNorm,
          'weekLabel': '${mondayNorm.day}.${mondayNorm.month}.',
          'count': 0,
          'durationMinutes': 0.0,
          'tonnage': 0.0,
        },
      );
    }

    for (int w = weeksBack - 1; w >= 0; w--) {
      ensureWeek(effectiveUntil.subtract(Duration(days: w * 7)));
    }

    final workoutRows =
        await (dbInstance.select(dbInstance.workoutLogs)
              ..where(
                (tbl) =>
                    tbl.status.equals('completed') &
                    tbl.startTime.isBetweenValues(
                      since,
                      effectiveUntil.add(const Duration(days: 1)),
                    ),
              )
              ..orderBy([(t) => drift.OrderingTerm(expression: t.startTime)]))
            .get();

    for (final row in workoutRows) {
      final start = row.startTime;
      ensureWeek(start);

      final monday = start.subtract(Duration(days: start.weekday - 1));
      final mondayNorm = DateTime(monday.year, monday.month, monday.day);
      final key =
          '${mondayNorm.year}-${mondayNorm.month.toString().padLeft(2, '0')}-${mondayNorm.day.toString().padLeft(2, '0')}';

      final durationMinutes = row.endTime == null
          ? 0.0
          : row.endTime!
                    .difference(start)
                    .inSeconds
                    .clamp(0, 24 * 60 * 60)
                    .toDouble() /
                60.0;

      weekMap[key]!['count'] = (weekMap[key]!['count'] as int) + 1;
      weekMap[key]!['durationMinutes'] =
          (weekMap[key]!['durationMinutes'] as double) + durationMinutes;
    }

    final tonnageRows =
        await (dbInstance.select(dbInstance.setLogs).join([
              drift.innerJoin(
                dbInstance.workoutLogs,
                dbInstance.workoutLogs.id.equalsExp(
                  dbInstance.setLogs.workoutLogId,
                ),
              ),
              // Joined only so the tonnage can tell a pull-up from a curl.
              drift.leftOuterJoin(
                dbInstance.exercises,
                dbInstance.exercises.id.equalsExp(
                  dbInstance.setLogs.exerciseId,
                ),
              ),
            ])..where(
              dbInstance.setLogs.isCompleted.equals(true) &
                  dbInstance.setLogs.setType.isNotIn(['warmup']) &
                  // A body-weight set has no weight to be greater than zero.
                  dbInstance.setLogs.reps.isBiggerThanValue(0) &
                  dbInstance.workoutLogs.status.equals('completed') &
                  dbInstance.workoutLogs.startTime.isBetweenValues(
                    since,
                    effectiveUntil.add(const Duration(days: 1)),
                  ),
            ))
            .get();

    final bodyweights = await _loadBodyweightHistory(dbInstance);

    for (final row in tonnageRows) {
      final logRow = row.readTable(dbInstance.workoutLogs);
      final start = logRow.startTime;
      ensureWeek(start);

      final monday = start.subtract(Duration(days: start.weekday - 1));
      final mondayNorm = DateTime(monday.year, monday.month, monday.day);
      final key =
          '${mondayNorm.year}-${mondayNorm.month.toString().padLeft(2, '0')}-${mondayNorm.day.toString().padLeft(2, '0')}';

      // This was the last hand-rolled `weight * reps` in the file, and it made
      // the consistency tracker disagree with the volume chart about the same
      // week of pull-ups.
      final tonnage = _rowTonnage(dbInstance, row, bodyweights, start);
      weekMap[key]!['tonnage'] = (weekMap[key]!['tonnage'] as double) + tonnage;
    }

    final result = weekMap.values.toList()
      ..sort(
        (a, b) =>
            (a['weekStart'] as DateTime).compareTo(b['weekStart'] as DateTime),
      );
    PerfDebugTimer.logDuration(
      area: 'db',
      label: 'getWeeklyConsistencyMetrics',
      elapsed: stopwatch.elapsed,
      fields: {
        'workoutRows': workoutRows.length,
        'setRows': tonnageRows.length,
        'weeks': weeksBack,
      },
    );
    return result;
  }

  /// Returns key training stats.
  Future<Map<String, dynamic>> getTrainingStats() async {
    final stopwatch = Stopwatch()..start();
    final now = DateTime.now();
    final dbInstance = await database;

    final allLogs =
        await (dbInstance.select(dbInstance.workoutLogs)
              ..where((tbl) => tbl.status.equals('completed'))
              ..orderBy([
                (t) => drift.OrderingTerm(
                  expression: t.startTime,
                  mode: drift.OrderingMode.desc,
                ),
              ]))
            .get();

    final totalWorkouts = allLogs.length;

    final thisMonday = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: now.weekday - 1));
    final thisWeekCount = allLogs
        .where(
          (r) =>
              !r.startTime.isBefore(thisMonday) &&
              r.startTime.isBefore(thisMonday.add(const Duration(days: 7))),
        )
        .length;

    final fourWeeksAgo = now.subtract(const Duration(days: 28));
    final last4Count = allLogs
        .where((r) => r.startTime.isAfter(fourWeeksAgo))
        .length;
    final avgPerWeek = last4Count / 4.0;

    // Current weekly streak
    int streakWeeks = 0;
    for (int w = 0; w < 52; w++) {
      final weekStart = thisMonday.subtract(Duration(days: w * 7));
      final weekEnd = weekStart.add(const Duration(days: 7));
      final hasWorkout = allLogs.any(
        (r) =>
            !r.startTime.isBefore(weekStart) && r.startTime.isBefore(weekEnd),
      );
      if (hasWorkout) {
        streakWeeks++;
      } else {
        break;
      }
    }

    final result = {
      'totalWorkouts': totalWorkouts,
      'thisWeekCount': thisWeekCount,
      'avgPerWeek': avgPerWeek,
      'streakWeeks': streakWeeks,
    };
    PerfDebugTimer.logDuration(
      area: 'db',
      label: 'getTrainingStats',
      elapsed: stopwatch.elapsed,
      fields: {'rows': allLogs.length},
    );
    return result;
  }

  /// Returns the set of dates that had completed workouts.
  Future<Set<DateTime>> getWorkoutDatesSet({int daysBack = 91}) async {
    final now = DateTime.now();
    final since = now.subtract(Duration(days: daysBack));
    final dbInstance = await database;

    final rows =
        await (dbInstance.select(dbInstance.workoutLogs)..where(
              (tbl) =>
                  tbl.status.equals('completed') &
                  tbl.startTime.isBetweenValues(
                    since,
                    now.add(const Duration(days: 1)),
                  ),
            ))
            .get();

    return rows.map((r) {
      final d = r.startTime;
      return DateTime(d.year, d.month, d.day);
    }).toSet();
  }

  /// Returns workout counts per day.
  Future<Map<DateTime, int>> getWorkoutDayCounts({int daysBack = 120}) async {
    final now = DateTime.now();
    final since = now.subtract(Duration(days: daysBack));
    final dbInstance = await database;

    final rows =
        await (dbInstance.select(dbInstance.workoutLogs)..where(
              (tbl) =>
                  tbl.status.equals('completed') &
                  tbl.startTime.isBetweenValues(
                    since,
                    now.add(const Duration(days: 1)),
                  ),
            ))
            .get();

    final Map<DateTime, int> counts = {};
    for (final row in rows) {
      final d = row.startTime;
      final day = DateTime(d.year, d.month, d.day);
      counts[day] = (counts[day] ?? 0) + 1;
    }
    return counts;
  }

  /// The all-time best set for each rep bracket, across all exercises.
  ///
  /// Ranked on effective load, so a set of weighted dips can win a bracket and
  /// a set on the assisted pull-up machine cannot win one by being easy.
  Future<Map<String, Map<String, dynamic>?>> getAllTimePRsByRepBracket() async {
    final dbInstance = await database;

    String bracket(int reps) {
      if (reps == 1) return '1 RM';
      if (reps <= 3) return '2\u20133 RM';
      if (reps <= 6) return '4\u20136 RM';
      if (reps <= 10) return '7\u201310 RM';
      if (reps <= 15) return '11\u201315 RM';
      return '15+ RM';
    }

    final result = <String, Map<String, dynamic>?>{
      '1 RM': null,
      '2\u20133 RM': null,
      '4\u20136 RM': null,
      '7\u201310 RM': null,
      '11\u201315 RM': null,
      '15+ RM': null,
    };

    for (final set in await _qualifyingRepSets(dbInstance)) {
      final b = bracket(set.reps);
      final current = result[b];
      if (current == null || set.load > (current['weight'] as double)) {
        result[b] = {
          'exerciseName': set.name,
          'weight': set.load,
          'reps': set.reps,
        };
      }
    }

    return result;
  }

  /// The best set per exercise, heaviest first.
  ///
  /// 'weight' is the effective load, for the reason given on
  /// [_qualifyingRepSets]: ranking exercises against each other by the number
  /// in the weight column put an assistance machine among the heavy lifts and
  /// left every pull-up out of the list entirely.
  Future<List<Map<String, dynamic>>> getAllTimeGlobalPRs({
    int limit = 10,
  }) async {
    final dbInstance = await database;

    final best = await _bestRepSetPerExercise(dbInstance);
    best.sort((a, b) => b.load.compareTo(a.load));

    return best
        .take(limit)
        .map((e) => {'exerciseName': e.name, 'weight': e.load, 'reps': e.reps})
        .toList();
  }

  /// Monthly volume buckets for the last [monthsBack] months.
  Future<List<Map<String, dynamic>>> getMonthlyVolumeData({
    int monthsBack = 6,
  }) async {
    final now = DateTime.now();
    final firstOfThisMonth = DateTime(now.year, now.month, 1);
    final since = DateTime(
      firstOfThisMonth.year,
      firstOfThisMonth.month - (monthsBack - 1),
      1,
    );
    final dbInstance = await database;

    final query =
        dbInstance.select(dbInstance.setLogs).join([
            drift.innerJoin(
              dbInstance.workoutLogs,
              dbInstance.workoutLogs.id.equalsExp(
                dbInstance.setLogs.workoutLogId,
              ),
            ),
            drift.leftOuterJoin(
              dbInstance.exercises,
              dbInstance.exercises.id.equalsExp(dbInstance.setLogs.exerciseId),
            ),
          ])
          ..where(
            (dbInstance.exercises.categoryName.isNull() |
                    dbInstance.exercises.categoryName.lower().isNotValue(
                      'cardio',
                    )) &
                dbInstance.setLogs.isCompleted.equals(true) &
                dbInstance.setLogs.setType.isNotIn(['warmup']) &
                // A body-weight set has no weight to be greater than zero. Which
                // sets carry load is decided when the tonnage is computed, not by
                // a predicate that cannot see the exercise.
                dbInstance.setLogs.reps.isBiggerThanValue(0) &
                dbInstance.workoutLogs.status.equals('completed') &
                dbInstance.workoutLogs.startTime.isBetweenValues(
                  since,
                  now.add(const Duration(days: 1)),
                ),
          )
          ..orderBy([
            drift.OrderingTerm(expression: dbInstance.workoutLogs.startTime),
          ]);

    final rows = await query.get();

    final bodyweights = await _loadBodyweightHistory(dbInstance);
    final Map<String, Map<String, dynamic>> monthMap = {};

    void ensureMonth(DateTime date) {
      final start = DateTime(date.year, date.month, 1);
      final key = '${start.year}-${start.month.toString().padLeft(2, '0')}';
      monthMap.putIfAbsent(
        key,
        () => {
          'monthStart': start,
          'monthLabel': '${start.month}/${start.year.toString().substring(2)}',
          'tonnage': 0.0,
          'setCount': 0,
        },
      );
    }

    for (int i = monthsBack - 1; i >= 0; i--) {
      ensureMonth(
        DateTime(firstOfThisMonth.year, firstOfThisMonth.month - i, 1),
      );
    }

    for (final r in rows) {
      final logRow = r.readTable(dbInstance.workoutLogs);
      final monthStart = DateTime(
        logRow.startTime.year,
        logRow.startTime.month,
        1,
      );
      final key =
          '${monthStart.year}-${monthStart.month.toString().padLeft(2, '0')}';

      ensureMonth(logRow.startTime);

      monthMap[key]!['tonnage'] =
          (monthMap[key]!['tonnage'] as double) +
          _rowTonnage(dbInstance, r, bodyweights, logRow.startTime);
      monthMap[key]!['setCount'] = (monthMap[key]!['setCount'] as int) + 1;
    }

    final result = monthMap.values.toList()
      ..sort(
        (a, b) => (a['monthStart'] as DateTime).compareTo(
          b['monthStart'] as DateTime,
        ),
      );
    return result;
  }

  /// Finds exercises with the strongest PR momentum.
  Future<List<Map<String, dynamic>>> getNotablePrImprovements({
    int daysWindow = 30,
    int limit = 5,
    bool sortByRecentDate = false,
  }) async {
    final stopwatch = Stopwatch()..start();
    final now = DateTime.now();
    final dbInstance = await database;

    DateTime previousStart;
    DateTime recentStart;

    if (daysWindow >= 3650) {
      final earliest =
          await (dbInstance.select(dbInstance.workoutLogs)
                ..where((tbl) => tbl.status.equals('completed'))
                ..orderBy([(t) => drift.OrderingTerm(expression: t.startTime)])
                ..limit(1))
              .getSingleOrNull();

      final t0 = earliest?.startTime ?? now.subtract(const Duration(days: 365));
      final lifetimeDays = now.difference(t0).inDays;
      final halfDays = (lifetimeDays / 2).floor();
      final midpoint = t0.add(Duration(days: halfDays));

      previousStart = t0;
      recentStart = midpoint;
    } else {
      recentStart = now.subtract(Duration(days: daysWindow));
      previousStart = recentStart.subtract(Duration(days: daysWindow));
    }

    final query =
        dbInstance.select(dbInstance.setLogs).join([
          drift.innerJoin(
            dbInstance.workoutLogs,
            dbInstance.workoutLogs.id.equalsExp(
              dbInstance.setLogs.workoutLogId,
            ),
          ),
          drift.leftOuterJoin(
            dbInstance.exercises,
            dbInstance.exercises.id.equalsExp(dbInstance.setLogs.exerciseId),
          ),
        ])..where(
          (dbInstance.exercises.categoryName.isNull() |
                  dbInstance.exercises.categoryName.lower().isNotValue(
                    'cardio',
                  )) &
              dbInstance.setLogs.isCompleted.equals(true) &
              dbInstance.setLogs.setType.isNotIn(['warmup']) &
              // No weight filter: a pull-up carries the user's body weight and a
              // set on an assistance machine carries body weight minus the
              // number entered. Both are resolved below, where the exercise is
              // in hand.
              dbInstance.setLogs.reps.isBiggerThanValue(0) &
              dbInstance.workoutLogs.status.equals('completed') &
              dbInstance.workoutLogs.startTime.isBetweenValues(
                previousStart,
                now.add(const Duration(days: 1)),
              ),
        );

    final rows = await query.get();

    final bodyweights = await _loadBodyweightHistory(dbInstance);

    final Map<String, double> previousBest = {};
    final Map<String, double> recentBest = {};
    final Map<String, DateTime> recentBestAchievedAt = {};

    for (final r in rows) {
      final setRow = r.readTable(dbInstance.setLogs);
      final exRow = r.readTableOrNull(dbInstance.exercises);
      final logRow = r.readTable(dbInstance.workoutLogs);
      final name = (setRow.exerciseNameSnapshot ?? '').trim();
      if (name.isEmpty) continue;

      // This used to run a private Epley formula over the effective load,
      // while the rest of the app estimates with Brzycki through the shared
      // helper. The same set therefore carried one number on the detail screen
      // and a different one in this list, and a 20-rep set — which Brzycki
      // declines to extrapolate from at all — produced an improvement here out
      // of nothing.
      //
      // Null means there is nothing honest to estimate from: a body-weight set
      // from before the user ever recorded a weight, or a rep count outside
      // the range the formula holds for. Those are skipped, not counted as
      // zero.
      final value = estimatedOneRepMaxKg(
        trackingType: exRow?.trackingType,
        loadMode: exRow?.loadMode,
        loggedWeightKg: setRow.weight,
        reps: setRow.reps,
        bodyweightKg: bodyweights.at(logRow.startTime),
      );
      if (value == null || value <= 0) continue;

      final isRecent = !logRow.startTime.isBefore(recentStart);
      if (isRecent) {
        final currentBest = recentBest[name] ?? 0.0;
        final currentBestAt = recentBestAchievedAt[name];
        if (value > currentBest ||
            (value == currentBest &&
                (currentBestAt == null ||
                    logRow.startTime.isAfter(currentBestAt)))) {
          recentBest[name] = value;
          recentBestAchievedAt[name] = logRow.startTime;
        }
      } else {
        if (value > (previousBest[name] ?? 0.0)) previousBest[name] = value;
      }
    }

    final result = <Map<String, dynamic>>[];
    for (final entry in recentBest.entries) {
      final name = entry.key;
      final recent = entry.value;
      final previous = previousBest[name] ?? 0.0;
      if (previous <= 0 || recent <= previous) continue;

      final improvementPct = ((recent - previous) / previous) * 100;
      result.add({
        'exerciseName': name,
        'previousBestE1rm': previous,
        'recentBestE1rm': recent,
        'improvementPct': improvementPct,
        'achievedAt': recentBestAchievedAt[name],
      });
    }

    result.sort(
      sortByRecentDate
          ? (a, b) => (b['achievedAt'] as DateTime).compareTo(
              a['achievedAt'] as DateTime,
            )
          : (a, b) => (b['improvementPct'] as double).compareTo(
              a['improvementPct'] as double,
            ),
    );
    final limited = result.take(limit).toList();
    PerfDebugTimer.logDuration(
      area: 'db',
      label: 'getNotablePrImprovements',
      elapsed: stopwatch.elapsed,
      fields: {
        'rows': rows.length,
        'resultRows': limited.length,
        'range': daysWindow >= 3650 ? 'all-time' : '${daysWindow}d',
      },
    );
    return limited;
  }

  Future<double> getAverageCompletedWorkoutsPerWeek({
    int weeksBack = 4,
    DateTime? now,
  }) async {
    final dbInstance = await database;
    final referenceTime = now ?? DateTime.now();
    final lookbackDays = weeksBack * 7;
    final start = referenceTime.subtract(Duration(days: lookbackDays));

    final countExpr = dbInstance.workoutLogs.id.count();
    final query = dbInstance.selectOnly(dbInstance.workoutLogs)
      ..addColumns([countExpr])
      ..where(dbInstance.workoutLogs.status.equals('completed'))
      ..where(dbInstance.workoutLogs.startTime.isBiggerOrEqualValue(start))
      ..where(
        dbInstance.workoutLogs.startTime.isSmallerOrEqualValue(referenceTime),
      );

    final row = await query.getSingleOrNull();
    final completedCount = row?.read(countExpr) ?? 0;
    if (weeksBack <= 0) return 0;
    return completedCount / weeksBack;
  }

  /// Computes personal records achieved within [start]..[end] across every
  /// supported [ExerciseMetric] record type.
  ///
  /// For each exercise and metric, sets are evaluated chronologically across all
  /// completed workouts up to [end]. A workout inside [start]..[end] registers
  /// a record when it beats the running all-time best established by prior
  /// workouts; the exercise's first workout ever establishes the initial
  /// baseline rather than a PR with no prior reference.
  Future<PeriodPersonalRecordsResult> getPeriodPersonalRecords({
    required DateTime start,
    required DateTime end,
  }) async {
    final stopwatch = Stopwatch()..start();
    final dbInstance = await database;

    final anyWorkoutRow =
        await (dbInstance.select(dbInstance.workoutLogs)
              ..where((tbl) => tbl.status.equals('completed'))
              ..limit(1))
            .getSingleOrNull();
    final hasAnyCompletedWorkouts = anyWorkoutRow != null;
    if (!hasAnyCompletedWorkouts) {
      return PeriodPersonalRecordsResult(
        hasAnyCompletedWorkouts: false,
        recordsByMetric: {
          for (final metric in ExerciseMetric.values) metric: const [],
        },
      );
    }

    final query =
        dbInstance.select(dbInstance.setLogs).join([
            drift.innerJoin(
              dbInstance.workoutLogs,
              dbInstance.workoutLogs.id.equalsExp(
                dbInstance.setLogs.workoutLogId,
              ),
            ),
            drift.leftOuterJoin(
              dbInstance.exercises,
              dbInstance.exercises.id.equalsExp(dbInstance.setLogs.exerciseId),
            ),
          ])
          ..where(
            dbInstance.setLogs.isCompleted.equals(true) &
                dbInstance.setLogs.setType.isNotIn(['warmup']) &
                dbInstance.workoutLogs.status.equals('completed') &
                dbInstance.workoutLogs.startTime.isSmallerOrEqualValue(end),
          )
          ..orderBy([
            drift.OrderingTerm(expression: dbInstance.workoutLogs.startTime),
            drift.OrderingTerm(expression: dbInstance.workoutLogs.localId),
            drift.OrderingTerm(expression: dbInstance.setLogs.logOrder),
            drift.OrderingTerm(expression: dbInstance.setLogs.localId),
          ]);

    final rows = await query.get();
    final bodyweights = await _loadBodyweightHistory(dbInstance);

    // Group sets per (workoutKey, exerciseKey) preserving chronological workout order.
    final workoutOrder = <String>[];
    final workoutsById =
        <
          String,
          ({
            DateTime startTime,
            Map<String, _PeriodExerciseWorkoutRollup> exercises,
          })
        >{};
    final latestNames = <String, String>{};
    final latestExerciseIds = <String, String?>{};

    for (final row in rows) {
      final setRow = row.readTable(dbInstance.setLogs);
      final logRow = row.readTable(dbInstance.workoutLogs);
      final exRow = row.readTableOrNull(dbInstance.exercises);

      final rawName = (setRow.exerciseNameSnapshot ?? '').trim();
      if (rawName.isEmpty) continue;

      final exerciseKey = rawName.toLowerCase();
      latestNames[exerciseKey] = rawName;
      if (setRow.exerciseId != null && setRow.exerciseId!.isNotEmpty) {
        latestExerciseIds[exerciseKey] = setRow.exerciseId;
      }

      final workoutKey = logRow.id;
      var workoutEntry = workoutsById[workoutKey];
      if (workoutEntry == null) {
        workoutEntry = (
          startTime: logRow.startTime,
          exercises: <String, _PeriodExerciseWorkoutRollup>{},
        );
        workoutsById[workoutKey] = workoutEntry;
        workoutOrder.add(workoutKey);
      }

      final rollup = workoutEntry.exercises.putIfAbsent(
        exerciseKey,
        _PeriodExerciseWorkoutRollup.new,
      );

      final isCardio = (exRow?.categoryName ?? '').toLowerCase() == 'cardio';
      final shape = _PrShape.of(exRow?.trackingType, isCardio);
      final reps = setRow.reps ?? 0;
      final weight = setRow.weight ?? 0.0;
      final distance = setRow.distance ?? 0.0;
      final duration = setRow.durationSeconds ?? 0;
      final bw = bodyweights.at(logRow.startTime);

      if (shape == _PrShape.reps && reps > 0) {
        final effectiveLoad = effectiveSetLoadKg(
          trackingType: exRow?.trackingType,
          loadMode: exRow?.loadMode,
          loggedWeightKg: setRow.weight,
          bodyweightKg: bw,
        );

        final e1rm = estimatedOneRepMaxKg(
          trackingType: exRow?.trackingType,
          loadMode: exRow?.loadMode,
          loggedWeightKg: setRow.weight,
          reps: reps,
          bodyweightKg: bw,
        );
        if (e1rm != null && e1rm > 0) {
          rollup.considerHigher(
            ExerciseMetric.est1rm,
            _PeriodMetricCandidate(
              value: e1rm,
              achievedAt: logRow.startTime,
              weightKg: effectiveLoad,
              reps: reps,
            ),
          );
        }

        final volume = setTonnageKg(
          trackingType: exRow?.trackingType,
          loadMode: exRow?.loadMode,
          loggedWeightKg: setRow.weight,
          reps: reps,
          bodyweightKg: bw,
        );
        if (volume > 0) {
          rollup.considerHigher(
            ExerciseMetric.volume,
            _PeriodMetricCandidate(
              value: volume,
              achievedAt: logRow.startTime,
              weightKg: effectiveLoad,
              reps: reps,
            ),
          );
        }
      }

      final supportsMaxWeight =
          (shape == _PrShape.reps || exRow?.trackingType == 'time_weight') &&
          exRow?.loadMode != 'assisted' &&
          weight > 0;
      if (supportsMaxWeight) {
        rollup.considerMaxWeight(
          _PeriodMetricCandidate(
            value: weight,
            achievedAt: logRow.startTime,
            weightKg: weight,
            reps: reps > 0 ? reps : null,
            durationSeconds: duration > 0 ? duration : null,
          ),
        );
      }

      if (shape == _PrShape.distance && distance > 0) {
        rollup.considerHigher(
          ExerciseMetric.distance,
          _PeriodMetricCandidate(
            value: distance,
            achievedAt: logRow.startTime,
            distanceKm: distance,
            durationSeconds: duration > 0 ? duration : null,
          ),
        );
      }

      if ((shape == _PrShape.distance || shape == _PrShape.duration) &&
          duration > 0) {
        rollup.considerHigher(
          ExerciseMetric.duration,
          _PeriodMetricCandidate(
            value: duration.toDouble(),
            achievedAt: logRow.startTime,
            distanceKm: distance > 0 ? distance : null,
            durationSeconds: duration,
          ),
        );
      }

      if (shape == _PrShape.distance && distance > 0 && duration > 0) {
        final paceSecPerKm = duration / distance;
        rollup.considerPace(
          _PeriodMetricCandidate(
            value: paceSecPerKm,
            achievedAt: logRow.startTime,
            distanceKm: distance,
            durationSeconds: duration,
          ),
        );
      }
    }

    final states = <ExerciseMetric, Map<String, _PeriodExerciseState>>{
      for (final metric in ExerciseMetric.values) metric: {},
    };

    for (final workoutKey in workoutOrder) {
      final workout = workoutsById[workoutKey]!;
      final inRange = !workout.startTime.isBefore(start);

      for (final entry in workout.exercises.entries) {
        final exerciseKey = entry.key;
        final rollup = entry.value;

        for (final metricEntry in rollup.bestByMetric.entries) {
          final metric = metricEntry.key;
          final candidate = metricEntry.value;
          final state = states[metric]!.putIfAbsent(
            exerciseKey,
            _PeriodExerciseState.new,
          );
          final lowerIsBetter = metric == ExerciseMetric.pace;
          final isBetter = state.runningBest == null
              ? true
              : (lowerIsBetter
                    ? candidate.value < state.runningBest!
                    : candidate.value > state.runningBest!);

          if (!inRange) {
            if (isBetter) {
              state.runningBest = candidate.value;
            }
          } else {
            if (state.runningBest == null) {
              state.runningBest = candidate.value;
              state.baselineBeforeRange = candidate.value;
            } else if (isBetter) {
              state.baselineBeforeRange ??= state.runningBest;
              state.runningBest = candidate.value;
              state.bestPrInRange = candidate;
            }
          }
        }
      }
    }

    final recordsByMetric = <ExerciseMetric, List<PeriodPersonalRecord>>{};
    for (final metric in ExerciseMetric.values) {
      final list = <PeriodPersonalRecord>[];
      final lowerIsBetter = metric == ExerciseMetric.pace;
      for (final entry in states[metric]!.entries) {
        final exerciseKey = entry.key;
        final state = entry.value;
        final best = state.bestPrInRange;
        final baseline = state.baselineBeforeRange;
        if (best == null || baseline == null || baseline <= 0) continue;

        final delta = lowerIsBetter
            ? baseline - best.value
            : best.value - baseline;
        if (delta <= 0) continue;

        final improvementPct = (delta / baseline) * 100.0;
        list.add(
          PeriodPersonalRecord(
            metric: metric,
            exerciseName: latestNames[exerciseKey] ?? exerciseKey,
            exerciseId: latestExerciseIds[exerciseKey],
            previousValue: baseline,
            newValue: best.value,
            deltaValue: delta,
            improvementPct: improvementPct,
            achievedAt: best.achievedAt,
            weightKg: best.weightKg,
            reps: best.reps,
            distanceKm: best.distanceKm,
            durationSeconds: best.durationSeconds,
          ),
        );
      }

      list.sort((a, b) {
        final pctCmp = b.improvementPct.compareTo(a.improvementPct);
        if (pctCmp != 0) return pctCmp;
        final dateCmp = b.achievedAt.compareTo(a.achievedAt);
        if (dateCmp != 0) return dateCmp;
        return a.exerciseName.compareTo(b.exerciseName);
      });
      recordsByMetric[metric] = list;
    }

    PerfDebugTimer.logDuration(
      area: 'db',
      label: 'getPeriodPersonalRecords',
      elapsed: stopwatch.elapsed,
      fields: {'rows': rows.length},
    );

    return PeriodPersonalRecordsResult(
      hasAnyCompletedWorkouts: true,
      recordsByMetric: recordsByMetric,
    );
  }
}

class PeriodPersonalRecord {
  final ExerciseMetric metric;
  final String exerciseName;
  final String? exerciseId;
  final double previousValue;
  final double newValue;
  final double deltaValue;
  final double improvementPct;
  final DateTime achievedAt;
  final double? weightKg;
  final int? reps;
  final double? distanceKm;
  final int? durationSeconds;

  const PeriodPersonalRecord({
    required this.metric,
    required this.exerciseName,
    this.exerciseId,
    required this.previousValue,
    required this.newValue,
    required this.deltaValue,
    required this.improvementPct,
    required this.achievedAt,
    this.weightKg,
    this.reps,
    this.distanceKm,
    this.durationSeconds,
  });
}

class PeriodPersonalRecordsResult {
  final bool hasAnyCompletedWorkouts;
  final Map<ExerciseMetric, List<PeriodPersonalRecord>> recordsByMetric;

  const PeriodPersonalRecordsResult({
    required this.hasAnyCompletedWorkouts,
    required this.recordsByMetric,
  });
}

class _PeriodMetricCandidate {
  final double value;
  final DateTime achievedAt;
  final double? weightKg;
  final int? reps;
  final double? distanceKm;
  final int? durationSeconds;

  const _PeriodMetricCandidate({
    required this.value,
    required this.achievedAt,
    this.weightKg,
    this.reps,
    this.distanceKm,
    this.durationSeconds,
  });
}

class _PeriodExerciseWorkoutRollup {
  final Map<ExerciseMetric, _PeriodMetricCandidate> bestByMetric = {};

  void considerHigher(ExerciseMetric metric, _PeriodMetricCandidate candidate) {
    final current = bestByMetric[metric];
    if (current == null || candidate.value > current.value) {
      bestByMetric[metric] = candidate;
    }
  }

  void considerMaxWeight(_PeriodMetricCandidate candidate) {
    final current = bestByMetric[ExerciseMetric.maxWeight];
    if (current == null ||
        candidate.value > current.value ||
        (candidate.value == current.value &&
            (candidate.reps ?? 0) > (current.reps ?? 0))) {
      bestByMetric[ExerciseMetric.maxWeight] = candidate;
    }
  }

  void considerPace(_PeriodMetricCandidate candidate) {
    final current = bestByMetric[ExerciseMetric.pace];
    if (current == null ||
        candidate.value < current.value ||
        (candidate.value == current.value &&
            (candidate.distanceKm ?? 0) > (current.distanceKm ?? 0))) {
      bestByMetric[ExerciseMetric.pace] = candidate;
    }
  }
}

class _PeriodExerciseState {
  double? runningBest;
  double? baselineBeforeRange;
  _PeriodMetricCandidate? bestPrInRange;
}

class _ExerciseMuscleLookup {
  final Map<String, _ExerciseMuscleProfile> byId;
  final Map<String, _ExerciseMuscleProfile> byName;

  const _ExerciseMuscleLookup({required this.byId, required this.byName});
}

class _ExerciseMuscleProfile {
  final List<String> primary;
  final List<String> secondary;
  final String? movementPattern;
  final Map<String, double> muscleContributions;

  const _ExerciseMuscleProfile({
    required this.primary,
    required this.secondary,
    this.movementPattern,
    this.muscleContributions = const {},
  });

  double? contributionFor(String muscleGroup) =>
      muscleContributions[muscleGroup];
}
