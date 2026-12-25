import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../data/database_helper.dart';
import '../../../../data/drift_database.dart' as db;
import '../../../../services/bls_food_catalog_refresh_service.dart';
import '../../domain/any_chart/any_chart_models.dart';
import '../bls_micronutrient_analytics_data_adapter.dart';

/// Central registry of all built-in and dynamically discovered Any-Chart
/// metrics across Sleep, Pulse/HRV, Nutrition, Body, Activity, Training,
/// Wellbeing, Supplements, and BLS Micronutrients.
class AnyChartMetricCatalog {
  const AnyChartMetricCatalog({
    this._databaseHelper,
    BlsMicronutrientAnalyticsDataAdapter? micronutrientAdapter,
  }) : _micronutrientAdapter =
           micronutrientAdapter ?? const BlsMicronutrientAnalyticsDataAdapter();

  final DatabaseHelper? _databaseHelper;
  final BlsMicronutrientAnalyticsDataAdapter _micronutrientAdapter;

  DatabaseHelper get _helper => _databaseHelper ?? DatabaseHelper.instance;

  static const String measurementPrefix = 'measurement:';
  static const String supplementPrefix = 'supplement:';
  static const String micronutrientPrefix = 'micro:';
  static const String exerciseE1rmPrefix = 'exercise_e1rm:';

  static const List<String> standardBodyMeasurementKeys = <String>[
    'neck',
    'shoulder',
    'chest',
    'waist',
    'abdomen',
    'hips',
    'left_bicep',
    'right_bicep',
    'left_forearm',
    'right_forearm',
    'left_thigh',
    'right_thigh',
    'left_calf',
    'right_calf',
  ];

  /// Complete ordered catalog of built-in static metrics.
  static const List<AnyChartMetricDescriptor> builtInMetrics =
      <AnyChartMetricDescriptor>[
        // --- Sleep ---
        AnyChartMetricDescriptor(
          id: 'sleep.score',
          category: AnyChartMetricCategory.sleep,
          kind: AnyChartMetricKind.state,
          unitKind: AnyChartUnitKind.points,
          defaultAccentColor: Color(0xFF5E5CE6),
          icon: LucideIcons.moon,
          fractionDigits: 0,
          minVariance: 10.0,
          minBound: 0.0,
          maxBound: 100.0,
          isHigherBetter: true,
        ),
        AnyChartMetricDescriptor(
          id: 'sleep.duration',
          category: AnyChartMetricCategory.sleep,
          kind: AnyChartMetricKind.state,
          unitKind: AnyChartUnitKind.hours,
          defaultAccentColor: Color(0xFF6366F1),
          icon: LucideIcons.clock,
          fractionDigits: 1,
          minVariance: 1.0,
          isHigherBetter: true,
        ),
        AnyChartMetricDescriptor(
          id: 'sleep.efficiency',
          category: AnyChartMetricCategory.sleep,
          kind: AnyChartMetricKind.state,
          unitKind: AnyChartUnitKind.percent,
          defaultAccentColor: Color(0xFF818CF8),
          icon: LucideIcons.sparkles,
          fractionDigits: 0,
          minVariance: 6.0,
          minBound: 0.0,
          maxBound: 100.0,
          isHigherBetter: true,
        ),
        AnyChartMetricDescriptor(
          id: 'sleep.regularity',
          category: AnyChartMetricCategory.sleep,
          kind: AnyChartMetricKind.state,
          unitKind: AnyChartUnitKind.percent,
          defaultAccentColor: Color(0xFF7C3AED),
          icon: LucideIcons.repeat,
          fractionDigits: 0,
          minVariance: 8.0,
          minBound: 0.0,
          maxBound: 100.0,
          isHigherBetter: true,
        ),
        AnyChartMetricDescriptor(
          id: 'sleep.deep',
          category: AnyChartMetricCategory.sleep,
          kind: AnyChartMetricKind.dailySum,
          unitKind: AnyChartUnitKind.minutes,
          defaultAccentColor: Color(0xFF4338CA),
          icon: LucideIcons.moon_star,
          fractionDigits: 0,
          minVariance: 20.0,
          isHigherBetter: true,
        ),
        AnyChartMetricDescriptor(
          id: 'sleep.rem',
          category: AnyChartMetricCategory.sleep,
          kind: AnyChartMetricKind.dailySum,
          unitKind: AnyChartUnitKind.minutes,
          defaultAccentColor: Color(0xFF8B5CF6),
          icon: LucideIcons.brain,
          fractionDigits: 0,
          minVariance: 20.0,
          isHigherBetter: true,
        ),
        AnyChartMetricDescriptor(
          id: 'sleep.light',
          category: AnyChartMetricCategory.sleep,
          kind: AnyChartMetricKind.dailySum,
          unitKind: AnyChartUnitKind.minutes,
          defaultAccentColor: Color(0xFFA78BFA),
          icon: LucideIcons.cloud_moon,
          fractionDigits: 0,
          minVariance: 30.0,
        ),
        AnyChartMetricDescriptor(
          id: 'sleep.awake',
          category: AnyChartMetricCategory.sleep,
          kind: AnyChartMetricKind.dailySum,
          unitKind: AnyChartUnitKind.minutes,
          defaultAccentColor: Color(0xFFF59E0B),
          icon: LucideIcons.sun,
          fractionDigits: 0,
          minVariance: 10.0,
          isHigherBetter: false,
          allowZeroValues: true,
        ),
        AnyChartMetricDescriptor(
          id: 'sleep.interruptions',
          category: AnyChartMetricCategory.sleep,
          kind: AnyChartMetricKind.dailySum,
          unitKind: AnyChartUnitKind.count,
          defaultAccentColor: Color(0xFFFB923C),
          icon: LucideIcons.bell_ring,
          fractionDigits: 0,
          minVariance: 2.0,
          isHigherBetter: false,
          allowZeroValues: true,
        ),
        AnyChartMetricDescriptor(
          id: 'sleep.resting_hr',
          category: AnyChartMetricCategory.sleep,
          kind: AnyChartMetricKind.state,
          unitKind: AnyChartUnitKind.bpm,
          defaultAccentColor: Color(0xFFEC4899),
          icon: LucideIcons.heart_pulse,
          fractionDigits: 0,
          minVariance: 6.0,
          isHigherBetter: false,
        ),

        // --- Pulse & HRV ---
        AnyChartMetricDescriptor(
          id: 'pulse.resting',
          category: AnyChartMetricCategory.pulse,
          kind: AnyChartMetricKind.state,
          unitKind: AnyChartUnitKind.bpm,
          defaultAccentColor: Color(0xFFFF375F),
          icon: LucideIcons.heart_pulse,
          fractionDigits: 0,
          minVariance: 6.0,
          isHigherBetter: false,
        ),
        AnyChartMetricDescriptor(
          id: 'pulse.avg',
          category: AnyChartMetricCategory.pulse,
          kind: AnyChartMetricKind.state,
          unitKind: AnyChartUnitKind.bpm,
          defaultAccentColor: Color(0xFFEF4444),
          icon: LucideIcons.activity,
          fractionDigits: 0,
          minVariance: 8.0,
        ),
        AnyChartMetricDescriptor(
          id: 'pulse.min',
          category: AnyChartMetricCategory.pulse,
          kind: AnyChartMetricKind.state,
          unitKind: AnyChartUnitKind.bpm,
          defaultAccentColor: Color(0xFFF43F5E),
          icon: LucideIcons.arrow_down_right,
          fractionDigits: 0,
          minVariance: 6.0,
        ),
        AnyChartMetricDescriptor(
          id: 'pulse.max',
          category: AnyChartMetricCategory.pulse,
          kind: AnyChartMetricKind.state,
          unitKind: AnyChartUnitKind.bpm,
          defaultAccentColor: Color(0xFFDC2626),
          icon: LucideIcons.arrow_up_right,
          fractionDigits: 0,
          minVariance: 12.0,
        ),
        AnyChartMetricDescriptor(
          id: 'pulse.hrv',
          category: AnyChartMetricCategory.pulse,
          kind: AnyChartMetricKind.state,
          unitKind: AnyChartUnitKind.ms,
          defaultAccentColor: Color(0xFF10B981),
          icon: LucideIcons.audio_waveform,
          fractionDigits: 0,
          minVariance: 10.0,
          isHigherBetter: true,
        ),

        // --- Nutrition ---
        AnyChartMetricDescriptor(
          id: 'nutrition.calories',
          category: AnyChartMetricCategory.nutrition,
          kind: AnyChartMetricKind.dailySum,
          unitKind: AnyChartUnitKind.kcal,
          defaultAccentColor: Color(0xFFF97316),
          icon: LucideIcons.flame,
          fractionDigits: 0,
          minVariance: 200.0,
          excludeIncompleteNutritionDays: true,
        ),
        AnyChartMetricDescriptor(
          id: 'nutrition.protein',
          category: AnyChartMetricCategory.nutrition,
          kind: AnyChartMetricKind.dailySum,
          unitKind: AnyChartUnitKind.grams,
          defaultAccentColor: Color(0xFF3B82F6),
          icon: LucideIcons.beef,
          fractionDigits: 0,
          minVariance: 20.0,
          excludeIncompleteNutritionDays: true,
        ),
        AnyChartMetricDescriptor(
          id: 'nutrition.carbs',
          category: AnyChartMetricCategory.nutrition,
          kind: AnyChartMetricKind.dailySum,
          unitKind: AnyChartUnitKind.grams,
          defaultAccentColor: Color(0xFFEAB308),
          icon: LucideIcons.wheat,
          fractionDigits: 0,
          minVariance: 30.0,
          excludeIncompleteNutritionDays: true,
        ),
        AnyChartMetricDescriptor(
          id: 'nutrition.fat',
          category: AnyChartMetricCategory.nutrition,
          kind: AnyChartMetricKind.dailySum,
          unitKind: AnyChartUnitKind.grams,
          defaultAccentColor: Color(0xFFA855F7),
          icon: LucideIcons.droplet,
          fractionDigits: 0,
          minVariance: 12.0,
          excludeIncompleteNutritionDays: true,
        ),
        AnyChartMetricDescriptor(
          id: 'nutrition.water',
          category: AnyChartMetricCategory.nutrition,
          kind: AnyChartMetricKind.dailySum,
          unitKind: AnyChartUnitKind.liquid,
          defaultAccentColor: Color(0xFF0EA5E9),
          icon: LucideIcons.glass_water,
          fractionDigits: 0,
          minVariance: 400.0,
          isHigherBetter: true,
        ),
        AnyChartMetricDescriptor(
          id: 'nutrition.caffeine',
          category: AnyChartMetricCategory.nutrition,
          kind: AnyChartMetricKind.dailySum,
          unitKind: AnyChartUnitKind.milligrams,
          defaultAccentColor: Color(0xFF92400E),
          icon: LucideIcons.coffee,
          fractionDigits: 0,
          minVariance: 50.0,
          allowZeroValues: true,
        ),
        AnyChartMetricDescriptor(
          id: 'nutrition.sugar',
          category: AnyChartMetricCategory.nutrition,
          kind: AnyChartMetricKind.dailySum,
          unitKind: AnyChartUnitKind.grams,
          defaultAccentColor: Color(0xFFEC4899),
          icon: LucideIcons.candy,
          fractionDigits: 0,
          minVariance: 15.0,
          excludeIncompleteNutritionDays: true,
        ),
        AnyChartMetricDescriptor(
          id: 'nutrition.fiber',
          category: AnyChartMetricCategory.nutrition,
          kind: AnyChartMetricKind.dailySum,
          unitKind: AnyChartUnitKind.grams,
          defaultAccentColor: Color(0xFF22C55E),
          icon: LucideIcons.sprout,
          fractionDigits: 0,
          minVariance: 8.0,
          isHigherBetter: true,
          excludeIncompleteNutritionDays: true,
        ),
        AnyChartMetricDescriptor(
          id: 'nutrition.salt',
          category: AnyChartMetricCategory.nutrition,
          kind: AnyChartMetricKind.dailySum,
          unitKind: AnyChartUnitKind.grams,
          defaultAccentColor: Color(0xFF64748B),
          icon: LucideIcons.sparkles,
          fractionDigits: 1,
          minVariance: 1.5,
          excludeIncompleteNutritionDays: true,
        ),
        AnyChartMetricDescriptor(
          id: 'nutrition.calorie_delta',
          category: AnyChartMetricCategory.nutrition,
          kind: AnyChartMetricKind.dailySum,
          unitKind: AnyChartUnitKind.kcalDelta,
          defaultAccentColor: Color(0xFFEA580C),
          icon: LucideIcons.scale,
          fractionDigits: 0,
          minVariance: 200.0,
          excludeIncompleteNutritionDays: true,
          allowZeroValues: true,
          allowNegativeValues: true,
        ),

        // --- Body ---
        AnyChartMetricDescriptor(
          id: 'body.weight',
          category: AnyChartMetricCategory.body,
          kind: AnyChartMetricKind.state,
          unitKind: AnyChartUnitKind.weight,
          defaultAccentColor: Color(0xFF0A84FF),
          icon: LucideIcons.scale,
          fractionDigits: 1,
          minVariance: 1.5,
        ),
        AnyChartMetricDescriptor(
          id: 'body.weight_trend',
          category: AnyChartMetricCategory.body,
          kind: AnyChartMetricKind.state,
          unitKind: AnyChartUnitKind.weight,
          defaultAccentColor: Color(0xFF2563EB),
          icon: LucideIcons.trending_up,
          fractionDigits: 1,
          minVariance: 1.5,
        ),
        AnyChartMetricDescriptor(
          id: 'body.fat_percent',
          category: AnyChartMetricCategory.body,
          kind: AnyChartMetricKind.state,
          unitKind: AnyChartUnitKind.percent,
          defaultAccentColor: Color(0xFF06B6D4),
          icon: LucideIcons.percent,
          fractionDigits: 1,
          minVariance: 1.5,
          minBound: 0.0,
          maxBound: 100.0,
        ),

        // --- Activity ---
        AnyChartMetricDescriptor(
          id: 'activity.steps',
          category: AnyChartMetricCategory.activity,
          kind: AnyChartMetricKind.dailySum,
          unitKind: AnyChartUnitKind.steps,
          defaultAccentColor: Color(0xFF10B981),
          icon: LucideIcons.footprints,
          fractionDigits: 0,
          minVariance: 1500.0,
          isHigherBetter: true,
        ),
        AnyChartMetricDescriptor(
          id: 'activity.cardio_duration',
          category: AnyChartMetricCategory.activity,
          kind: AnyChartMetricKind.dailySum,
          unitKind: AnyChartUnitKind.minutes,
          defaultAccentColor: Color(0xFF14B8A6),
          icon: LucideIcons.timer,
          fractionDigits: 0,
          minVariance: 15.0,
        ),
        AnyChartMetricDescriptor(
          id: 'activity.cardio_distance',
          category: AnyChartMetricCategory.activity,
          kind: AnyChartMetricKind.dailySum,
          unitKind: AnyChartUnitKind.distance,
          defaultAccentColor: Color(0xFF0D9488),
          icon: LucideIcons.route,
          fractionDigits: 1,
          minVariance: 1.5,
        ),
        AnyChartMetricDescriptor(
          id: 'activity.cardio_calories',
          category: AnyChartMetricCategory.activity,
          kind: AnyChartMetricKind.dailySum,
          unitKind: AnyChartUnitKind.kcal,
          defaultAccentColor: Color(0xFFF97316),
          icon: LucideIcons.flame,
          fractionDigits: 0,
          minVariance: 100.0,
        ),

        // --- Training ---
        AnyChartMetricDescriptor(
          id: 'training.volume',
          category: AnyChartMetricCategory.training,
          kind: AnyChartMetricKind.dailySum,
          unitKind: AnyChartUnitKind.weight,
          defaultAccentColor: Color(0xFF22C55E),
          icon: LucideIcons.dumbbell,
          fractionDigits: 0,
          minVariance: 500.0,
        ),
        AnyChartMetricDescriptor(
          id: 'training.sets',
          category: AnyChartMetricCategory.training,
          kind: AnyChartMetricKind.dailySum,
          unitKind: AnyChartUnitKind.count,
          defaultAccentColor: Color(0xFF16A34A),
          icon: LucideIcons.layers,
          fractionDigits: 0,
          minVariance: 5.0,
        ),
        AnyChartMetricDescriptor(
          id: 'training.reps',
          category: AnyChartMetricCategory.training,
          kind: AnyChartMetricKind.dailySum,
          unitKind: AnyChartUnitKind.count,
          defaultAccentColor: Color(0xFF15803D),
          icon: LucideIcons.repeat_2,
          fractionDigits: 0,
          minVariance: 20.0,
        ),
        AnyChartMetricDescriptor(
          id: 'training.duration',
          category: AnyChartMetricCategory.training,
          kind: AnyChartMetricKind.dailySum,
          unitKind: AnyChartUnitKind.minutes,
          defaultAccentColor: Color(0xFF059669),
          icon: LucideIcons.clock_3,
          fractionDigits: 0,
          minVariance: 15.0,
        ),
        AnyChartMetricDescriptor(
          id: 'training.workouts',
          category: AnyChartMetricCategory.training,
          kind: AnyChartMetricKind.dailySum,
          unitKind: AnyChartUnitKind.count,
          defaultAccentColor: Color(0xFF34D399),
          icon: LucideIcons.calendar_check,
          fractionDigits: 0,
          minVariance: 1.0,
        ),
        AnyChartMetricDescriptor(
          id: 'training.avg_rpe',
          category: AnyChartMetricCategory.training,
          kind: AnyChartMetricKind.rating,
          unitKind: AnyChartUnitKind.rpe,
          defaultAccentColor: Color(0xFFF59E0B),
          icon: LucideIcons.gauge,
          fractionDigits: 1,
          minVariance: 1.0,
          minBound: 1.0,
          maxBound: 10.0,
        ),
        AnyChartMetricDescriptor(
          id: 'training.avg_rir',
          category: AnyChartMetricCategory.training,
          kind: AnyChartMetricKind.rating,
          unitKind: AnyChartUnitKind.rpe,
          defaultAccentColor: Color(0xFFD97706),
          icon: LucideIcons.battery_medium,
          fractionDigits: 1,
          minVariance: 1.0,
          minBound: 0.0,
          maxBound: 10.0,
          allowZeroValues: true,
        ),
        AnyChartMetricDescriptor(
          id: 'training.max_e1rm',
          category: AnyChartMetricCategory.training,
          kind: AnyChartMetricKind.state,
          unitKind: AnyChartUnitKind.weight,
          defaultAccentColor: Color(0xFFEAB308),
          icon: LucideIcons.trophy,
          fractionDigits: 1,
          minVariance: 5.0,
        ),

        // --- Wellbeing ---
        AnyChartMetricDescriptor(
          id: 'wellbeing.energy',
          category: AnyChartMetricCategory.wellbeing,
          kind: AnyChartMetricKind.rating,
          unitKind: AnyChartUnitKind.score5,
          defaultAccentColor: Color(0xFFF59E0B),
          icon: LucideIcons.zap,
          fractionDigits: 1,
          minVariance: 1.0,
          minBound: 1.0,
          maxBound: 5.0,
          isHigherBetter: true,
        ),
        AnyChartMetricDescriptor(
          id: 'wellbeing.sleep_feeling',
          category: AnyChartMetricCategory.wellbeing,
          kind: AnyChartMetricKind.rating,
          unitKind: AnyChartUnitKind.score5,
          defaultAccentColor: Color(0xFF3B82F6),
          icon: LucideIcons.moon_star,
          fractionDigits: 1,
          minVariance: 1.0,
          minBound: 1.0,
          maxBound: 5.0,
          isHigherBetter: true,
        ),
        AnyChartMetricDescriptor(
          id: 'wellbeing.hunger',
          category: AnyChartMetricCategory.wellbeing,
          kind: AnyChartMetricKind.rating,
          unitKind: AnyChartUnitKind.score5,
          defaultAccentColor: Color(0xFFEA580C),
          icon: LucideIcons.utensils,
          fractionDigits: 1,
          minVariance: 1.0,
          minBound: 1.0,
          maxBound: 5.0,
        ),
        AnyChartMetricDescriptor(
          id: 'wellbeing.satiety',
          category: AnyChartMetricCategory.wellbeing,
          kind: AnyChartMetricKind.rating,
          unitKind: AnyChartUnitKind.score5,
          defaultAccentColor: Color(0xFF8B5CF6),
          icon: LucideIcons.circle_check,
          fractionDigits: 1,
          minVariance: 1.0,
          minBound: 1.0,
          maxBound: 5.0,
        ),
        AnyChartMetricDescriptor(
          id: 'wellbeing.complaints_count',
          category: AnyChartMetricCategory.wellbeing,
          kind: AnyChartMetricKind.dailySum,
          unitKind: AnyChartUnitKind.count,
          defaultAccentColor: Color(0xFFEF4444),
          icon: LucideIcons.circle_exclamation_point,
          fractionDigits: 0,
          minVariance: 1.0,
          isHigherBetter: false,
          allowZeroValues: true,
        ),
        AnyChartMetricDescriptor(
          id: 'wellbeing.complaint_severity',
          category: AnyChartMetricCategory.wellbeing,
          kind: AnyChartMetricKind.rating,
          unitKind: AnyChartUnitKind.none,
          defaultAccentColor: Color(0xFFDC2626),
          icon: LucideIcons.thermometer,
          fractionDigits: 1,
          minVariance: 1.0,
          minBound: 1.0,
          maxBound: 3.0,
          isHigherBetter: false,
        ),
        AnyChartMetricDescriptor(
          id: 'wellbeing.bowel_count',
          category: AnyChartMetricCategory.wellbeing,
          kind: AnyChartMetricKind.dailySum,
          unitKind: AnyChartUnitKind.count,
          defaultAccentColor: Color(0xFF84CC16),
          icon: LucideIcons.clipboard_list,
          fractionDigits: 0,
          minVariance: 1.0,
          allowZeroValues: true,
        ),

        // --- Supplements ---
        AnyChartMetricDescriptor(
          id: 'supplements.total_logs',
          category: AnyChartMetricCategory.supplements,
          kind: AnyChartMetricKind.dailySum,
          unitKind: AnyChartUnitKind.count,
          defaultAccentColor: Color(0xFF06B6D4),
          icon: LucideIcons.pill,
          fractionDigits: 0,
          minVariance: 2.0,
        ),
      ];

  static final Map<String, AnyChartMetricDescriptor> _builtInById = {
    for (final m in builtInMetrics) m.id: m,
    for (final key in standardBodyMeasurementKeys)
      '$measurementPrefix$key': _bodyMeasurementDescriptor(key),
  };

  /// Synchronous lookup for any built-in metric or standard body measurement.
  static AnyChartMetricDescriptor? builtInById(String id) => _builtInById[id];

  static AnyChartMetricDescriptor _bodyMeasurementDescriptor(
    String typeKey, {
    String? customUnit,
    bool hasRecordedData = false,
  }) {
    final isStandard = standardBodyMeasurementKeys.contains(typeKey);
    final isPercent = customUnit == '%';
    final isWeight = customUnit == 'kg' || customUnit == 'lbs';
    final unitKind = isPercent
        ? AnyChartUnitKind.percent
        : isWeight
        ? AnyChartUnitKind.weight
        : (customUnit == null || customUnit == 'cm' || customUnit == 'in')
        ? AnyChartUnitKind.bodyLength
        : AnyChartUnitKind.custom;

    return AnyChartMetricDescriptor(
      id: '$measurementPrefix$typeKey',
      category: AnyChartMetricCategory.body,
      kind: AnyChartMetricKind.state,
      unitKind: unitKind,
      customUnit: unitKind == AnyChartUnitKind.custom ? customUnit : null,
      measurementKey: isStandard ? typeKey : null,
      customLabel: isStandard ? null : typeKey,
      defaultAccentColor: const Color(0xFF0891B2),
      icon: LucideIcons.ruler,
      fractionDigits: 1,
      minVariance: isPercent ? 1.5 : 2.0,
      hasRecordedData: hasRecordedData,
    );
  }

  /// Loads the full catalog (built-in + dynamic user measurements, supplements,
  /// BLS micronutrients, and top logged exercises) with availability flags.
  Future<List<AnyChartMetricDescriptor>> loadAvailableCatalog({
    String languageCode = 'en',
  }) async {
    final database = await _helper.database;
    final availability = await _probeAvailability(database);

    final metrics = <AnyChartMetricDescriptor>[
      for (final metric in builtInMetrics)
        metric.copyWith(hasRecordedData: availability.contains(metric.id)),
    ];

    // 1. Standard & custom body measurements (excluding weight & fat_percent
    // which are already first-class entries).
    final recordedMeasurements = await _loadRecordedMeasurementTypes(database);
    final seenMeasurementKeys = <String>{'weight', 'fat_percent'};
    for (final key in standardBodyMeasurementKeys) {
      seenMeasurementKeys.add(key);
      metrics.add(
        _bodyMeasurementDescriptor(
          key,
          customUnit: recordedMeasurements[key],
          hasRecordedData: recordedMeasurements.containsKey(key),
        ),
      );
    }
    for (final entry in recordedMeasurements.entries) {
      if (seenMeasurementKeys.add(entry.key)) {
        metrics.add(
          _bodyMeasurementDescriptor(
            entry.key,
            customUnit: entry.value,
            hasRecordedData: true,
          ),
        );
      }
    }

    // 2. Tracked or logged supplements.
    final supplementDescriptors = await _loadSupplementDescriptors(database);
    metrics.addAll(supplementDescriptors);

    // 3. Top logged exercises (daily best e1RM).
    final exerciseDescriptors = await _loadLoggedExerciseDescriptors(
      database,
      languageCode: languageCode,
    );
    metrics.addAll(exerciseDescriptors);

    // 4. Logged BLS micronutrients (from the past 365 days).
    final microDescriptors = await _loadMicronutrientDescriptors(
      languageCode: languageCode,
    );
    metrics.addAll(microDescriptors);

    return List.unmodifiable(metrics);
  }

  /// Resolves a single descriptor by ID, supporting both built-in and dynamic
  /// IDs (`measurement:*`, `supplement:*`, `micro:*`, `exercise_e1rm:*`).
  Future<AnyChartMetricDescriptor> resolveDescriptor(
    String id, {
    String languageCode = 'en',
  }) async {
    final builtIn = _builtInById[id];
    if (builtIn != null) return builtIn;

    final database = await _helper.database;
    if (id.startsWith(measurementPrefix)) {
      final typeKey = id.substring(measurementPrefix.length);
      final recorded = await _loadRecordedMeasurementTypes(database);
      return _bodyMeasurementDescriptor(
        typeKey,
        customUnit: recorded[typeKey],
        hasRecordedData: recorded.containsKey(typeKey),
      );
    }

    if (id.startsWith(supplementPrefix)) {
      final suppId = id.substring(supplementPrefix.length);
      final row = await (database.select(
        database.supplements,
      )..where((t) => t.id.equals(suppId))).getSingleOrNull();
      if (row != null) {
        return AnyChartMetricDescriptor(
          id: id,
          category: AnyChartMetricCategory.supplements,
          kind: AnyChartMetricKind.dailySum,
          unitKind: AnyChartUnitKind.custom,
          customUnit: row.unit,
          customLabel: row.name,
          defaultAccentColor: const Color(0xFF06B6D4),
          icon: LucideIcons.pill,
          fractionDigits: row.unit == 'g' ? 1 : 0,
          minVariance: row.dose > 0 ? row.dose : 1.0,
          hasRecordedData: true,
        );
      }
    }

    if (id.startsWith(exerciseE1rmPrefix)) {
      final exerciseId = id.substring(exerciseE1rmPrefix.length);
      final label = await _resolveExerciseName(
        database,
        exerciseId,
        languageCode: languageCode,
      );
      return AnyChartMetricDescriptor(
        id: id,
        category: AnyChartMetricCategory.training,
        kind: AnyChartMetricKind.state,
        unitKind: AnyChartUnitKind.weight,
        customLabel: label,
        defaultAccentColor: const Color(0xFFEAB308),
        icon: LucideIcons.dumbbell,
        fractionDigits: 1,
        minVariance: 5.0,
        hasRecordedData: true,
      );
    }

    if (id.startsWith(micronutrientPrefix)) {
      final code = id.substring(micronutrientPrefix.length);
      final list = await _loadMicronutrientDescriptors(
        languageCode: languageCode,
      );
      for (final d in list) {
        if (d.id == id) return d;
      }
      return AnyChartMetricDescriptor(
        id: id,
        category: AnyChartMetricCategory.micronutrients,
        kind: AnyChartMetricKind.dailySum,
        unitKind: AnyChartUnitKind.custom,
        customLabel: code,
        defaultAccentColor: const Color(0xFF10B981),
        icon: LucideIcons.sparkles,
        fractionDigits: 1,
        minVariance: 5.0,
        excludeIncompleteNutritionDays: true,
      );
    }

    return AnyChartMetricDescriptor.fallback(id);
  }

  Future<Set<String>> _probeAvailability(db.AppDatabase database) async {
    final available = <String>{};

    Future<bool> hasRows(String sql) async {
      try {
        final row = await database.customSelect(sql).getSingleOrNull();
        return row != null;
      } catch (_) {
        return false;
      }
    }

    // Sleep
    try {
      final sleepRow = await database
          .customSelect(
            'SELECT score, total_sleep_minutes, sleep_efficiency_pct, regularity_sri, resting_heart_rate_bpm, interruptions_count, interruptions_wake_minutes FROM sleep_nightly_analyses LIMIT 50',
          )
          .get();
      if (sleepRow.isNotEmpty) {
        for (final r in sleepRow) {
          if (r.readNullable<double>('score') != null) {
            available.add('sleep.score');
          }
          if (r.readNullable<int>('total_sleep_minutes') != null) {
            available.add('sleep.duration');
            available.add('sleep.efficiency');
          }
          if (r.readNullable<double>('sleep_efficiency_pct') != null) {
            available.add('sleep.efficiency');
          }
          if (r.readNullable<double>('regularity_sri') != null) {
            available.add('sleep.regularity');
          }
          if (r.readNullable<double>('resting_heart_rate_bpm') != null) {
            available.add('sleep.resting_hr');
            available.add('pulse.resting');
          }
          if (r.readNullable<int>('interruptions_count') != null) {
            available.add('sleep.interruptions');
          }
          if (r.readNullable<int>('interruptions_wake_minutes') != null) {
            available.add('sleep.awake');
          }
        }
      }
      final stageRows = await database
          .customSelect(
            'SELECT DISTINCT stage FROM sleep_canonical_stage_segments LIMIT 10',
          )
          .get();
      for (final r in stageRows) {
        final stage = r.readNullable<String>('stage');
        if (stage == 'deep') available.add('sleep.deep');
        if (stage == 'rem') available.add('sleep.rem');
        if (stage == 'light') available.add('sleep.light');
        if (stage == 'awake') available.add('sleep.awake');
      }
    } catch (_) {
      // Sleep tables may not exist yet on fresh DB.
    }

    // Pulse & HRV
    if (await hasRows('SELECT 1 FROM pulse_hourly_aggregates LIMIT 1')) {
      available.addAll([
        'pulse.resting',
        'pulse.avg',
        'pulse.min',
        'pulse.max',
      ]);
    }
    if (await hasRows('SELECT 1 FROM pulse_hrv_samples LIMIT 1')) {
      available.add('pulse.hrv');
    }

    // Nutrition
    final hasNutrition =
        await hasRows(
          'SELECT 1 FROM nutrition_logs WHERE deleted_at IS NULL LIMIT 1',
        ) ||
        await hasRows(
          'SELECT 1 FROM macro_entries WHERE deleted_at IS NULL LIMIT 1',
        );
    if (hasNutrition) {
      available.addAll([
        'nutrition.calories',
        'nutrition.protein',
        'nutrition.carbs',
        'nutrition.fat',
        'nutrition.sugar',
        'nutrition.fiber',
        'nutrition.salt',
        'nutrition.calorie_delta',
      ]);
    }
    if (await hasRows(
      'SELECT 1 FROM fluid_logs WHERE deleted_at IS NULL LIMIT 1',
    )) {
      available.add('nutrition.water');
    }
    if (await hasRows(
          'SELECT 1 FROM fluid_logs WHERE deleted_at IS NULL AND caffeine_per100ml > 0 LIMIT 1',
        ) ||
        await hasRows(
          'SELECT 1 FROM macro_entries WHERE deleted_at IS NULL AND total_caffeine > 0 LIMIT 1',
        ) ||
        await hasRows(
          "SELECT 1 FROM supplement_logs sl JOIN supplements s ON s.id = sl.supplement_id WHERE sl.deleted_at IS NULL AND s.code = 'caffeine' LIMIT 1",
        )) {
      available.add('nutrition.caffeine');
    }

    // Body
    if (await hasRows(
      "SELECT 1 FROM measurements WHERE deleted_at IS NULL AND type = 'weight' LIMIT 1",
    )) {
      available.addAll(['body.weight', 'body.weight_trend']);
    }
    if (await hasRows(
      "SELECT 1 FROM measurements WHERE deleted_at IS NULL AND type = 'fat_percent' LIMIT 1",
    )) {
      available.add('body.fat_percent');
    }

    // Steps & Cardio
    if (await hasRows(
      'SELECT 1 FROM health_step_segments WHERE deleted_at IS NULL LIMIT 1',
    )) {
      available.add('activity.steps');
    }
    if (await hasRows(
      'SELECT 1 FROM cardio_activities WHERE deleted_at IS NULL LIMIT 1',
    )) {
      available.addAll([
        'activity.cardio_duration',
        'activity.cardio_distance',
        'activity.cardio_calories',
      ]);
    }

    // Workouts
    if (await hasRows(
      'SELECT 1 FROM workout_logs WHERE deleted_at IS NULL AND end_time IS NOT NULL LIMIT 1',
    )) {
      available.addAll([
        'training.volume',
        'training.sets',
        'training.reps',
        'training.duration',
        'training.workouts',
        'training.max_e1rm',
      ]);
    }
    if (await hasRows(
      'SELECT 1 FROM set_logs WHERE deleted_at IS NULL AND is_completed = 1 AND rpe IS NOT NULL LIMIT 1',
    )) {
      available.add('training.avg_rpe');
    }
    if (await hasRows(
      'SELECT 1 FROM set_logs WHERE deleted_at IS NULL AND is_completed = 1 AND rir IS NOT NULL LIMIT 1',
    )) {
      available.add('training.avg_rir');
    }

    // Wellbeing
    try {
      final wbKinds = await database
          .customSelect(
            'SELECT DISTINCT kind FROM wellbeing_entries WHERE deleted_at IS NULL',
          )
          .get();
      for (final row in wbKinds) {
        switch (row.readNullable<String>('kind')) {
          case 'energy':
            available.add('wellbeing.energy');
          case 'sleep':
            available.add('wellbeing.sleep_feeling');
          case 'hunger':
            available.add('wellbeing.hunger');
          case 'satiety':
            available.add('wellbeing.satiety');
          case 'complaint':
            available.add('wellbeing.complaints_count');
            available.add('wellbeing.complaint_severity');
          case 'bowel':
            available.add('wellbeing.bowel_count');
        }
      }
    } catch (_) {}

    // Supplements
    if (await hasRows(
      'SELECT 1 FROM supplement_logs WHERE deleted_at IS NULL LIMIT 1',
    )) {
      available.add('supplements.total_logs');
    }

    return available;
  }

  Future<Map<String, String>> _loadRecordedMeasurementTypes(
    db.AppDatabase database,
  ) async {
    try {
      final rows = await database
          .customSelect('''
            SELECT type, unit
            FROM measurements
            WHERE deleted_at IS NULL
            GROUP BY type
            ORDER BY COUNT(*) DESC
          ''')
          .get();
      return {
        for (final row in rows)
          row.read<String>('type'): row.readNullable<String>('unit') ?? 'cm',
      };
    } catch (_) {
      return const {};
    }
  }

  Future<List<AnyChartMetricDescriptor>> _loadSupplementDescriptors(
    db.AppDatabase database,
  ) async {
    try {
      final rows = await database
          .customSelect('''
            SELECT s.id, s.name, s.unit, s.dose, s.is_tracked,
                   COUNT(sl.id) AS log_count
            FROM supplements s
            LEFT JOIN supplement_logs sl
              ON sl.supplement_id = s.id AND sl.deleted_at IS NULL
            WHERE s.deleted_at IS NULL
            GROUP BY s.id
            HAVING s.is_tracked = 1 OR COUNT(sl.id) > 0
            ORDER BY log_count DESC, s.name ASC
            LIMIT 30
          ''')
          .get();
      return [
        for (final row in rows)
          AnyChartMetricDescriptor(
            id: '$supplementPrefix${row.read<String>('id')}',
            category: AnyChartMetricCategory.supplements,
            kind: AnyChartMetricKind.dailySum,
            unitKind: AnyChartUnitKind.custom,
            customUnit: row.read<String>('unit'),
            customLabel: row.read<String>('name'),
            defaultAccentColor: const Color(0xFF06B6D4),
            icon: LucideIcons.pill,
            fractionDigits: row.read<String>('unit') == 'g' ? 1 : 0,
            minVariance: (row.readNullable<double>('dose') ?? 1.0) > 0
                ? row.read<double>('dose')
                : 1.0,
            hasRecordedData: row.read<int>('log_count') > 0,
          ),
      ];
    } catch (_) {
      return const [];
    }
  }

  Future<List<AnyChartMetricDescriptor>> _loadLoggedExerciseDescriptors(
    db.AppDatabase database, {
    required String languageCode,
  }) async {
    try {
      final rows = await database
          .customSelect(
            '''
            SELECT
              sl.exercise_id AS exercise_id,
              MAX(sl.exercise_name_snapshot) AS fallback_name,
              COUNT(DISTINCT wl.id) AS session_count
            FROM set_logs sl
            JOIN workout_logs wl ON wl.id = sl.workout_log_id
            WHERE sl.deleted_at IS NULL
              AND wl.deleted_at IS NULL
              AND wl.end_time IS NOT NULL
              AND sl.is_completed = 1
              AND sl.exercise_id IS NOT NULL
              AND sl.weight > 0
              AND sl.reps > 0
            GROUP BY sl.exercise_id
            ORDER BY session_count DESC
            LIMIT 20
            ''',
          )
          .get();
      if (rows.isEmpty) return const [];

      final exerciseIds = [
        for (final row in rows) row.read<String>('exercise_id'),
      ];
      final namesById = await _loadExerciseNames(
        database,
        exerciseIds,
        languageCode: languageCode,
      );

      return [
        for (final row in rows)
          AnyChartMetricDescriptor(
            id: '$exerciseE1rmPrefix${row.read<String>('exercise_id')}',
            category: AnyChartMetricCategory.training,
            kind: AnyChartMetricKind.state,
            unitKind: AnyChartUnitKind.weight,
            customLabel:
                '${namesById[row.read<String>('exercise_id')] ?? row.readNullable<String>('fallback_name') ?? row.read<String>('exercise_id')} (e1RM)',
            defaultAccentColor: const Color(0xFFEAB308),
            icon: LucideIcons.dumbbell,
            fractionDigits: 1,
            minVariance: 5.0,
            hasRecordedData: true,
          ),
      ];
    } catch (_) {
      return const [];
    }
  }

  Future<Map<String, String>> _loadExerciseNames(
    db.AppDatabase database,
    List<String> exerciseIds, {
    required String languageCode,
  }) async {
    if (exerciseIds.isEmpty) return const {};
    final rows = await (database.select(
      database.exerciseTranslations,
    )..where((t) => t.exerciseId.isIn(exerciseIds))).get();

    final map = <String, String>{};
    for (final row in rows) {
      if (row.languageCode == languageCode) {
        map[row.exerciseId] = row.name;
      } else if (!map.containsKey(row.exerciseId) && row.languageCode == 'en') {
        map[row.exerciseId] = row.name;
      } else {
        map.putIfAbsent(row.exerciseId, () => row.name);
      }
    }
    return map;
  }

  Future<String> _resolveExerciseName(
    db.AppDatabase database,
    String exerciseId, {
    required String languageCode,
  }) async {
    final names = await _loadExerciseNames(
      database,
      [exerciseId],
      languageCode: languageCode,
    );
    if (names.containsKey(exerciseId)) {
      return '${names[exerciseId]!} (e1RM)';
    }
    final fallback = await (database.select(database.setLogs)
          ..where((t) => t.exerciseId.equals(exerciseId))
          ..limit(1))
        .getSingleOrNull();
    return '${fallback?.exerciseNameSnapshot ?? exerciseId} (e1RM)';
  }

  Future<List<AnyChartMetricDescriptor>> _loadMicronutrientDescriptors({
    required String languageCode,
  }) async {
    try {
      final installed = await BlsFoodCatalogRefreshService.instance
          .isInstalled();
      if (!installed) return const [];
      final now = DateTime.now();
      final summary = await _micronutrientAdapter.fetchSummary(
        range: DateTimeRange(
          start: DateTime(now.year - 1, now.month, now.day),
          end: now,
        ),
        languageCode: languageCode,
      );
      if (summary.nutrients.isEmpty) return const [];
      final sorted = List<MicronutrientAverage>.from(summary.nutrients)
        ..sort((a, b) => b.loggedDays.compareTo(a.loggedDays));
      return [
        for (final nutrient in sorted.take(25))
          AnyChartMetricDescriptor(
            id: '$micronutrientPrefix${nutrient.code}',
            category: AnyChartMetricCategory.micronutrients,
            kind: AnyChartMetricKind.dailySum,
            unitKind: AnyChartUnitKind.custom,
            customUnit: nutrient.unit,
            customLabel: nutrient.name,
            defaultAccentColor: const Color(0xFF10B981),
            icon: LucideIcons.sparkles,
            fractionDigits: nutrient.averagePerLoggedDay >= 100 ? 0 : 1,
            minVariance: nutrient.averagePerLoggedDay > 0
                ? nutrient.averagePerLoggedDay * 0.25
                : 1.0,
            excludeIncompleteNutritionDays: true,
            hasRecordedData: true,
          ),
      ];
    } catch (_) {
      return const [];
    }
  }
}
