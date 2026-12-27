import 'dart:math' as math;

import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../generated/app_localizations.dart';
import '../../../../services/unit_service.dart';
import '../../../../theme/app_colors.dart';
import '../../../../util/l10n_ext.dart';
import '../../domain/any_chart/any_chart_models.dart';

/// Localization, formatting, and color-pairing helpers for Any-Chart UI.
class AnyChartL10n {
  const AnyChartL10n._();

  static String categoryLabel(
    AppLocalizations l10n,
    AnyChartMetricCategory category,
  ) => switch (category) {
    AnyChartMetricCategory.sleep => l10n.anyChartCategorySleep,
    AnyChartMetricCategory.pulse => l10n.anyChartCategoryPulse,
    AnyChartMetricCategory.nutrition => l10n.anyChartCategoryNutrition,
    AnyChartMetricCategory.body => l10n.anyChartCategoryBody,
    AnyChartMetricCategory.activity => l10n.anyChartCategoryActivity,
    AnyChartMetricCategory.training => l10n.anyChartCategoryTraining,
    AnyChartMetricCategory.wellbeing => l10n.anyChartCategoryWellbeing,
    AnyChartMetricCategory.supplements => l10n.anyChartCategorySupplements,
    AnyChartMetricCategory.micronutrients =>
      l10n.anyChartCategoryMicronutrients,
  };

  static String profileName(AppLocalizations l10n, AnyChartProfile profile) {
    return switch (profile.presetNameKey) {
      'recovery' => l10n.anyChartPresetRecovery,
      'body_nutrition' => l10n.anyChartPresetBodyNutrition,
      'activity_sleep' => l10n.anyChartPresetActivitySleep,
      _ => profile.name.trim().isEmpty
          ? l10n.anyChartProfileDefaultName(1)
          : profile.name,
    };
  }

  static String metricLabel(
    AppLocalizations l10n,
    AnyChartMetricDescriptor descriptor,
  ) {
    if (descriptor.measurementKey != null) {
      return l10n.getLocalizedMeasurementName(descriptor.measurementKey!);
    }
    if (descriptor.customLabel != null && descriptor.customLabel!.isNotEmpty) {
      return descriptor.customLabel!;
    }
    return switch (descriptor.id) {
      'sleep.score' => l10n.anyChartMetricSleepScore,
      'sleep.duration' => l10n.anyChartMetricSleepDuration,
      'sleep.efficiency' => l10n.anyChartMetricSleepEfficiency,
      'sleep.regularity' => l10n.anyChartMetricSleepRegularity,
      'sleep.deep' => l10n.anyChartMetricSleepDeep,
      'sleep.rem' => l10n.anyChartMetricSleepRem,
      'sleep.light' => l10n.anyChartMetricSleepLight,
      'sleep.awake' => l10n.anyChartMetricSleepAwake,
      'sleep.interruptions' => l10n.anyChartMetricSleepInterruptions,
      'sleep.resting_hr' => l10n.anyChartMetricSleepRestingHr,
      'pulse.resting' => l10n.anyChartMetricPulseResting,
      'pulse.avg' => l10n.anyChartMetricPulseAvg,
      'pulse.min' => l10n.anyChartMetricPulseMin,
      'pulse.max' => l10n.anyChartMetricPulseMax,
      'pulse.hrv' => l10n.anyChartMetricPulseHrv,
      'nutrition.calories' => l10n.anyChartMetricCalories,
      'nutrition.protein' => l10n.anyChartMetricProtein,
      'nutrition.carbs' => l10n.anyChartMetricCarbs,
      'nutrition.fat' => l10n.anyChartMetricFat,
      'nutrition.water' => l10n.anyChartMetricWater,
      'nutrition.caffeine' => l10n.anyChartMetricCaffeine,
      'nutrition.sugar' => l10n.anyChartMetricSugar,
      'nutrition.fiber' => l10n.anyChartMetricFiber,
      'nutrition.salt' => l10n.anyChartMetricSalt,
      'nutrition.calorie_delta' => l10n.anyChartMetricCalorieDelta,
      'body.weight' => l10n.anyChartMetricWeight,
      'body.weight_trend' => l10n.anyChartMetricWeightTrend,
      'body.fat_percent' => l10n.anyChartMetricBodyFat,
      'activity.steps' => l10n.anyChartMetricSteps,
      'activity.cardio_duration' => l10n.anyChartMetricCardioDuration,
      'activity.cardio_distance' => l10n.anyChartMetricCardioDistance,
      'activity.cardio_calories' => l10n.anyChartMetricCardioCalories,
      'training.volume' => l10n.anyChartMetricTrainingVolume,
      'training.sets' => l10n.anyChartMetricTrainingSets,
      'training.reps' => l10n.anyChartMetricTrainingReps,
      'training.duration' => l10n.anyChartMetricTrainingDuration,
      'training.workouts' => l10n.anyChartMetricTrainingWorkouts,
      'training.avg_rpe' => l10n.anyChartMetricTrainingRpe,
      'training.avg_rir' => l10n.anyChartMetricTrainingRir,
      'training.max_e1rm' => l10n.anyChartMetricTrainingMaxE1rm,
      'wellbeing.energy' => l10n.anyChartMetricWellbeingEnergy,
      'wellbeing.sleep_feeling' => l10n.anyChartMetricWellbeingSleep,
      'wellbeing.hunger' => l10n.anyChartMetricWellbeingHunger,
      'wellbeing.satiety' => l10n.anyChartMetricWellbeingSatiety,
      'wellbeing.complaints_count' => l10n.anyChartMetricWellbeingComplaints,
      'wellbeing.complaint_severity' => l10n.anyChartMetricWellbeingSeverity,
      'wellbeing.bowel_count' => l10n.anyChartMetricWellbeingBowel,
      'supplements.total_logs' => l10n.anyChartMetricSupplementsLogs,
      _ => descriptor.id,
    };
  }

  static String viewModeLabel(
    AppLocalizations l10n,
    AnyChartViewMode mode,
  ) => switch (mode) {
    AnyChartViewMode.auto => l10n.anyChartModeAuto,
    AnyChartViewMode.line => l10n.anyChartModeLine,
    AnyChartViewMode.bar => l10n.anyChartModeBar,
    AnyChartViewMode.scatter => l10n.anyChartModeScatter,
  };

  static String seriesStyleLabel(
    AppLocalizations l10n,
    AnyChartSeriesStyle style,
  ) => switch (style) {
    AnyChartSeriesStyle.auto => l10n.anyChartModeAuto,
    AnyChartSeriesStyle.line => l10n.anyChartModeLine,
    AnyChartSeriesStyle.bar => l10n.anyChartModeBar,
    AnyChartSeriesStyle.area => l10n.anyChartStyleArea,
  };

  static String correlationStrengthLabel(
    AppLocalizations l10n,
    AnyChartCorrelationStrength strength,
  ) => switch (strength) {
    AnyChartCorrelationStrength.insufficient =>
      l10n.anyChartCorrelationInsufficient,
    AnyChartCorrelationStrength.strongPositive =>
      l10n.anyChartCorrelationStrongPositive,
    AnyChartCorrelationStrength.moderatePositive =>
      l10n.anyChartCorrelationModeratePositive,
    AnyChartCorrelationStrength.weakPositive =>
      l10n.anyChartCorrelationWeakPositive,
    AnyChartCorrelationStrength.neutral => l10n.anyChartCorrelationNeutral,
    AnyChartCorrelationStrength.weakNegative =>
      l10n.anyChartCorrelationWeakNegative,
    AnyChartCorrelationStrength.moderateNegative =>
      l10n.anyChartCorrelationModerateNegative,
    AnyChartCorrelationStrength.strongNegative =>
      l10n.anyChartCorrelationStrongNegative,
  };

  static String formatLagOffset(int lagDays) {
    if (lagDays > 0) return '+$lagDays';
    return '$lagDays';
  }

  /// Formats a canonical value with its unit for KPI cards and scrub tooltips.
  static String formatValue(
    double? canonicalValue,
    AnyChartMetricDescriptor descriptor,
    UnitService units, {
    String? locale,
    bool includeUnit = true,
    bool showPlusSign = false,
  }) {
    if (canonicalValue == null || !canonicalValue.isFinite) return '—';
    final display = descriptor.toDisplayValue(canonicalValue, units);
    final digits = descriptor.fractionDigits;
    final prefix = (showPlusSign || descriptor.unitKind == AnyChartUnitKind.kcalDelta) &&
            display > 0
        ? '+'
        : '';

    final String numberText;
    if (digits == 0) {
      numberText = NumberFormat.decimalPattern(locale).format(display.round());
    } else {
      final rounded = double.parse(display.toStringAsFixed(digits));
      numberText = NumberFormat.decimalPatternDigits(
        locale: locale,
        decimalDigits: digits,
      ).format(rounded);
    }

    final unit = includeUnit ? descriptor.unitSuffix(units) : '';
    if (unit.isEmpty) return '$prefix$numberText';
    if (unit == '%' || unit == '/5') return '$prefix$numberText$unit';
    return '$prefix$numberText $unit';
  }

  /// Compact axis tick label (abbreviates large numbers like `12.4k` so Y-axis
  /// ticks never overlap the chart).
  static String formatAxisTick(
    double displayValue,
    AnyChartMetricDescriptor descriptor,
    UnitService units, {
    String? locale,
  }) {
    if (!displayValue.isFinite) return '';
    final abs = displayValue.abs();
    final prefix =
        descriptor.unitKind == AnyChartUnitKind.kcalDelta && displayValue > 0
        ? '+'
        : '';
    final unit = descriptor.unitSuffix(units);

    String compactNum;
    if (abs >= 10000) {
      compactNum = '${(displayValue / 1000).toStringAsFixed(1)}k';
    } else if (descriptor.fractionDigits == 0) {
      compactNum = NumberFormat.decimalPattern(
        locale,
      ).format(displayValue.round());
    } else {
      compactNum = NumberFormat.decimalPatternDigits(
        locale: locale,
        decimalDigits: descriptor.fractionDigits,
      ).format(displayValue);
    }

    if (unit.isEmpty) return '$prefix$compactNum';
    if (unit == '%' || unit == '/5') return '$prefix$compactNum$unit';
    // Keep very long axis labels tidy on narrow phones.
    if (compactNum.length + unit.length > 9) return '$prefix$compactNum';
    return '$prefix$compactNum $unit';
  }

  /// Resolves high-contrast, theme-harmonious colors for Metric A and Metric B.
  ///
  /// Uses Train Libre's [MacroColors] when applicable, respects the user's
  /// primary accent color, and automatically chooses a contrasting fallback for
  /// Metric B if the two defaults are perceptually too close.
  static ({Color primary, Color secondary}) resolveSeriesColors(
    BuildContext context,
    AnyChartMetricDescriptor primary,
    AnyChartMetricDescriptor? secondary,
  ) {
    final theme = Theme.of(context);
    final macros = theme.extension<MacroColors>();

    Color colorFor(AnyChartMetricDescriptor d, {required bool isPrimary}) {
      if (macros != null) {
        switch (d.id) {
          case 'nutrition.calories':
          case 'nutrition.calorie_delta':
            return macros.calories;
          case 'nutrition.protein':
            return macros.protein;
          case 'nutrition.carbs':
            return macros.carbs;
          case 'nutrition.fat':
            return macros.fat;
          case 'nutrition.water':
            return macros.water;
          case 'nutrition.sugar':
            return macros.sugar;
          case 'nutrition.fiber':
            return macros.fiber;
          case 'nutrition.salt':
            return macros.salt;
          case 'nutrition.caffeine':
            return macros.caffeine;
        }
      }
      if (isPrimary &&
          (d.id == 'body.weight' || d.id == 'body.weight_trend')) {
        return theme.colorScheme.primary;
      }
      return d.defaultAccentColor;
    }

    final primaryColor = colorFor(primary, isPrimary: true);
    if (secondary == null) {
      return (primary: primaryColor, secondary: const Color(0xFFF97316));
    }

    var secondaryColor = colorFor(secondary, isPrimary: false);
    if (_colorDistance(primaryColor, secondaryColor) < 0.34) {
      const candidates = <Color>[
        Color(0xFFF97316), // Warm orange
        Color(0xFF10B981), // Emerald
        Color(0xFFEC4899), // Rose
        Color(0xFF8B5CF6), // Violet
        Color(0xFF0EA5E9), // Sky
      ];
      for (final candidate in candidates) {
        if (_colorDistance(primaryColor, candidate) >= 0.40) {
          secondaryColor = candidate;
          break;
        }
      }
    }

    return (primary: primaryColor, secondary: secondaryColor);
  }

  static double _colorDistance(Color a, Color b) {
    final dr = a.r - b.r;
    final dg = a.g - b.g;
    final db = a.b - b.b;
    return math.sqrt(dr * dr + dg * dg + db * db);
  }
}
