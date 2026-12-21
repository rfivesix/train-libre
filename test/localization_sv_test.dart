import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:train_libre/features/diary/domain/models/food_item.dart';
import 'package:train_libre/features/workout/presentation/manual_plan_text.dart';
import 'package:train_libre/generated/app_localizations.dart';
import 'package:train_libre/services/base_food_language_service.dart';

void main() {
  test('Swedish locale loads for regional device locales', () async {
    expect(AppLocalizations.supportedLocales, contains(const Locale('sv')));
    expect(
      AppLocalizations.delegate.isSupported(const Locale('sv', 'SE')),
      isTrue,
    );

    final swedish = await AppLocalizations.delegate.load(
      const Locale('sv', 'SE'),
    );

    expect(swedish.settingsBaseFoodLanguageSwedish, 'Svenska');
    expect(swedish.calories, 'Kalorier');
  });

  test('BaseFoodLanguage.sv resolves to sv in both helpers', () {
    expect(
      BaseFoodLanguageService.resolveLanguageCodeFromLocale(
        choice: BaseFoodLanguage.sv,
        locale: 'en',
      ),
      'sv',
    );
    expect(
      BaseFoodLanguageService.resolveLanguageCodeFromLocale(
        choice: BaseFoodLanguage.auto,
        locale: 'sv',
      ),
      'sv',
    );
  });

  test('FoodItem.getLocalizedName uses nameSv when present and falls back to English', () {
    final withSwedish = FoodItem(
      barcode: 'bls_1',
      name: 'Haferflocken',
      nameDe: 'Haferflocken',
      nameEn: 'Oats',
      nameSv: 'Havregryn',
      calories: 370,
      protein: 13.5,
      carbs: 58.7,
      fat: 7.0,
    );
    final withoutSwedish = FoodItem(
      barcode: 'bls_2',
      name: 'Haferflocken',
      nameDe: 'Haferflocken',
      nameEn: 'Oats',
      calories: 370,
      protein: 13.5,
      carbs: 58.7,
      fat: 7.0,
    );

    expect(withSwedish.getLocalizedName(null, languageCode: 'sv'), 'Havregryn');
    expect(withoutSwedish.getLocalizedName(null, languageCode: 'sv'), 'Oats');
  });

  testWidgets('ManualPlanText provides Swedish copy', (tester) async {
    late ManualPlanText text;
    await tester.pumpWidget(
      Localizations(
        locale: const Locale('sv'),
        delegates: AppLocalizations.localizationsDelegates,
        child: Builder(
          builder: (context) {
            text = ManualPlanText(context);
            return const SizedBox.shrink();
          },
        ),
      ),
    );

    expect(text.get('plans'), 'Träningsplaner');
    expect(text.get('rest'), 'Vilodag');
  });
}
