import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:train_libre/data/database_helper.dart';
import 'package:train_libre/data/drift_database.dart' show AppDatabase;
import 'package:train_libre/features/diary/presentation/create_food_screen.dart';
import 'package:train_libre/generated/app_localizations.dart';
import 'package:train_libre/l10n/app_localization_delegates.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  for (final separator in [',', '.']) {
    testWidgets('Saves decimal nutrients with $separator', (tester) async {
      SharedPreferences.setMockInitialValues({});
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      DatabaseHelper.setDriftDb(db);
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('de'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: appLocalizationDelegates,
          home: const CreateFoodScreen(),
        ),
      );
      await tester.pumpAndSettle();
      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'Test');
      await tester.enterText(fields.at(2), '85${separator}6');
      await tester.enterText(fields.at(3), '12${separator}5');
      await tester.enterText(fields.at(8), '0${separator}8');
      await tester.tap(find.text('Speichern'));
      await tester.pumpAndSettle();
      final values = await tester.runAsync(() async {
        final row = await db
            .customSelect(
              "SELECT calories,protein,salt FROM products WHERE name='Test'",
            )
            .getSingle();
        return row.data;
      });
      await tester.pumpAndSettle();
      expect(values, {'calories': 86, 'protein': 12.5, 'salt': 0.8});
    });
  }
}
