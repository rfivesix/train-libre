import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoScrollbar;
import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:train_libre/data/database_helper.dart';
import 'package:train_libre/data/drift_database.dart' as db;
import 'package:train_libre/features/diary/data/sources/product_local_data_source.dart';
import 'package:train_libre/features/diary/domain/models/food_item.dart';
import 'package:train_libre/features/diary/presentation/add_food_screen.dart';
import 'package:train_libre/generated/app_localizations.dart';
import 'package:train_libre/l10n/app_localization_delegates.dart';
import 'package:train_libre/services/theme_service.dart';

void main() {
  for (final tab in [0, 1]) {
    testWidgets('food tab $tab starts its scrollbar at the list edge', (
      tester,
    ) async {
      SharedPreferences.setMockInitialValues({});
      final database = db.AppDatabase(NativeDatabase.memory());
      DatabaseHelper.setDriftDb(database);
      addTearDown(DatabaseHelper.closeAndResetDriftDb);
      final products = ProductLocalDataSource.forTesting(database);
      for (var index = 0; index < 15; index++) {
        final barcode = 'food-$index';
        await products.insertProduct(
          FoodItem(
            barcode: barcode,
            name: 'Food $index',
            calories: 100,
            protein: 1,
            carbs: 1,
            fat: 1,
            source: FoodItemSource.user,
          ),
        );
        await products.addFavorite(barcode);
        await database
            .into(database.nutritionLogs)
            .insert(
              db.NutritionLogsCompanion(
                id: drift.Value('log-$index'),
                legacyBarcode: drift.Value(barcode),
                consumedAt: drift.Value(
                  DateTime.now().subtract(const Duration(days: 1)),
                ),
                amount: const drift.Value(100),
              ),
            );
      }

      await tester.pumpWidget(
        ChangeNotifierProvider(
          create: (_) => ThemeService(),
          child: MaterialApp(
            locale: const Locale('de'),
            localizationsDelegates: appLocalizationDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(
                context,
              ).copyWith(padding: const EdgeInsets.only(top: 44, bottom: 34)),
              child: child!,
            ),
            home: AddFoodScreen(initialTab: tab, selectionMode: true),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(Tab), findsNWidgets(3));
      if (tab == 0) {
        expect(find.byType(TextField), findsOneWidget);
        expect(find.text('Food 0'), findsOneWidget);
        expect(find.text('Relevanz'), findsNothing);
        expect(find.text('🍳'), findsNothing);
        expect(
          tester.getTopLeft(find.text('Eigene Lebensmittel')).dx,
          tester.getTopLeft(find.text('Food 0')).dx,
        );
      }
      final scrollbar = find.byType(CupertinoScrollbar);
      expect(scrollbar, findsOneWidget);
      final paint = tester.widget<CustomPaint>(
        find
            .descendant(
              of: scrollbar,
              matching: find.byWidgetPredicate(
                (widget) =>
                    widget is CustomPaint &&
                    widget.foregroundPainter is ScrollbarPainter,
              ),
            )
            .first,
      );
      final painter = paint.foregroundPainter! as ScrollbarPainter;
      expect(painter.padding.resolve(TextDirection.ltr).top, 0);
      final controller = tester
          .widget<CupertinoScrollbar>(scrollbar)
          .controller!;
      expect(controller.offset, 0);
      await tester.drag(find.byType(ListView), const Offset(0, -350));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(controller.offset, greaterThan(0));
      expect(painter.fadeoutOpacityAnimation.value, greaterThan(0));
      await tester.pumpWidget(const SizedBox.shrink());
    });
  }
}
