part of '../workout_local_data_source.dart';

extension RoutinesQueries on WorkoutLocalDataSource {
  Future<void> initializeProgressionConfig(int id, String data) async {
    final dbInstance = await database;
    await (dbInstance.update(dbInstance.routineExercises)..where(
          (row) => row.localId.equals(id) & row.progressionData.isNull(),
        ))
        .write(
          db.RoutineExercisesCompanion(progressionData: drift.Value(data)),
        );
  }

  Future<void> saveProgressionConfig(
    String key,
    String data, {
    bool equipmentOnly = false,
  }) async {
    final d = await database;
    final incoming = ProgressionConfig.decode(data);
    await d.transaction(() async {
      final rows = await d.select(d.routineExercises).get();
      for (final row in rows) {
        final existing = ProgressionConfig.decode(row.progressionData);
        if (existing.prescriptionKey != key) continue;
        // A review from an older workout must not undo a later policy edit.
        final updated = equipmentOnly
            ? existing.copyWith(
                ladder: incoming.ladder,
                equipmentIdentity: incoming.equipmentIdentity,
                contextNote: incoming.contextNote,
              )
            : existing.copyWith(
                loadMode: incoming.loadMode,
                baselines: {...existing.baselines, ...incoming.baselines},
                events: [
                  ...existing.events,
                  ...incoming.events.where(
                    (e) => e.action != ReviewAction.offered,
                  ),
                ],
              );
        await (d.update(
          d.routineExercises,
        )..where((t) => t.id.equals(row.id))).write(
          db.RoutineExercisesCompanion(
            progressionData: drift.Value(updated.encode()),
          ),
        );
      }
    });
  }

  Future<void> updateProgressionData(int id, String? data) async {
    final dbInstance = await database;
    await (dbInstance.update(
      dbInstance.routineExercises,
    )..where((t) => t.localId.equals(id))).write(
      db.RoutineExercisesCompanion(progressionData: drift.Value(data)),
    );
  }

  RoutineFolder _mapRoutineFolderRow(db.RoutineFolder row) => RoutineFolder(
    id: row.localId,
    uuid: row.id,
    name: row.name,
    orderIndex: row.orderIndex,
    createdAt: row.createdAt,
  );

  int _compareRoutineRows(db.Routine a, db.Routine b) =>
      compareRoutinesInFolder<db.Routine>(
        idOf: (r) => r.localId,
        nameOf: (r) => r.name,
        sortOrderOf: (r) => r.sortOrder,
        lastUsedAtOf: (r) => r.lastUsedAt,
        createdAtOf: (r) => r.createdAt,
        a: a,
        b: b,
      );

  Future<int?> _nextTopSortOrderInFolder(
    db.AppDatabase dbInstance,
    String? folderId,
  ) async {
    final rows =
        await (dbInstance.select(dbInstance.routines)..where(
              (tbl) => folderId == null
                  ? tbl.folderId.isNull()
                  : tbl.folderId.equals(folderId),
            ))
            .get();
    final orders = rows
        .map((r) => r.sortOrder)
        .whereType<int>()
        .toList(growable: false);
    if (orders.isEmpty) return null;
    final minOrder = orders.reduce((a, b) => a < b ? a : b);
    return minOrder - 1;
  }

  Stream<List<RoutineFolder>> watchRoutineFolders() {
    final dbInstance = _dbInstance;
    final query = dbInstance.select(dbInstance.routineFolders)
      ..orderBy([
        (t) => drift.OrderingTerm(expression: t.orderIndex),
        (t) => drift.OrderingTerm(
          expression: t.createdAt,
          mode: drift.OrderingMode.desc,
        ),
        (t) => drift.OrderingTerm(
          expression: t.localId,
          mode: drift.OrderingMode.desc,
        ),
      ]);
    return query.watch().map(
      (rows) => rows.map(_mapRoutineFolderRow).toList(growable: false),
    );
  }

  Future<List<RoutineFolder>> getAllRoutineFolders() async {
    final dbInstance = await database;
    final rows =
        await (dbInstance.select(dbInstance.routineFolders)..orderBy([
              (t) => drift.OrderingTerm(expression: t.orderIndex),
              (t) => drift.OrderingTerm(
                expression: t.createdAt,
                mode: drift.OrderingMode.desc,
              ),
              (t) => drift.OrderingTerm(
                expression: t.localId,
                mode: drift.OrderingMode.desc,
              ),
            ]))
            .get();
    return rows.map(_mapRoutineFolderRow).toList(growable: false);
  }

  Future<RoutineFolder> createRoutineFolder(String name) async {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(name, 'name', 'Folder name must not be empty');
    }

    final dbInstance = await database;
    return dbInstance.transaction(() async {
      final existing = await dbInstance.select(dbInstance.routineFolders).get();
      final normalized = trimmed.toLowerCase();
      if (existing.any((f) => f.name.trim().toLowerCase() == normalized)) {
        throw ArgumentError.value(
          name,
          'name',
          'A folder with this name already exists',
        );
      }

      final minOrderQuery = dbInstance.selectOnly(dbInstance.routineFolders)
        ..addColumns([dbInstance.routineFolders.orderIndex.min()]);
      final minOrderResult = await minOrderQuery.getSingle();
      final minOrder = minOrderResult.read(
        dbInstance.routineFolders.orderIndex.min(),
      );
      final nextOrder = (minOrder ?? 1) - 1;

      final row = await dbInstance
          .into(dbInstance.routineFolders)
          .insertReturning(
            db.RoutineFoldersCompanion(
              name: drift.Value(trimmed),
              orderIndex: drift.Value(nextOrder),
            ),
          );
      return _mapRoutineFolderRow(row);
    });
  }

  Future<void> renameRoutineFolder(String folderUuid, String newName) async {
    final trimmed = newName.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(
        newName,
        'newName',
        'Folder name must not be empty',
      );
    }

    final dbInstance = await database;
    await dbInstance.transaction(() async {
      final existing = await dbInstance.select(dbInstance.routineFolders).get();
      final normalized = trimmed.toLowerCase();
      if (existing.any(
        (f) =>
            f.id != folderUuid && f.name.trim().toLowerCase() == normalized,
      )) {
        throw ArgumentError.value(
          newName,
          'newName',
          'A folder with this name already exists',
        );
      }

      await (dbInstance.update(
        dbInstance.routineFolders,
      )..where((tbl) => tbl.id.equals(folderUuid))).write(
        db.RoutineFoldersCompanion(
          name: drift.Value(trimmed),
          updatedAt: drift.Value(DateTime.now()),
        ),
      );
    });
  }

  Future<void> deleteRoutineFolder(String folderUuid) async {
    final dbInstance = await database;
    await dbInstance.transaction(() async {
      final folderRoutines =
          await (dbInstance.select(dbInstance.routines)
                ..where((tbl) => tbl.folderId.equals(folderUuid)))
              .get();
      folderRoutines.sort(_compareRoutineRows);

      final myRoutines =
          await (dbInstance.select(dbInstance.routines)
                ..where((tbl) => tbl.folderId.isNull()))
              .get();
      final myOrders = myRoutines
          .map((r) => r.sortOrder)
          .whereType<int>()
          .toList(growable: false);
      final hasManualOrderInMyRoutines = myOrders.isNotEmpty;
      final maxOrder = hasManualOrderInMyRoutines
          ? myOrders.reduce((a, b) => a > b ? a : b)
          : -1;

      final now = DateTime.now();
      for (int i = 0; i < folderRoutines.length; i++) {
        final routine = folderRoutines[i];
        await (dbInstance.update(
          dbInstance.routines,
        )..where((tbl) => tbl.localId.equals(routine.localId))).write(
          db.RoutinesCompanion(
            folderId: const drift.Value(null),
            sortOrder: drift.Value(
              hasManualOrderInMyRoutines ? maxOrder + 1 + i : null,
            ),
            updatedAt: drift.Value(now),
          ),
        );
      }

      await (dbInstance.delete(
        dbInstance.routineFolders,
      )..where((tbl) => tbl.id.equals(folderUuid))).go();
    });
  }

  Future<void> moveRoutineToFolder({
    required int routineId,
    required String? targetFolderId,
    required int targetIndex,
  }) async {
    final dbInstance = await database;
    await dbInstance.transaction(() async {
      final moved =
          await (dbInstance.select(dbInstance.routines)
                ..where((tbl) => tbl.localId.equals(routineId)))
              .getSingleOrNull();
      if (moved == null) return;

      final sourceFolderId = moved.folderId;
      final targetRows =
          await (dbInstance.select(dbInstance.routines)..where(
                (tbl) =>
                    (targetFolderId == null
                        ? tbl.folderId.isNull()
                        : tbl.folderId.equals(targetFolderId)) &
                    tbl.localId.equals(routineId).not(),
              ))
              .get();
      targetRows.sort(_compareRoutineRows);

      final clampedIndex = targetIndex.clamp(0, targetRows.length);
      targetRows.insert(clampedIndex, moved);

      final now = DateTime.now();
      for (int i = 0; i < targetRows.length; i++) {
        final row = targetRows[i];
        await (dbInstance.update(
          dbInstance.routines,
        )..where((tbl) => tbl.localId.equals(row.localId))).write(
          db.RoutinesCompanion(
            folderId: drift.Value(targetFolderId),
            sortOrder: drift.Value(i),
            updatedAt: drift.Value(now),
          ),
        );
      }

      if (sourceFolderId != targetFolderId) {
        final sourceRows =
            await (dbInstance.select(dbInstance.routines)..where(
                  (tbl) => sourceFolderId == null
                      ? tbl.folderId.isNull()
                      : tbl.folderId.equals(sourceFolderId),
                ))
                .get();
        if (sourceRows.any((r) => r.sortOrder != null)) {
          sourceRows.sort(_compareRoutineRows);
          for (int i = 0; i < sourceRows.length; i++) {
            await (dbInstance.update(
              dbInstance.routines,
            )..where((tbl) => tbl.localId.equals(sourceRows[i].localId))).write(
              db.RoutinesCompanion(
                sortOrder: drift.Value(i),
                updatedAt: drift.Value(now),
              ),
            );
          }
        }
      }
    });
  }

  Future<List<Routine>> getAllRoutines() async {
    final dbInstance = await database;
    final rows = await (dbInstance.select(
      dbInstance.routines,
    )..orderBy([(t) => drift.OrderingTerm(expression: t.name)])).get();

    return rows
        .map(
          (r) => Routine(
            id: r.localId,
            name: r.name,
            lastUsedAt: r.lastUsedAt,
            createdAt: r.createdAt,
            folderId: r.folderId,
            sortOrder: r.sortOrder,
          ),
        )
        .toList();
  }

  Stream<List<Routine>> watchAllRoutines() {
    final dbInstance = _dbInstance;
    final query = dbInstance.select(dbInstance.routines)
      ..orderBy([(t) => drift.OrderingTerm(expression: t.name)]);
    return query.watch().map((rows) {
      return rows
          .map(
            (r) => Routine(
              id: r.localId,
              name: r.name,
              lastUsedAt: r.lastUsedAt,
              createdAt: r.createdAt,
              folderId: r.folderId,
              sortOrder: r.sortOrder,
            ),
          )
          .toList();
    });
  }

  /// Reactively observes all routines with their associated exercises and exercise translations.
  ///
  /// Uses a single joined query across [routines], [routineExercises], [exercises], and
  /// [exerciseTranslations] to prevent N+1 queries. Automatically triggers on updates to
  /// any of these tables. Results are sorted descending by last used date (with creation date as fallback).
  Stream<List<Routine>> watchAllRoutinesWithDetails() {
    final dbInstance = _dbInstance;
    final query = dbInstance.select(dbInstance.routines).join([
      drift.leftOuterJoin(
        dbInstance.routineExercises,
        dbInstance.routineExercises.routineId.equalsExp(dbInstance.routines.id),
      ),
      drift.leftOuterJoin(
        dbInstance.exercises,
        dbInstance.exercises.id.equalsExp(
          dbInstance.routineExercises.exerciseId,
        ),
      ),
      drift.leftOuterJoin(
        dbInstance.exerciseTranslations,
        dbInstance.exerciseTranslations.exerciseId.equalsExp(
          dbInstance.exercises.id,
        ),
      ),
    ]);

    return query.watch().map((rows) {
      final Map<int, db.Routine> routineRows = {};
      final Map<int, Map<int, db.RoutineExercise>> reByRoutine = {};
      final Map<int, db.Exercise> exerciseRows = {};
      final Map<String, Map<String, ExerciseText>> translationsByExerciseUuid =
          {};

      for (final row in rows) {
        final r = row.readTable(dbInstance.routines);
        routineRows[r.localId] = r;

        final re = row.readTableOrNull(dbInstance.routineExercises);
        if (re != null) {
          reByRoutine.putIfAbsent(r.localId, () => {})[re.localId] = re;
        }

        final ex = row.readTableOrNull(dbInstance.exercises);
        if (ex != null) {
          exerciseRows[ex.localId] = ex;
        }

        final tr = row.readTableOrNull(dbInstance.exerciseTranslations);
        if (tr != null && tr.name.trim().isNotEmpty) {
          translationsByExerciseUuid.putIfAbsent(
            tr.exerciseId,
            () => {},
          )[tr.languageCode] = ExerciseText(
            name: tr.name,
            description: tr.description ?? '',
          );
        }
      }

      final List<Routine> routines = [];

      for (final r in routineRows.values) {
        final reMap = reByRoutine[r.localId] ?? {};
        final sortedReList = reMap.values.toList()
          ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));

        final List<RoutineExercise> domainExercises = [];
        for (final re in sortedReList) {
          final matchingEx = exerciseRows.values
              .where((e) => e.id == re.exerciseId)
              .firstOrNull;

          if (matchingEx != null) {
            final texts = translationsByExerciseUuid[matchingEx.id] ?? {};
            final domainEx = Exercise(
              id: matchingEx.localId,
              uuid: matchingEx.id,
              source: matchingEx.source,
              replacesExerciseId: matchingEx.replacesExerciseId,
              texts: texts,
              categoryName: matchingEx.categoryName ?? 'Other',
              imagePath: matchingEx.imagePath,
              primaryMuscles: WorkoutLocalDataSource._parseMuscleList(
                matchingEx.musclesPrimary,
              ),
              secondaryMuscles: WorkoutLocalDataSource._parseMuscleList(
                matchingEx.musclesSecondary,
              ),
              mechanic: matchingEx.mechanic,
              forceVector: matchingEx.forceVector,
              movementPattern: matchingEx.movementPattern,
              laterality: matchingEx.laterality,
              difficulty: matchingEx.difficulty,
              trackingType: matchingEx.trackingType,
              loadMode: matchingEx.loadMode,
              supportsAddedWeight: matchingEx.supportsAddedWeight,
              primaryEquipment: matchingEx.primaryEquipment,
            );

            domainExercises.add(
              RoutineExercise(
                id: re.localId,
                exercise: domainEx,
                setTemplates: const [],
                pauseSeconds: re.pauseSeconds,
                supersetGroup: re.supersetGroup,
                progressionData: re.progressionData,
                notes: re.notes,
              ),
            );
          }
        }

        routines.add(
          Routine(
            id: r.localId,
            name: r.name,
            exercises: domainExercises,
            lastUsedAt: r.lastUsedAt,
            createdAt: r.createdAt,
            folderId: r.folderId,
            sortOrder: r.sortOrder,
          ),
        );
      }

      routines.sort(compareRoutinesByFolderOrder);

      return routines;
    });
  }

  Future<void> touchRoutineLastUsed(int routineId, [DateTime? time]) async {
    final dbInstance = await database;
    final timestamp = time ?? DateTime.now();
    await (dbInstance.update(dbInstance.routines)
          ..where((tbl) => tbl.localId.equals(routineId)))
        .write(db.RoutinesCompanion(lastUsedAt: drift.Value(timestamp)));
  }

  Future<List<Routine>> getAllRoutinesWithDetails() async {
    final basicRoutines = await getAllRoutines();
    final detailed = <Routine>[];
    for (var r in basicRoutines) {
      if (r.id != null) {
        final d = await getRoutineById(r.id!);
        if (d != null) detailed.add(d);
      }
    }
    return detailed;
  }

  Future<Routine> createRoutine(String name, {String? folderId}) async {
    final dbInstance = await database;
    final now = DateTime.now();
    final sortOrder = await _nextTopSortOrderInFolder(dbInstance, folderId);
    final row = await dbInstance
        .into(dbInstance.routines)
        .insertReturning(
          db.RoutinesCompanion(
            name: drift.Value(name),
            lastUsedAt: drift.Value(now),
            folderId: drift.Value(folderId),
            sortOrder: drift.Value(sortOrder),
          ),
        );
    return Routine(
      id: row.localId,
      name: row.name,
      lastUsedAt: row.lastUsedAt,
      createdAt: row.createdAt,
      folderId: row.folderId,
      sortOrder: row.sortOrder,
    );
  }

  Future<void> updateRoutineName(int routineId, String newName) async {
    final dbInstance = await database;
    await (dbInstance.update(dbInstance.routines)
          ..where((tbl) => tbl.localId.equals(routineId)))
        .write(db.RoutinesCompanion(name: drift.Value(newName)));
  }

  // FIX: Added initialSetCount parameter.
  Future<RoutineExercise?> addExerciseToRoutine(
    int routineId,
    int exerciseId, {
    int initialSetCount = 3,
  }) async {
    final dbInstance = await database;

    // UUIDs holen
    final routineUuid = await _getUuidFromLocalId(
      dbInstance.routines,
      routineId,
    );
    final exerciseUuid = await _getUuidFromLocalId(
      dbInstance.exercises,
      exerciseId,
    );

    if (routineUuid == null || exerciseUuid == null) return null;

    // Determine max order
    final maxOrderQuery = dbInstance.selectOnly(dbInstance.routineExercises)
      ..addColumns([dbInstance.routineExercises.orderIndex.max()])
      ..where(dbInstance.routineExercises.routineId.equals(routineUuid));
    final maxOrderResult = await maxOrderQuery.getSingle();
    final maxOrder =
        maxOrderResult.read(dbInstance.routineExercises.orderIndex.max()) ?? -1;

    // Insert RoutineExercise
    final reRow = await dbInstance
        .into(dbInstance.routineExercises)
        .insertReturning(
          db.RoutineExercisesCompanion(
            routineId: drift.Value(routineUuid),
            exerciseId: drift.Value(exerciseUuid),
            orderIndex: drift.Value(maxOrder + 1),
            supersetGroup: const drift.Value(null),
          ),
        );

    // FIX: Dynamic number of sets instead of hardcoded 3.
    final templates = <SetTemplate>[];
    final defaultParsedRange = parseRepRange('8-12');
    for (int i = 0; i < initialSetCount; i++) {
      final stRow = await dbInstance
          .into(dbInstance.routineSetTemplates)
          .insertReturning(
            db.RoutineSetTemplatesCompanion(
              routineExerciseId: drift.Value(reRow.id),
              setType: const drift.Value('normal'),
              targetReps: const drift.Value('8-12'),
              targetRepMin: drift.Value(defaultParsedRange?.min),
              targetRepMax: drift.Value(defaultParsedRange?.max),
            ),
          );
      templates.add(
        SetTemplate(
          id: stRow.localId,
          setType: 'normal',
          targetReps: '8-12',
          targetRepMin: defaultParsedRange?.min,
          targetRepMax: defaultParsedRange?.max,
        ),
      );
    }

    // Load exercise data for return value
    final exRow = await (dbInstance.select(
      dbInstance.exercises,
    )..where((tbl) => tbl.id.equals(exerciseUuid))).getSingle();

    return RoutineExercise(
      id: reRow.localId,
      exercise: await _mapExerciseRowToModel(dbInstance, exRow),
      setTemplates: templates,
    );
  }

  Future<void> removeExerciseFromRoutine(int routineExerciseId) async {
    final dbInstance = await database;
    await dbInstance.transaction(() async {
      final removed =
          await (dbInstance.select(dbInstance.routineExercises)
                ..where((tbl) => tbl.localId.equals(routineExerciseId)))
              .getSingleOrNull();

      // OnDelete cascade in the DB definition deletes child templates.
      await (dbInstance.delete(
        dbInstance.routineExercises,
      )..where((tbl) => tbl.localId.equals(routineExerciseId))).go();

      final group = removed?.supersetGroup;
      if (group == null) return;
      final remaining =
          await (dbInstance.select(dbInstance.routineExercises)..where(
                (tbl) =>
                    tbl.routineId.equals(removed!.routineId) &
                    tbl.supersetGroup.equals(group),
              ))
              .get();
      if (remaining.length == 1) {
        await (dbInstance.update(
          dbInstance.routineExercises,
        )..where((tbl) => tbl.id.equals(remaining.single.id))).write(
          const db.RoutineExercisesCompanion(supersetGroup: drift.Value(null)),
        );
      }
    });
  }

  Future<void> updateExerciseOrder(
    int routineId,
    List<RoutineExercise> orderedExercises,
  ) async {
    final dbInstance = await database;
    final normalized = normalizeSupersetGroups(orderedExercises);
    await dbInstance.transaction(() async {
      for (int i = 0; i < normalized.length; i++) {
        final re = normalized[i];
        if (re.id != null) {
          await (dbInstance.update(
            dbInstance.routineExercises,
          )..where((tbl) => tbl.localId.equals(re.id!))).write(
            db.RoutineExercisesCompanion(
              orderIndex: drift.Value(i),
              supersetGroup: drift.Value(re.supersetGroup),
            ),
          );
        }
      }
    });
  }

  /// Retrieves a detailed [Routine] including all exercises and set templates.
  Future<Routine?> getRoutineById(int id) async {
    final dbInstance = await database;

    // 1. Load routine
    final routineRow = await (dbInstance.select(
      dbInstance.routines,
    )..where((tbl) => tbl.localId.equals(id))).getSingleOrNull();

    if (routineRow == null) return null;

    // 2. Load RoutineExercises
    final routineExercisesQuery =
        dbInstance.select(dbInstance.routineExercises).join([
            drift.innerJoin(
              dbInstance.exercises,
              dbInstance.exercises.id.equalsExp(
                dbInstance.routineExercises.exerciseId,
              ),
            ),
          ])
          ..where(dbInstance.routineExercises.routineId.equals(routineRow.id))
          ..orderBy([
            drift.OrderingTerm(
              expression: dbInstance.routineExercises.orderIndex,
            ),
          ]);

    final reRows = await routineExercisesQuery.get();
    final List<RoutineExercise> exercisesList = [];

    for (final row in reRows) {
      final reData = row.readTable(dbInstance.routineExercises);
      final exData = row.readTable(dbInstance.exercises);

      // 3. Load SetTemplates
      final templates =
          await (dbInstance.select(dbInstance.routineSetTemplates)
                ..where((tbl) => tbl.routineExerciseId.equals(reData.id))
                ..orderBy([(t) => drift.OrderingTerm(expression: t.localId)]))
              .get();

      final setTemplates = templates
          .map(
            (t) => SetTemplate(
              id: t.localId,
              setType: t.setType,
              targetReps: t.targetReps,
              targetWeight: t.targetWeight,
              targetRir: t.targetRir,
              targetRpe: t.targetRpe,
              targetRepMin: t.targetRepMin,
              targetRepMax: t.targetRepMax,
            ),
          )
          .toList();

      exercisesList.add(
        RoutineExercise(
          id: reData.localId,
          exercise: await _mapExerciseRowToModel(dbInstance, exData),
          setTemplates: setTemplates,
          pauseSeconds: reData.pauseSeconds,
          supersetGroup: reData.supersetGroup,
          progressionData: reData.progressionData,
          notes: reData.notes,
        ),
      );
    }

    return Routine(
      id: routineRow.localId,
      name: routineRow.name,
      exercises: normalizeSupersetGroups(exercisesList),
      lastUsedAt: routineRow.lastUsedAt,
      createdAt: routineRow.createdAt,
      folderId: routineRow.folderId,
      sortOrder: routineRow.sortOrder,
    );
  }

  Future<void> updateSetTemplate(SetTemplate setTemplate) async {
    if (setTemplate.id == null) return;
    final dbInstance = await database;
    final parsed = parseRepRange(setTemplate.targetReps);
    await (dbInstance.update(
      dbInstance.routineSetTemplates,
    )..where((tbl) => tbl.localId.equals(setTemplate.id!))).write(
      db.RoutineSetTemplatesCompanion(
        setType: drift.Value(setTemplate.setType),
        targetReps: drift.Value(setTemplate.targetReps),
        targetWeight: drift.Value(setTemplate.targetWeight),
        targetRir: drift.Value(setTemplate.targetRir),
        targetRpe: drift.Value(setTemplate.targetRpe),
        targetRepMin: drift.Value(setTemplate.targetRepMin ?? parsed?.min),
        targetRepMax: drift.Value(setTemplate.targetRepMax ?? parsed?.max),
      ),
    );
  }

  Future<void> replaceSetTemplatesForExercise(
    int routineExerciseId,
    List<SetTemplate> newTemplates,
  ) async {
    final dbInstance = await database;
    final reUuid = await _getUuidFromLocalId(
      dbInstance.routineExercises,
      routineExerciseId,
    );
    if (reUuid == null) return;

    await dbInstance.transaction(() async {
      // Delete
      await (dbInstance.delete(
        dbInstance.routineSetTemplates,
      )..where((tbl) => tbl.routineExerciseId.equals(reUuid))).go();

      // Insert new
      for (final t in newTemplates) {
        final parsed = parseRepRange(t.targetReps);
        await dbInstance
            .into(dbInstance.routineSetTemplates)
            .insert(
              db.RoutineSetTemplatesCompanion(
                routineExerciseId: drift.Value(reUuid),
                setType: drift.Value(t.setType),
                targetReps: drift.Value(t.targetReps),
                targetWeight: drift.Value(t.targetWeight),
                targetRir: drift.Value(t.targetRir),
                targetRpe: drift.Value(t.targetRpe),
                targetRepMin: drift.Value(t.targetRepMin ?? parsed?.min),
                targetRepMax: drift.Value(t.targetRepMax ?? parsed?.max),
              ),
            );
      }
    });
  }

  Future<void> deleteRoutine(int routineId) async {
    final dbInstance = await database;
    await dbInstance.transaction(() async {
      final routine = await (dbInstance.select(
        dbInstance.routines,
      )..where((tbl) => tbl.localId.equals(routineId))).getSingleOrNull();
      if (routine == null) return;

      // Workout logs retain a nullable reference so that deleting a saved
      // routine never deletes or invalidates the user's workout history.
      // Preserve the readable routine name for old logs that predate a name
      // snapshot as well.
      await dbInstance.customStatement(
        '''
        UPDATE workout_logs
        SET routine_id = NULL,
            routine_name_snapshot = COALESCE(routine_name_snapshot, ?)
        WHERE routine_id = ?
        ''',
        [routine.name, routine.id],
      );

      await (dbInstance.delete(dbInstance.curatedTemplateImports)..where(
            (tbl) =>
                tbl.entityType.equals('routine') &
                tbl.entityId.equals(routine.id),
          ))
          .go();

      await (dbInstance.delete(
        dbInstance.routines,
      )..where((tbl) => tbl.localId.equals(routineId))).go();
    });
  }

  Future<void> duplicateRoutine(int routineId) async {
    final original = await getRoutineById(routineId);
    if (original == null) return;

    final newRoutine = await createRoutine(
      '${original.name} (Kopie)',
      folderId: original.folderId,
    );
    if (newRoutine.id == null) return;

    for (final re in original.exercises) {
      if (re.exercise.id == null) continue;
      // Add exercise (creates default templates)
      final newRe = await addExerciseToRoutine(newRoutine.id!, re.exercise.id!);

      if (newRe != null) {
        // Overwrite templates with copied values
        await replaceSetTemplatesForExercise(newRe.id!, re.setTemplates);
        await updateProgressionData(
          newRe.id!,
          re.progressionData == null
              ? null
              : re.progression
                    .copyWith(prescriptionKey: const Uuid().v4())
                    .encode(),
        );
        // Copy rest duration
        await updatePauseTime(newRe.id!, re.pauseSeconds);
        await updateSupersetGroup(newRe.id!, re.supersetGroup);
        // Copy notes
        await updateRoutineExerciseNotes(newRe.id!, re.notes);
      }
    }
  }

  Future<void> updatePauseTime(int routineExerciseId, int? seconds) async {
    final dbInstance = await database;
    await (dbInstance.update(
      dbInstance.routineExercises,
    )..where((tbl) => tbl.localId.equals(routineExerciseId))).write(
      db.RoutineExercisesCompanion(pauseSeconds: drift.Value(seconds)),
    );
  }

  Future<void> updateSupersetGroup(
    int routineExerciseId,
    int? supersetGroup,
  ) async {
    final dbInstance = await database;
    await (dbInstance.update(
      dbInstance.routineExercises,
    )..where((tbl) => tbl.localId.equals(routineExerciseId))).write(
      db.RoutineExercisesCompanion(supersetGroup: drift.Value(supersetGroup)),
    );
  }

  Future<void> updateRoutineExerciseNotes(
    int routineExerciseId,
    String? notes,
  ) async {
    final dbInstance = await database;
    final normalized = notes?.trim();
    if ((normalized?.length ?? 0) > 10000) {
      throw ArgumentError.value(notes, 'notes', 'Note exceeds 10000 chars');
    }
    await (dbInstance.update(
      dbInstance.routineExercises,
    )..where((tbl) => tbl.localId.equals(routineExerciseId))).write(
      db.RoutineExercisesCompanion(
        notes: drift.Value(
          normalized == null || normalized.isEmpty ? null : normalized,
        ),
        updatedAt: drift.Value(DateTime.now()),
      ),
    );
  }

  Future<void> saveWorkoutExerciseNote({
    required int workoutLogId,
    int? exerciseBlock,
    required String exerciseName,
    required String? notes,
  }) async {
    final dbInstance = await database;
    final workoutLogUuid = await _getUuidFromLocalId(
      dbInstance.workoutLogs,
      workoutLogId,
    );
    if (workoutLogUuid == null) return;

    final targetBlock =
        exerciseBlock ??
        (await (dbInstance.select(dbInstance.setLogs)
                  ..where(
                    (tbl) =>
                        tbl.workoutLogId.equals(workoutLogUuid) &
                        tbl.exerciseNameSnapshot.equals(exerciseName),
                  )
                  ..orderBy([(tbl) => drift.OrderingTerm.asc(tbl.logOrder)])
                  ..limit(1))
                .getSingleOrNull())
            ?.exerciseBlock ??
        0;

    await dbInstance.transaction(() async {
      final normalized = notes?.trim();
      final existingRow =
          await (dbInstance.select(dbInstance.workoutExerciseLogs)
                ..where(
                  (tbl) =>
                      tbl.workoutLogId.equals(workoutLogUuid) &
                      tbl.exerciseBlock.equals(targetBlock),
                )
                ..limit(1))
              .getSingleOrNull();

      if (normalized == null || normalized.isEmpty) {
        if (existingRow != null) {
          await (dbInstance.delete(
            dbInstance.workoutExerciseLogs,
          )..where((tbl) => tbl.localId.equals(existingRow.localId))).go();
        }
        return;
      }
      if (normalized.length > 10000) {
        throw ArgumentError.value(notes, 'notes', 'Note exceeds 10000 chars');
      }

      final matchingSet =
          await (dbInstance.select(dbInstance.setLogs)
                ..where(
                  (tbl) =>
                      tbl.workoutLogId.equals(workoutLogUuid) &
                      tbl.exerciseBlock.equals(targetBlock),
                )
                ..limit(1))
              .getSingleOrNull();
      // An imported set can intentionally be unlinked pending review.
      final exerciseUuid = matchingSet != null
          ? matchingSet.exerciseId
          : (await getExerciseByName(exerciseName))?.uuid;

      final companion = db.WorkoutExerciseLogsCompanion(
        workoutLogId: drift.Value(workoutLogUuid),
        exerciseId: drift.Value(exerciseUuid),
        exerciseNameSnapshot: drift.Value(exerciseName),
        notes: drift.Value(normalized),
        exerciseBlock: drift.Value(targetBlock),
        updatedAt: drift.Value(DateTime.now()),
      );

      if (existingRow != null) {
        await (dbInstance.update(dbInstance.workoutExerciseLogs)
              ..where((tbl) => tbl.localId.equals(existingRow.localId)))
            .write(companion);
      } else {
        await dbInstance.into(dbInstance.workoutExerciseLogs).insert(companion);
      }
    });
  }

  Future<Map<int, String>> getWorkoutExerciseNotesByBlock(
    int workoutLogId,
  ) async {
    final dbInstance = await database;
    final workoutLogUuid = await _getUuidFromLocalId(
      dbInstance.workoutLogs,
      workoutLogId,
    );
    if (workoutLogUuid == null) return {};

    final rows = await (dbInstance.select(
      dbInstance.workoutExerciseLogs,
    )..where((tbl) => tbl.workoutLogId.equals(workoutLogUuid))).get();

    return {
      for (final r in rows)
        if (r.exerciseBlock != null && (r.notes?.isNotEmpty ?? false))
          r.exerciseBlock!: r.notes!,
    };
  }

  Future<Map<String, String>> getWorkoutExerciseNotes(int workoutLogId) async {
    final dbInstance = await database;
    final workoutLogUuid = await _getUuidFromLocalId(
      dbInstance.workoutLogs,
      workoutLogId,
    );
    if (workoutLogUuid == null) return {};
    final rows = await (dbInstance.select(
      dbInstance.workoutExerciseLogs,
    )..where((tbl) => tbl.workoutLogId.equals(workoutLogUuid))).get();
    return {
      for (final row in rows)
        if (row.notes?.isNotEmpty == true &&
            row.exerciseNameSnapshot?.isNotEmpty == true)
          row.exerciseNameSnapshot!: row.notes!,
    };
  }

  Future<Routine?> getRoutineByName(String name) async {
    final dbInstance = await database;
    final row =
        await (dbInstance.select(dbInstance.routines)
              ..where((tbl) => tbl.name.equals(name))
              ..limit(1))
            .getSingleOrNull();

    if (row != null) {
      return getRoutineById(row.localId);
    }
    return null;
  }

  Future<Routine?> getRoutineByUuid(String uuid) async {
    final dbInstance = await database;
    final row =
        await (dbInstance.select(dbInstance.routines)
              ..where((tbl) => tbl.id.equals(uuid))
              ..limit(1))
            .getSingleOrNull();

    if (row != null) {
      return getRoutineById(row.localId);
    }
    return null;
  }

  Future<void> syncRoutineWithWorkout({
    required String routineUuid,
    required int workoutLogId,
  }) async {
    final dbInstance = await database;
    final workoutLogUuid = await _getUuidFromLocalId(
      dbInstance.workoutLogs,
      workoutLogId,
    );
    if (workoutLogUuid == null) return;

    await dbInstance.transaction(() async {
      // 1. Get original routine row
      final routineRow =
          await (dbInstance.select(dbInstance.routines)
                ..where((tbl) => tbl.id.equals(routineUuid))
                ..limit(1))
              .getSingleOrNull();
      if (routineRow == null) return;

      // 2. Load original routine exercises
      final originalExercises =
          await (dbInstance.select(dbInstance.routineExercises)
                ..where((tbl) => tbl.routineId.equals(routineUuid))
                ..orderBy([
                  (t) => drift.OrderingTerm(expression: t.orderIndex),
                ]))
              .get();

      final originalExByUuid = {
        for (final re in originalExercises) re.exerciseId: re,
      };

      // 3. Load completed session sets
      final completedSets =
          await (dbInstance.select(dbInstance.setLogs)
                ..where(
                  (tbl) =>
                      tbl.workoutLogId.equals(workoutLogUuid) &
                      tbl.isCompleted.equals(true),
                )
                ..orderBy([(t) => drift.OrderingTerm(expression: t.logOrder)]))
              .get();

      // Helper to resolve exercise uuid inside transaction
      Future<String?> resolveExerciseUuid(db.SetLog set) async {
        if (set.exerciseId != null && set.exerciseId!.isNotEmpty) {
          return set.exerciseId;
        }
        final exercise = await getExerciseByName(
          set.exerciseNameSnapshot ?? '',
        );
        return exercise?.uuid;
      }

      // 4. Determine unique exercises in the completed session in execution order
      final orderedExerciseUuids = <String>[];
      final setsByExerciseUuid = <String, List<db.SetLog>>{};

      for (final set in completedSets) {
        final uuid = await resolveExerciseUuid(set);
        if (uuid == null) continue;
        if (!orderedExerciseUuids.contains(uuid)) {
          orderedExerciseUuids.add(uuid);
        }
        setsByExerciseUuid.putIfAbsent(uuid, () => []).add(set);
      }

      // 5. Delete routine exercises that were not executed in the completed session
      for (final originalRe in originalExercises) {
        if (!orderedExerciseUuids.contains(originalRe.exerciseId)) {
          await (dbInstance.delete(
            dbInstance.routineExercises,
          )..where((tbl) => tbl.id.equals(originalRe.id))).go();
        }
      }

      // 6. Realignment, expansion, contraction, and absorption
      for (
        int orderIndex = 0;
        orderIndex < orderedExerciseUuids.length;
        orderIndex++
      ) {
        final exerciseUuid = orderedExerciseUuids[orderIndex];
        final setsForEx = setsByExerciseUuid[exerciseUuid]!;

        final originalRe = originalExByUuid[exerciseUuid];
        String routineExerciseUuid;

        if (originalRe != null) {
          // Rule 1: Sequence Order Realignment (No Deletion)
          await (dbInstance.update(
            dbInstance.routineExercises,
          )..where((tbl) => tbl.id.equals(originalRe.id))).write(
            db.RoutineExercisesCompanion(
              orderIndex: drift.Value(orderIndex),
              supersetGroup: drift.Value(setsForEx.first.supersetGroup),
            ),
          );
          routineExerciseUuid = originalRe.id;
        } else {
          // Rule 3: Total Absorption for Novel Entities
          final newReRow = await dbInstance
              .into(dbInstance.routineExercises)
              .insertReturning(
                db.RoutineExercisesCompanion(
                  progressionData: drift.Value(
                    ProgressionConfig.decode(setsForEx.first.progressionData)
                        .copyWith(
                          prescriptionKey: const Uuid().v4(),
                          events: [],
                        )
                        .encode(),
                  ),
                  routineId: drift.Value(routineUuid),
                  exerciseId: drift.Value(exerciseUuid),
                  orderIndex: drift.Value(orderIndex),
                  supersetGroup: drift.Value(setsForEx.first.supersetGroup),
                ),
              );
          routineExerciseUuid = newReRow.id;
        }

        // Load original templates for this exercise (if it existed)
        final List<db.RoutineSetTemplate> originalTemplates;
        if (originalRe != null) {
          originalTemplates =
              await (dbInstance.select(dbInstance.routineSetTemplates)
                    ..where(
                      (tbl) => tbl.routineExerciseId.equals(originalRe.id),
                    )
                    ..orderBy([
                      (t) => drift.OrderingTerm(expression: t.localId),
                    ]))
                  .get();
        } else {
          originalTemplates = const [];
        }

        // Separate templates and sets into warmup and working buckets
        final originalWarmups = originalTemplates
            .where((t) => t.setType.toLowerCase() == 'warmup')
            .toList();
        final originalWorkings = originalTemplates
            .where((t) => t.setType.toLowerCase() != 'warmup')
            .toList();

        final completedWarmups = setsForEx
            .where((s) => s.setType.toLowerCase() == 'warmup')
            .toList();
        final completedWorkings = setsForEx
            .where((s) => s.setType.toLowerCase() != 'warmup')
            .toList();

        // Sync Warmups
        await _syncSetTemplatesBucket(
          dbInstance: dbInstance,
          routineExerciseUuid: routineExerciseUuid,
          originalTemplates: originalWarmups,
          completedSets: completedWarmups,
        );

        // Sync Workings
        await _syncSetTemplatesBucket(
          dbInstance: dbInstance,
          routineExerciseUuid: routineExerciseUuid,
          originalTemplates: originalWorkings,
          completedSets: completedWorkings,
        );

        // 7. Re-order/re-create templates to enforce warmups are always stored/loaded before workings (localId order)
        final finalTemplates =
            await (dbInstance.select(dbInstance.routineSetTemplates)..where(
                  (tbl) => tbl.routineExerciseId.equals(routineExerciseUuid),
                ))
                .get();

        final sortedTemplates = [
          ...finalTemplates.where((t) => t.setType.toLowerCase() == 'warmup'),
          ...finalTemplates.where((t) => t.setType.toLowerCase() != 'warmup'),
        ];

        // Delete existing templates for this exercise
        await (dbInstance.delete(dbInstance.routineSetTemplates)..where(
              (tbl) => tbl.routineExerciseId.equals(routineExerciseUuid),
            ))
            .go();

        // Re-insert in correct sorted order to establish sequential localId ordering
        for (final t in sortedTemplates) {
          await dbInstance
              .into(dbInstance.routineSetTemplates)
              .insert(
                db.RoutineSetTemplatesCompanion(
                  id: drift.Value(t.id),
                  routineExerciseId: drift.Value(routineExerciseUuid),
                  setType: drift.Value(t.setType),
                  targetReps: drift.Value(t.targetReps),
                  targetWeight: drift.Value(t.targetWeight),
                  targetRir: drift.Value(t.targetRir),
                  targetRpe: drift.Value(t.targetRpe),
                  targetRepMin: drift.Value(t.targetRepMin),
                  targetRepMax: drift.Value(t.targetRepMax),
                  createdAt: drift.Value(t.createdAt),
                  updatedAt: drift.Value(t.updatedAt),
                ),
              );
        }
      }
    });
  }

  Future<void> _syncSetTemplatesBucket({
    required db.AppDatabase dbInstance,
    required String routineExerciseUuid,
    required List<db.RoutineSetTemplate> originalTemplates,
    required List<db.SetLog> completedSets,
  }) async {
    final origCount = originalTemplates.length;
    final compCount = completedSets.length;
    final maxCount = origCount > compCount ? origCount : compCount;

    for (int i = 0; i < maxCount; i++) {
      if (i < origCount && i < compCount) {
        // Scenario A: Slot Overlap (The Match Fence)
        final setLog = completedSets[i];
        // If the user adjusted the specific set's rest time / pause intervals, update the routine exercise pauseSeconds
        if (setLog.restTimeSeconds != null && setLog.restTimeSeconds! > 0) {
          await (dbInstance.update(
            dbInstance.routineExercises,
          )..where((tbl) => tbl.id.equals(routineExerciseUuid))).write(
            db.RoutineExercisesCompanion(
              pauseSeconds: drift.Value(setLog.restTimeSeconds),
            ),
          );
        }
      } else if (i >= origCount && i < compCount) {
        // Scenario B: Volume Expansion (Sets Added)
        final setLog = completedSets[i];

        String? targetReps;
        int? targetRepMin;
        int? targetRepMax;
        double? targetWeight;
        int? targetRir;
        double? targetRpe;

        if (originalTemplates.isNotEmpty) {
          final lastTemplate = originalTemplates.last;
          targetReps = lastTemplate.targetReps;
          final parsed = parseRepRange(targetReps);
          targetRepMin = lastTemplate.targetRepMin ?? parsed?.min;
          targetRepMax = lastTemplate.targetRepMax ?? parsed?.max;
          targetWeight = lastTemplate.targetWeight;
          targetRir = lastTemplate.targetRir;
          targetRpe = lastTemplate.targetRpe;
        }
        // Leave targetReps, targetWeight, and targetRir unset when no prior
        // template exists so syncing structure/order never overwrites or fills
        // routine targets with logged workout weights or reps.

        await dbInstance
            .into(dbInstance.routineSetTemplates)
            .insert(
              db.RoutineSetTemplatesCompanion(
                routineExerciseId: drift.Value(routineExerciseUuid),
                setType: drift.Value(setLog.setType),
                targetReps: drift.Value(targetReps),
                targetWeight: drift.Value(targetWeight),
                targetRir: drift.Value(targetRir),
                targetRpe: drift.Value(targetRpe),
                targetRepMin: drift.Value(targetRepMin),
                targetRepMax: drift.Value(targetRepMax),
              ),
            );

        if (setLog.restTimeSeconds != null && setLog.restTimeSeconds! > 0) {
          await (dbInstance.update(
            dbInstance.routineExercises,
          )..where((tbl) => tbl.id.equals(routineExerciseUuid))).write(
            db.RoutineExercisesCompanion(
              pauseSeconds: drift.Value(setLog.restTimeSeconds),
            ),
          );
        }
      } else if (i < origCount && i >= compCount) {
        // Scenario C: Volume Contraction (Sets Removed)
        final templateToDelete = originalTemplates[i];
        await (dbInstance.delete(
          dbInstance.routineSetTemplates,
        )..where((tbl) => tbl.localId.equals(templateToDelete.localId))).go();
      }
    }
  }

  Future<Routine> createRoutineFromWorkout({
    required int workoutLogId,
    required String name,
  }) async {
    final dbInstance = await database;
    final workoutLogUuid = await _getUuidFromLocalId(
      dbInstance.workoutLogs,
      workoutLogId,
    );
    if (workoutLogUuid == null) {
      throw Exception('Workout log not found');
    }

    return await dbInstance.transaction(() async {
      // 1. Create Routine
      final now = DateTime.now();
      final sortOrder = await _nextTopSortOrderInFolder(dbInstance, null);
      final routineRow = await dbInstance
          .into(dbInstance.routines)
          .insertReturning(
            db.RoutinesCompanion(
              name: drift.Value(name),
              lastUsedAt: drift.Value(now),
              sortOrder: drift.Value(sortOrder),
            ),
          );

      // 2. Load completed session sets
      final completedSets =
          await (dbInstance.select(dbInstance.setLogs)
                ..where(
                  (tbl) =>
                      tbl.workoutLogId.equals(workoutLogUuid) &
                      tbl.isCompleted.equals(true),
                )
                ..orderBy([(t) => drift.OrderingTerm(expression: t.logOrder)]))
              .get();

      // Helper to resolve exercise uuid
      Future<String?> resolveExerciseUuid(db.SetLog set) async {
        if (set.exerciseId != null && set.exerciseId!.isNotEmpty) {
          return set.exerciseId;
        }
        final exercise = await getExerciseByName(
          set.exerciseNameSnapshot ?? '',
        );
        return exercise?.uuid;
      }

      // 3. Determine unique exercises
      final orderedExerciseUuids = <String>[];
      final setsByExerciseUuid = <String, List<db.SetLog>>{};

      for (final set in completedSets) {
        final uuid = await resolveExerciseUuid(set);
        if (uuid == null) continue;
        if (!orderedExerciseUuids.contains(uuid)) {
          orderedExerciseUuids.add(uuid);
        }
        setsByExerciseUuid.putIfAbsent(uuid, () => []).add(set);
      }

      // 4. Create routine exercises and set templates
      for (
        int orderIndex = 0;
        orderIndex < orderedExerciseUuids.length;
        orderIndex++
      ) {
        final exerciseUuid = orderedExerciseUuids[orderIndex];
        final setsForEx = setsByExerciseUuid[exerciseUuid]!;

        final newReRow = await dbInstance
            .into(dbInstance.routineExercises)
            .insertReturning(
              db.RoutineExercisesCompanion(
                progressionData: drift.Value(
                  ProgressionConfig.decode(setsForEx.first.progressionData)
                      .copyWith(prescriptionKey: const Uuid().v4(), events: [])
                      .encode(),
                ),
                routineId: drift.Value(routineRow.id),
                exerciseId: drift.Value(exerciseUuid),
                orderIndex: drift.Value(orderIndex),
                supersetGroup: drift.Value(setsForEx.first.supersetGroup),
              ),
            );

        // Sort setsForEx to ensure warmups are first, and workings are second
        final sortedSets = [
          ...setsForEx.where((s) => s.setType.toLowerCase() == 'warmup'),
          ...setsForEx.where((s) => s.setType.toLowerCase() != 'warmup'),
        ];

        int? pauseSeconds;
        for (final setLog in sortedSets) {
          if (setLog.restTimeSeconds != null && setLog.restTimeSeconds! > 0) {
            pauseSeconds = setLog.restTimeSeconds;
          }

          final targetReps = setLog.reps?.toString();
          final repVal = (setLog.reps != null && setLog.reps! > 0)
              ? setLog.reps
              : null;
          final targetWeight = setLog.weight;
          final targetRir = setLog.rir;
          final targetRpe = setLog.rpe;

          await dbInstance
              .into(dbInstance.routineSetTemplates)
              .insert(
                db.RoutineSetTemplatesCompanion(
                  routineExerciseId: drift.Value(newReRow.id),
                  setType: drift.Value(setLog.setType),
                  targetReps: drift.Value(targetReps),
                  targetWeight: drift.Value(targetWeight),
                  targetRir: drift.Value(targetRir),
                  targetRpe: drift.Value(targetRpe),
                  targetRepMin: drift.Value(repVal),
                  targetRepMax: drift.Value(repVal),
                ),
              );
        }

        if (pauseSeconds != null) {
          await (dbInstance.update(
            dbInstance.routineExercises,
          )..where((tbl) => tbl.id.equals(newReRow.id))).write(
            db.RoutineExercisesCompanion(
              pauseSeconds: drift.Value(pauseSeconds),
            ),
          );
        }
      }

      return Routine(
        id: routineRow.localId,
        name: routineRow.name,
        lastUsedAt: routineRow.lastUsedAt,
        createdAt: routineRow.createdAt,
        folderId: routineRow.folderId,
        sortOrder: routineRow.sortOrder,
      );
    });
  }
}
