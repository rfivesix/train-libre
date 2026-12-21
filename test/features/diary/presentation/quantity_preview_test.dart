import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:train_libre/features/diary/domain/models/food_item.dart';
import 'package:train_libre/features/diary/presentation/dialogs/quantity_log_flow.dart';
import 'package:train_libre/generated/app_localizations.dart';
import 'package:train_libre/l10n/app_localization_delegates.dart';

void main() {
  testWidgets(
    'quantity sheet recalculates all macros and keeps the selected meal and beverage values',
    (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      QuantitySelection? result;
      final time = DateTime(2026, 10, 5, 8, 45);
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: appLocalizationDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async {
                  result = await showQuantityMenu(
                    context,
                    FoodItem(
                      barcode: '123',
                      name: 'Milk',
                      calories: 60,
                      protein: 3,
                      carbs: 5,
                      fat: 3.5,
                      isLiquid: true,
                      caffeineMgPer100ml: 30,
                      productQuantity: 1000,
                    ),
                    initialQuantity: 200,
                    initialDate: time,
                    editing: true,
                    initialCaffeine: 0,
                    initialMealType: 'mealtypeLunch',
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      expect(tester.testTextInput.isVisible, isFalse);
      expect(find.text('120 kcal'), findsOneWidget);
      expect(find.text('6.0 g'), findsOneWidget);
      expect(find.text('10.0 g'), findsOneWidget);
      expect(find.text('7.0 g'), findsOneWidget);
      await tester.tap(find.text('500 ml'));
      await tester.pumpAndSettle();
      expect(find.text('300 kcal'), findsOneWidget);
      await tester.enterText(find.byType(TextField).first, '150');
      await tester.pumpAndSettle();
      expect(find.text('90 kcal'), findsOneWidget);
      final save = find.textContaining('· 90 kcal');
      await tester.ensureVisible(save);
      await tester.pumpAndSettle();
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(result?.timestamp, time);
      expect(result?.quantity, 150);
      expect(result?.mealType, 'mealtypeLunch');
      expect(result?.caffeinePer100ml, 0);
      expect(result?.isLiquid, true);
    },
  );

  testWidgets(
    'solid food sheet shows gram quick-amount chips and +/- 10 g steppers',
    (tester) async {
      tester.view.physicalSize = const Size(375, 812);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      QuantitySelection? result;
      final time = DateTime(2026, 10, 5, 12, 0);
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: appLocalizationDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Builder(
              builder: (context) => TextButton(
                onPressed: () async {
                  result = await showQuantityMenu(
                    context,
                    FoodItem(
                      barcode: '456',
                      name: 'Oat Bread',
                      calories: 212,
                      protein: 6.65,
                      carbs: 39.0,
                      fat: 1.55,
                    ),
                    initialQuantity: 100,
                    initialDate: time,
                    preserveTimestamp: true,
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();
      for (final chip in ['50 g', '100 g', '150 g', '200 g', '250 g']) {
        expect(find.text(chip), findsOneWidget);
      }
      expect(find.text('Amount in grams'), findsNothing);
      expect(find.text('g'), findsOneWidget);
      expect(find.text('212 kcal'), findsOneWidget);
      await tester.tap(find.text('200 g'));
      await tester.pumpAndSettle();
      expect(find.text('424 kcal'), findsOneWidget);
      await tester.tap(find.byTooltip('+ 10 g'));
      await tester.pumpAndSettle();
      expect(find.text('445 kcal'), findsOneWidget);
      await tester.tap(find.byTooltip('− 10 g'));
      await tester.pumpAndSettle();
      expect(find.text('424 kcal'), findsOneWidget);
      final add = find.textContaining('· 424 kcal');
      await tester.ensureVisible(add);
      await tester.pumpAndSettle();
      await tester.tap(add);
      await tester.pumpAndSettle();
      expect(result?.quantity, 200);
      expect(result?.timestamp, time);
      expect(result?.isLiquid, false);
    },
  );
}
