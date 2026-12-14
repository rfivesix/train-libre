import 'package:drift/native.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:train_libre/data/database_helper.dart';
import 'package:train_libre/data/drift_database.dart' show AppDatabase;
import 'package:train_libre/features/diary/data/sources/product_local_data_source.dart';
import 'package:train_libre/features/diary/domain/drink_preset.dart';
import 'package:train_libre/features/diary/domain/models/fluid_entry.dart';
import 'package:train_libre/features/diary/domain/models/food_item.dart';
import 'package:train_libre/features/diary/presentation/dialogs/drink_log_flow.dart';
import 'package:train_libre/features/diary/presentation/dialogs/fluid_dialog_content.dart';
import 'package:train_libre/features/diary/presentation/widgets/nutrition_metric_grid.dart';
import 'package:train_libre/generated/app_localizations.dart';
import 'package:train_libre/l10n/app_localization_delegates.dart';
import 'package:train_libre/services/unit_service.dart';
import 'package:train_libre/widgets/common/app_button.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final date = DateTime(2026, 12, 8, 10, 30);
  final coffee = FoodItem(
    barcode: 'bls:N410100',
    name: 'Coffee',
    nameDe: 'Kaffee (Getränk)',
    source: FoodItemSource.base,
    isFluid: true,
    calories: 1,
    protein: 0.1,
    carbs: 0,
    fat: 0,
    caffeineMgPer100ml: 40,
  );

  Future<UnitService> pumpDrink(
    WidgetTester tester, {
    FluidEntry? editing,
  }) async {
    SharedPreferences.setMockInitialValues({'unit_system': 'metric'});
    final units = UnitService();
    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: units,
        child: MaterialApp(
          locale: const Locale('de'),
          localizationsDelegates: appLocalizationDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: SizedBox(
                width: 340,
                child: FluidDialogContent(
                  timestamp: date,
                  catalog: {coffee.barcode: coffee},
                  editing: editing,
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    return units;
  }

  testWidgets(
    'sizes follow the chosen drink, retain compatible amounts and preview live values',
    (tester) async {
      await pumpDrink(tester);
      expect(tester.testTextInput.isVisible, isFalse);
      expect(find.byIcon(LucideIcons.scan_barcode), findsNothing);
      expect(find.text('Menge'), findsNothing);
      expect(find.text('ml'), findsOneWidget);
      expect(find.text('250 ml eintragen'), findsOneWidget);
      expect(find.text('500 ml'), findsOneWidget);
      await tester.tap(find.text('Kaffee'));
      await tester.pumpAndSettle();
      expect(find.text('250 ml eintragen'), findsOneWidget);
      expect(find.text('BLS · Kaffee (Getränk)'), findsOneWidget);
      expect(find.byType(NutritionMetricGrid), findsOneWidget);
      expect(find.text('100 mg'), findsOneWidget);
      await tester.tap(find.text('Tee'));
      await tester.pumpAndSettle();
      expect(find.text('300 ml eintragen'), findsOneWidget);
      expect(find.text('60 mg'), findsOneWidget);
      await tester.tap(find.text('Saft'));
      await tester.pumpAndSettle();
      expect(find.text('Geschätzte Werte'), findsNothing);
      expect(find.byType(NutritionMetricGrid), findsOneWidget);
      await tester.tap(find.text('Schnaps'));
      await tester.pumpAndSettle();
      expect(find.text('Geschätzte Werte'), findsNothing);
      expect(find.text('40 ml eintragen'), findsOneWidget);
      expect(find.text('20 ml'), findsOneWidget);
      expect(find.text('40 ml'), findsOneWidget);
      await tester.tap(find.text('20 ml'));
      await tester.pumpAndSettle();
      expect(find.text('20 ml eintragen'), findsOneWidget);
      expect(find.text('45 kcal'), findsOneWidget);
      await tester.tap(find.byTooltip('+ 10 ml'));
      await tester.pumpAndSettle();
      expect(find.text('30 ml eintragen'), findsOneWidget);
      await tester.enterText(find.byType(TextField), '0');
      await tester.pump();
      expect(
        tester.widget<AppButton>(find.byType(AppButton)).onPressed,
        isNull,
      );
    },
  );

  testWidgets(
    'a custom coffee retains its own sugar and caffeine when edited',
    (tester) async {
      final units = await pumpDrink(
        tester,
        editing: FluidEntry(
          id: 8,
          timestamp: date,
          name: 'Kaffee',
          quantityInMl: 300,
          sugarPer100ml: 4.5,
          caffeinePer100ml: 15,
        ),
      );
      expect(find.byType(TextField), findsNWidgets(4));
      expect(find.text('45 mg'), findsOneWidget);
      expect(find.text('13.5 g'), findsOneWidget);
      await units.setUnitSystem(UnitSystem.imperial);
      await tester.pumpAndSettle();
      expect(find.text('10.14'), findsOneWidget);
      expect(find.text('fl oz'), findsOneWidget);
      expect(find.text('45 mg'), findsOneWidget);
      expect(find.text('13.5 g'), findsOneWidget);
    },
  );

  testWidgets(
    'zero preset accepts optional caffeine and preserves it on edit',
    (tester) async {
      await pumpDrink(tester);
      await tester.tap(find.text('Zero'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('330 ml'));
      await tester.pumpAndSettle();
      expect(find.text('Koffein (optional)'), findsOneWidget);
      await tester.enterText(find.byType(TextField).last, '10');
      await tester.pump();
      expect(find.text('33 mg'), findsOneWidget);

      await pumpDrink(
        tester,
        editing: FluidEntry(
          id: 12,
          timestamp: date,
          name: 'Zero',
          quantityInMl: 330,
          kcal: 0,
          sugarPer100ml: 0,
          carbsPer100ml: 0,
          caffeinePer100ml: 10,
        ),
      );
      expect(find.byType(TextField), findsNWidgets(2));
      expect(find.text('33 mg'), findsOneWidget);
      expect(find.text('10'), findsOneWidget);
    },
  );

  test('the seven mapped BLS products have unique stable IDs', () {
    final ids = DrinkPreset.values.map((p) => p.barcode).whereType<String>();
    expect(ids.toSet(), hasLength(7));
    expect(DrinkPreset.coffee.barcode, coffee.barcode);
    expect(DrinkPreset.coffee.nutrition(coffee).caffeine, 40);
    expect(DrinkPreset.spirits.sizes, [20, 40]);
  });

  test('converting a standalone drink into BLS coffee links its log and replaces the dose once', () async {
    final database = AppDatabase(NativeDatabase.memory());
    DatabaseHelper.setDriftDb(database);
    addTearDown(DatabaseHelper.closeAndResetDriftDb);
    final db = DatabaseHelper.instance;
    await db.ensureStandardSupplements();
    await ProductLocalDataSource.instance.insertProduct(coffee);
    await saveDrink(
      FluidEntry(
        name: 'Energy',
        quantityInMl: 250,
        timestamp: date,
        caffeinePer100ml: 32,
      ),
    );
    final before = await database.select(database.fluidLogs).getSingle();
    final oldDose = await database.select(database.supplementLogs).getSingle();
    expect(oldDose.amount, 80);
    expect(oldDose.sourceFluidLogId, before.id);
    await saveDrink(
      FluidEntry(
        id: before.localId,
        name: 'Kaffee',
        quantityInMl: 150,
        timestamp: date,
        caffeinePer100ml: 40,
        kcal: 2,
      ),
      product: coffee,
    );
    final food = await database.select(database.nutritionLogs).getSingle();
    final drink = await database.select(database.fluidLogs).getSingle();
    final dose = await database.select(database.supplementLogs).getSingle();
    expect(food.legacyBarcode, coffee.barcode);
    expect(food.amount, 150);
    expect(food.mealType, 'mealtypeBreakfast');
    expect(drink.linkedNutritionLogId, food.id);
    expect(drink.amountMl, 150);
    expect(dose.sourceNutritionLogId, food.id);
    expect(dose.amount, 60);
    await db.deleteFluidEntry(drink.localId);
    expect(await database.select(database.nutritionLogs).get(), isEmpty);
    expect(await database.select(database.supplementLogs).get(), isEmpty);
  });
}
