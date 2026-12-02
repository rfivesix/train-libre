import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:train_libre/util/cancellation_token.dart';
import 'package:train_libre/data/drift_database.dart';
import 'package:train_libre/features/sleep/data/processing/sleep_pipeline_service.dart';
import 'package:train_libre/features/sleep/platform/ingestion/sleep_ingestion_models.dart';

void main() {
  test(
    'pipeline imports, persists analyses and supports forced recompute',
    () async {
      final db = AppDatabase(
        NativeDatabase.memory(
          setup: (rawDb) => rawDb.execute('PRAGMA foreign_keys = ON;'),
        ),
      );
      final service = SleepPipelineService(database: db);

      final batch = SleepRawIngestionBatch(
        sessions: [
          SleepIngestionSession(
            recordId: 'session-1',
            startAtUtc: DateTime.utc(2026, 3, 1, 22),
            endAtUtc: DateTime.utc(2026, 3, 2, 6),
            platformSessionType: 'sleep',
            sourcePlatform: 'healthkit',
          ),
        ],
        stageSegments: [
          SleepIngestionStageSegment(
            recordId: 'seg-1',
            sessionRecordId: 'session-1',
            startAtUtc: DateTime.utc(2026, 3, 1, 22),
            endAtUtc: DateTime.utc(2026, 3, 2, 2),
            platformStage: 'core',
            sourcePlatform: 'healthkit',
          ),
          SleepIngestionStageSegment(
            recordId: 'seg-2',
            sessionRecordId: 'session-1',
            startAtUtc: DateTime.utc(2026, 3, 2, 2),
            endAtUtc: DateTime.utc(2026, 3, 2, 2, 5),
            platformStage: 'awake',
            sourcePlatform: 'healthkit',
          ),
          SleepIngestionStageSegment(
            recordId: 'seg-3',
            sessionRecordId: 'session-1',
            startAtUtc: DateTime.utc(2026, 3, 2, 2, 5),
            endAtUtc: DateTime.utc(2026, 3, 2, 6),
            platformStage: 'core',
            sourcePlatform: 'healthkit',
          ),
        ],
        heartRateSamples: [
          SleepIngestionHeartRateSample(
            recordId: 'hr-1',
            sessionRecordId: 'session-1',
            sampledAtUtc: DateTime.utc(2026, 3, 2, 1),
            bpm: 52,
            sourcePlatform: 'healthkit',
          ),
        ],
      );

      final first = await service.runImport(batch: batch);
      expect(first.importedSessions, 1);
      expect(first.analyzedNights, 1);

      final second = await service.runImport(
        batch: batch,
        forceRecompute: true,
      );
      expect(second.importedSessions, 1);
      expect(second.analyzedNights, 1);

      final analysesCount = await db
          .customSelect('SELECT COUNT(*) c FROM sleep_nightly_analyses')
          .getSingle();
      expect(analysesCount.read<int>('c'), 1);

      final analysis = await db.customSelect('''
      SELECT
        analysis_version,
        score,
        interruptions_count,
        interruptions_wake_minutes,
        score_completeness,
        regularity_sri,
        regularity_valid_days,
        regularity_is_stable
      FROM sleep_nightly_analyses
      LIMIT 1
      ''').getSingle();
      expect(
        analysis.read<String>('analysis_version'),
        'sleep-health-score-v5',
      );
      expect(analysis.readNullable<double>('score'), isNotNull);
      expect(analysis.readNullable<int>('interruptions_count'), 1);
      expect(analysis.readNullable<int>('interruptions_wake_minutes'), 5);
      expect(
        analysis.readNullable<double>('score_completeness'),
        closeTo(0.70, 0.0001),
      );
      expect(analysis.readNullable<double>('regularity_sri'), isNull);
      expect(analysis.readNullable<int>('regularity_valid_days'), lessThan(5));
      expect(analysis.readNullable<int>('regularity_is_stable'), 0);

      await db.close();
    },
  );

  test('pipeline gracefully excludes architecture from completeness when stages are missing', () async {
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (rawDb) => rawDb.execute('PRAGMA foreign_keys = ON;'),
      ),
    );
    final service = SleepPipelineService(database: db);

    final batch = SleepRawIngestionBatch(
      sessions: [
        SleepIngestionSession(
          recordId: 'withings-session-1',
          startAtUtc: DateTime.utc(2026, 3, 1, 22),
          endAtUtc: DateTime.utc(2026, 3, 2, 6),
          platformSessionType: 'sleep',
          sourcePlatform: 'health_connect',
          sourceAppId: 'com.withings.mobile',
        ),
      ],
      stageSegments: [
        SleepIngestionStageSegment(
          recordId: 'withings-seg-1',
          sessionRecordId: 'withings-session-1',
          startAtUtc: DateTime.utc(2026, 3, 1, 22),
          endAtUtc: DateTime.utc(2026, 3, 2, 5, 10),
          platformStage: 'light',
          sourcePlatform: 'health_connect',
          sourceAppId: 'com.withings.mobile',
        ),
        SleepIngestionStageSegment(
          recordId: 'withings-seg-2',
          sessionRecordId: 'withings-session-1',
          startAtUtc: DateTime.utc(2026, 3, 2, 5, 10),
          endAtUtc: DateTime.utc(2026, 3, 2, 6),
          platformStage: 'deep',
          sourcePlatform: 'health_connect',
          sourceAppId: 'com.withings.mobile',
        ),
      ],
      heartRateSamples: const [],
    );

    await service.runImport(batch: batch);

    final analysis = await db.customSelect('''
      SELECT score, score_completeness
      FROM sleep_nightly_analyses
      WHERE session_id = 'withings-session-1'
      LIMIT 1
      ''').getSingle();

    final score = analysis.readNullable<double>('score');
    expect(score, isNotNull);
    // Staged sleep without wake segments still scores WASO as 0, while REM
    // (10%), regularity (10%) and heart rate are missing (completeness = 0.80).
    expect(
      analysis.readNullable<double>('score_completeness'),
      closeTo(0.80, 0.0001),
    );

    await db.close();
  });

  test(
    'forced recompute deletes raw imports for sessions in target window',
    () async {
      final db = AppDatabase(
        NativeDatabase.memory(
          setup: (rawDb) => rawDb.execute('PRAGMA foreign_keys = ON;'),
        ),
      );
      final service = SleepPipelineService(database: db);

      final batchOne = SleepRawIngestionBatch(
        sessions: [
          SleepIngestionSession(
            recordId: 'session-1',
            startAtUtc: DateTime.utc(2026, 3, 1, 22),
            endAtUtc: DateTime.utc(2026, 3, 2, 6),
            platformSessionType: 'sleep',
            sourcePlatform: 'healthkit',
          ),
        ],
        stageSegments: const [],
        heartRateSamples: const [],
      );

      final batchTwo = SleepRawIngestionBatch(
        sessions: [
          SleepIngestionSession(
            recordId: 'session-2',
            startAtUtc: DateTime.utc(2026, 3, 10, 22),
            endAtUtc: DateTime.utc(2026, 3, 11, 6),
            platformSessionType: 'sleep',
            sourcePlatform: 'healthkit',
          ),
        ],
        stageSegments: const [],
        heartRateSamples: const [],
      );

      await service.runImport(batch: batchOne);

      await service.runImport(
        batch: batchTwo,
        forceRecompute: true,
        recomputeFromInclusive: DateTime.utc(2026, 3, 1),
        recomputeToExclusive: DateTime.utc(2026, 3, 3),
      );

      final rows = await db
          .customSelect('SELECT id FROM sleep_raw_imports ORDER BY id')
          .get();
      final ids = rows.map((row) => row.read<String>('id')).toList();
      expect(ids, ['raw:session-2']);

      await db.close();
    },
  );

  test(
    'pipeline uses regularity in score when enough valid days exist',
    () async {
      final db = AppDatabase(
        NativeDatabase.memory(
          setup: (rawDb) => rawDb.execute('PRAGMA foreign_keys = ON;'),
        ),
      );
      final service = SleepPipelineService(database: db);

      final sessions = <SleepIngestionSession>[];
      final segments = <SleepIngestionStageSegment>[];
      for (var i = 0; i < 7; i++) {
        final start = DateTime.utc(2026, 3, 1 + i, 22);
        final end = DateTime.utc(2026, 3, 2 + i, 6);
        final sessionId = 'session-$i';
        sessions.add(
          SleepIngestionSession(
            recordId: sessionId,
            startAtUtc: start,
            endAtUtc: end,
            platformSessionType: 'sleep',
            sourcePlatform: 'healthkit',
          ),
        );
        segments.addAll([
          SleepIngestionStageSegment(
            recordId: 'seg-$i-1',
            sessionRecordId: sessionId,
            startAtUtc: start,
            endAtUtc: start.add(const Duration(hours: 4)),
            platformStage: 'core',
            sourcePlatform: 'healthkit',
          ),
          SleepIngestionStageSegment(
            recordId: 'seg-$i-2',
            sessionRecordId: sessionId,
            startAtUtc: start.add(const Duration(hours: 4)),
            endAtUtc: start.add(const Duration(hours: 4, minutes: 10)),
            platformStage: 'awake',
            sourcePlatform: 'healthkit',
          ),
          SleepIngestionStageSegment(
            recordId: 'seg-$i-3',
            sessionRecordId: sessionId,
            startAtUtc: start.add(const Duration(hours: 4, minutes: 10)),
            endAtUtc: end,
            platformStage: 'core',
            sourcePlatform: 'healthkit',
          ),
        ]);
      }
      final batch = SleepRawIngestionBatch(
        sessions: sessions,
        stageSegments: segments,
        heartRateSamples: const [],
      );
      await service.runImport(batch: batch);

      final latest = await db.customSelect('''
      SELECT
        score,
        score_completeness,
        regularity_sri,
        regularity_valid_days,
        regularity_is_stable
      FROM sleep_nightly_analyses
      WHERE night_date = '2026-03-08'
      LIMIT 1
      ''').getSingle();
      expect(latest.readNullable<double>('score'), isNotNull);
      expect(
        latest.readNullable<double>('score_completeness'),
        closeTo(0.80, 0.0001),
      );
      expect(latest.readNullable<double>('regularity_sri'), isNull);
      expect(
        latest.readNullable<int>('regularity_valid_days'),
        greaterThanOrEqualTo(7),
      );
      expect(latest.readNullable<int>('regularity_is_stable'), 1);

      await db.close();
    },
  );

  test('pipeline keeps the longest session for identical starts from the same source', () async {
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (rawDb) => rawDb.execute('PRAGMA foreign_keys = ON;'),
      ),
    );
    final service = SleepPipelineService(database: db);

    final start = DateTime.utc(2026, 3, 1, 23);
    final shortEnd = DateTime.utc(2026, 3, 2, 1);
    final longEnd = DateTime.utc(2026, 3, 2, 5, 30);
    final batch = SleepRawIngestionBatch(
      sessions: [
        SleepIngestionSession(
          recordId: 'session-short',
          startAtUtc: start,
          endAtUtc: shortEnd,
          platformSessionType: 'sleep',
          sourcePlatform: 'health_connect',
          sourceAppId: 'com.withings.mobile',
        ),
        SleepIngestionSession(
          recordId: 'session-long',
          startAtUtc: start,
          endAtUtc: longEnd,
          platformSessionType: 'sleep',
          sourcePlatform: 'health_connect',
          sourceAppId: 'com.withings.mobile',
        ),
      ],
      stageSegments: [
        SleepIngestionStageSegment(
          recordId: 'seg-short',
          sessionRecordId: 'session-short',
          startAtUtc: start,
          endAtUtc: shortEnd,
          platformStage: 'light',
          sourcePlatform: 'health_connect',
          sourceAppId: 'com.withings.mobile',
        ),
        SleepIngestionStageSegment(
          recordId: 'seg-long',
          sessionRecordId: 'session-long',
          startAtUtc: start,
          endAtUtc: longEnd,
          platformStage: 'light',
          sourcePlatform: 'health_connect',
          sourceAppId: 'com.withings.mobile',
        ),
      ],
      heartRateSamples: const [],
    );

    await service.runImport(batch: batch);

    final sessions = await db
        .customSelect(
          'SELECT id, ended_at FROM sleep_canonical_sessions ORDER BY id',
        )
        .get();
    expect(sessions.length, 1);
    expect(sessions.first.read<String>('id'), 'session-long');
    expect(
      sessions.first.read<int>('ended_at'),
      longEnd.millisecondsSinceEpoch,
    );

    final segments = await db
        .customSelect('SELECT COUNT(*) c FROM sleep_canonical_stage_segments')
        .getSingle();
    expect(segments.read<int>('c'), 1);

    await db.close();
  });

  test(
    'pipeline preserves non-overlapping daytime naps from different records',
    () async {
      final db = AppDatabase(
        NativeDatabase.memory(
          setup: (rawDb) => rawDb.execute('PRAGMA foreign_keys = ON;'),
        ),
      );
      final service = SleepPipelineService(database: db);

      final napOne = SleepRawIngestionBatch(
        sessions: [
          SleepIngestionSession(
            recordId: 'nap-1',
            startAtUtc: DateTime.utc(2026, 3, 1, 13),
            endAtUtc: DateTime.utc(2026, 3, 1, 13, 30),
            platformSessionType: 'sleep',
            sourcePlatform: 'health_connect',
            sourceAppId: 'com.withings.mobile',
          ),
        ],
        stageSegments: const [],
        heartRateSamples: const [],
      );

      final napTwo = SleepRawIngestionBatch(
        sessions: [
          SleepIngestionSession(
            recordId: 'nap-2',
            startAtUtc: DateTime.utc(2026, 3, 1, 14),
            endAtUtc: DateTime.utc(2026, 3, 1, 14, 30),
            platformSessionType: 'sleep',
            sourcePlatform: 'health_connect',
            sourceAppId: 'com.withings.mobile',
          ),
        ],
        stageSegments: const [],
        heartRateSamples: const [],
      );

      await service.runImport(batch: napOne);
      await service.runImport(batch: napTwo);

      final sessions = await db
          .customSelect('SELECT COUNT(*) c FROM sleep_canonical_sessions')
          .getSingle();
      expect(sessions.read<int>('c'), 2);

      await db.close();
    },
  );

  test('pipeline handles multi-session sleep: classifies core vs. nap, sets nap score to null, aggregates volume metrics linearly, and dedupes overlaps by duration', () async {
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (rawDb) => rawDb.execute('PRAGMA foreign_keys = ON;'),
      ),
    );
    final service = SleepPipelineService(database: db);

    final batch = SleepRawIngestionBatch(
      sessions: [
        SleepIngestionSession(
          recordId: 'core-session',
          startAtUtc: DateTime.utc(2026, 3, 1, 21),
          endAtUtc: DateTime.utc(2026, 3, 2, 5),
          platformSessionType: 'sleep',
          sourcePlatform: 'healthkit',
        ),
        SleepIngestionSession(
          recordId: 'nap-session',
          startAtUtc: DateTime.utc(2026, 3, 2, 13),
          endAtUtc: DateTime.utc(2026, 3, 2, 13, 45),
          platformSessionType: 'sleep',
          sourcePlatform: 'healthkit',
        ),
      ],
      stageSegments: [
        SleepIngestionStageSegment(
          recordId: 'core-seg-1',
          sessionRecordId: 'core-session',
          startAtUtc: DateTime.utc(2026, 3, 1, 21),
          endAtUtc: DateTime.utc(2026, 3, 2, 1),
          platformStage: 'deep',
          sourcePlatform: 'healthkit',
        ),
        SleepIngestionStageSegment(
          recordId: 'core-seg-2',
          sessionRecordId: 'core-session',
          startAtUtc: DateTime.utc(2026, 3, 2, 1),
          endAtUtc: DateTime.utc(2026, 3, 2, 5),
          platformStage: 'core',
          sourcePlatform: 'healthkit',
        ),
        SleepIngestionStageSegment(
          recordId: 'nap-seg-1',
          sessionRecordId: 'nap-session',
          startAtUtc: DateTime.utc(2026, 3, 2, 13),
          endAtUtc: DateTime.utc(2026, 3, 2, 13, 45),
          platformStage: 'core',
          sourcePlatform: 'healthkit',
        ),
      ],
      heartRateSamples: const [],
    );

    final result = await service.runImport(batch: batch);
    expect(result.importedSessions, 2);
    expect(result.analyzedNights, 2);

    final dbSessions = await db
        .customSelect(
          'SELECT id, session_type FROM sleep_canonical_sessions ORDER BY id',
        )
        .get();
    expect(dbSessions.length, 2);
    expect(dbSessions[0].read<String>('id'), 'core-session');
    expect(dbSessions[0].read<String>('session_type'), 'mainSleep');
    expect(dbSessions[1].read<String>('id'), 'nap-session');
    expect(dbSessions[1].read<String>('session_type'), 'nap');

    final dbAnalyses = await db
        .customSelect(
          'SELECT id, session_id, score, total_sleep_minutes FROM sleep_nightly_analyses ORDER BY session_id',
        )
        .get();
    expect(dbAnalyses.length, 2);

    final coreAnalysis = dbAnalyses.firstWhere(
      (a) => a.read<String>('session_id') == 'core-session',
    );
    expect(coreAnalysis.readNullable<double>('score'), isNotNull);
    expect(coreAnalysis.readNullable<int>('total_sleep_minutes'), 480);

    final napAnalysis = dbAnalyses.firstWhere(
      (a) => a.read<String>('session_id') == 'nap-session',
    );
    expect(napAnalysis.readNullable<double>('score'), isNull);

    final shorterOverlappingNap = SleepRawIngestionBatch(
      sessions: [
        SleepIngestionSession(
          recordId: 'shorter-nap-session',
          startAtUtc: DateTime.utc(2026, 3, 2, 13, 10),
          endAtUtc: DateTime.utc(2026, 3, 2, 13, 40),
          platformSessionType: 'sleep',
          sourcePlatform: 'healthkit',
        ),
      ],
      stageSegments: const [],
      heartRateSamples: const [],
    );

    final resultShort = await service.runImport(batch: shorterOverlappingNap);
    expect(resultShort.importedSessions, 0);

    final longerOverlappingNap = SleepRawIngestionBatch(
      sessions: [
        SleepIngestionSession(
          recordId: 'longer-nap-session',
          startAtUtc: DateTime.utc(2026, 3, 2, 12, 30),
          endAtUtc: DateTime.utc(2026, 3, 2, 14, 0),
          platformSessionType: 'sleep',
          sourcePlatform: 'healthkit',
        ),
      ],
      stageSegments: const [],
      heartRateSamples: const [],
    );

    final resultLong = await service.runImport(batch: longerOverlappingNap);
    expect(resultLong.importedSessions, 1);

    final finalSessions = await db
        .customSelect('SELECT id FROM sleep_canonical_sessions ORDER BY id')
        .get();
    expect(finalSessions.length, 2);
    final finalIds = finalSessions.map((s) => s.read<String>('id')).toList();
    expect(finalIds.contains('core-session'), isTrue);
    expect(finalIds.contains('longer-nap-session'), isTrue);
    expect(finalIds.contains('nap-session'), isFalse);

    await db.close();
  });

  test('pipeline allows non-enveloping overlaps to coexist (e.g. nap starting before main sleep ends)', () async {
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (rawDb) => rawDb.execute('PRAGMA foreign_keys = ON;'),
      ),
    );
    final service = SleepPipelineService(database: db);

    // 1. Main Sleep: 22:00 to 06:00 (8 hours)
    final mainSleep = SleepRawIngestionBatch(
      sessions: [
        SleepIngestionSession(
          recordId: 'main-sleep',
          startAtUtc: DateTime.utc(2026, 3, 1, 22),
          endAtUtc: DateTime.utc(2026, 3, 2, 6),
          platformSessionType: 'sleep',
          sourcePlatform: 'healthkit',
        ),
      ],
      stageSegments: const [],
      heartRateSamples: const [],
    );

    // 2. Overlapping Nap: 05:30 to 07:00 (1.5 hours) - overlaps but not enveloped
    final overlappingNap = SleepRawIngestionBatch(
      sessions: [
        SleepIngestionSession(
          recordId: 'overlapping-nap',
          startAtUtc: DateTime.utc(2026, 3, 2, 5, 30),
          endAtUtc: DateTime.utc(2026, 3, 2, 7),
          platformSessionType: 'sleep',
          sourcePlatform: 'healthkit',
        ),
      ],
      stageSegments: const [],
      heartRateSamples: const [],
    );

    await service.runImport(batch: mainSleep);
    final secondResult = await service.runImport(batch: overlappingNap);

    // In the new logic, both should be imported because neither envelopes the other
    expect(secondResult.importedSessions, 1);

    final sessions = await db
        .customSelect('SELECT COUNT(*) c FROM sleep_canonical_sessions')
        .getSingle();
    expect(sessions.read<int>('c'), 2);

    await db.close();
  });
  test(
    'asleep-only data remains partial and offline history migrates atomically',
    () async {
      final db = AppDatabase(
        NativeDatabase.memory(
          setup: (rawDb) => rawDb.execute('PRAGMA foreign_keys = ON;'),
        ),
      );
      final service = SleepPipelineService(database: db);
      final start = DateTime.utc(2026, 1, 1, 22);
      final batch = SleepRawIngestionBatch(
        sessions: [
          SleepIngestionSession(
            recordId: 'old',
            startAtUtc: start,
            endAtUtc: start.add(const Duration(hours: 8)),
            platformSessionType: 'sleep',
            sourcePlatform: 'healthkit',
          ),
        ],
        stageSegments: [
          SleepIngestionStageSegment(
            recordId: 'old-stage',
            sessionRecordId: 'old',
            startAtUtc: start,
            endAtUtc: start.add(const Duration(hours: 8)),
            platformStage: 'asleep',
            sourcePlatform: 'healthkit',
          ),
        ],
        heartRateSamples: const [],
      );
      await service.runImport(batch: batch, analysisVersion: 'old');
      final before = await db
          .customSelect(
            "SELECT * FROM sleep_nightly_analyses WHERE session_id = 'old'",
          )
          .getSingle();
      expect(
        before.readNullable<double>('score_completeness'),
        closeTo(.45, .0001),
      );
      expect(before.readNullable<double>('sleep_efficiency_pct'), isNull);
      expect(before.readNullable<int>('interruptions_wake_minutes'), isNull);
      final token = CancellationToken();
      await expectLater(
        service.recomputeStoredHistory(
          token: token,
          onProgress: (index, total) {
            if (index == 1) token.cancel();
          },
        ),
        throwsA(isA<OperationCanceledException>()),
      );
      final afterCancellation = await db
          .customSelect(
            "SELECT * FROM sleep_nightly_analyses WHERE session_id = 'old'",
          )
          .getSingle();
      expect(afterCancellation.read<String>('analysis_version'), 'old');
      expect(
        afterCancellation.readNullable<double>('score'),
        before.readNullable<double>('score'),
      );
      expect(await service.recomputeStoredHistory(), 1);
      final migrated = await db
          .customSelect(
            "SELECT * FROM sleep_nightly_analyses WHERE session_id = 'old'",
          )
          .getSingle();
      expect(
        migrated.read<String>('analysis_version'),
        'sleep-health-score-v5',
      );
      expect(
        migrated.readNullable<double>('score_completeness'),
        closeTo(.45, .0001),
      );
      expect(await service.recomputeStoredHistory(), 0);
      expect(
        (await db
                .customSelect(
                  'SELECT COUNT(*) AS n FROM sleep_canonical_stage_segments',
                )
                .getSingle())
            .read<int>('n'),
        1,
      );
      expect(
        (await db
                .customSelect('SELECT COUNT(*) AS n FROM sleep_raw_imports')
                .getSingle())
            .read<int>('n'),
        1,
      );
      await db.close();
    },
  );
  test(
    'overlapping main fragments count once while a distant nap is excluded',
    () async {
      final db = AppDatabase(
        NativeDatabase.memory(
          setup: (rawDb) => rawDb.execute('PRAGMA foreign_keys = ON;'),
        ),
      );
      final service = SleepPipelineService(database: db);
      SleepIngestionSession session(String id, DateTime start, DateTime end) =>
          SleepIngestionSession(
            recordId: id,
            startAtUtc: start,
            endAtUtc: end,
            platformSessionType: 'sleep',
            sourcePlatform: 'healthkit',
          );
      SleepIngestionStageSegment segment(
        String id,
        DateTime start,
        DateTime end,
      ) => SleepIngestionStageSegment(
        recordId: '$id-stage',
        sessionRecordId: id,
        startAtUtc: start,
        endAtUtc: end,
        platformStage: 'asleep',
        sourcePlatform: 'healthkit',
      );
      final start = DateTime.utc(2026, 1, 1, 22);
      final s2 = start.add(const Duration(hours: 3, minutes: 30));
      final end1 = start.add(const Duration(hours: 4));
      final end = start.add(const Duration(hours: 8));
      final nap = start.add(const Duration(hours: 15));
      final napEnd = nap.add(const Duration(hours: 1));
      await service.runImport(
        batch: SleepRawIngestionBatch(
          sessions: [
            session('one', start, end1),
            session('two', s2, end),
            session('nap', nap, napEnd),
          ],
          stageSegments: [
            segment('one', start, end1),
            segment('two', s2, end),
            segment('nap', nap, napEnd),
          ],
          heartRateSamples: const [],
        ),
      );
      final scored = await db
          .customSelect(
            'SELECT total_sleep_minutes FROM sleep_nightly_analyses WHERE score IS NOT NULL',
          )
          .getSingle();
      expect(scored.read<int>('total_sleep_minutes'), 480);
      await db.close();
    },
  );

  test(
    'staged sleep without awakenings scores WASO as 0 instead of unavailable',
    () async {
      final db = AppDatabase(
        NativeDatabase.memory(
          setup: (rawDb) => rawDb.execute('PRAGMA foreign_keys = ON;'),
        ),
      );
      final service = SleepPipelineService(database: db);

      final start = DateTime.utc(2026, 3, 1, 22);
      final batch = SleepRawIngestionBatch(
        sessions: [
          SleepIngestionSession(
            recordId: 'staged-zero-wake',
            startAtUtc: start,
            endAtUtc: start.add(const Duration(hours: 8)),
            platformSessionType: 'sleep',
            sourcePlatform: 'healthkit',
          ),
        ],
        stageSegments: [
          SleepIngestionStageSegment(
            recordId: 'seg-light',
            sessionRecordId: 'staged-zero-wake',
            startAtUtc: start,
            endAtUtc: start.add(const Duration(hours: 5)),
            platformStage: 'core',
            sourcePlatform: 'healthkit',
          ),
          SleepIngestionStageSegment(
            recordId: 'seg-deep',
            sessionRecordId: 'staged-zero-wake',
            startAtUtc: start.add(const Duration(hours: 5)),
            endAtUtc: start.add(const Duration(hours: 6, minutes: 30)),
            platformStage: 'deep',
            sourcePlatform: 'healthkit',
          ),
          SleepIngestionStageSegment(
            recordId: 'seg-rem',
            sessionRecordId: 'staged-zero-wake',
            startAtUtc: start.add(const Duration(hours: 6, minutes: 30)),
            endAtUtc: start.add(const Duration(hours: 8)),
            platformStage: 'rem',
            sourcePlatform: 'healthkit',
          ),
        ],
        heartRateSamples: const [],
      );

      await service.runImport(batch: batch);

      final analysis = await db.customSelect('''
        SELECT
          score,
          interruptions_count,
          interruptions_wake_minutes,
          score_completeness,
          score_breakdown_json
        FROM sleep_nightly_analyses
        WHERE session_id = 'staged-zero-wake'
        LIMIT 1
      ''').getSingle();

      expect(analysis.readNullable<double>('score'), isNotNull);
      expect(analysis.readNullable<int>('interruptions_count'), 0);
      expect(analysis.readNullable<int>('interruptions_wake_minutes'), 0);
      expect(
        analysis.readNullable<double>('score_completeness'),
        closeTo(0.90, 0.0001),
      );

      final breakdown = jsonDecode(
        analysis.read<String>('score_breakdown_json'),
      ) as Map<String, dynamic>;
      expect(
        (breakdown['wasoScore'] as num?)?.toDouble(),
        closeTo(100.0, 0.0001),
      );
      expect(
        (breakdown['continuityScore'] as num?)?.toDouble(),
        closeTo(100.0, 0.0001),
      );
      expect(breakdown['seScore'], isNull);

      await db.close();
    },
  );

  test('recomputeStoredHistory migrates staged zero-wake nights with null WASO once and is idempotent', () async {
    final db = AppDatabase(
      NativeDatabase.memory(
        setup: (rawDb) => rawDb.execute('PRAGMA foreign_keys = ON;'),
      ),
    );
    final service = SleepPipelineService(database: db);

    final start = DateTime.utc(2026, 3, 2, 22);
    final batch = SleepRawIngestionBatch(
      sessions: [
        SleepIngestionSession(
          recordId: 'legacy-zero-wake',
          startAtUtc: start,
          endAtUtc: start.add(const Duration(hours: 8)),
          platformSessionType: 'sleep',
          sourcePlatform: 'healthkit',
        ),
      ],
      stageSegments: [
        SleepIngestionStageSegment(
          recordId: 'legacy-seg-light',
          sessionRecordId: 'legacy-zero-wake',
          startAtUtc: start,
          endAtUtc: start.add(const Duration(hours: 5)),
          platformStage: 'core',
          sourcePlatform: 'healthkit',
        ),
        SleepIngestionStageSegment(
          recordId: 'legacy-seg-deep',
          sessionRecordId: 'legacy-zero-wake',
          startAtUtc: start.add(const Duration(hours: 5)),
          endAtUtc: start.add(const Duration(hours: 6, minutes: 30)),
          platformStage: 'deep',
          sourcePlatform: 'healthkit',
        ),
        SleepIngestionStageSegment(
          recordId: 'legacy-seg-rem',
          sessionRecordId: 'legacy-zero-wake',
          startAtUtc: start.add(const Duration(hours: 6, minutes: 30)),
          endAtUtc: start.add(const Duration(hours: 8)),
          platformStage: 'rem',
          sourcePlatform: 'healthkit',
        ),
      ],
      heartRateSamples: const [],
    );

    await service.runImport(batch: batch);

    // Simulate legacy stored v4 row affected by the bug where WASO/interruptions
    // were stored as NULL despite staged sleep segments.
    await db.customUpdate('''
        UPDATE sleep_nightly_analyses
        SET
          analysis_version = 'sleep-health-score-v4',
          interruptions_count = NULL,
          interruptions_wake_minutes = NULL,
          score_breakdown_json = '{"score":98.0,"state":"good","completeness":0.65,"durationScore":100.0,"deepScore":100.0,"remScore":90.0,"regularityValidDays":1,"regularityUsed":false,"regularityStable":false}'
        WHERE session_id = 'legacy-zero-wake'
        ''');

    expect(await service.recomputeStoredHistory(), 1);

    final migrated = await db.customSelect('''
        SELECT
          interruptions_count,
          interruptions_wake_minutes,
          score_completeness,
          score_breakdown_json
        FROM sleep_nightly_analyses
        WHERE session_id = 'legacy-zero-wake'
        LIMIT 1
      ''').getSingle();

    expect(migrated.readNullable<int>('interruptions_count'), 0);
    expect(migrated.readNullable<int>('interruptions_wake_minutes'), 0);
    expect(
      migrated.readNullable<double>('score_completeness'),
      closeTo(0.90, 0.0001),
    );
    final breakdown = jsonDecode(
      migrated.read<String>('score_breakdown_json'),
    ) as Map<String, dynamic>;
    expect(
      (breakdown['wasoScore'] as num?)?.toDouble(),
      closeTo(100.0, 0.0001),
    );
    expect(
      (breakdown['continuityScore'] as num?)?.toDouble(),
      closeTo(100.0, 0.0001),
    );

    expect(await service.recomputeStoredHistory(), 0);

    await db.close();
  });
  test(
    'incomplete staged timelines remain unknown after v4 migration',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      final service = SleepPipelineService(database: db);
      final start = DateTime.utc(2026, 3, 3, 22);
      final batch = SleepRawIngestionBatch(
        sessions: [
          SleepIngestionSession(
            recordId: 'gap',
            startAtUtc: start,
            endAtUtc: start.add(const Duration(hours: 8)),
            platformSessionType: 'sleep',
            sourcePlatform: 'healthkit',
          ),
        ],
        stageSegments: [
          SleepIngestionStageSegment(
            recordId: 'before-gap',
            sessionRecordId: 'gap',
            startAtUtc: start,
            endAtUtc: start.add(const Duration(hours: 3)),
            platformStage: 'core',
            sourcePlatform: 'healthkit',
          ),
          SleepIngestionStageSegment(
            recordId: 'after-gap',
            sessionRecordId: 'gap',
            startAtUtc: start.add(const Duration(hours: 4)),
            endAtUtc: start.add(const Duration(hours: 8)),
            platformStage: 'rem',
            sourcePlatform: 'healthkit',
          ),
        ],
        heartRateSamples: const [],
      );
      await service.runImport(
        batch: batch,
        analysisVersion: 'sleep-health-score-v4',
      );
      expect(await service.recomputeStoredHistory(), 1);
      final analysis = await db
          .customSelect(
            "SELECT interruptions_count, interruptions_wake_minutes, analysis_version "
            "FROM sleep_nightly_analyses WHERE session_id = 'gap'",
          )
          .getSingle();
      expect(analysis.readNullable<int>('interruptions_count'), isNull);
      expect(analysis.readNullable<int>('interruptions_wake_minutes'), isNull);
      expect(
        analysis.read<String>('analysis_version'),
        'sleep-health-score-v5',
      );
      expect(await service.recomputeStoredHistory(), 0);
      await db.close();
    },
  );
}
