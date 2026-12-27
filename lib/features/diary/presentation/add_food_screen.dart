import 'meal_editor_screen.dart';
import '../../../util/date_util.dart';
import '../../../widgets/common/app_scrollbar.dart';
import 'widgets/food_search_sections.dart';
// lib/screens/add_food_screen.dart (Final & De-Materialisiert)

import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:material_ui/material_ui.dart';

import '../../../demo/demo_unavailable.dart';

import '../../../data/database_helper.dart';
import '../data/sources/product_local_data_source.dart';
import '../../../generated/app_localizations.dart';
import '../domain/food_name_matching.dart';
import '../domain/models/food_entry.dart';
import '../domain/models/food_item.dart';
import '../domain/models/meal_entry.dart';
import '../domain/models/macro_entry.dart';
import '../../supplements/domain/models/supplement.dart';
import '../../supplements/domain/models/supplement_log.dart';
import 'create_food_screen.dart';
import 'dialogs/macro_entry_form.dart';
import 'food_detail_screen.dart';
import 'meal_screen.dart';
import 'scanner_screen.dart';
import 'ai_meal_capture_screen.dart';
import '../../../util/design_constants.dart';
import '../../../widgets/common/card_morph_route.dart';
import '../../app/presentation/widgets/glass_bottom_menu.dart';
import '../../../widgets/common/glass_fab.dart';
import '../../../widgets/common/global_app_bar.dart';
import 'widgets/food_item_search_tile.dart';
import 'widgets/meal_item_card.dart';
import 'widgets/catalog_category_tile.dart';
import 'widgets/confirm_log_meal_bottom_sheet.dart';
import 'add_food_navigation_result.dart';
import '../../../services/telemetry/telemetry_service.dart';

import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../../services/haptic_feedback_service.dart';
import '../../../services/theme_service.dart';
import '../../../services/base_food_language_service.dart';

import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../widgets/common/empty_states/cold_start_empty_state.dart';
import '../../../core/infrastructure/basis_data_manager.dart';
import '../../../widgets/common/database_placeholder_widget.dart';
import '../../../navigation/push_route_and_wait.dart';
import '../../../widgets/common/app_button.dart';

// lib/screens/add_food_screen.dart

class MealCardNutritionTotals {
  const MealCardNutritionTotals({
    required this.ingredientCount,
    required this.kcal,
    required this.carbs,
    required this.fat,
    required this.protein,
  });

  final int ingredientCount;
  final int kcal;
  final double carbs;
  final double fat;
  final double protein;
}

MealCardNutritionTotals calculateMealCardNutritionTotals({
  required List<Map<String, dynamic>> items,
  required Map<String, FoodItem> productsByBarcode,
}) {
  var kcal = 0;
  var carbs = 0.0;
  var fat = 0.0;
  var protein = 0.0;

  for (final item in items) {
    final barcode = item['barcode'] as String?;
    if (barcode == null) continue;
    final quantity = (item['quantity_in_grams'] as num?)?.toDouble() ?? 0.0;
    final foodItem = productsByBarcode[barcode];
    if (foodItem == null) continue;

    final factor = quantity / 100.0;
    kcal += (foodItem.calories * factor).round();
    carbs += foodItem.carbs * factor;
    fat += foodItem.fat * factor;
    protein += foodItem.protein * factor;
  }

  return MealCardNutritionTotals(
    ingredientCount: items.length,
    kcal: kcal,
    carbs: carbs,
    fat: fat,
    protein: protein,
  );
}

/// A comprehensive screen for searching and adding food items to the nutrition diary.
///
/// Features multiple tabs for catalog search with suggestions, favorites,
/// and pre-defined meals. Supports barcode scanning and creating custom food items.
class AddFoodScreen extends StatefulWidget {
  /// The index of the tab to display initially.
  final int initialTab;

  /// Optional initial date for the tracked entry.
  final DateTime? initialDate; // <--- New
  /// Optional category or meal type identifier for the entry.
  final String? initialMealType; // <--- New

  /// When true, the screen acts as a food picker — tapping an item pops it
  /// back to the caller instead of logging it. Used by AI meal review.
  final bool selectionMode;

  /// When true, the barcode scanner opens straight away on the first frame.
  ///
  /// Used by the Home Screen "Barcode scannen" quick action, which wants the
  /// camera rather than the search list, but wants the same scan → lookup →
  /// log flow once a code has been read.
  final bool autoOpenScanner;

  const AddFoodScreen({
    super.key,
    this.initialTab = 0,
    this.initialDate, // <--- New
    this.initialMealType, // <--- New
    this.selectionMode = false,
    this.autoOpenScanner = false,
  });

  @override
  State<AddFoodScreen> createState() => _AddFoodScreenState();
}

class _AddFoodScreenState extends State<AddFoodScreen>
    with SingleTickerProviderStateMixin {
  List<FoodItem> _foundFoodItems = [];
  bool _isLoadingSearch = false;
  String _searchInitialText = "";
  final _searchController = TextEditingController();

  List<FoodItem> _favoriteFoodItems = [];
  bool _isLoadingFavorites = true;

  List<FoodItem> _suggestions = [];
  bool _loadingSuggestions = true;

  List<FoodItem> _customFoodItems = [];
  bool _isLoadingCustomFoods = false;

  late TabController _tabController;
  final TextEditingController _baseSearchCtrl = TextEditingController();
  // String _baseSearch = '';
  Timer? _baseSearchDebounce;
  Timer? _searchDebounce;
  int _searchGeneration = 0;

  List<Map<String, dynamic>> _baseCategories = [];
  final Map<String, List<FoodItem>> _catItems = {}; // key -> Produkte
  final Set<String> _loadingCats = {}; // Loading indicator per category
  String? _selectedCategoryKey;
  Map<String, dynamic>? _selectedCategory;
  String _categoryFilterOriginQuery = '';
  // Meals
  List<Map<String, dynamic>> _meals = [];
  final Map<int, List<Map<String, dynamic>>> _mealItemsCache = {};
  final Map<int, Future<MealCardNutritionTotals>> _mealTotalsFutureCache = {};
  bool _isLoadingMeals = true;
  int _currentTab = 0; // 0=catalog, 1=favorites, 2=meals
  final bool _suspendFab = false;
  bool _isFabHidden = false;
  static const double _bottomPadding = 100.0;
  static const EdgeInsets _resultsPadding = EdgeInsets.fromLTRB(
    DesignConstants.cardPaddingInternal,
    DesignConstants.cardPaddingInternal,
    DesignConstants.cardPaddingInternal,
    _bottomPadding,
  );

  Future<void> _loadMeals() async {
    if (!mounted) return;
    setState(() {
      _isLoadingMeals = true;
      _mealItemsCache.clear();
      _mealTotalsFutureCache.clear();
    });
    final rows = await DatabaseHelper.instance.getMeals();
    if (!mounted) return;
    setState(() {
      _meals = rows;
      _isLoadingMeals = false;
    });
  }

  Future<List<Map<String, dynamic>>> _getMealItems(int mealId) async {
    if (_mealItemsCache.containsKey(mealId)) return _mealItemsCache[mealId]!;
    final rows = await DatabaseHelper.instance.getMealItems(mealId);
    _mealItemsCache[mealId] = rows;
    return rows;
  }

  Future<Map<String, FoodItem>> _getProductsForMealItems(
    List<Map<String, dynamic>> items,
  ) async {
    final barcodes = items
        .map((item) => item['barcode'] as String?)
        .whereType<String>()
        .toSet()
        .toList();
    final products = await ProductLocalDataSource.instance
        .getProductsByBarcodes(barcodes);
    return {for (final product in products) product.barcode: product};
  }

  Future<MealCardNutritionTotals> _getMealTotals(int mealId) {
    return _mealTotalsFutureCache.putIfAbsent(mealId, () async {
      final items = await _getMealItems(mealId);
      final productsByBarcode = await _getProductsForMealItems(items);
      return calculateMealCardNutritionTotals(
        items: items,
        productsByBarcode: productsByBarcode,
      );
    });
  }

  Future<void> _loadBaseCategories() async {
    _baseCategories = await ProductLocalDataSource.instance.getBaseCategories();
    if (mounted) setState(() {});
  }

  String _resolveBaseCategoryTitle(
    Map<String, dynamic> category,
    String baseFoodLang,
  ) {
    final key = category['key'] as String;
    final de = (category['name_de'] as String?)?.trim();
    final en = (category['name_en'] as String?)?.trim();
    final fr = (category['name_fr'] as String?)?.trim();
    final it = (category['name_it'] as String?)?.trim();
    final ja = (category['name_ja'] as String?)?.trim();
    final es = (category['name_es'] as String?)?.trim();
    final nl = (category['name_nl'] as String?)?.trim();
    final sv = (category['name_sv'] as String?)?.trim();

    String? pick(String? value) => value?.isNotEmpty == true ? value : null;

    final localized = switch (baseFoodLang) {
      'de' => pick(de) ?? pick(en),
      'en' => pick(en) ?? pick(de),
      'fr' => pick(fr) ?? pick(en) ?? pick(de),
      'it' => pick(it) ?? pick(en) ?? pick(de),
      'ja' => pick(ja) ?? pick(en) ?? pick(de),
      'es' => pick(es) ?? pick(en) ?? pick(de),
      'nl' => pick(nl) ?? pick(en) ?? pick(de),
      'sv' => pick(sv) ?? pick(en) ?? pick(de),
      _ => pick(en) ?? pick(de),
    };

    return localized ?? key;
  }

  List<Map<String, dynamic>> _matchingBaseCategories(String query) {
    final qTokens = FoodNameMatching.tokens(query);
    if (qTokens.isEmpty || _baseCategories.isEmpty) return const [];
    const nameKeys = [
      'name_de',
      'name_en',
      'name_fr',
      'name_it',
      'name_ja',
      'name_es',
      'name_nl',
      'name_sv',
    ];
    final matches = <Map<String, dynamic>>[];
    for (final cat in _baseCategories) {
      final normalizedNames = <String>[
        for (final k in nameKeys)
          if ((cat[k] as String?)?.trim().isNotEmpty == true)
            FoodNameMatching.normalize(cat[k] as String),
      ].where((s) => s.isNotEmpty).toList();
      if (normalizedNames.isEmpty) continue;
      final isMatch = qTokens.every(
        (qt) => normalizedNames.any(
          (name) =>
              name
                  .split(' ')
                  .any((w) => qt.length <= 2 ? w == qt : w.startsWith(qt)) ||
              (qt.length >= 3 && name.contains(qt)),
        ),
      );
      if (isMatch) matches.add(cat);
    }
    return matches.take(6).toList(growable: false);
  }

  void _toggleCategoryFilter(Map<String, dynamic> category) {
    final key = category['key'] as String;
    HapticFeedbackService.instance.selectionFeedback();
    if (_selectedCategoryKey == key) {
      setState(() {
        _selectedCategoryKey = null;
        _selectedCategory = null;
        _categoryFilterOriginQuery = '';
      });
      return;
    }
    setState(() {
      _selectedCategoryKey = key;
      _selectedCategory = category;
      _categoryFilterOriginQuery = _searchController.text.trim();
    });
    unawaited(_loadCategoryItems(key));
  }

  List<FoodItem> _filterCategoryItems(List<FoodItem> items, String query) {
    if (query.isEmpty || query == _categoryFilterOriginQuery) return items;
    final tokens = FoodNameMatching.tokens(query);
    if (tokens.isEmpty) return items;
    return items
        .where((item) {
          final names = <String>[
            item.name,
            item.nameDe,
            item.nameEn,
            item.nameFr,
            item.nameIt,
            item.nameJa,
            item.nameEs,
            item.nameNl,
            item.nameSv,
          ].map(FoodNameMatching.normalize).where((s) => s.isNotEmpty).toList();
          return tokens.every(
            (qt) => names.any(
              (n) =>
                  n
                      .split(' ')
                      .any(
                        (w) => qt.length <= 2 ? w == qt : w.startsWith(qt),
                      ) ||
                  (qt.length >= 3 && n.contains(qt)),
            ),
          );
        })
        .toList(growable: false);
  }

  Future<void> _loadCategoryItems(String key) async {
    if (_catItems.containsKey(key) || _loadingCats.contains(key)) return;
    _loadingCats.add(key);
    if (mounted) setState(() {});
    final items = await ProductLocalDataSource.instance.getBaseFoods(
      categoryKey: key,
      limit: 500, // generous because the DB is local
    );
    _catItems[key] = items;
    _loadingCats.remove(key);
    if (mounted) setState(() {});
  }

  void _onBaseSearchChanged(String v) {
    _baseSearchDebounce?.cancel();
    /*
    _baseSearchDebounce = Timer(const Duration(milliseconds: 250), () {
      setState(() => _baseSearch = v.trim());
    });
    */
  }

  bool? _hasSearchableFoods;

  Future<void> _checkDbStatus() async {
    final initialized = await ProductLocalDataSource.instance
        .hasSearchableProducts();
    if (mounted) {
      setState(() {
        _hasSearchableFoods = initialized;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _hasSearchableFoods =
        ProductLocalDataSource.instance.isKnownToHaveSearchableProducts
        ? true
        : null;
    unawaited(
      TelemetryService.instance.trackScreenView(
        screenName: ScreenName.addFoodSearch,
      ),
    );
    _tabController = TabController(
      length: 3,
      vsync: this,
      initialIndex: widget.initialTab,
    );
    _currentTab = _tabController.index;
    _tabController.addListener(() {
      if (_currentTab != _tabController.index) {
        setState(() {
          _currentTab = _tabController.index;
        });
      }
    });

    _checkDbStatus();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _checkDbStatus();
      if (!mounted) return;
      if (_hasSearchableFoods == false) {
        await BasisDataManager.instance.promptOffDatabaseDownloadIfFirstTime(
          context,
        );
        await _checkDbStatus();
      }
      // Only after the first-run database prompt has been dealt with — opening
      // the camera on top of that dialog would bury it.
      if (widget.autoOpenScanner && mounted) {
        _scanBarcodeAndPop();
      }
    });

    _loadFavorites();
    _loadSuggestions();
    _loadCustomFoods();
    _baseSearchCtrl.addListener(
      () => _onBaseSearchChanged(_baseSearchCtrl.text),
    );
    _loadBaseCategories();
    _loadMeals();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_searchInitialText.isEmpty) {
      _searchInitialText = AppLocalizations.of(context)!.searchInitialHint;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _tabController.dispose();
    _baseSearchDebounce?.cancel();
    _searchDebounce?.cancel();
    _baseSearchCtrl.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    _searchGeneration++;
    if (_searchDebounce?.isActive ?? false) _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      _runFilter(query);
    });
  }

  void _runFilter(String enteredKeyword) async {
    _searchDebounce?.cancel();
    final generation = ++_searchGeneration;
    final l10n = AppLocalizations.of(context)!;
    if (enteredKeyword.trim().isEmpty) {
      setState(() {
        _selectedCategoryKey = null;
        _selectedCategory = null;
        _categoryFilterOriginQuery = '';
        _foundFoodItems = [];
        _isLoadingSearch = false;
        _searchInitialText = l10n.searchInitialHint;
      });
      return;
    }
    setState(() {
      _isLoadingSearch = true;
    });

    final results = await ProductLocalDataSource.instance.searchProductsForUser(
      enteredKeyword,
    );

    if (mounted && generation == _searchGeneration) {
      setState(() {
        _foundFoodItems = results;
        _isLoadingSearch = false;
        if (results.isEmpty) {
          _searchInitialText = l10n.searchNoResults;
        }
      });
    }
  }

  void _navigateAndCreateFood({
    BuildContext? sourceContext,
    WidgetBuilder? sourceBuilder,
    void Function(bool hidden)? onSourceVisibilityChanged,
  }) {
    Navigator.of(context)
        .push(
          CardMorphRoute(
            sourceContext: sourceContext,
            sourceBorderRadius: 28.0,
            sourceBuilder: sourceBuilder,
            onSourceVisibilityChanged: onSourceVisibilityChanged,
            builder: (context) => const CreateFoodScreen(),
          ),
        )
        .then((_) {
          _searchController.clear();
          _runFilter('');
          _loadFavorites();
          _loadSuggestions();
          _loadCustomFoods();
        });
  }

  Future<void> _loadFavorites() async {
    setState(() {
      _isLoadingFavorites = true;
    });
    final results = await ProductLocalDataSource.instance.getFavoriteProducts();
    if (mounted) {
      setState(() {
        _favoriteFoodItems = results;
        _isLoadingFavorites = false;
      });
    }
  }

  Future<void> _loadSuggestions() async {
    setState(() {
      _loadingSuggestions = true;
    });
    final target = (widget.initialDate ?? DateTime.now()).withCurrentTime;
    final results = await ProductLocalDataSource.instance.getRelevantProducts(
      target: target,
      meal:
          widget.initialMealType ??
          MealTypeTimeExtension.fromDateTime(target).toMealTypeKey,
    );
    if (mounted) {
      setState(() {
        _suggestions = results;
        _loadingSuggestions = false;
      });
    }
  }

  Future<void> _loadCustomFoods() async {
    if (!mounted) return;
    setState(() {
      _isLoadingCustomFoods = true;
    });
    final results = await ProductLocalDataSource.instance.getCustomFoods();
    if (mounted) {
      setState(() {
        _customFoodItems = results;
        _isLoadingCustomFoods = false;
        if (results.isNotEmpty) _hasSearchableFoods = true;
      });
    }
  }

  Future<void> _createMealAndOpenEditor(
    AppLocalizations l10n, {
    BuildContext? sourceContext,
    WidgetBuilder? sourceBuilder,
    void Function(bool hidden)? onSourceVisibilityChanged,
  }) async {
    final sourceRect = CardMorphRoute.measureRect(sourceContext);
    // Keep a non-empty default name to satisfy the NOT NULL DB constraint.
    final defaultName = l10n.mealTypeLabel; // e.g. "Meal"
    final newMealId = await DatabaseHelper.instance.insertMeal(
      name: defaultName,
      notes: '',
    );
    if (!mounted) return;

    final meal = {'id': newMealId, 'name': defaultName, 'notes': ''};

    await Navigator.of(context).push(
      CardMorphRoute(
        sourceRect: sourceRect,
        sourceBorderRadius: 28.0,
        sourceBuilder: sourceBuilder,
        onSourceVisibilityChanged: onSourceVisibilityChanged,
        builder: (_) => MealScreen(meal: meal, startInEdit: true),
      ),
    );

    // Refresh list state after returning from the editor.
    await _loadMeals();

    // Optional cleanup:
    // If the user exits without changes, remove the placeholder meal.
    try {
      final items = await DatabaseHelper.instance.getMealItems(newMealId);
      // Delete if it still has the default name and no ingredients.
      final created = _meals.firstWhere((m) => m['id'] == newMealId);
      if ((created['name'] as String) == defaultName && items.isEmpty) {
        await DatabaseHelper.instance.deleteMeal(newMealId);
        await _loadMeals();
      }
    } catch (_) {
      /* ignore: cleanup is best-effort */
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isLightMode = Theme.of(context).brightness == Brightness.light;

    // Compute top padding because the body extends behind the app bar.
    final double topPadding =
        MediaQuery.of(context).padding.top + kToolbarHeight;

    // Floating action button label by active tab.
    String fabLabel;
    if (_suspendFab) {
      fabLabel = '';
    } else if (_currentTab == 2) {
      fabLabel = l10n.mealsCreate;
    } else {
      fabLabel = l10n.fabCreateOwnFood;
    }

    return Scaffold(
      extendBodyBehindAppBar: true, // Required for the glass app bar effect.
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,

      // Use GlobalAppBar for consistent top-level navigation styling.
      appBar: GlobalAppBar(title: l10n.nutritionExplorerTitle),

      body: Stack(
        children: [
          Column(
            children: [
              // Spacer prevents content from rendering below the transparent app bar.
              SizedBox(height: topPadding),

              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: DesignConstants.cardPaddingInternal,
                  vertical: DesignConstants.spacingXS,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TabBar(
                      controller: _tabController,
                      isScrollable: false,
                      indicator: const BoxDecoration(),
                      splashFactory: NoSplash.splashFactory,
                      overlayColor: WidgetStateProperty.all(Colors.transparent),
                      labelPadding: EdgeInsets.zero,
                      labelColor: isLightMode ? Colors.black : Colors.white,
                      unselectedLabelColor: Theme.of(context)
                          .colorScheme
                          .onSurfaceVariant,
                      labelStyle: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                      unselectedLabelStyle: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                      tabs: [
                        Tab(text: l10n.tabCatalogSearch),
                        Tab(text: l10n.tabFavorites),
                        Tab(text: l10n.tabMeals),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildCatalogSearchTab(l10n),
                    _buildFavoritesTab(l10n),
                    _buildMealsTab(l10n),
                  ],
                ),
              ),
            ],
          ),
          // Soft bottom fade-out vignette shadow
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: IgnorePointer(
              child: Container(
                height: DesignConstants.bottomVignetteHeight,
                decoration: BoxDecoration(
                  gradient: DesignConstants.bottomVignetteGradient(
                    !isLightMode,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: _suspendFab
          ? null
          : Opacity(
              opacity: _isFabHidden ? 0.0 : 1.0,
              child: IgnorePointer(
                ignoring: _isFabHidden,
                child: Builder(
                  builder: (fabCtx) {
                    Widget buildFab({VoidCallback? onPressed}) => GlassFab(
                      label: fabLabel,
                      onPressed: onPressed ?? () {},
                    );

                    return GlassFab(
                      label: fabLabel,
                      onPressed: () {
                        if (_currentTab == 2) {
                          _createMealAndOpenEditor(
                            l10n,
                            sourceContext: fabCtx,
                            sourceBuilder: (_) => buildFab(),
                            onSourceVisibilityChanged: (hidden) {
                              if (mounted) {
                                setState(() => _isFabHidden = hidden);
                              }
                            },
                          );
                        } else {
                          _navigateAndCreateFood(
                            sourceContext: fabCtx,
                            sourceBuilder: (_) => buildFab(),
                            onSourceVisibilityChanged: (hidden) {
                              if (mounted) {
                                setState(() => _isFabHidden = hidden);
                              }
                            },
                          );
                        }
                      },
                    );
                  },
                ),
              ),
            ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  Widget _buildFavoritesTab(AppLocalizations l10n) {
    if (_isLoadingFavorites) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_favoriteFoodItems.isEmpty) {
      return ColdStartEmptyState(
        icon: LucideIcons.heart,
        title: l10n.noFavorites,
        subtitle: l10n.favoritesEmptyState,
        callToAction: '',
        showArrow: false,
      );
    }
    return Column(
      children: [
        Expanded(
          child: MediaQuery.removePadding(
            context: context,
            removeTop: true,
            child: AppScrollbar(
              builder: (context, scrollController) => ListView.builder(
                controller: scrollController,
                scrollCacheExtent: const ScrollCacheExtent.pixels(1500.0),
                padding: _resultsPadding,
                itemCount: _favoriteFoodItems.length,
                itemBuilder: (context, index) =>
                    _buildFoodListItem(_favoriteFoodItems[index]),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFoodListItem(FoodItem item) {
    return FoodItemSearchTile(
      item: item,
      onAdd: () => Navigator.of(context).pop(item),
      onTap: () async {
        final result = await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => FoodDetailScreen(foodItem: item),
          ),
        );
        if (!mounted) return;

        if (result is FoodItem) {
          Navigator.of(context).pop(result);
        } else {
          _loadFavorites();
          _loadSuggestions();
        }
      },
    );
  }

  // Add this new method.
  void _scanBarcodeAndPop() async {
    final l10n = AppLocalizations.of(context)!;
    // Open the scanner and wait for a barcode (String) result.
    final String? barcode = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (context) => const ScannerScreen()),
    );

    // If a barcode was returned and the screen still exists...
    if (barcode != null && mounted) {
      // ...search for the product in the database.
      final foodItem = await ProductLocalDataSource.instance
          .getProductByBarcode(barcode);
      if (!mounted) return;

      // If the product was found...
      if (foodItem != null) {
        unawaited(
          TelemetryService.instance.trackFeatureUsed(
            featureKey: FeatureKey.barcodeScanned,
          ),
        );
        // ...close AddFoodScreen and return the found item, tagged so the
        // logging screen can attribute the entry to the scanner.
        Navigator.of(context).pop(ScannedFoodItem(foodItem));
      } else {
        // Otherwise, show a short info message.
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.snackbarBarcodeNotFound(barcode))),
          );
        }
      }
    }
  }

  Future<void> _openMacroEntryForm() async {
    final l10n = AppLocalizations.of(context)!;
    final formKey = GlobalKey<MacroEntryFormState>();
    final saved = await showGlassBottomMenu<bool>(
      context: context,
      title: l10n.macroEntryTitle,
      contentBuilder: (sheetContext, close) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          MacroEntryForm(
            key: formKey,
            initialDate: widget.initialDate,
            initialMealType: widget.initialMealType ?? 'mealtypeBreakfast',
          ),
          const SizedBox(height: DesignConstants.spacingM),
          Row(
            children: [
              Expanded(
                child: AppButton.secondary(
                  onPressed: close,
                  label: l10n.cancel,
                  tooltip: l10n.cancel,
                ),
              ),
              const SizedBox(width: DesignConstants.spacingM),
              Expanded(
                child: AppButton.primary(
                  onPressed: () async {
                    final MacroEntry? entry = formKey.currentState
                        ?.createEntry();
                    if (entry == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.macroEntryInvalidValues)),
                      );
                      return;
                    }
                    try {
                      await DatabaseHelper.instance.insertMacroEntry(entry);
                      if (sheetContext.mounted) {
                        Navigator.of(sheetContext).pop(true);
                      }
                    } catch (_) {
                      if (!mounted) return;
                      ScaffoldMessenger.of(context)
                          .showSnackBar(SnackBar(content: Text(l10n.error)));
                    }
                  },
                  label: l10n.buttonSave,
                  tooltip: l10n.buttonSave,
                ),
              ),
            ],
          ),
        ],
      ),
    );
    if (saved == true && mounted) Navigator.of(context).pop(true);
  }

  Widget _buildCatalogSearchTab(AppLocalizations l10n) {
    final colorScheme = Theme.of(context).colorScheme;

    final isSearching = _searchController.text.trim().isNotEmpty;
    final showActionLabels =
        !isSearching && MediaQuery.sizeOf(context).width >= 390;
    final searchRow = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: DesignConstants.cardPaddingInternal,
        vertical: 0,
      ),
      child: Row(
        children: [
          Expanded(
            child: SizedBox(
              height: 48,
              child: TextField(
                controller: _searchController,
                onChanged: _onSearchChanged,
                textAlignVertical: TextAlignVertical.center,
                decoration: InputDecoration(
                  hintText: l10n.searchHintText,
                  isDense: true,
                  prefixIcon: Icon(
                    LucideIcons.search,
                    color: colorScheme.onSurfaceVariant,
                    size: 20,
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          padding: EdgeInsets.zero,
                          tooltip: l10n.clearSearch,
                          icon: Icon(
                            LucideIcons.x,
                            color: colorScheme.onSurfaceVariant,
                            size: 20,
                          ),
                          onPressed: () {
                            _searchController.clear();
                            _runFilter('');
                          },
                        )
                      : null,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: DesignConstants.spacingM,
                    vertical: DesignConstants.spacingM,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          // Screen E1 AI Scan button right in the search row.
          // With AI features off, the same slot opens the barcode scanner.
          if (!context.watch<ThemeService>().isAiEnabled)
            GestureDetector(
              onTap: _scanBarcodeAndPop,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeInOut,
                height: 48,
                padding: EdgeInsets.symmetric(
                  horizontal: isSearching ? 14 : 16,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.primary,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      LucideIcons.scan_barcode,
                      color: Color(0xFF12120F),
                      size: 19,
                    ),
                    if (showActionLabels) ...[
                      const SizedBox(width: 6),
                      Text(
                        l10n.scann_barcode_capslock,
                        style: const TextStyle(
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                          color: Color(0xFF12120F),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            )
          else
            GestureDetector(
              onTap: () async {
                final result = await pushRouteAndWaitForCompletion<bool>(
                  context,
                  MaterialPageRoute<bool>(
                    builder: (_) => AiMealCaptureScreen(
                      initialDate: widget.initialDate,
                      initialMealType: widget.initialMealType,
                    ),
                  ),
                );
                if (result == true && mounted) {
                  Navigator.of(context).pop(true);
                }
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeInOut,
                height: 48,
                padding: EdgeInsets.symmetric(
                  horizontal: isSearching ? 14 : 16,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.primary,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      LucideIcons.sparkles,
                      color: Color(0xFF12120F),
                      size: 19,
                    ),
                    if (showActionLabels) ...[
                      const SizedBox(width: 6),
                      const Text(
                        'AI',
                        style: TextStyle(
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                          color: Color(0xFF12120F),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          if (!widget.selectionMode) ...[
            const SizedBox(width: 6),
            AppButton.secondary(
              onPressed: _openMacroEntryForm,
              label: showActionLabels ? l10n.macroEntryButton : '',
              tooltip: l10n.macroEntryButton,
              semanticsLabel: l10n.macroEntryButton,
              icon: LucideIcons.chart_pie,
              size: AppButtonSize.regular,
            ),
          ],
        ],
      ),
    );

    if (_hasSearchableFoods == null) {
      return Column(
        children: [
          searchRow,
          const Expanded(child: Center(child: CircularProgressIndicator())),
        ],
      );
    }

    if (_hasSearchableFoods == false) {
      return Column(
        children: [
          searchRow,
          Expanded(
            child: DatabasePlaceholderWidget(
              title: l10n.offDownloadTitle,
              body: l10n.offPlaceholderText,
              icon: LucideIcons.database,
              onDownloadPressed: () async {
                if (kIsWeb) {
                  showDemoUnavailableSnackBar(context);
                  return;
                }
                await BasisDataManager.instance
                    .promptOffDatabaseDownloadIfFirstTime(context);
                await _checkDbStatus();
              },
            ),
          ),
        ],
      );
    }

    final String q = _searchController.text.trim();
    if (q.isEmpty && _selectedCategoryKey == null) {
      final showCategories = !_loadingSuggestions && _suggestions.isEmpty;
      final count = showCategories
          ? _baseCategories.length
          : _suggestions.length;
      return Column(
        children: [
          searchRow,
          const SizedBox(height: DesignConstants.spacingS),
          if (_loadingSuggestions) const LinearProgressIndicator(minHeight: 2),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                _catItems.clear();
                await Future.wait([
                  _loadSuggestions(),
                  _loadBaseCategories(),
                  _loadCustomFoods(),
                ]);
              },
              child: MediaQuery.removePadding(
                context: context,
                removeTop: true,
                child: AppScrollbar(
                  builder: (context, controller) => ListView.builder(
                    controller: controller,
                    physics: const AlwaysScrollableScrollPhysics(),
                    scrollCacheExtent: const ScrollCacheExtent.pixels(1500.0),
                    padding: const EdgeInsets.only(bottom: _bottomPadding),
                    itemCount: count + 1,
                    itemBuilder: (context, idx) {
                      if (idx == 0) {
                        return Theme(
                          data: Theme.of(context)
                              .copyWith(dividerColor: Colors.transparent),
                          child: ExpansionTile(
                            tilePadding: showCategories
                                ? null
                                : const EdgeInsetsDirectional.only(
                                    start:
                                        2 * DesignConstants.cardPaddingInternal,
                                    end: DesignConstants.cardPaddingInternal,
                                  ),
                            leading: showCategories
                                ? const Text(
                                    '🍳',
                                    style: TextStyle(fontSize: 20),
                                  )
                                : null,
                            title: Text(l10n.customFoodsTitle),
                            initiallyExpanded: false,
                            children: [
                              if (_isLoadingCustomFoods)
                                const Padding(
                                  padding: EdgeInsets.symmetric(
                                    vertical: DesignConstants.spacingM,
                                  ),
                                  child: Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                )
                              else if (_customFoodItems.isEmpty)
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: DesignConstants.spacingM,
                                  ),
                                  child: Center(
                                    child: Text(l10n.emptyCategory),
                                  ),
                                )
                              else
                                ListView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  padding: DesignConstants.cardPadding.copyWith(
                                    top: 0,
                                  ),
                                  itemCount: _customFoodItems.length,
                                  itemBuilder: (context, i) =>
                                      _buildFoodListItem(_customFoodItems[i]),
                                ),
                            ],
                          ),
                        );
                      }

                      if (!showCategories) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: DesignConstants.cardPaddingInternal,
                          ),
                          child: _buildFoodListItem(_suggestions[idx - 1]),
                        );
                      }

                      final cat = _baseCategories[idx - 1];
                      final key = cat['key'] as String;
                      final emoji = (cat['emoji'] as String?)?.trim();
                      final themeService = Provider.of<ThemeService>(context);
                      final baseFoodLang =
                          BaseFoodLanguageService.resolveLanguageCode(
                            choice: themeService.baseFoodLanguage,
                            context: context,
                          );
                      final title = _resolveBaseCategoryTitle(
                        cat,
                        baseFoodLang,
                      );

                      return CatalogCategoryTile(
                        categoryKey: key,
                        title: title,
                        emoji: emoji,
                        isLoading: _loadingCats.contains(key),
                        items: _catItems[key],
                        onExpansionChanged: (expanded) {
                          if (expanded) _loadCategoryItems(key);
                        },
                        itemTileBuilder: _buildFoodListItem,
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }

    // BLS first; lexical ranking is retained within each section.
    final matchedCategories = _matchingBaseCategories(q);
    final chipCategories = <Map<String, dynamic>>[
      if (_selectedCategory != null &&
          !matchedCategories.any((c) => c['key'] == _selectedCategoryKey))
        _selectedCategory!,
      ...matchedCategories,
    ];
    final baseFoodLang = chipCategories.isEmpty
        ? 'en'
        : BaseFoodLanguageService.resolveLanguageCode(
            choice: Provider.of<ThemeService>(context).baseFoodLanguage,
            context: context,
          );

    final activeCategoryKey = _selectedCategoryKey;
    final isCategoryLoading =
        activeCategoryKey != null &&
        _loadingCats.contains(activeCategoryKey) &&
        !_catItems.containsKey(activeCategoryKey);
    final categoryItems = activeCategoryKey == null
        ? const <FoodItem>[]
        : _filterCategoryItems(_catItems[activeCategoryKey] ?? const [], q);
    final listItems = activeCategoryKey == null
        ? FoodSearchSections(_foundFoodItems)
        : null;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      children: [
        searchRow,
        if (chipCategories.isNotEmpty) ...[
          const SizedBox(height: DesignConstants.spacingS),
          SizedBox(
            height: 40,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: DesignConstants.cardPaddingInternal,
              ),
              itemCount: chipCategories.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(width: DesignConstants.spacingS),
              itemBuilder: (context, index) {
                final cat = chipCategories[index];
                final key = cat['key'] as String;
                final emoji = (cat['emoji'] as String?)?.trim();
                final title = _resolveBaseCategoryTitle(cat, baseFoodLang);
                final isSelected = key == activeCategoryKey;
                final fg = isSelected ? colors.onPrimary : colors.onSurface;
                return Semantics(
                  selected: isSelected,
                  button: true,
                  child: Material(
                    color: isSelected
                        ? colors.primary
                        : colors.onSurface.withValues(alpha: 0.08),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(100),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => _toggleCategoryFilter(cat),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (emoji != null && emoji.isNotEmpty)
                              Text(emoji, style: const TextStyle(fontSize: 15))
                            else
                              Icon(
                                LucideIcons.folder_open,
                                size: 15,
                                color: fg,
                              ),
                            const SizedBox(width: 6),
                            Text(
                              title,
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: fg,
                                fontWeight: isSelected
                                    ? FontWeight.w700
                                    : FontWeight.w600,
                              ),
                            ),
                            if (isSelected) ...[
                              const SizedBox(width: 6),
                              Icon(LucideIcons.x, size: 14, color: fg),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
        const SizedBox(height: DesignConstants.spacingS),
        Expanded(
          child: activeCategoryKey != null
              ? (isCategoryLoading
                    ? const Center(child: CircularProgressIndicator())
                    : categoryItems.isEmpty
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: DesignConstants.spacingXL,
                          ),
                          child: Text(
                            q.isNotEmpty && q != _categoryFilterOriginQuery
                                ? l10n.searchNoResults
                                : l10n.emptyCategory,
                            style: theme.textTheme.titleMedium,
                          ),
                        ),
                      )
                    : ListView.builder(
                        scrollCacheExtent: const ScrollCacheExtent.pixels(
                          1500.0,
                        ),
                        padding: _resultsPadding,
                        itemCount: categoryItems.length,
                        itemBuilder: (context, index) =>
                            _buildFoodListItem(categoryItems[index]),
                      ))
              : ((_isLoadingSearch && listItems!.isEmpty)
                    ? const Center(child: CircularProgressIndicator())
                    : (listItems!.isEmpty && chipCategories.isEmpty
                          ? Center(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: DesignConstants.spacingXL,
                                ),
                                child: Text(
                                  l10n.searchNoResults,
                                  style: theme.textTheme.titleMedium,
                                ),
                              ),
                            )
                          : ListView.builder(
                              scrollCacheExtent: const ScrollCacheExtent.pixels(
                                1500.0,
                              ),
                              padding: _resultsPadding,
                              itemCount: listItems.length,
                              itemBuilder: (context, index) {
                                return listItems.buildRow(
                                  index,
                                  l10n,
                                  _buildFoodListItem,
                                );
                              },
                            ))),
        ),
      ],
    );
  }

  Widget _buildMealsTab(AppLocalizations l10n) {
    if (_isLoadingMeals) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_meals.isEmpty) {
      return ColdStartEmptyState(
        icon: LucideIcons.utensils,
        title: l10n.mealsEmptyTitle,
        subtitle: l10n.mealsEmptyBody,
        callToAction: l10n.mealsCreate,
        targetCenter: false,
        customEndXOffset: 110.0,
        customTargetYOffset: 100.0 + MediaQuery.paddingOf(context).bottom,
      );
    }

    return RefreshIndicator(
      onRefresh: _loadMeals,
      child: ListView.builder(
        padding: _resultsPadding,
        itemCount: _meals.length,
        itemBuilder: (_, i) {
          final meal = _meals[i];
          return _buildMealCard(meal, l10n);
        },
      ),
    );
  }

  Widget _buildMealCard(Map<String, dynamic> meal, AppLocalizations l10n) {
    final mealId = meal['id'] as int;

    return MealItemCard(
      meal: meal,
      compact: true,
      mealTotalsFuture: _getMealTotals(mealId),
      ingredientCount: _mealItemsCache[mealId]?.length ?? 0,
      onAdd: () => _confirmAndLogMeal(meal, l10n),
      onEdit: () async {
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => MealScreen(meal: meal, startInEdit: true),
          ),
        );
        await _loadMeals();
      },
      onDuplicate: () async {
        await DatabaseHelper.instance.duplicateMeal(
          mealId,
          copySuffix: l10n.mealCopySuffix,
        );
        await _loadMeals();
      },
      onDelete: () => _deleteMeal(meal, l10n),
      onTap: () async {
        await Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => MealScreen(meal: meal)));
        await _loadMeals();
      },
    );
  }

  Future<void> _deleteMeal(
    Map<String, dynamic> meal,
    AppLocalizations l10n,
  ) async {
    // New helper
    final ok = await showDeleteConfirmation(
      context,
      title: l10n.mealDeleteConfirmTitle,
      content: l10n.mealDeleteConfirmBody(meal['name'] as String),
    );

    if (!ok) return;
    final mealId = meal['id'] as int;
    await DatabaseHelper.instance.deleteMeal(mealId);
    _mealItemsCache.remove(mealId);
    _mealTotalsFutureCache.remove(mealId);
    await _loadMeals();
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.mealDeleted)));
    }
  }

  Future<void> _confirmAndLogMeal(
    Map<String, dynamic> meal,
    AppLocalizations l10n,
  ) async {
    final mealId = meal['id'] as int;
    final rawItems = List<Map<String, dynamic>>.from(
      await _getMealItems(mealId),
    );
    if (rawItems.isEmpty) return;

    final products = await _getProductsForMealItems(rawItems);

    if (!mounted) return;

    await showGlassBottomMenu<bool>(
      context: context,
      contentBuilder: (ctx, close) {
        return ConfirmLogMealBottomSheet(
          mealName: meal['name'] as String,
          rawItems: rawItems,
          products: products,
          recipeCookedWeightInGrams: (meal['cooked_weight_in_grams'] as num?)
              ?.toInt(),
          recipeServingCount: (meal['serving_count'] as num?)?.toInt(),
          initialDate: widget.initialDate ?? DateTime.now(),
          initialMealType: widget.initialMealType ?? 'mealtypeBreakfast',
          onSave: (date, mealType, quantities) async {
            final foodEntries = rawItems.map((item) {
              final barcode = item['barcode'] as String;
              return FoodEntry(
                barcode: barcode,
                timestamp: date,
                quantityInGrams:
                    quantities[item['id']?.toString() ?? barcode] ??
                    (item['quantity_in_grams'] as int),
                mealType: mealType,
              );
            }).toList();
            final foodEntryIds = await DatabaseHelper.instance
                .insertMealEntryWithFoodEntries(
                  MealEntry(
                    id: const Uuid().v4(),
                    title: meal['name'] as String,
                    consumedAt: date,
                    mealType: mealType,
                    source: 'template',
                  ),
                  foodEntries,
                );
            for (var i = 0; i < foodEntries.length; i++) {
              final bc = foodEntries[i].barcode;
              final qty = foodEntries[i].quantityInGrams;
              final fi = products[bc];
              final c100 = fi?.effectiveCaffeinePer100ml;
              if (fi?.isFluidOrLiquid == true && c100 != null && c100 > 0) {
                await _logCaffeineDose(
                  c100 * (qty / 100.0),
                  date,
                  foodEntryId: foodEntryIds[i],
                );
              }
            }

            if (mounted) {
              HapticFeedbackService.instance.confirmationFeedback();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.mealAddedToDiarySuccess)),
              );
            }
          },
        );
      },
    );
  }

  Future<void> _logCaffeineDose(
    double doseMg,
    DateTime timestamp, {
    int? foodEntryId,
  }) async {
    if (doseMg <= 0) return;

    // Search/create caffeine supplement
    final supplements = await DatabaseHelper.instance.getAllSupplements();
    final caffeine = supplements.firstWhere(
      (s) => s.isCaffeine,
      orElse: () => Supplement(
        name: 'Caffeine',
        defaultDose: 100,
        unit: 'mg',
        dailyLimit: 400,
        code: 'caffeine',
        isBuiltin: true,
      ),
    );

    final caffeineId =
        caffeine.id ??
        (await DatabaseHelper.instance.insertSupplement(caffeine));

    await DatabaseHelper.instance.insertSupplementLog(
      SupplementLog(
        supplementId: caffeineId,
        dose: doseMg,
        unit: 'mg',
        timestamp: timestamp,
        sourceFoodEntryId: foodEntryId,
      ),
    );
  }
}
