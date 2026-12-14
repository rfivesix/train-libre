import '../../../util/util_convert.dart';
import 'models/daily_goal.dart';
import 'models/daily_nutrition.dart';
import 'models/fluid_entry.dart';
import 'models/food_entry.dart';
import 'models/macro_entry.dart';
import 'models/food_item.dart';
import 'models/tracked_food_item.dart';
import '../../supplements/domain/models/supplement.dart';
import '../../supplements/domain/models/supplement_log.dart';
import '../../supplements/domain/models/tracked_supplement.dart';
import '../../workout/domain/models/workout_log.dart';

class DailyNutritionState {
  final DailyNutrition summary;
  final Map<String, List<TrackedFoodItem>> entriesByMeal;
  final Map<String, List<MacroEntry>> macroEntriesByMeal;
  final List<TrackedSupplement> trackedSupplements;
  final Map<String, dynamic>? workoutSummary;

  DailyNutritionState({
    required this.summary,
    required this.entriesByMeal,
    required this.macroEntriesByMeal,
    required this.trackedSupplements,
    this.workoutSummary,
  });
}

class CalculateDailyNutritionUseCase {
  DailyNutritionState execute({
    required DailyGoal? goals,
    required int targetSugar,
    required int targetFiber,
    required int targetSalt,
    required int targetCaffeine,
    required List<FoodEntry> foodEntries,
    List<MacroEntry> macroEntries = const [],
    required List<FluidEntry> fluidEntries,
    required Map<String, FoodItem> foodProductsByBarcode,
    required Map<int, FoodItem> foodProductsByArchiveLocalId,
    required List<WorkoutLog> workoutLogs,
    required List<Supplement> supplementsForDate,
    required List<Supplement> allSupplements,
    required List<SupplementLog> todaysSupplementLogs,
  }) {
    final targetCalories = goals?.targetCalories ?? 2500;
    final targetProtein = goals?.targetProtein ?? 180;
    final targetCarbs = goals?.targetCarbs ?? 250;
    final targetFat = goals?.targetFat ?? 80;
    final targetWater = goals?.targetWater ?? 3000;

    final summary = DailyNutrition(
      targetCalories: targetCalories,
      targetProtein: targetProtein,
      targetCarbs: targetCarbs,
      targetFat: targetFat,
      targetWater: targetWater,
      targetSugar: targetSugar,
      targetFiber: targetFiber,
      targetSalt: targetSalt,
      targetCaffeine: targetCaffeine,
    );

    // Workout Summary
    Map<String, dynamic>? workoutSummary;
    Duration totalDuration = Duration.zero;
    double totalVolume = 0.0;
    int totalSets = 0;
    int completedCount = 0;
    final completedWorkouts = <WorkoutLog>[];

    for (final log in workoutLogs) {
      if (log.endTime == null) continue;
      completedCount++;
      completedWorkouts.add(log);
      totalDuration += log.endTime!.difference(log.startTime);
      totalSets += log.sets.length;
      for (final set in log.sets) {
        totalVolume += (set.weightKg ?? 0) * (set.reps ?? 0);
      }
    }

    if (completedCount > 0) {
      workoutSummary = {
        'duration': totalDuration,
        'volume': totalVolume,
        'sets': totalSets,
        'count': completedCount,
        'workouts': completedWorkouts,
      };
    }

    // Food and cache properties for O(1) quantity matching
    final Map<int, List<int>> fluidFoodSignatures = {};
    final Map<String, List<TrackedFoodItem>> groupedEntries = {
      'mealtypeBreakfast': [],
      'mealtypeLunch': [],
      'mealtypeDinner': [],
      'mealtypeSnack': [],
    };
    final Map<String, List<MacroEntry>> groupedMacroEntries = {
      'mealtypeBreakfast': [],
      'mealtypeLunch': [],
      'mealtypeDinner': [],
      'mealtypeSnack': [],
    };

    for (final entry in foodEntries) {
      final foodItem = entry.archiveLocalId != null
          ? foodProductsByArchiveLocalId[entry.archiveLocalId!]
          : foodProductsByBarcode[entry.barcode];
      if (foodItem != null) {
        if (foodItem.isFluid || (foodItem.isLiquid ?? false)) {
          final qty = entry.quantityInGrams;
          final ms = entry.timestamp.millisecondsSinceEpoch;
          final signatureList = fluidFoodSignatures[qty];
          if (signatureList != null) {
            signatureList.add(ms);
          } else {
            fluidFoodSignatures[qty] = [ms];
          }
        }

        final ratio = entry.quantityInGrams / 100.0;
        summary.calories += (foodItem.calories * ratio).round();
        summary.protein += (foodItem.protein * ratio).round();
        summary.carbs += (foodItem.carbs * ratio).round();
        summary.fat += (foodItem.fat * ratio).round();
        summary.sugar += (foodItem.sugar ?? 0) * ratio;
        summary.fiber += (foodItem.fiber ?? 0) * ratio;
        summary.salt += (foodItem.salt ?? 0) * ratio;

        final trackedItem = TrackedFoodItem(entry: entry, item: foodItem);
        groupedEntries[entry.mealType]?.add(trackedItem);
      }
    }

    for (final entry in macroEntries) {
      summary.calories += entry.totalCalories.round();
      summary.protein += entry.totalProtein.round();
      summary.carbs += entry.totalCarbs.round();
      summary.fat += entry.totalFat.round();
      summary.sugar += entry.totalSugar ?? 0;
      summary.fiber += entry.totalFiber ?? 0;
      summary.salt += entry.totalSalt ?? 0;
      summary.caffeine += entry.totalCaffeine ?? 0;
      groupedMacroEntries[entry.mealType]?.add(entry);
    }

    // Fluids
    for (final entry in fluidEntries) {
      summary.water += entry.quantityInMl;

      // Short-circuit: skip evaluating duplicate logic if entry is already explicitly linked
      if (entry.linkedFoodEntryId != null || entry.linkedMacroEntryId != null) {
        continue;
      }

      bool isDuplicateOfFood = false;
      final matchingMsList = fluidFoodSignatures[entry.quantityInMl];
      if (matchingMsList != null) {
        final entryMs = entry.timestamp.millisecondsSinceEpoch;
        for (final ms in matchingMsList) {
          // Defensive match: same day/time and similar quantity (< 2 seconds)
          if ((entryMs - ms).abs() < 2000) {
            isDuplicateOfFood = true;
            break;
          }
        }
      }

      if (isDuplicateOfFood) {
        continue;
      }

      summary.calories += entry.kcal ?? 0;
      final factor = entry.quantityInMl / 100.0;
      summary.sugar += (entry.sugarPer100ml ?? 0) * factor;
      summary.carbs += ((entry.carbsPer100ml ?? 0) * factor).round();
    }

    for (var meal in groupedEntries.values) {
      meal.sort((a, b) => b.entry.timestamp.compareTo(a.entry.timestamp));
    }
    for (var meal in groupedMacroEntries.values) {
      meal.sort((a, b) => b.timestamp.compareTo(a.timestamp));
    }

    // Supplements
    final Map<int, double> todaysDoses = {};
    final units = <int, String>{
      for (final s in allSupplements)
        if (s.id != null) s.id!: s.unit,
      for (final s in supplementsForDate)
        if (s.id != null) s.id!: s.unit,
    };
    for (final log in todaysSupplementLogs) {
      final targetUnit = units[log.supplementId] ?? log.unit;
      if (!compatibleSupplementUnits(log.unit, targetUnit)) {
        // Keep the detail sheet accessible even on unscheduled days.
        todaysDoses[log.supplementId] ??= 0.0;
        continue;
      }
      final amount = convert(
        log.dose,
        normalizeSupplementUnit(log.unit),
        normalizeSupplementUnit(targetUnit),
      );
      final currentDose = todaysDoses[log.supplementId];
      if (currentDose != null) {
        todaysDoses[log.supplementId] = currentDose + amount;
      } else {
        todaysDoses[log.supplementId] = amount;
      }
    }

    final double targetCaffeineDouble = targetCaffeine.toDouble();
    final Set<int> trackedSuppIds = {};
    final List<TrackedSupplement> trackedSupps = [];

    for (final s in supplementsForDate) {
      final hasLog = todaysDoses.containsKey(s.id);
      if (s.isTracked || hasLog) {
        var supplementToUse = s;
        if (s.isCaffeine && s.dailyGoal == null && s.dailyLimit == null) {
          supplementToUse = Supplement(
            id: s.id,
            code: s.code,
            name: s.name,
            defaultDose: s.defaultDose,
            unit: s.unit,
            dailyLimit: convert(
              targetCaffeineDouble,
              'mg',
              normalizeSupplementUnit(s.unit),
            ),
            notes: s.notes,
            isBuiltin: s.isBuiltin,
            isTracked: s.isTracked,
          );
        }
        trackedSupps.add(
          TrackedSupplement(
            supplement: supplementToUse,
            totalDosedToday: todaysDoses[s.id] ?? 0.0,
          ),
        );
        if (s.id != null) {
          trackedSuppIds.add(s.id!);
        }
      }
    }

    Supplement? caffeineSupplement;
    // Fast path: Find unaccounted active doses to short-circuit iteration.
    int unaccountedDoses = 0;
    for (final id in todaysDoses.keys) {
      if (!trackedSuppIds.contains(id)) unaccountedDoses++;
    }

    for (final s in allSupplements) {
      // Short-circuit if we found caffeine and accounted for all active logs
      if (caffeineSupplement != null && unaccountedDoses == 0) {
        break;
      }

      final isCaffeine = s.isCaffeine;

      if (caffeineSupplement == null && isCaffeine) {
        caffeineSupplement = s;
      }

      if (unaccountedDoses > 0 &&
          s.id != null &&
          todaysDoses.containsKey(s.id) &&
          !trackedSuppIds.contains(s.id)) {
        var supplementToUse = s;
        if (isCaffeine && s.dailyGoal == null && s.dailyLimit == null) {
          supplementToUse = Supplement(
            id: s.id,
            code: s.code,
            name: s.name,
            defaultDose: s.defaultDose,
            unit: s.unit,
            dailyLimit: convert(
              targetCaffeineDouble,
              'mg',
              normalizeSupplementUnit(s.unit),
            ),
            notes: s.notes,
            isBuiltin: s.isBuiltin,
            isTracked: s.isTracked,
          );
        }
        trackedSupps.add(
          TrackedSupplement(
            supplement: supplementToUse,
            totalDosedToday: todaysDoses[s.id]!,
          ),
        );
        trackedSuppIds.add(s.id!);
        unaccountedDoses--;
      }
    }

    if (caffeineSupplement != null && caffeineSupplement.id != null) {
      final unit = normalizeSupplementUnit(units[caffeineSupplement.id]);
      if (compatibleSupplementUnits(unit, 'mg')) {
        summary.caffeine += convert(
          todaysDoses[caffeineSupplement.id] ?? 0.0,
          unit,
          'mg',
        );
      }
    }

    return DailyNutritionState(
      summary: summary,
      entriesByMeal: groupedEntries,
      macroEntriesByMeal: groupedMacroEntries,
      trackedSupplements: trackedSupps,
      workoutSummary: workoutSummary,
    );
  }
}
