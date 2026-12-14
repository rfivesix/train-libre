import 'models/fluid_entry.dart';
import 'models/food_item.dart';

/// Values per 100 ml for the preview and the corresponding diary entry.
/// The beverage catalog is optional. Its exact BLS food wins over the estimate.
typedef DrinkNutrition = ({
  double kcal,
  double sugar,
  double carbs,
  double caffeine,
});

enum DrinkPreset {
  water([250, 330, 500, 750, 1000], barcode: 'bls:N110000'),
  sparkling([250, 330, 500, 1000], barcode: 'bls:N127000'),
  tea([200, 300, 500], barcode: 'bls:N630000', caffeine: 20),
  coffee([30, 150, 250, 350], barcode: 'bls:N410100', kcal: 1, caffeine: 40),
  soda([250, 330, 500], barcode: 'bls:N340000', kcal: 41, sugar: 10.3),
  zero([250, 330, 500], barcode: 'bls:N352000'),
  juice(
    [200, 250, 330],
    barcode: 'bls:F110600',
    kcal: 44,
    sugar: 9.585,
    carbs: 10.585,
  ),
  energy([250, 355, 500], kcal: 45, sugar: 11, caffeine: 32),
  // Alcoholic drinks aren't flagged as fluids in the BLS catalog. Keep
  // standalone estimates rather than duplicating them in the solid food list.
  beer([330, 500], kcal: 38, sugar: 0.108, carbs: 2.218, alcohol: 3.88),
  wine([100, 150, 200], kcal: 70, sugar: 0.67, carbs: 0.7, alcohol: 9.2),
  spirits([20, 40], kcal: 225, alcohol: 32.1),
  custom([250, 330, 500]);

  const DrinkPreset(
    this.sizes, {
    this.barcode,
    double kcal = 0,
    double sugar = 0,
    double? carbs,
    double caffeine = 0,
    this.alcohol = 0,
  }) : estimate = (
         kcal: kcal,
         sugar: sugar,
         carbs: carbs ?? sugar,
         caffeine: caffeine,
       );

  final List<int> sizes;
  final String? barcode;
  final DrinkNutrition estimate;
  final double alcohol;

  int get stepMl => sizes.first <= 40 ? 10 : 50;
  int initialMl(int? current) => sizes.contains(current) ? current! : sizes[1];

  DrinkNutrition nutrition(FoodItem? item) {
    if (item == null) return estimate;
    return (
      kcal: item.calories.toDouble(),
      sugar: item.sugar ?? 0,
      carbs: item.carbs,
      // Respect an explicit zero for caffeine-free soft drinks.
      caffeine:
          item.caffeineMgPer100ml ??
          item.caffeineMgPer100g ??
          estimate.caffeine,
    );
  }

  /// Legacy and custom drinks have no preset ID. Name alone isn't sufficient
  /// evidence, since e.g. a manually entered coffee can contain added sugar.
  bool matches(FluidEntry entry) =>
      this != custom &&
      entry.sugarPer100ml == estimate.sugar &&
      entry.carbsPer100ml == estimate.carbs &&
      (this == zero || entry.caffeinePer100ml == estimate.caffeine) &&
      (entry.kcal ?? 0) == (estimate.kcal * entry.quantityInMl / 100).round();
}
