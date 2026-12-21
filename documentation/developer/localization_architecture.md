# Localization architecture

Train Libre has separate localization systems for app UI strings and catalog content. Adding a language to one does not automatically translate the other.

Language and country codes represent different things: Swedish uses the ISO 639-1 language code `sv`, while Sweden uses the ISO 3166-1 country code `SE` (stored as `se` in OFF catalog identifiers). A locale such as `sv-SE` combines both. Use `sv` for Swedish translations in the app, OpenExerciseDB, BLS, and Open Food Facts data; use `se` for the Swedish OFF country catalog.

## App UI strings

The canonical message catalogs are `lib/l10n/app_en.arb`, `app_de.arb`, `app_fr.arb`, `app_it.arb`, `app_ja.arb`, `app_es.arb`, `app_nl.arb`, and `app_sv.arb`. Flutter's generated localization output is under `lib/generated/`; edit the ARB sources, not generated Dart. `lib/main.dart` configures the generated delegates and `AppLocalizations.supportedLocales` on the app's `MaterialApp`.

To add or change UI translations:

1. Add the locale's ARB catalog and keep its message keys and placeholder metadata aligned with the other catalogs (English is the reference catalog).
2. Update locale-specific UI choices or formatters if the feature explicitly enumerates languages; the Flutter locale list alone does not update those controls.
3. Run the localization generator configured by the Flutter project (`flutter gen-l10n`) and review generated changes.
4. Search native UI resources separately when the text belongs to an iOS widget/extension or Android resource rather than Flutter.

Fallback behavior for Flutter-generated messages follows the configured Flutter localization delegates and supported locale list. A missing translation in an individual ARB should be fixed in the catalog; do not infer fallback behavior for product/catalog data from Flutter's UI fallback.

## Food catalog display languages

`BaseFoodLanguageService` (`lib/services/base_food_language_service.dart`) persists a separate food display preference (`auto`, `en`, `de`, `fr`, `it`, `ja`, `es`, `nl`, `sv`) in SharedPreferences. In automatic mode it considers the app language (`sv` resolves to `'sv'`) and active OFF catalog country (`se` resolves to `'sv'`), then falls back to English. It returns a language code used by catalog lookup; it does not control the app's UI locale.

For BLS base foods, Drift schema v52 (`Products.nameSv`, `Products.categorySv`, `FoodCategories.nameSv`) and `FoodSearchIndex` v2 (`food_search_v2` indexing `name_es`, `name_nl`, `name_sv` plus combining ring `\u030a` folding) store and index Swedish names when present, while `BasisDataRowMappers.mapProductRow` and `FoodItem.getLocalizedName` fall back to English (`name_en`) when Swedish translations are not yet in the catalog. `BlsFoodCatalogRefreshService` and `BasisDataManager` accept BLS schemas through v4 with either two (`es`, `nl`) or three (`es`, `nl`, `sv`) food translation languages. External BLS `food_translations` (`sv`), BLS nutrient translations (`BlsNutrientRepository` reads Swedish nutrient translations from schema 4 and falls back to English for older catalogs), and OpenExerciseDB `sv` exercise translations are supplied by separate catalog releases; exercise search preserves Unicode letters including `å` and includes Swedish exercise/equipment synonyms. Food search/index behavior is described in [Food search](food_search.md).

## Exercise names and search

The bundled exercise catalog contains names in 23 languages with varying coverage. All 1,018 active exercises have Swedish names. The search index loads translations across languages for matching. `ExerciseLocaleChain` uses the catalog language registry to choose which translations may be displayed. The number of searchable languages is independent of the eight app interface languages. Bundled training template text falls back to English when a translation is missing.

## Known fallbacks and non-ARB surfaces

- `lib/features/settings/presentation/legal_screen.dart` provides German and English legal texts; Swedish (`sv`) and other locales fall back to English.
- `lib/features/whats_new/domain/whats_new_content.g.dart` includes Swedish release notes where available; missing versions fall back to English.
- `lib/features/ai_assistant/presentation/widgets/cloud_chat_turn_view.dart` contains German/English draft card labels and `lib/services/ai_prompts.dart` (`_blsNamingGuidance`) supplies German BLS catalog naming guidance.
- `lib/features/workout/presentation/manual_plan_text.dart`, `ios/Runner/sv.lproj/InfoPlist.strings`, `ios/TrainLibreLiveActivity/Localizable.xcstrings`, and `android/app/src/main/res/values-sv/widget_strings*.xml` include explicit Swedish (`sv`) copy.

## Adding locale support safely

For a new locale, inspect each independent surface that needs it:

- Flutter ARB strings, generated localization, and any explicit settings labels.
- Base-food display preference enum/resolution and available catalog columns/data.
- Exercise catalog translations and language selection/fallback code.
- Food-search normalization and alias data where language-specific matching is intended.
- Native iOS/Android widget and configuration strings.
- Website/legal and store metadata, which are separate assets and release workflows.

Only list a locale as supported on a surface after its data and fallback behavior are present. Catalog generation scripts and source datasets are not interchangeable with the app's UI localization pipeline.
