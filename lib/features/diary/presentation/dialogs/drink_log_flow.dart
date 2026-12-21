import '../../../../data/database_helper.dart';
import '../../domain/models/fluid_entry.dart';
import '../../domain/models/food_entry.dart';
import '../../domain/models/food_item.dart';
import '../meal_editor_screen.dart';
import 'quantity_log_flow.dart';

/// The fluid row owns its hydration volume. When an exact BLS food is
/// available the linked nutrition row owns calories, macros and micronutrients.
Future<void> saveDrink(FluidEntry entry, {FoodItem? product}) async {
  final db = DatabaseHelper.instance;
  await db.dbInstance.transaction(() async {
    final existingId = entry.id;
    if (existingId != null) {
      // Only standalone drinks are edited here. Delete before attaching a
      // new food, as that changes the key used to find the previous dose.
      await db.supplementLocalDataSource.deleteCaffeineLogByFluidEntryId(
        existingId,
      );
    }
    final foodId = product == null
        ? null
        : await db.insertFoodEntry(
            FoodEntry(
              barcode: product.barcode,
              timestamp: entry.timestamp,
              quantityInGrams: entry.quantityInMl,
              mealType: MealTypeTimeExtension.fromDateTime(entry.timestamp)
                  .toMealTypeKey,
            ),
          );
    final drink = entry.copyWith(linkedFoodEntryId: foodId);
    final int fluidId;
    if (existingId == null) {
      fluidId = await db.insertFluidEntry(drink);
    } else {
      await db.updateFluidEntry(drink);
      fluidId = existingId;
    }
    final dose = (entry.caffeinePer100ml ?? 0) * entry.quantityInMl / 100;
    if (dose > 0) {
      await logDrinkCaffeineDose(
        doseMg: dose,
        timestamp: entry.timestamp,
        foodEntryId: foodId,
        fluidEntryId: fluidId,
      );
    }
  });
}
