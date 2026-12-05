import 'package:flutter_test/flutter_test.dart';
import 'package:train_libre/features/diary/domain/calculate_daily_nutrition_use_case.dart';
import 'package:train_libre/features/diary/domain/models/macro_entry.dart';
import 'package:train_libre/features/supplements/domain/models/supplement.dart';
import 'package:train_libre/features/supplements/domain/models/supplement_log.dart';

void main() {
  test(
    'catalog-linked caffeine and food-linked logs count once in nutrition',
    () {
      final now = DateTime(2026, 12, 5);
      final caffeine = Supplement(
        id: 5,
        code: 'caffeine',
        name: 'Caffeine',
        defaultDose: 100,
        unit: 'mg',
      );
      final state = CalculateDailyNutritionUseCase().execute(
        goals: null,
        targetSugar: 0,
        targetFiber: 0,
        targetSalt: 0,
        targetCaffeine: 400,
        foodEntries: [],
        fluidEntries: [],
        foodProductsByBarcode: {},
        foodProductsByArchiveLocalId: {},
        workoutLogs: [],
        macroEntries: [
          MacroEntry(
            id: 'macro',
            timestamp: now,
            mealType: 'mealtypeSnack',
            calories: 0,
            protein: 0,
            carbs: 0,
            fat: 0,
            caffeine: 20,
            calculatedNutrient: 'calories',
          ),
        ],
        supplementsForDate: [caffeine],
        allSupplements: [caffeine],
        todaysSupplementLogs: [
          SupplementLog(supplementId: 5, dose: 100, unit: 'mg', timestamp: now),
          SupplementLog(
            supplementId: 5,
            dose: 60,
            unit: 'mg',
            timestamp: now,
            sourceFoodEntryId: 7,
          ),
        ],
      );
      expect(state.summary.caffeine, 180);
      expect(state.trackedSupplements.single.totalDosedToday, 160);
    },
  );
}
