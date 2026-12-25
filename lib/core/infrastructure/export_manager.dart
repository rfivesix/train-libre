// lib/core/infrastructure/export_manager.dart

import 'dart:io';
import 'dart:convert';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:excel_community/excel_community.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:intl/intl.dart';
import 'package:drift/drift.dart' as drift;
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../features/workout/data/sources/workout_local_data_source.dart';
import '../../features/workout/domain/models/workout_exercise_notes.dart';
import '../../data/database_helper.dart';
import 'catalog_state_prefs.dart';
import '../../services/health/steps_sync_service.dart';
import '../../services/health/health_models.dart';
import '../../features/diary/domain/models/food_entry.dart';
import '../../features/diary/domain/models/food_item.dart';
import '../../services/bls_food_catalog_refresh_service.dart';

// =============================================================================
// PURE DART DTOS FOR TYPE-SAFE ISOLATE MESSAGE PASSING
// =============================================================================

class NutritionRowDto {
  final String timestampStr;
  final String name;
  final String type;
  final int quantity;
  final double calories;
  final double protein;
  final double carbs;
  final double fat;
  final double sugar;
  final double fiber;
  final double caffeine;
  final int water;

  const NutritionRowDto({
    required this.timestampStr,
    required this.name,
    required this.type,
    required this.quantity,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    required this.sugar,
    required this.fiber,
    required this.caffeine,
    required this.water,
  });
}

class WorkoutRowDto {
  final String workoutName;
  final String exerciseName;
  final int setIndex;
  final double? weight;
  final int? reps;
  final int? rir;
  final double? rpe;
  final String? setNotes;
  final String? workoutComments;
  final int? exerciseBlock;
  final String? workoutExerciseNote;

  const WorkoutRowDto({
    required this.workoutName,
    required this.exerciseName,
    required this.setIndex,
    this.weight,
    this.reps,
    this.rir,
    this.rpe,
    this.setNotes,
    this.workoutComments,
    this.exerciseBlock,
    this.workoutExerciseNote,
  });
}

class PinnedNoteRowDto {
  final String scope;
  final String owner;
  final String exerciseName;
  final String note;

  const PinnedNoteRowDto({
    required this.scope,
    required this.owner,
    required this.exerciseName,
    required this.note,
  });
}

class SleepRowDto {
  final String nightDate;
  final String startTimeIso;
  final String endTimeIso;
  final int totalSleepMinutes;
  final double deepMinutes;
  final double lightMinutes;
  final double remMinutes;
  final double awakeMinutes;
  final double score;

  const SleepRowDto({
    required this.nightDate,
    required this.startTimeIso,
    required this.endTimeIso,
    required this.totalSleepMinutes,
    required this.deepMinutes,
    required this.lightMinutes,
    required this.remMinutes,
    required this.awakeMinutes,
    required this.score,
  });
}

class HealthStepSegmentDto {
  final String provider;
  final String? sourceId;
  final DateTime startAt;
  final DateTime endAt;
  final int stepCount;

  const HealthStepSegmentDto({
    required this.provider,
    this.sourceId,
    required this.startAt,
    required this.endAt,
    required this.stepCount,
  });
}

class PulseHourlyAggregateDto {
  final DateTime bucketStart;
  final double minBpm;
  final double maxBpm;
  final double sumBpm;
  final int sampleCount;

  const PulseHourlyAggregateDto({
    required this.bucketStart,
    required this.minBpm,
    required this.maxBpm,
    required this.sumBpm,
    required this.sampleCount,
  });
}

class WorkoutHeartRateDto {
  final double min;
  final double max;
  final double avg;

  const WorkoutHeartRateDto({
    required this.min,
    required this.max,
    required this.avg,
  });
}

class MeasurementRowDto {
  final DateTime timestamp;
  final String type;
  final double value;
  final String unit;

  const MeasurementRowDto({
    required this.timestamp,
    required this.type,
    required this.value,
    required this.unit,
  });
}

/// One relational data table included in the complete workbook export.
///
/// Values are normalized to Excel-safe scalar types before this object is
/// sent to the workbook-generation isolate. Nested JSON values remain JSON
/// text so their complete content can still be inspected or copied.
class WorkbookTableDto {
  final String name;
  final List<String> columns;
  final List<List<Object?>> rows;

  const WorkbookTableDto({
    required this.name,
    required this.columns,
    required this.rows,
  });
}

class ExcelExportData {
  final List<NutritionRowDto> nutritionRows;
  final List<WorkoutRowDto> workoutRows;
  final List<SleepRowDto> sleepRows;
  final List<HealthStepSegmentDto> stepSegments;
  final List<PulseHourlyAggregateDto> pulseAggregates;
  final Map<String, WorkoutHeartRateDto> workoutHeartRatesByDay;
  final StepsSourcePolicy stepsSourcePolicy;
  final List<MeasurementRowDto> measurementRows;
  final List<PinnedNoteRowDto> pinnedNoteRows;
  final List<WorkbookTableDto> completeDataSheets;

  const ExcelExportData({
    required this.nutritionRows,
    required this.workoutRows,
    required this.sleepRows,
    required this.stepSegments,
    required this.pulseAggregates,
    required this.workoutHeartRatesByDay,
    required this.stepsSourcePolicy,
    required this.measurementRows,
    required this.pinnedNoteRows,
    required this.completeDataSheets,
  });
}

class _WorkbookTableSpec {
  const _WorkbookTableSpec(
    this.tableName,
    this.sheetName, {
    this.query,
    this.excludedColumns = const {},
  });

  final String tableName;
  final String sheetName;
  final String? query;
  final Set<String> excludedColumns;
}

// =============================================================================
// MAIN EXPORT MANAGER
// =============================================================================

class ExportManager {
  static const List<_WorkbookTableSpec> _completeWorkbookTables = [
    _WorkbookTableSpec(
      'profiles',
      'profiles',
      excludedColumns: {'profile_image_path'},
    ),
    _WorkbookTableSpec('app_settings', 'app_settings'),
    _WorkbookTableSpec(
      'exercises',
      'custom_exercises',
      excludedColumns: {'image_path'},
      query: '''
        SELECT e.* FROM exercises e
        WHERE e.is_custom = 1 OR e.id IN (
          SELECT exercise_id FROM routine_exercises
          UNION SELECT exercise_id FROM set_logs WHERE exercise_id IS NOT NULL
          UNION SELECT exercise_id FROM pinned_exercise_notes
        )
      ''',
    ),
    _WorkbookTableSpec(
      'exercise_translations',
      'exercise_translations',
      query: '''
        SELECT t.* FROM exercise_translations t
        JOIN exercises e ON e.id = t.exercise_id
        WHERE e.is_custom = 1 OR e.id IN (
          SELECT exercise_id FROM routine_exercises
          UNION SELECT exercise_id FROM set_logs WHERE exercise_id IS NOT NULL
          UNION SELECT exercise_id FROM pinned_exercise_notes
        )
      ''',
    ),
    _WorkbookTableSpec('routine_folders', 'routine_folders'),
    _WorkbookTableSpec('routines', 'routines'),
    _WorkbookTableSpec('routine_exercises', 'routine_exercises'),
    _WorkbookTableSpec('routine_set_templates', 'routine_set_templates'),
    _WorkbookTableSpec(
      'workout_logs',
      'workout_logs',
      excludedColumns: {'photo_path', 'photo_thumb_path', 'photo_extra_paths'},
    ),
    _WorkbookTableSpec('set_logs', 'set_logs'),
    _WorkbookTableSpec('cardio_activities', 'cardio_activities'),
    _WorkbookTableSpec('cardio_samples', 'cardio_samples'),
    _WorkbookTableSpec(
      'products',
      'food_items',
      query: '''
        SELECT p.* FROM products p
        WHERE p.source = 'user' OR p.id IN (
          SELECT product_id FROM nutrition_logs WHERE product_id IS NOT NULL
          UNION SELECT product_id FROM meal_items WHERE product_id IS NOT NULL
          UNION SELECT referenced_product.id FROM products referenced_product
            JOIN nutrition_logs n ON n.legacy_barcode = referenced_product.barcode
          UNION SELECT referenced_product.id FROM products referenced_product
            JOIN meal_items m ON m.product_barcode = referenced_product.barcode
        )
      ''',
    ),
    _WorkbookTableSpec('off_products_archive', 'food_snapshots'),
    _WorkbookTableSpec('nutrition_logs', 'nutrition_logs'),
    _WorkbookTableSpec('fluid_logs', 'fluid_logs'),
    _WorkbookTableSpec('supplements', 'supplements'),
    _WorkbookTableSpec('supplement_logs', 'supplement_logs'),
    _WorkbookTableSpec('measurements', 'measurements'),
    _WorkbookTableSpec(
      'meal_entries',
      'meal_entries',
      excludedColumns: {'photo_path', 'photo_thumb_path'},
    ),
    _WorkbookTableSpec('meals', 'saved_meals'),
    _WorkbookTableSpec('meal_items', 'saved_meal_items'),
    _WorkbookTableSpec('favorites', 'food_favorites'),
    _WorkbookTableSpec('daily_goals_history', 'daily_goals_history'),
    _WorkbookTableSpec(
      'supplement_settings_history',
      'supplement_settings_history',
    ),
    _WorkbookTableSpec(
      'health_step_segments',
      'health_step_segments',
      excludedColumns: {'source_id', 'external_key'},
    ),
    _WorkbookTableSpec('workout_exercise_logs', 'workout_exercise_logs'),
    _WorkbookTableSpec('pinned_exercise_notes', 'pinned_exercise_notes'),
    _WorkbookTableSpec('user_food_overrides', 'user_food_overrides'),
    _WorkbookTableSpec(
      'user_food_override_translations',
      'food_override_translations',
    ),
    _WorkbookTableSpec('user_goals', 'user_goals'),
    _WorkbookTableSpec('goal_events', 'goal_events'),
    _WorkbookTableSpec('goal_reviews', 'goal_reviews'),
    _WorkbookTableSpec('training_plans', 'training_plans'),
    _WorkbookTableSpec('training_plan_revisions', 'training_plan_revisions'),
    _WorkbookTableSpec(
      'training_plan_activations',
      'training_plan_activations',
    ),
    _WorkbookTableSpec(
      'training_plan_occurrences',
      'training_plan_occurrences',
    ),
    _WorkbookTableSpec(
      'sleep_canonical_sessions',
      'sleep_sessions',
      excludedColumns: {'source_app_id', 'source_record_hash'},
    ),
    _WorkbookTableSpec(
      'sleep_canonical_stage_segments',
      'sleep_stages',
      excludedColumns: {'source_app_id', 'source_record_hash'},
    ),
    _WorkbookTableSpec(
      'sleep_canonical_heart_rate_samples',
      'sleep_heart_rate',
      excludedColumns: {'source_app_id', 'source_record_hash'},
    ),
    _WorkbookTableSpec(
      'sleep_nightly_analyses',
      'sleep_analyses',
      excludedColumns: {'source_app_id', 'source_record_hash'},
    ),
    _WorkbookTableSpec('pulse_hourly_aggregates', 'pulse_hourly_aggregates'),
    _WorkbookTableSpec(
      'pulse_hrv_samples',
      'pulse_hrv_samples',
      excludedColumns: {'native_id', 'source_id'},
    ),
    _WorkbookTableSpec('posts', 'shared_posts'),
    _WorkbookTableSpec('social_interactions', 'social_interactions'),
  ];

  /// Shared table allowlist so new persistence domains are considered
  /// explicitly instead of silently disappearing from the analysis export.
  @visibleForTesting
  static List<String> get completeWorkbookTableNames =>
      List.unmodifiable(_completeWorkbookTables.map((spec) => spec.tableName));

  @visibleForTesting
  static Future<List<WorkbookTableDto>> collectCompleteDataSheetsForTesting({
    required DatabaseHelper databaseHelper,
    SharedPreferences? preferences,
    List<FoodEntry>? foodEntries,
    List<BlsNutrientFact>? nutrientFacts,
    bool? catalogAvailable,
  }) => _collectCompleteDataSheets(
    databaseHelper: databaseHelper,
    preferences: preferences,
    foodEntries: foodEntries,
    nutrientFacts: nutrientFacts,
    catalogAvailable: catalogAvailable,
  );

  @visibleForTesting
  static List<int>? buildWorkbookForTesting(ExcelExportData data) =>
      _generateExcelIsolate(data);

  static Future<List<WorkbookTableDto>> _collectCompleteDataSheets({
    required DatabaseHelper databaseHelper,
    SharedPreferences? preferences,
    List<FoodEntry>? foodEntries,
    List<BlsNutrientFact>? nutrientFacts,
    bool? catalogAvailable,
  }) async {
    final dbInst = databaseHelper.dbInstance;
    final sheets = <WorkbookTableDto>[];

    for (final spec in _completeWorkbookTables) {
      if (!RegExp(r'^[a-zA-Z0-9_]+$').hasMatch(spec.tableName)) continue;
      final query = spec.query ?? 'SELECT * FROM ${spec.tableName}';
      final rows = await dbInst.customSelect(query).get();
      final pragmaRows = await dbInst
          .customSelect('PRAGMA table_info(${spec.tableName})')
          .get();
      final columns = pragmaRows
          .map((row) => row.read<String>('name'))
          .where((name) => !spec.excludedColumns.contains(name))
          .toList(growable: false);
      sheets.add(
        WorkbookTableDto(
          name: spec.sheetName,
          columns: columns,
          rows: rows
              .map(
                (row) => columns
                    .map(
                      (column) => _normalizeWorkbookValue(
                        spec.tableName,
                        column,
                        row.data[column],
                      ),
                    )
                    .toList(growable: false),
              )
              .toList(growable: false),
        ),
      );
    }

    final prefs = preferences ?? await SharedPreferences.getInstance();
    final preferenceRows = <List<Object?>>[];
    final preferenceKeys = prefs.getKeys().toList()..sort();
    for (final key in preferenceKeys) {
      final lowerKey = key.toLowerCase();
      if (!_shouldExportPreference(key, lowerKey)) continue;
      preferenceRows.add([
        key,
        prefs.get(key) == null ? '' : prefs.get(key).runtimeType.toString(),
        _normalizeWorkbookValue('preferences', 'value', prefs.get(key)),
      ]);
    }
    sheets.add(
      WorkbookTableDto(
        name: 'app_preferences',
        columns: const ['key', 'value_type', 'value'],
        rows: preferenceRows,
      ),
    );

    // The backup query also resolves older rows whose barcode is null but
    // whose product_id still points at a BLS food. That relationship is needed
    // for micronutrients as well as for restoring the diary.
    final entries =
        foodEntries ?? await databaseHelper.getAllFoodEntriesForBackup();
    final blsEntries = entries
        .where((entry) => entry.barcode.startsWith('bls:'))
        .where((entry) => entry.quantityInGrams > 0)
        .toList(growable: false);
    final installed =
        catalogAvailable ??
        (blsEntries.isEmpty
            ? true
            : await BlsFoodCatalogRefreshService.instance.isInstalled());
    final facts =
        nutrientFacts ??
        (blsEntries.isEmpty
            ? const <BlsNutrientFact>[]
            : await const BlsNutrientRepository().getFactsForBarcodes(
                blsEntries.map((entry) => entry.barcode),
                kIsWeb ? 'en' : Platform.localeName.split(RegExp('[-_]')).first,
              ));
    sheets.addAll(_micronutrientSheets(blsEntries, facts, installed));
    return sheets;
  }

  static List<WorkbookTableDto> _micronutrientSheets(
    List<FoodEntry> entries,
    List<BlsNutrientFact> facts,
    bool catalogAvailable,
  ) {
    final factsByBarcode = <String, List<BlsNutrientFact>>{};
    for (final fact in facts) {
      factsByBarcode.putIfAbsent(fact.barcode, () => []).add(fact);
    }

    final nutrientRows = <List<Object?>>[];
    final coverageRows = <List<Object?>>[];
    for (final entry in entries) {
      final entryFacts = factsByBarcode[entry.barcode] ?? const [];
      coverageRows.add([
        entry.id,
        entry.mealEntryId,
        entry.timestamp.toIso8601String(),
        entry.barcode,
        entry.quantityInGrams,
        catalogAvailable ? 1 : 0,
        entryFacts.length,
      ]);
      for (final fact in entryFacts) {
        nutrientRows.add([
          entry.id,
          entry.mealEntryId,
          entry.timestamp.toIso8601String(),
          entry.barcode,
          entry.quantityInGrams,
          fact.code,
          fact.name,
          fact.group,
          fact.unit,
          fact.value,
          fact.value == null ? null : fact.value! * entry.quantityInGrams / 100,
          fact.valueText,
          fact.origin,
          fact.reference,
        ]);
      }
    }

    return [
      WorkbookTableDto(
        name: 'micronutrients',
        columns: const [
          'food_entry_id',
          'meal_entry_id',
          'consumed_at',
          'barcode',
          'quantity_g',
          'nutrient_code',
          'nutrient_name',
          'nutrient_group',
          'unit',
          'value_per_100g',
          'consumed_amount',
          'value_text',
          'origin',
          'reference',
        ],
        rows: nutrientRows,
      ),
      WorkbookTableDto(
        name: 'micronutrient_coverage',
        columns: const [
          'food_entry_id',
          'meal_entry_id',
          'consumed_at',
          'barcode',
          'quantity_g',
          'bls_catalog_available',
          'nutrient_facts_exported',
        ],
        rows: coverageRows,
      ),
    ];
  }

  static Object? _normalizeWorkbookValue(
    String tableName,
    String columnName,
    Object? value,
  ) {
    if (value == null) return null;
    if (value is DateTime) return value.toUtc().toIso8601String();
    if (value is bool) return value ? 1 : 0;
    if (value is Uint8List) return base64Encode(value);
    if (tableName == 'meal_entries' &&
        columnName == 'capture_meta' &&
        value is String) {
      return _removeLocalMediaReferences(value);
    }
    if (value is List || value is Map) return jsonEncode(value);

    if (value is int && _isTimestampColumn(tableName, columnName)) {
      return DateTime.fromMillisecondsSinceEpoch(
        value,
        isUtc: true,
      ).toIso8601String();
    }
    return value;
  }

  static bool _shouldExportPreference(String key, String lowerKey) {
    const excludedPreferenceKeys = {
      'ai_meal_scan_diagnostics_v1',
      'perf_jank_stats_v1',
      'perf_startup_trace_v1',
    };
    return !key.startsWith('ai_api_key_') &&
        !CatalogStatePrefs.isCatalogStateKey(key) &&
        !lowerKey.startsWith('bls_food_catalog_') &&
        !lowerKey.startsWith('auto_backup_') &&
        !lowerKey.startsWith('last_auto_backup_') &&
        !excludedPreferenceKeys.contains(lowerKey) &&
        !lowerKey.contains('telemetry') &&
        !lowerKey.contains('posthog') &&
        !lowerKey.contains('device_id') &&
        !lowerKey.contains('installation_id') &&
        !lowerKey.contains('api_key') &&
        !lowerKey.contains('secret') &&
        !lowerKey.contains('password') &&
        !lowerKey.contains('token') &&
        !lowerKey.contains('path') &&
        !lowerKey.contains('uri') &&
        !lowerKey.contains('directory');
  }

  static String _removeLocalMediaReferences(String value) {
    try {
      final decoded = jsonDecode(value);
      if (decoded is Map) {
        final sanitized = Map<String, dynamic>.from(decoded)
          ..remove('extra_photos');
        return jsonEncode(sanitized);
      }
    } catch (_) {
      // Keep malformed capture metadata available as stored text.
    }
    return value;
  }

  static bool _isTimestampColumn(String tableName, String columnName) {
    if (tableName.startsWith('pulse_') && columnName.endsWith('_ms')) {
      return true;
    }
    if (tableName.startsWith('sleep_') &&
        !const {
          'regularity_valid_days',
          'interruptions_count',
        }.contains(columnName) &&
        !columnName.endsWith('_minutes') &&
        columnName != 'id' &&
        columnName != 'session_id' &&
        columnName != 'raw_import_id') {
      return columnName.endsWith('_at') ||
          columnName.endsWith('_at_ms') ||
          columnName.endsWith('_date');
    }
    const dateColumns = {
      'created_at',
      'updated_at',
      'deleted_at',
      'birthday',
      'last_used_at',
      'start_time',
      'end_time',
      'consumed_at',
      'taken_at',
      'date',
      'start_date',
      'started_on',
      'paused_on',
      'effective_on',
      'ended_on',
      'scheduled_on',
      'resolved_at',
      'start_at',
      'end_at',
      'occurred_at',
      'window_start',
      'window_end',
      'baseline_date',
      'target_date',
      'retired_at',
      'imported_at',
      'normalized_at',
      'sampled_at',
      'analyzed_at',
    };
    return dateColumns.contains(columnName);
  }

  static Future<Map<String, double>?> _getWorkoutHeartRate(
    String workoutLogId,
    DateTime startTime,
    DateTime endTime,
  ) async {
    final dbInst = DatabaseHelper.instance.dbInstance;
    // 1. Try to read from cardio_samples
    try {
      final rows = await dbInst
          .customSelect(
            '''
        SELECT s.data_json
        FROM cardio_activities a
        JOIN cardio_samples s ON a.id = s.cardio_activity_id
        WHERE a.workout_log_id = ? AND s.data_type = 'HeartRate'
      ''',
            variables: [drift.Variable<String>(workoutLogId)],
          )
          .get();
      if (rows.isNotEmpty) {
        final dataJson = rows.first.read<String>('data_json');
        final decoded = jsonDecode(dataJson);
        if (decoded is List && decoded.isNotEmpty) {
          double min = double.infinity;
          double max = double.negativeInfinity;
          double sum = 0;
          int count = 0;
          for (final item in decoded) {
            double? bpm;
            if (item is num) {
              bpm = item.toDouble();
            } else if (item is Map) {
              bpm = (item['bpm'] ?? item['value'])?.toDouble();
            }
            if (bpm != null && bpm > 0) {
              min = math.min(min, bpm);
              max = math.max(max, bpm);
              sum += bpm;
              count++;
            }
          }
          if (count > 0) {
            return {'min': min, 'max': max, 'avg': sum / count};
          }
        }
      }
    } catch (_) {}

    // 2. Fallback to overlapping pulse aggregates
    try {
      final startMs = startTime.millisecondsSinceEpoch;
      final endMs = endTime.millisecondsSinceEpoch;
      final rows = await dbInst
          .customSelect(
            '''
        SELECT min_bpm, max_bpm, sum_bpm, sample_count
        FROM pulse_hourly_aggregates
        WHERE bucket_end_ms > ? AND bucket_start_ms < ?
      ''',
            variables: [
              drift.Variable<int>(startMs),
              drift.Variable<int>(endMs),
            ],
          )
          .get();
      if (rows.isNotEmpty) {
        double min = double.infinity;
        double max = double.negativeInfinity;
        double sum = 0;
        int totalCount = 0;
        for (final r in rows) {
          final count = r.read<num>('sample_count').toInt();
          if (count > 0) {
            min = math.min(min, r.read<double>('min_bpm'));
            max = math.max(max, r.read<double>('max_bpm'));
            sum += r.read<double>('sum_bpm');
            totalCount += count;
          }
        }
        if (totalCount > 0) {
          return {'min': min, 'max': max, 'avg': sum / totalCount};
        }
      }
    } catch (_) {}

    return null;
  }

  static Future<void> exportToExcel() async {
    final foodHelper = DatabaseHelper.instance;
    final dbInst = foodHelper.dbInstance;

    // -------------------------------------------------------------------------
    // 1. Pre-fetch Nutrition Sheet Data
    // -------------------------------------------------------------------------
    final entries = await foodHelper.getAllFoodEntries();
    final fluidEntries = await foodHelper.getAllFluidEntries();

    // O(N) single-pass iteration to extract unique IDs without intermediate list allocations
    final Set<int> archiveIdsSet = {};
    final Set<String> barcodesSet = {};

    for (final entry in entries) {
      if (entry.archiveLocalId != null) {
        archiveIdsSet.add(entry.archiveLocalId!);
      } else {
        barcodesSet.add(entry.barcode);
      }
    }

    final Map<int, FoodItem> archiveProductsMap = {};
    final Map<String, FoodItem> legacyProductsMap = {};

    if (archiveIdsSet.isNotEmpty) {
      final archiveIds = archiveIdsSet.toList();
      final archivedProducts = await foodHelper.productLocalDataSource
          .getProductsByArchiveIds(archiveIds);
      archiveProductsMap.addAll(archivedProducts);
    }

    if (barcodesSet.isNotEmpty) {
      final barcodes = barcodesSet.toList();
      final legacyProducts = await foodHelper.productLocalDataSource
          .getProductsByBarcodes(barcodes);
      for (final p in legacyProducts) {
        legacyProductsMap[p.barcode] = p;
      }
    }

    final List<NutritionRowDto> nutritionRows = [];
    for (var entry in entries) {
      final p = entry.archiveLocalId != null
          ? archiveProductsMap[entry.archiveLocalId!]
          : legacyProductsMap[entry.barcode];
      if (p != null) {
        final ratio = entry.quantityInGrams / 100.0;
        nutritionRows.add(
          NutritionRowDto(
            timestampStr: DateFormat('yyyy-MM-dd HH:mm')
                .format(entry.timestamp),
            name: p.name,
            type: 'Essen',
            quantity: entry.quantityInGrams.toInt(),
            calories: p.calories * ratio,
            protein: p.protein * ratio,
            carbs: p.carbs * ratio,
            fat: p.fat * ratio,
            sugar: (p.sugar ?? 0.0) * ratio,
            fiber: (p.fiber ?? 0.0) * ratio,
            caffeine:
                (p.caffeineMgPer100g ?? p.caffeineMgPer100ml ?? 0.0) * ratio,
            water: 0,
          ),
        );
      }
    }

    for (var entry in fluidEntries) {
      final ratio = entry.quantityInMl / 100.0;
      nutritionRows.add(
        NutritionRowDto(
          timestampStr: DateFormat('yyyy-MM-dd HH:mm').format(entry.timestamp),
          name: entry.name,
          type: 'Trinken',
          quantity: entry.quantityInMl.toInt(),
          calories: (entry.kcal ?? 0) * ratio,
          protein: 0.0,
          carbs: (entry.carbsPer100ml ?? 0.0) * ratio,
          fat: 0.0,
          sugar: (entry.sugarPer100ml ?? 0.0) * ratio,
          fiber: 0.0,
          caffeine: (entry.caffeinePer100ml ?? 0.0) * ratio,
          water: entry.quantityInMl.toInt(),
        ),
      );
    }

    // -------------------------------------------------------------------------
    // 2. Pre-fetch Workouts Sheet Data
    // -------------------------------------------------------------------------
    final workoutHelper = WorkoutLocalDataSource.instance;
    final allWorkoutLogs = await workoutHelper.getFullWorkoutLogs();

    final List<WorkoutRowDto> workoutRows = [];
    for (var log in allWorkoutLogs) {
      final workoutName = log.routineName != null
          ? "${log.routineName} (${DateFormat('yyyy-MM-dd').format(log.startTime)})"
          : "Workout (${DateFormat('yyyy-MM-dd HH:mm').format(log.startTime)})";

      final exerciseSetCounts = <String, int>{};
      for (var set in log.sets) {
        final exercise = set.exerciseName;
        final setIndex = (exerciseSetCounts[exercise] ?? 0) + 1;
        exerciseSetCounts[exercise] = setIndex;

        workoutRows.add(
          WorkoutRowDto(
            workoutName: workoutName,
            exerciseName: set.exerciseName,
            setIndex: setIndex,
            weight: set.weightKg,
            reps: set.reps,
            rir: set.rir,
            rpe: set.rpe,
            setNotes: set.notes,
            workoutComments: log.notes,
            exerciseBlock: set.exerciseBlock,
            workoutExerciseNote: log.exerciseNotesByBlock[set.exerciseBlock] == null
                ? null
                : WorkoutExerciseNotes.display(log.exerciseNotesByBlock[set.exerciseBlock]!),
          ),
        );
      }
    }

    final pinnedNoteQuery = await dbInst.customSelect('''
      SELECT 'exercise' AS scope, '' AS owner,
             COALESCE(te.name, e.id) AS exercise_name, pn.notes AS note
      FROM pinned_exercise_notes pn
      JOIN exercises e ON e.id = pn.exercise_id
      LEFT JOIN exercise_translations te
        ON te.exercise_id = e.id AND te.language_code = 'en'
      UNION ALL
      SELECT 'routine' AS scope, r.name AS owner,
             COALESCE(tr.name, e.id) AS exercise_name, re.notes AS note
      FROM routine_exercises re
      JOIN routines r ON r.id = re.routine_id
      JOIN exercises e ON e.id = re.exercise_id
      LEFT JOIN exercise_translations tr
        ON tr.exercise_id = e.id AND tr.language_code = 'en'
      WHERE re.notes IS NOT NULL AND TRIM(re.notes) <> ''
      ORDER BY scope, owner, exercise_name
    ''').get();
    final pinnedNoteRows = pinnedNoteQuery
        .map(
          (row) => PinnedNoteRowDto(
            scope: row.read<String>('scope'),
            owner: row.read<String>('owner'),
            exerciseName: row.read<String>('exercise_name'),
            note: row.read<String>('note'),
          ),
        )
        .toList(growable: false);

    // -------------------------------------------------------------------------
    // 3. Pre-fetch Sleep Sheet Data
    // -------------------------------------------------------------------------
    final List<SleepRowDto> sleepRows = [];
    try {
      final sleepRowsFromDb = await dbInst.customSelect('''
        SELECT a.*, s.started_at, s.ended_at
        FROM sleep_nightly_analyses a
        JOIN sleep_canonical_sessions s ON a.session_id = s.id
        ORDER BY a.night_date ASC
      ''').get();

      final stageRows = await dbInst.customSelect('''
        SELECT session_id, stage, started_at, ended_at
        FROM sleep_canonical_stage_segments
      ''').get();

      final Map<String, Map<String, double>> sessionStages = {};
      for (final row in stageRows) {
        final sessionId = row.read<String>('session_id');
        final stage = row.read<String>('stage').toLowerCase();
        final startedAt = row.read<int>('started_at');
        final endedAt = row.read<int>('ended_at');
        final minutes = (endedAt - startedAt) / 60000.0;
        sessionStages.putIfAbsent(sessionId, () => {});

        String canonicalStage = 'light';
        if (stage.contains('deep')) {
          canonicalStage = 'deep';
        } else if (stage.contains('rem')) {
          canonicalStage = 'rem';
        } else if (stage.contains('awake') || stage.contains('wake')) {
          canonicalStage = 'awake';
        }

        sessionStages[sessionId]![canonicalStage] =
            (sessionStages[sessionId]![canonicalStage] ?? 0.0) + minutes;
      }

      for (final r in sleepRowsFromDb) {
        final sessionId = r.read<String>('session_id');
        final startTime = DateTime.fromMillisecondsSinceEpoch(
          r.read<int>('started_at'),
        );
        final endTime = DateTime.fromMillisecondsSinceEpoch(
          r.read<int>('ended_at'),
        );
        final stages = sessionStages[sessionId] ?? {};

        sleepRows.add(
          SleepRowDto(
            nightDate: r.read<String>('night_date'),
            startTimeIso: startTime.toIso8601String(),
            endTimeIso: endTime.toIso8601String(),
            totalSleepMinutes: r.readNullable<int>('total_sleep_minutes') ?? 0,
            deepMinutes: (stages['deep'] ?? 0.0),
            lightMinutes: (stages['light'] ?? 0.0),
            remMinutes: (stages['rem'] ?? 0.0),
            awakeMinutes: (stages['awake'] ?? 0.0),
            score: r.readNullable<double>('score') ?? 0.0,
          ),
        );
      }
    } catch (_) {}

    // -------------------------------------------------------------------------
    // 4. Pre-fetch Activity & Biometrics Sheet Data
    // -------------------------------------------------------------------------
    List<HealthStepSegmentDto> stepSegments = [];
    List<PulseHourlyAggregateDto> pulseAggregates = [];
    Map<String, WorkoutHeartRateDto> workoutHeartRatesByDay = {};
    StepsSourcePolicy stepsSourcePolicy = StepsSourcePolicy.autoDominant;

    try {
      final stepSegmentsRows = await dbInst
          .select(dbInst.healthStepSegments)
          .get();
      stepSegments = stepSegmentsRows
          .map(
            (s) => HealthStepSegmentDto(
              provider: s.provider,
              sourceId: s.sourceId,
              startAt: s.startAt,
              endAt: s.endAt,
              stepCount: s.stepCount,
            ),
          )
          .toList();

      final pulseRows = await dbInst.customSelect('''
        SELECT bucket_start_ms, min_bpm, max_bpm, sum_bpm, sample_count
        FROM pulse_hourly_aggregates
      ''').get();
      pulseAggregates = pulseRows
          .map(
            (r) => PulseHourlyAggregateDto(
              bucketStart: DateTime.fromMillisecondsSinceEpoch(
                r.read<int>('bucket_start_ms'),
              ),
              minBpm: r.read<double>('min_bpm'),
              maxBpm: r.read<double>('max_bpm'),
              sumBpm: r.read<double>('sum_bpm'),
              sampleCount: r.read<num>('sample_count').toInt(),
            ),
          )
          .toList();

      final workoutListForHr = await dbInst.customSelect('''
        SELECT id, start_time, end_time
        FROM workout_logs
        WHERE status = 'completed' AND end_time IS NOT NULL
      ''').get();

      final Map<String, List<Map<String, double>>> workoutHrByDate = {};
      for (final w in workoutListForHr) {
        final wId = w.read<String>('id');
        final startTime = DateTime.fromMillisecondsSinceEpoch(
          w.read<int>('start_time'),
        );
        final endTime = DateTime.fromMillisecondsSinceEpoch(
          w.read<int>('end_time'),
        );
        final day = DateFormat('yyyy-MM-dd')
            .format(startTime.toLocal()); // local timezone date

        final hr = await _getWorkoutHeartRate(wId, startTime, endTime);
        if (hr != null) {
          workoutHrByDate.putIfAbsent(day, () => []).add(hr);
        }
      }

      for (final entry in workoutHrByDate.entries) {
        final day = entry.key;
        double min = double.infinity;
        double max = double.negativeInfinity;
        double sum = 0;
        int count = 0;
        for (final hr in entry.value) {
          min = math.min(min, hr['min']!);
          max = math.max(max, hr['max']!);
          sum += hr['avg']!;
          count++;
        }
        if (count > 0) {
          workoutHeartRatesByDay[day] = WorkoutHeartRateDto(
            min: min,
            max: max,
            avg: sum / count,
          );
        }
      }

      try {
        stepsSourcePolicy = await StepsSyncService().getSourcePolicy();
      } catch (_) {}
    } catch (_) {}

    // -------------------------------------------------------------------------
    // 5. Pre-fetch Measurements Sheet Data
    // -------------------------------------------------------------------------
    final List<MeasurementRowDto> measurementRows = [];
    try {
      final sessions = await foodHelper.getMeasurementSessions();
      for (final s in sessions) {
        for (final m in s.measurements) {
          measurementRows.add(
            MeasurementRowDto(
              timestamp: s.timestamp,
              type: m.type,
              value: m.value,
              unit: m.unit,
            ),
          );
        }
      }
    } catch (_) {}

    // -------------------------------------------------------------------------
    // 6. Package and Spawn Background Isolate
    // -------------------------------------------------------------------------
    final data = ExcelExportData(
      nutritionRows: nutritionRows,
      workoutRows: workoutRows,
      sleepRows: sleepRows,
      stepSegments: stepSegments,
      pulseAggregates: pulseAggregates,
      workoutHeartRatesByDay: workoutHeartRatesByDay,
      stepsSourcePolicy: stepsSourcePolicy,
      measurementRows: measurementRows,
      pinnedNoteRows: pinnedNoteRows,
      completeDataSheets: await _collectCompleteDataSheets(
        databaseHelper: foodHelper,
      ),
    );

    final bytes = await compute(_generateExcelIsolate, data);

    // Save and Share
    if (bytes != null) {
      final tempDir = await getTemporaryDirectory();
      final file = File(
        '${tempDir.path}/train_libre_complete_export_${DateFormat('yyyyMMdd_HHmmss').format(DateTime.now())}.xlsx',
      );
      await file.writeAsBytes(bytes);

      try {
        await SharePlus.instance.share(
          ShareParams(
            files: [
              XFile(
                file.path,
                mimeType: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
              ),
            ],
            subject: 'Train Libre Complete Data Export',
            sharePositionOrigin: _sharePositionOrigin(),
          ),
        );
      } finally {
        if (await file.exists()) await file.delete();
      }
    }
  }

  // =============================================================================
  // BACKGROUND ISOLATE GENERATOR
  // =============================================================================

  static List<int>? _generateExcelIsolate(ExcelExportData data) {
    final excel = Excel.createExcel();
    excel.delete('Sheet1'); // Remove default sheet

    void writeCell(Sheet sheet, int col, int row, CellValue? value) {
      if (value != null) {
        sheet
                .cell(
                  CellIndex.indexByColumnRow(columnIndex: col, rowIndex: row),
                )
                .value =
            value;
      }
    }

    // -------------------------------------------------------------------------
    // 1. Nutrition Sheet
    // -------------------------------------------------------------------------
    final nutritionSheet = excel['Nutrition'];
    final nutritionHeaders = [
      'Zeitpunkt',
      'Name/Food',
      'Typ (Essen/Trinken)',
      'Menge (g/ml)',
      'Kalorien (kcal)',
      'Protein (g)',
      'Kohlenhydrate (g)',
      'Fett (g)',
      'Zucker (g)',
      'Ballaststoffe (g)',
      'Koffein (mg)',
      'Wasser/Flüssigkeit (ml)',
    ];
    for (int col = 0; col < nutritionHeaders.length; col++) {
      writeCell(nutritionSheet, col, 0, TextCellValue(nutritionHeaders[col]));
    }

    for (int r = 0; r < data.nutritionRows.length; r++) {
      final rowData = data.nutritionRows[r];
      final rowIndex = r + 1;
      writeCell(
        nutritionSheet,
        0,
        rowIndex,
        TextCellValue(rowData.timestampStr),
      );
      writeCell(nutritionSheet, 1, rowIndex, TextCellValue(rowData.name));
      writeCell(nutritionSheet, 2, rowIndex, TextCellValue(rowData.type));
      writeCell(nutritionSheet, 3, rowIndex, IntCellValue(rowData.quantity));
      writeCell(nutritionSheet, 4, rowIndex, DoubleCellValue(rowData.calories));
      writeCell(nutritionSheet, 5, rowIndex, DoubleCellValue(rowData.protein));
      writeCell(nutritionSheet, 6, rowIndex, DoubleCellValue(rowData.carbs));
      writeCell(nutritionSheet, 7, rowIndex, DoubleCellValue(rowData.fat));
      writeCell(nutritionSheet, 8, rowIndex, DoubleCellValue(rowData.sugar));
      writeCell(nutritionSheet, 9, rowIndex, DoubleCellValue(rowData.fiber));
      writeCell(
        nutritionSheet,
        10,
        rowIndex,
        DoubleCellValue(rowData.caffeine),
      );
      writeCell(nutritionSheet, 11, rowIndex, IntCellValue(rowData.water));
    }

    // -------------------------------------------------------------------------
    // 2. Workouts & Exercises Sheet (Holy Grail of Data Fidelity)
    // -------------------------------------------------------------------------
    final workoutSheet = excel['Workouts & Exercises'];
    final workoutHeaders = [
      'Workout Name',
      'Exercise',
      'Set Index',
      'Weight',
      'Reps',
      'RIR',
      'RPE',
      'Set Notes',
      'Workout Comments',
      'Exercise Block',
      'Workout Exercise Note',
    ];
    for (int col = 0; col < workoutHeaders.length; col++) {
      writeCell(workoutSheet, col, 0, TextCellValue(workoutHeaders[col]));
    }

    for (int r = 0; r < data.workoutRows.length; r++) {
      final rowData = data.workoutRows[r];
      final rowIndex = r + 1;
      writeCell(workoutSheet, 0, rowIndex, TextCellValue(rowData.workoutName));
      writeCell(workoutSheet, 1, rowIndex, TextCellValue(rowData.exerciseName));
      writeCell(workoutSheet, 2, rowIndex, IntCellValue(rowData.setIndex));

      // Explicit type safety checks & safe conversion
      if (rowData.weight != null) {
        writeCell(
          workoutSheet,
          3,
          rowIndex,
          DoubleCellValue(rowData.weight!.toDouble()),
        );
      }
      if (rowData.reps != null) {
        writeCell(
          workoutSheet,
          4,
          rowIndex,
          IntCellValue(rowData.reps!.toInt()),
        );
      }

      // CRITICAL COMPLIANCE: RIR/RPE must write empty text cell when null (no ?? 0)
      if (rowData.rir != null) {
        writeCell(
          workoutSheet,
          5,
          rowIndex,
          IntCellValue(rowData.rir!.toInt()),
        );
      } else {
        writeCell(workoutSheet, 5, rowIndex, TextCellValue(''));
      }

      if (rowData.rpe != null) {
        writeCell(workoutSheet, 6, rowIndex, DoubleCellValue(rowData.rpe!));
      } else {
        writeCell(workoutSheet, 6, rowIndex, TextCellValue(''));
      }

      writeCell(
        workoutSheet,
        7,
        rowIndex,
        TextCellValue(rowData.setNotes ?? ''),
      );
      writeCell(
        workoutSheet,
        8,
        rowIndex,
        TextCellValue(rowData.workoutComments ?? ''),
      );
      writeCell(
        workoutSheet,
        9,
        rowIndex,
        rowData.exerciseBlock == null
            ? TextCellValue('')
            : IntCellValue(rowData.exerciseBlock!),
      );
      writeCell(
        workoutSheet,
        10,
        rowIndex,
        TextCellValue(rowData.workoutExerciseNote ?? ''),
      );
    }

    final notesSheet = excel['Pinned Notes'];
    const notesHeaders = ['Scope', 'Routine', 'Exercise', 'Note'];
    for (int col = 0; col < notesHeaders.length; col++) {
      writeCell(notesSheet, col, 0, TextCellValue(notesHeaders[col]));
    }
    for (int r = 0; r < data.pinnedNoteRows.length; r++) {
      final note = data.pinnedNoteRows[r];
      final row = r + 1;
      writeCell(notesSheet, 0, row, TextCellValue(note.scope));
      writeCell(notesSheet, 1, row, TextCellValue(note.owner));
      writeCell(notesSheet, 2, row, TextCellValue(note.exerciseName));
      writeCell(notesSheet, 3, row, TextCellValue(note.note));
    }

    // -------------------------------------------------------------------------
    // 3. Sleep Sheet
    // -------------------------------------------------------------------------
    final sleepSheet = excel['Sleep'];
    final sleepHeaders = [
      'Datum',
      'Startzeit',
      'Endzeit',
      'Gesamtdauer (Min)',
      'Tiefschlaf (Min)',
      'Leichtschlaf (Min)',
      'REM-Schlaf (Min)',
      'Wach/Unterbrechungen (Min)',
      'Schlaf-Score',
    ];
    for (int col = 0; col < sleepHeaders.length; col++) {
      writeCell(sleepSheet, col, 0, TextCellValue(sleepHeaders[col]));
    }

    for (int r = 0; r < data.sleepRows.length; r++) {
      final rowData = data.sleepRows[r];
      final rowIndex = r + 1;
      writeCell(sleepSheet, 0, rowIndex, TextCellValue(rowData.nightDate));
      writeCell(sleepSheet, 1, rowIndex, TextCellValue(rowData.startTimeIso));
      writeCell(sleepSheet, 2, rowIndex, TextCellValue(rowData.endTimeIso));
      writeCell(
        sleepSheet,
        3,
        rowIndex,
        IntCellValue(rowData.totalSleepMinutes.toInt()),
      );
      writeCell(
        sleepSheet,
        4,
        rowIndex,
        DoubleCellValue(double.parse(rowData.deepMinutes.toStringAsFixed(1))),
      );
      writeCell(
        sleepSheet,
        5,
        rowIndex,
        DoubleCellValue(double.parse(rowData.lightMinutes.toStringAsFixed(1))),
      );
      writeCell(
        sleepSheet,
        6,
        rowIndex,
        DoubleCellValue(double.parse(rowData.remMinutes.toStringAsFixed(1))),
      );
      writeCell(
        sleepSheet,
        7,
        rowIndex,
        DoubleCellValue(double.parse(rowData.awakeMinutes.toStringAsFixed(1))),
      );
      writeCell(
        sleepSheet,
        8,
        rowIndex,
        DoubleCellValue(rowData.score.toDouble()),
      );
    }

    // -------------------------------------------------------------------------
    // 4. Biometrics & Wearables Sheet (Matrix Overhaul & Dynamic Layout)
    // -------------------------------------------------------------------------
    final activitySheet = excel['Biometrics & Wearables'];
    final activityHeaders = [
      'Datum',
      'Schritte (Gesamt)',
      'Schritte-Quelle',
      'Puls Min (BPM)',
      'Puls Max (BPM)',
      'Puls Avg (BPM)',
      'Workout Puls Min (BPM)',
      'Workout Puls Max (BPM)',
      'Workout Puls Avg (BPM)',
      'Weight (kg)',
      'Body Fat (%)',
    ];
    for (int col = 0; col < activityHeaders.length; col++) {
      writeCell(activitySheet, col, 0, TextCellValue(activityHeaders[col]));
    }

    // Chronologically aligned Outer-Join Matrix grouped by local date YYYY-MM-DD
    final allDates = <String>{};

    final stepSegmentsByDay = <String, List<HealthStepSegmentDto>>{};
    for (final seg in data.stepSegments) {
      final day = _formatDateLocal(seg.startAt);
      allDates.add(day);
      stepSegmentsByDay.putIfAbsent(day, () => []).add(seg);
    }

    final pulseByDay = <String, List<PulseHourlyAggregateDto>>{};
    for (final pulse in data.pulseAggregates) {
      final day = _formatDateLocal(pulse.bucketStart);
      allDates.add(day);
      pulseByDay.putIfAbsent(day, () => []).add(pulse);
    }

    allDates.addAll(data.workoutHeartRatesByDay.keys);

    // Group weight and body fat measurements by day for daily averaging / sparse mapping
    final weightValuesByDay = <String, List<double>>{};
    final bodyFatValuesByDay = <String, List<double>>{};

    for (final row in data.measurementRows) {
      final day = _formatDateLocal(row.timestamp);
      allDates.add(day);

      final typeLower = row.type.toLowerCase().trim();
      if (typeLower == 'weight') {
        weightValuesByDay.putIfAbsent(day, () => []).add(row.value);
      } else if (typeLower == 'body_fat' ||
          typeLower == 'bodyfat' ||
          typeLower == 'body fat') {
        bodyFatValuesByDay.putIfAbsent(day, () => []).add(row.value);
      }
    }

    final sortedDates = allDates.toList()..sort();

    for (int r = 0; r < sortedDates.length; r++) {
      final d = sortedDates[r];
      final rowIndex = r + 1;
      writeCell(activitySheet, 0, rowIndex, TextCellValue(d));

      // Steps Outer-Join with Policy resolution
      final dayStepsSegments = stepSegmentsByDay[d] ?? [];
      if (dayStepsSegments.isNotEmpty) {
        if (data.stepsSourcePolicy == StepsSourcePolicy.maxPerHour) {
          final stepsTotal = _calculateMaxPerHourSteps(dayStepsSegments);
          writeCell(activitySheet, 1, rowIndex, IntCellValue(stepsTotal));
          writeCell(
            activitySheet,
            2,
            rowIndex,
            TextCellValue('Merge (max per hour)'),
          );
        } else {
          final domResult = _calculateAutoDominantSteps(dayStepsSegments);
          writeCell(activitySheet, 1, rowIndex, IntCellValue(domResult.value));
          writeCell(activitySheet, 2, rowIndex, TextCellValue(domResult.key));
        }
      } else {
        writeCell(activitySheet, 1, rowIndex, TextCellValue(''));
        writeCell(activitySheet, 2, rowIndex, TextCellValue(''));
      }

      // Daily heart rate from the hourly pulse aggregates.
      final dayPulses = pulseByDay[d] ?? [];
      if (dayPulses.isNotEmpty) {
        double minHr = double.infinity;
        double maxHr = double.negativeInfinity;
        double sumHr = 0;
        int totalSamples = 0;
        for (final p in dayPulses) {
          minHr = math.min(minHr, p.minBpm);
          maxHr = math.max(maxHr, p.maxBpm);
          sumHr += p.sumBpm;
          totalSamples += p.sampleCount;
        }
        if (totalSamples > 0) {
          final avgHr = sumHr / totalSamples;
          writeCell(activitySheet, 3, rowIndex, DoubleCellValue(minHr));
          writeCell(activitySheet, 4, rowIndex, DoubleCellValue(maxHr));
          writeCell(
            activitySheet,
            5,
            rowIndex,
            DoubleCellValue(double.parse(avgHr.toStringAsFixed(1))),
          );
        } else {
          writeCell(activitySheet, 3, rowIndex, TextCellValue(''));
          writeCell(activitySheet, 4, rowIndex, TextCellValue(''));
          writeCell(activitySheet, 5, rowIndex, TextCellValue(''));
        }
      } else {
        writeCell(activitySheet, 3, rowIndex, TextCellValue(''));
        writeCell(activitySheet, 4, rowIndex, TextCellValue(''));
        writeCell(activitySheet, 5, rowIndex, TextCellValue(''));
      }

      // Workout Heart Rate Outer-Join aggregation
      final workoutHr = data.workoutHeartRatesByDay[d];
      if (workoutHr != null) {
        writeCell(activitySheet, 6, rowIndex, DoubleCellValue(workoutHr.min));
        writeCell(activitySheet, 7, rowIndex, DoubleCellValue(workoutHr.max));
        writeCell(
          activitySheet,
          8,
          rowIndex,
          DoubleCellValue(double.parse(workoutHr.avg.toStringAsFixed(1))),
        );
      } else {
        writeCell(activitySheet, 6, rowIndex, TextCellValue(''));
        writeCell(activitySheet, 7, rowIndex, TextCellValue(''));
        writeCell(activitySheet, 8, rowIndex, TextCellValue(''));
      }

      // Upgraded columns: Weight (kg) & Body Fat (%)
      final dayWeights = weightValuesByDay[d] ?? [];
      if (dayWeights.isNotEmpty) {
        final avgWeight =
            dayWeights.reduce((a, b) => a + b) / dayWeights.length;
        writeCell(
          activitySheet,
          9,
          rowIndex,
          DoubleCellValue(double.parse(avgWeight.toStringAsFixed(1))),
        );
      } else {
        writeCell(activitySheet, 9, rowIndex, TextCellValue(''));
      }

      final dayBodyFats = bodyFatValuesByDay[d] ?? [];
      if (dayBodyFats.isNotEmpty) {
        final avgBodyFat =
            dayBodyFats.reduce((a, b) => a + b) / dayBodyFats.length;
        writeCell(
          activitySheet,
          10,
          rowIndex,
          DoubleCellValue(double.parse(avgBodyFat.toStringAsFixed(1))),
        );
      } else {
        writeCell(activitySheet, 10, rowIndex, TextCellValue(''));
      }
    }

    // -------------------------------------------------------------------------
    // 5. Measurements Sheet (Sheet 5 - Raw chronological log)
    // -------------------------------------------------------------------------
    final measurementsSheet = excel['Measurements'];
    final measurementHeaders = [
      'Date',
      'Time',
      'Measurement Type',
      'Value',
      'Unit',
    ];
    for (int col = 0; col < measurementHeaders.length; col++) {
      writeCell(
        measurementsSheet,
        col,
        0,
        TextCellValue(measurementHeaders[col]),
      );
    }

    final sortedMeasurements = List<MeasurementRowDto>.from(
      data.measurementRows,
    )..sort((a, b) => a.timestamp.compareTo(b.timestamp));

    for (int r = 0; r < sortedMeasurements.length; r++) {
      final rowData = sortedMeasurements[r];
      final rowIndex = r + 1;

      final dateStr = DateFormat('yyyy-MM-dd')
          .format(rowData.timestamp.toLocal());
      final timeStr = DateFormat('HH:mm').format(rowData.timestamp.toLocal());

      writeCell(measurementsSheet, 0, rowIndex, TextCellValue(dateStr));
      writeCell(measurementsSheet, 1, rowIndex, TextCellValue(timeStr));
      writeCell(measurementsSheet, 2, rowIndex, TextCellValue(rowData.type));
      writeCell(
        measurementsSheet,
        3,
        rowIndex,
        DoubleCellValue(rowData.value.toDouble()),
      );
      writeCell(measurementsSheet, 4, rowIndex, TextCellValue(rowData.unit));
    }

    // The sheets above are convenient analysis views. These additional sheets
    // preserve the complete tabular user-data rows and their IDs/relationships.
    for (final tableData in data.completeDataSheets) {
      final sheet = excel[tableData.name];
      for (var column = 0; column < tableData.columns.length; column++) {
        writeCell(sheet, column, 0, TextCellValue(tableData.columns[column]));
      }
      for (var row = 0; row < tableData.rows.length; row++) {
        final values = tableData.rows[row];
        for (var column = 0; column < values.length; column++) {
          final value = values[column];
          final cellValue = switch (value) {
            null => null,
            int number => IntCellValue(number),
            num number => DoubleCellValue(number.toDouble()),
            _ => TextCellValue(value.toString()),
          };
          writeCell(sheet, column, row + 1, cellValue);
        }
      }
    }

    return excel.encode();
  }

  // =============================================================================
  // UTILITY ISOLATE HELPERS
  // =============================================================================

  static String _formatDateLocal(DateTime dt) {
    final local = dt.toLocal();
    final year = local.year.toString();
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    return '$year-$month-$day';
  }

  static int _calculateMaxPerHourSteps(
    List<HealthStepSegmentDto> segmentsForDay,
  ) {
    final hourlySourceSteps = <int, Map<String, int>>{};
    for (final seg in segmentsForDay) {
      final localStart = seg.startAt.toLocal();
      final hour = localStart.hour;
      final sourceKey = seg.sourceId ?? seg.provider;
      hourlySourceSteps.putIfAbsent(hour, () => {});
      hourlySourceSteps[hour]![sourceKey] =
          (hourlySourceSteps[hour]![sourceKey] ?? 0) + seg.stepCount;
    }

    int totalSteps = 0;
    for (final hour in hourlySourceSteps.keys) {
      final sourceMap = hourlySourceSteps[hour]!;
      if (sourceMap.isNotEmpty) {
        final maxVal = sourceMap.values.reduce(math.max);
        totalSteps += maxVal;
      }
    }
    return totalSteps;
  }

  static MapEntry<String, int> _calculateAutoDominantSteps(
    List<HealthStepSegmentDto> segmentsForDay,
  ) {
    final sourceTotals = <String, int>{};
    for (final seg in segmentsForDay) {
      final sourceKey = seg.sourceId ?? seg.provider;
      sourceTotals[sourceKey] = (sourceTotals[sourceKey] ?? 0) + seg.stepCount;
    }

    if (sourceTotals.isEmpty) return const MapEntry('', 0);

    String dominantSource = '';
    int maxSteps = -1;
    for (final entry in sourceTotals.entries) {
      if (entry.value > maxSteps) {
        maxSteps = entry.value;
        dominantSource = entry.key;
      } else if (entry.value == maxSteps) {
        if (entry.key.compareTo(dominantSource) < 0) {
          dominantSource = entry.key;
        }
      }
    }

    return MapEntry(dominantSource, maxSteps);
  }

  static ui.Rect _sharePositionOrigin() {
    final views = ui.PlatformDispatcher.instance.views;
    if (views.isEmpty) return const ui.Rect.fromLTWH(0, 0, 1, 1);
    final view = views.first;
    final logicalSize = view.physicalSize / view.devicePixelRatio;
    return ui.Rect.fromLTWH(
      0,
      0,
      math.max(1, logicalSize.width),
      math.max(1, logicalSize.height),
    );
  }
}
