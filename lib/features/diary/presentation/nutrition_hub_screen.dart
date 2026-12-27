import '../../profile/domain/models/goal_milestone.dart';
import '../../profile/presentation/goal_result_screen.dart';
import '../../nutrition_recommendation/data/recommendation_input_adapter.dart';
import '../../profile/presentation/goal_deadline_screen.dart';
import '../../profile/presentation/widgets/goal_milestone_badge.dart';
import '../../../widgets/common/app_scrollbar.dart';
// lib/features/diary/presentation/nutrition_hub_screen.dart

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../data/database_helper.dart';
import '../../../data/drift_database.dart' as db;
import '../../../generated/app_localizations.dart';
import '../../../services/haptic_feedback_service.dart';
import '../../../util/design_constants.dart';
import '../../../widgets/common/app_button.dart';
import '../../../widgets/common/bottom_content_spacer.dart';
import '../../../widgets/common/card_morph_route.dart';
import '../../../widgets/common/common.dart';
import '../../../widgets/common/summary_card.dart';

import 'package:uuid/uuid.dart';

import '../../nutrition_recommendation/data/recommendation_service.dart';
import '../../nutrition_recommendation/presentation/nutrition_recommendation_card.dart';
import '../../statistics/data/macro_analytics_data_adapter.dart';
import '../../profile/data/goal_repository_impl.dart';
import '../../profile/domain/models/goal_model.dart';
import '../../profile/domain/models/goal_progress.dart';
import '../../profile/domain/repositories/goal_repository.dart';
import '../../profile/domain/services/goal_notification_orchestrator.dart';
import '../../profile/presentation/widgets/goal_progress_hero_card.dart';
import '../../profile/presentation/widgets/adaptive_review_card.dart';
import '../../supplements/presentation/supplement_hub_screen.dart';
import '../data/sources/product_local_data_source.dart';
import '../domain/models/food_entry.dart';
import '../domain/models/food_item.dart';
import '../domain/models/meal_entry.dart';
import '../../supplements/domain/models/supplement.dart';
import '../../supplements/domain/models/supplement_log.dart';
import '../../app/presentation/widgets/glass_bottom_menu.dart';
import '../../sharing/share_service.dart';
import 'meal_screen.dart';
import 'widgets/confirm_log_meal_bottom_sheet.dart';

/// A portal for overviewing nutrition, progress, and meal planning.
///
/// Designed as a coherent progress dashboard featuring:
/// 1. Active goal summary
/// 2. Adaptive Review & Recommendations
/// 3. Daily Operating Targets
/// 4. Saved Meals
/// 5. Tools & Library
class NutritionHubScreen extends StatefulWidget {
  final IGoalRepository? goalRepository;

  const NutritionHubScreen({super.key, this.goalRepository});

  @override
  State<NutritionHubScreen> createState() => NutritionHubScreenState();
}

class NutritionHubScreenState extends State<NutritionHubScreen> {
  final _cardKey = GlobalKey();
  final _scroll = ScrollController();
  String? _presented;
  int? _percent;
  String? _badgeGoal;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  bool get _visible =>
      mounted &&
      TickerMode.valuesOf(context).enabled &&
      ModalRoute.of(context)?.isCurrent == true;

  final _deadlineSource = GlobalKey<GoalDeadlineSourceState>();
  bool _openingDeadline = false;
  String? _shownDeadline;
  Future<void> _openDeadline(
    GoalProgress progress,
    GoalMilestone? milestone, {
    bool manual = false,
  }) async {
    final goal = progress.goal;
    final key = '${goal.id}:${goal.targetDate}';
    if (_openingDeadline || (!manual && key == _shownDeadline)) return;
    _shownDeadline = key;
    _openingDeadline = true;
    try {
      if (_scroll.hasClients && _scroll.offset > 0) {
        _scroll.jumpTo(0);
        await WidgetsBinding.instance.endOfFrame;
      }
      double? trend;
      if (!goal.isMaintenanceOrRecomp) {
        try {
          final input = await RecommendationInputAdapter(
            databaseHelper: DatabaseHelper.instance,
          ).buildInput(now: DateTime.now(), rollingWindowDays: 21);
          if (input.weightLogCount >= 3) {
            trend = input.smoothedWeightSlopeKgPerWeek;
          }
        } catch (e) {
          debugPrint('Goal trend unavailable: $e');
        }
      }
      if (!mounted || !_visible || _deadlineSource.currentState == null) {
        _shownDeadline = null;
        return;
      }
      Future<void>? acknowledgement;
      Future<void> acknowledge() async {
        await _goalRepository.acknowledgeDeadline(goal);
        if (milestone != null && !milestone.complete) {
          await _goalRepository.acknowledgeMilestone(milestone.id);
        }
      }

      await _deadlineSource.currentState!.open(
        repository: _goalRepository,
        observedRate: trend,
        onOpened: () {
          if (!manual) acknowledgement = acknowledge();
        },
      );
      if (!manual && acknowledgement == null) {
        _shownDeadline = null;
        return;
      }
      await acknowledgement;
      if (mounted) await refresh(refreshIfDue: false);
    } finally {
      _openingDeadline = false;
    }
  }

  Future<void> _present(Goal goal, GoalMilestone result) async {
    if (!_visible || result.id == _presented) return;
    _presented = result.id;
    if (_scroll.hasClients && _scroll.offset > 0) {
      _scroll.jumpTo(0);
      await WidgetsBinding.instance.endOfFrame;
    }
    final box = _cardKey.currentContext?.findRenderObject() as RenderBox?;
    if (!mounted || !_visible || box == null || !box.hasSize) {
      _presented = null;
      return;
    }
    if (result.complete) {
      if (_percent != null) setState(() => _percent = null);
      final source = box.localToGlobal(Offset.zero) & box.size;
      final route = GoalResultScreen.show(
        context,
        goal: goal,
        result: result,
        source: source,
        repository: _goalRepository,
      );
      await _goalRepository.acknowledgeMilestone(result.id);
      await route;
      if (mounted) await refresh();
    } else {
      setState(() {
        _percent = result.percent;
        _badgeGoal = goal.id;
      });
      await _goalRepository.acknowledgeMilestone(result.id);
    }
  }

  Future<Map<String, dynamic>>? _hubDataFuture;
  final _recommendationService = AdaptiveNutritionRecommendationService();
  late final IGoalRepository _goalRepository;
  bool _isApplyingRecommendation = false;
  final Map<int, Future<List<Map<String, dynamic>>>> _mealItemsCache = {};
  final Map<String, Future<String?>> _mealIngredientSummaryCache = {};

  @override
  void initState() {
    super.initState();
    _goalRepository = widget.goalRepository ?? GoalRepositoryImpl();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_visible) _percent = null;
    if (_hubDataFuture == null) {
      final initialLoad = _loadHubData();
      _hubDataFuture = initialLoad;
      unawaited(_refreshInitialRecommendation(initialLoad));
    }
  }

  Future<void> _refreshInitialRecommendation(
    Future<Map<String, dynamic>> initialLoad,
  ) async {
    try {
      final data = await initialLoad;
      final state =
          data['recommendationState'] as AdaptiveNutritionRecommendationState;
      if (!mounted ||
          _hubDataFuture != initialLoad ||
          !state.isAdaptiveRecommendationDueNow) {
        return;
      }

      final recommendation = await _recommendationService
          .refreshRecommendationIfDue();
      if (!mounted || _hubDataFuture != initialLoad || recommendation == null) {
        return;
      }

      final updatedState = await _recommendationService.loadState(
        refreshIfDue: false,
      );
      if (!mounted || _hubDataFuture != initialLoad) return;
      setState(() {
        _hubDataFuture = Future.value({
          ...data,
          'recommendationState': updatedState,
        });
      });
    } catch (error) {
      debugPrint('Nutrition recommendation refresh failed: $error');
    }
  }

  Future<void> refresh({bool refreshIfDue = true}) async {
    if (!mounted) return;
    final load = _loadHubData(refreshIfDue: refreshIfDue);
    setState(() {
      _mealItemsCache.clear();
      _mealIngredientSummaryCache.clear();
      _hubDataFuture = load;
    });
    try {
      await load;
    } catch (_) {
      // The FutureBuilder displays the load error.
    }
  }

  Future<List<Map<String, dynamic>>> _mealItems(int mealId) =>
      _mealItemsCache.putIfAbsent(
        mealId,
        () async => List<Map<String, dynamic>>.from(
          await DatabaseHelper.instance.getMealItems(mealId),
        ),
      );

  Future<Map<String, FoodItem>> _productsForMealItems(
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

  Future<String?> _mealIngredientSummary(
    int mealId, {
    required String languageCode,
  }) {
    final cacheKey = '$mealId:$languageCode';
    return _mealIngredientSummaryCache.putIfAbsent(cacheKey, () async {
      final items = await _mealItems(mealId);
      final products = await _productsForMealItems(items);
      final names = <String>[];
      for (final item in items) {
        final barcode = item['barcode'] as String?;
        final name = barcode == null
            ? null
            : products[barcode]
                  ?.getLocalizedName(null, languageCode: languageCode)
                  .trim();
        if (name != null && name.isNotEmpty && !names.contains(name)) {
          names.add(name);
        }
      }
      return names.isEmpty ? null : names.join(', ');
    });
  }

  Future<void> _logRecipe(Map<String, dynamic> meal) async {
    final l10n = AppLocalizations.of(context)!;
    final mealId = meal['id'] as int;
    final items = await _mealItems(mealId);
    if (items.isEmpty || !mounted) return;

    final products = await _productsForMealItems(items);
    if (!mounted) return;

    await showGlassBottomMenu<bool>(
      context: context,
      contentBuilder: (sheetContext, close) => ConfirmLogMealBottomSheet(
        mealName: meal['name'] as String,
        rawItems: items,
        products: products,
        recipeCookedWeightInGrams: (meal['cooked_weight_in_grams'] as num?)
            ?.toInt(),
        recipeServingCount: (meal['serving_count'] as num?)?.toInt(),
        initialDate: DateTime.now(),
        initialMealType: 'mealtypeBreakfast',
        onSave: (date, mealType, quantities) async {
          final foodEntries = items.map((item) {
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
            final barcode = foodEntries[i].barcode;
            final quantity = foodEntries[i].quantityInGrams;
            final product = products[barcode];
            final caffeinePer100ml = product?.effectiveCaffeinePer100ml;
            if (product?.isFluidOrLiquid == true &&
                caffeinePer100ml != null &&
                caffeinePer100ml > 0) {
              await _logCaffeineDose(
                caffeinePer100ml * (quantity / 100.0),
                date,
                foodEntryId: foodEntryIds[i],
              );
            }
          }
          if (!mounted) return;
          HapticFeedbackService.instance.confirmationFeedback();
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(l10n.mealAddedToDiarySuccess)));
        },
      ),
    );
  }

  Future<void> _logCaffeineDose(
    double doseMg,
    DateTime timestamp, {
    required int foodEntryId,
  }) async {
    if (doseMg <= 0) return;
    final supplements = await DatabaseHelper.instance.getAllSupplements();
    final caffeine = supplements.firstWhere(
      (supplement) => supplement.isCaffeine,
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
        caffeine.id ?? await DatabaseHelper.instance.insertSupplement(caffeine);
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

  Future<Map<String, dynamic>> _loadHubData({bool refreshIfDue = false}) async {
    final today = DateTime.now();
    final goals = await DatabaseHelper.instance.getGoalsForDate(today);
    final meals = await DatabaseHelper.instance.getMeals();

    await GoalNotificationOrchestrator(goalRepository: _goalRepository)
        .synchronize();
    final activeGoal = await _goalRepository.getActiveGoal();
    GoalProgress? activeProgress;
    GoalReviewRecord? pendingReview;
    if (activeGoal != null) {
      activeProgress = await _goalRepository.getGoalProgress(activeGoal);
      pendingReview = await _goalRepository.getPendingReview(activeGoal.id);
    }

    final recommendationState = await _recommendationService.loadState(
      refreshIfDue: refreshIfDue,
    );
    final recentDailyIntakes = await const MacroAnalyticsDataAdapter()
        .fetchRecentDays(days: 7);

    final milestone = activeGoal == null
        ? null
        : await _goalRepository.pendingMilestone(activeGoal.id);
    final deadline = activeGoal?.targetDate;
    var expired = false;
    var showDeadline = false;
    // The target day itself remains available for a final weigh-in.
    if (activeGoal != null &&
        deadline != null &&
        activeProgress?.currentValue != null &&
        DateUtils.dateOnly(today).isAfter(DateUtils.dateOnly(deadline)) &&
        milestone?.complete != true) {
      final events = await _goalRepository.getGoalEvents(activeGoal.id);
      expired = !events
          .map(GoalMilestone.decode)
          .whereType<GoalMilestone>()
          .any(
            (m) =>
                m.complete &&
                m.target ==
                    (activeGoal.targetValue ?? activeGoal.baselineValueKg),
          );
      showDeadline =
          expired &&
          !events.any(
            (e) =>
                e.eventType == 'deadline_seen' &&
                DateUtils.isSameDay(e.occurredAt, deadline),
          );
    }
    return {
      'expired': expired,
      'showDeadline': showDeadline,
      'meals': meals,
      'dailyGoals': goals,
      'milestone': milestone,
      'activeGoal': activeGoal,
      'activeProgress': activeProgress,
      'pendingReview': pendingReview,
      'recommendationState': recommendationState,
      'recentDailyIntakes': recentDailyIntakes,
    };
  }

  Future<void> _applyRecommendation() async {
    if (_isApplyingRecommendation) return;
    setState(() => _isApplyingRecommendation = true);

    final applied = await _recommendationService
        .applyLatestRecommendationToActiveTargets();
    if (!mounted) return;
    setState(() => _isApplyingRecommendation = false);

    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          applied
              ? l10n.adaptiveRecommendationAppliedToGoalsSnack
              : l10n.adaptiveRecommendationNotAvailableSnack,
        ),
      ),
    );
    await refresh();
  }

  bool _isRecalculatingRecommendation = false;

  Future<void> _recalculateRecommendationNow() async {
    if (_isRecalculatingRecommendation) return;
    setState(() => _isRecalculatingRecommendation = true);

    await _recommendationService.recalculateRecommendationNow();
    if (!mounted) return;
    setState(() => _isRecalculatingRecommendation = false);

    final l10n = AppLocalizations.of(context)!;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.adaptiveRecommendationRecalculatedSnack)),
    );
    await refresh();
  }

  Future<void> _createMealAndOpenEditor() async {
    final l10n = AppLocalizations.of(context)!;
    final defaultName = l10n.mealNameLabel;
    final newMealId = await DatabaseHelper.instance.insertMeal(
      name: defaultName,
      notes: '',
    );
    final meal = {'id': newMealId, 'name': defaultName, 'notes': ''};

    if (!mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MealScreen(meal: meal, startInEdit: true),
      ),
    );

    final items = await DatabaseHelper.instance.getMealItems(newMealId);
    final createdMeals = await DatabaseHelper.instance.getMeals();
    final createdMeal = createdMeals.firstWhere(
      (m) => m['id'] == newMealId,
      orElse: () => {},
    );

    if (createdMeal.isNotEmpty &&
        (createdMeal['name'] as String) == defaultName &&
        items.isEmpty) {
      await DatabaseHelper.instance.deleteMeal(newMealId);
    }

    refresh();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final double appBarHeight = MediaQuery.of(context).padding.top;

    const EdgeInsets basePadding = DesignConstants.cardPadding;
    final EdgeInsets finalPadding = basePadding.copyWith(
      top: basePadding.top + appBarHeight,
    );

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: FutureBuilder<Map<String, dynamic>>(
        future: _hubDataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting &&
              !snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError || !snapshot.hasData) {
            return Center(child: Text(l10n.error));
          }

          final data = snapshot.data!;
          final meals = data['meals'] as List<Map<String, dynamic>>;
          final activeGoal = data['activeGoal'] as Goal?;
          final activeProgress = data['activeProgress'] as GoalProgress?;

          final milestone = data['milestone'] as GoalMilestone?;
          final expired = data['expired'] == true;
          if (snapshot.connectionState == ConnectionState.done &&
              activeGoal != null &&
              _visible) {
            final load = _hubDataFuture;
            if (expired &&
                activeProgress != null &&
                data['showDeadline'] == true) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted &&
                    load == _hubDataFuture &&
                    _visible &&
                    !_openingDeadline) {
                  _openDeadline(activeProgress, milestone);
                }
              });
            } else if (!expired &&
                milestone != null &&
                milestone.id != _presented) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (mounted && load == _hubDataFuture) {
                  _present(activeGoal, milestone);
                }
              });
            }
          }
          final pendingReview = data['pendingReview'] as GoalReviewRecord?;
          final recommendationState =
              data['recommendationState']
                  as AdaptiveNutritionRecommendationState;

          return RefreshIndicator(
            onRefresh: refresh,
            child: AppScrollbar(
              controller: _scroll,
              builder: (context, scrollController) => ListView(
                controller: scrollController,
                padding: finalPadding,
                children: [
                  Stack(
                    key: _cardKey,
                    children: [
                      GoalDeadlineSource(
                        key: _deadlineSource,
                        progress: activeProgress,
                        child: GoalProgressHeroCard(
                          goal: activeGoal,
                          progress: activeProgress,
                          repository: _goalRepository,
                          onRefresh: refresh,
                        ),
                      ),
                      if (_percent case final percent?
                          when _badgeGoal == activeGoal?.id)
                        Positioned.fill(
                          child: GoalMilestoneBadge(
                            key: ValueKey(_presented),
                            percent: percent,
                            onDismiss: () => setState(() => _percent = null),
                          ),
                        ),
                    ],
                  ),
                  if (expired && activeGoal != null && activeProgress != null)
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.goalTargetDateReminderTitle),
                      subtitle: Text(l10n.weeklyReviewAdjustDate),
                      trailing: const Icon(LucideIcons.chevron_right),
                      onTap: () => _openDeadline(
                        activeProgress,
                        milestone,
                        manual: true,
                      ),
                    ),
                  const SizedBox(height: DesignConstants.spacingL),

                  // Modul 2: Wöchentlicher Review (falls fällig oder ausstehend)
                  if (pendingReview != null) ...[
                    AdaptiveReviewCard(
                      activeGoal: activeGoal,
                      pendingReview: pendingReview,
                      isRecommendationDue:
                          recommendationState.isAdaptiveRecommendationDueNow,
                      nextDueAt:
                          recommendationState.nextAdaptiveRecommendationDueAt,
                      onRefresh: () => refresh(refreshIfDue: false),
                    ),
                    const SizedBox(height: DesignConstants.spacingL),
                  ],

                  // A pending review is the single primary action. It already
                  // contains the recommendation, so the standalone card returns
                  // after the review has been completed.
                  if (pendingReview == null) ...[
                    AppSectionHeader(
                      title: l10n.adaptiveRecommendationCardTitle,
                    ),
                    _buildGoalsAndRecommendationCard(
                      context,
                      recommendationState,
                      data['dailyGoals'] as db.DailyGoalsHistoryData?,
                      data['recentDailyIntakes'] as List<DailyMacroIntake>?,
                    ),
                    const SizedBox(height: DesignConstants.spacingXL),
                  ],

                  // Supplements are a first-class nutrition workflow, not a
                  // utility hidden after recipes or exploration tools.
                  AppSectionHeader(title: l10n.supplementTrackerTitle),
                  Builder(
                    builder: (sourceCtx) => MorphSourceScope(
                      builder: (context, setHidden) => _buildNavigationCard(
                        context: context,
                        icon: LucideIcons.pill,
                        title: l10n.supplementTrackerTitle,
                        subtitle: l10n.supplementTrackerDescription,
                        onTap: () {
                          Navigator.of(context).push(
                            CardMorphRoute(
                              sourceContext: sourceCtx,
                              sourceBuilder: (_) => _buildNavigationCard(
                                context: context,
                                icon: LucideIcons.pill,
                                title: l10n.supplementTrackerTitle,
                                subtitle: l10n.supplementTrackerDescription,
                              ),
                              sourceBorderRadius: DesignConstants.borderRadiusL,
                              onSourceVisibilityChanged: setHidden,
                              builder: (_) => const SupplementHubScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: DesignConstants.spacingXL),

                  // Recipes mirror workout routines: one clear creation action,
                  // followed by the complete saved collection in a vertical list.
                  AppSectionHeader(title: l10n.nutritionSectionMyMeals),
                  SizedBox(
                    width: double.infinity,
                    child: AppButton.primary(
                      label: l10n.mealsCreate,
                      onPressed: _createMealAndOpenEditor,
                    ),
                  ),
                  const SizedBox(height: DesignConstants.spacingS),
                  if (meals.isEmpty)
                    SummaryCard(
                      margin: const EdgeInsets.symmetric(
                        vertical: DesignConstants.spacingXS,
                      ),
                      padding: const EdgeInsets.all(
                        DesignConstants.cardPaddingInternal,
                      ),
                      child: Text(
                        l10n.emptyStateNutritionRecipesCallout,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurface
                              .withValues(alpha: 0.65),
                          height: 1.35,
                        ),
                      ),
                    )
                  else
                    for (final meal in meals) _buildRecipeCard(context, meal),
                  const BottomContentSpacer(),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildGoalsAndRecommendationCard(
    BuildContext context,
    AdaptiveNutritionRecommendationState recommendationState,
    db.DailyGoalsHistoryData? currentGoals,
    List<DailyMacroIntake>? recentDailyIntakes,
  ) {
    return NutritionRecommendationCard(
      goal: recommendationState.goal,
      targetRateKgPerWeek: recommendationState.targetRateKgPerWeek,
      recommendation: recommendationState.latestGeneratedRecommendation,
      maintenanceEstimate: recommendationState.latestMaintenanceEstimate,
      generatedAt: recommendationState.latestGeneratedAt,
      nextAdaptiveRecommendationDueAt:
          recommendationState.nextAdaptiveRecommendationDueAt,
      isAdaptiveRecommendationDueNow:
          recommendationState.isAdaptiveRecommendationDueNow,
      isRecalculating: _isRecalculatingRecommendation,
      isApplying: _isApplyingRecommendation,
      onRecalculate: _recalculateRecommendationNow,
      onApply: _applyRecommendation,
      currentCalories: currentGoals?.targetCalories,
      currentProteinGrams: currentGoals?.targetProtein,
      currentCarbsGrams: currentGoals?.targetCarbs,
      currentFatGrams: currentGoals?.targetFat,
      recentDailyIntakes: recentDailyIntakes,
    );
  }

  Widget _buildRecipeCard(BuildContext context, Map<String, dynamic> meal) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final summaryFuture = _mealIngredientSummary(
      meal['id'] as int,
      languageCode: Localizations.localeOf(context).languageCode,
    );

    Widget buildIngredientSummary() => FutureBuilder<String?>(
      future: summaryFuture,
      builder: (context, snapshot) {
        final summary = snapshot.data;
        if (summary == null || summary.isEmpty) {
          return const SizedBox.shrink();
        }
        return Padding(
          padding: const EdgeInsets.only(
            top: DesignConstants.spacingXS,
            right: DesignConstants.spacingS,
          ),
          child: Text(
            summary,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
              height: 1.35,
            ),
          ),
        );
      },
    );

    Widget buildCardPreview() => SummaryCard(
      margin: const EdgeInsets.symmetric(vertical: DesignConstants.spacingXS),
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              DesignConstants.cardPaddingInternal,
              DesignConstants.cardPaddingInternal,
              DesignConstants.spacingS,
              DesignConstants.spacingXS,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        meal['name'] as String,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: DesignConstants.spacingS),
                    Icon(
                      LucideIcons.ellipsis_vertical,
                      color: theme.colorScheme.onSurfaceVariant,
                      size: DesignConstants.iconSizeM,
                    ),
                  ],
                ),
                buildIngredientSummary(),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              DesignConstants.cardPaddingInternal,
              DesignConstants.spacingS,
              DesignConstants.cardPaddingInternal,
              DesignConstants.cardPaddingInternal,
            ),
            child: SizedBox(
              width: double.infinity,
              child: AppButton.primary(
                label: l10n.mealsAddToDiary,
                onPressed: () {},
              ),
            ),
          ),
        ],
      ),
    );

    return MorphSourceScope(
      builder: (context, setHidden) => Builder(
        builder: (sourceContext) {
          Future<void> openRecipe({bool edit = false}) async {
            await Navigator.of(context).push(
              CardMorphRoute(
                sourceContext: sourceContext,
                sourceBuilder: (_) => buildCardPreview(),
                sourceBorderRadius: DesignConstants.borderRadiusL,
                onSourceVisibilityChanged: setHidden,
                builder: (_) => MealScreen(meal: meal, startInEdit: edit),
              ),
            );
            await refresh();
          }

          return SummaryCard(
            margin: const EdgeInsets.symmetric(
              vertical: DesignConstants.spacingXS,
            ),
            padding: EdgeInsets.zero,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                InkWell(
                  onTap: openRecipe,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(DesignConstants.borderRadiusL),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      DesignConstants.cardPaddingInternal,
                      DesignConstants.cardPaddingInternal,
                      DesignConstants.spacingS,
                      DesignConstants.spacingXS,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Text(
                                meal['name'] as String,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            PlatformAdaptivePopupMenu<String>(
                              icon: Icon(
                                LucideIcons.ellipsis_vertical,
                                color: theme.colorScheme.onSurfaceVariant,
                                size: DesignConstants.iconSizeM,
                              ),
                              items: [
                                PlatformAdaptivePopupMenuItem(
                                  value: 'share',
                                  label: l10n.share,
                                  icon: DesignConstants.adaptiveShareIcon,
                                ),
                                PlatformAdaptivePopupMenuItem(
                                  value: 'edit',
                                  label: l10n.mealsEdit,
                                  icon: LucideIcons.pencil,
                                ),
                                PlatformAdaptivePopupMenuItem(
                                  value: 'duplicate',
                                  label: l10n.mealDuplicate,
                                  icon: LucideIcons.copy,
                                ),
                                PlatformAdaptivePopupMenuItem(
                                  value: 'delete',
                                  label: l10n.mealsDelete,
                                  icon: LucideIcons.trash,
                                  isDestructive: true,
                                ),
                              ],
                              onSelected: (action) async {
                                switch (action) {
                                  case 'share':
                                    await const ShareService()
                                        .showRecipeShareSheet(
                                          context: context,
                                          meal: meal,
                                        );
                                    break;
                                  case 'edit':
                                    await openRecipe(edit: true);
                                    break;
                                  case 'duplicate':
                                    await DatabaseHelper.instance.duplicateMeal(
                                      meal['id'] as int,
                                      copySuffix: l10n.mealCopySuffix,
                                    );
                                    await refresh();
                                    break;
                                  case 'delete':
                                    await _deleteRecipe(meal, l10n);
                                    break;
                                }
                              },
                            ),
                          ],
                        ),
                        buildIngredientSummary(),
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    DesignConstants.cardPaddingInternal,
                    DesignConstants.spacingS,
                    DesignConstants.cardPaddingInternal,
                    DesignConstants.cardPaddingInternal,
                  ),
                  child: SizedBox(
                    width: double.infinity,
                    child: AppButton.primary(
                      label: l10n.mealsAddToDiary,
                      onPressed: () => _logRecipe(meal),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _deleteRecipe(
    Map<String, dynamic> meal,
    AppLocalizations l10n,
  ) async {
    final confirmed = await showDeleteConfirmation(
      context,
      title: l10n.mealDeleteConfirmTitle,
      content: l10n.mealDeleteConfirmBody(meal['name'] as String),
    );
    if (!confirmed) return;
    await DatabaseHelper.instance.deleteMeal(meal['id'] as int);
    await refresh();
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.mealDeleted)));
    }
  }

  Widget _buildNavigationCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    VoidCallback? onTap,
  }) {
    final theme = Theme.of(context);
    final content = Padding(
      padding: const EdgeInsets.all(DesignConstants.cardPaddingInternal),
      child: Row(
        children: [
          Icon(
            icon,
            size: DesignConstants.iconSizeL,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(width: DesignConstants.spacingM),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: DesignConstants.spacingXS),
                Text(
                  subtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: DesignConstants.spacingS),
          Icon(
            LucideIcons.chevron_right,
            size: DesignConstants.iconSizeM,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    );

    return SummaryCard(
      margin: EdgeInsets.zero,
      padding: EdgeInsets.zero,
      child: onTap == null
          ? content
          : InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(
                DesignConstants.borderRadiusL,
              ),
              child: content,
            ),
    );
  }
}
