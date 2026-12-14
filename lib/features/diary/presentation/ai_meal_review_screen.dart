import 'dart:io';
import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:uuid/uuid.dart';

import '../../../data/database_helper.dart';
import '../../../generated/app_localizations.dart';
import '../domain/models/food_entry.dart';
import '../domain/models/food_item.dart';
import '../domain/models/meal_entry.dart';
import '../domain/models/macro_entry.dart';
import '../domain/macro_entry_calculator.dart';
import '../domain/repositories/diary_repository.dart';
import '../data/meal_photo_store.dart';
import '../domain/models/meal_capture_meta.dart';
import '../../../services/ai_meal_validation.dart';
import '../../../services/ai_meal_context.dart';
import '../../../services/ai_meal_review_telemetry.dart';
import '../../../services/ai_meal_scan_log_service.dart';
import '../../../services/ai_matching_language_service.dart';
import '../../../services/ai_service.dart';
import '../../../services/ai/ai_cancellation.dart';
import '../../settings/presentation/ai_settings_screen.dart';
import 'widgets/ai_meal_error_menu.dart';
import '../../../services/haptic_feedback_service.dart';
import '../../../util/date_util.dart';
import '../../../util/design_constants.dart';
import '../../../widgets/common/global_app_bar.dart';
import '../../app/presentation/widgets/glass_bottom_menu.dart';
import 'general_food_selection_screen.dart';
import 'dialogs/macro_entry_form.dart';
import 'food_detail_screen.dart';
import 'util/meal_moment_format.dart';
import 'meal_editor_screen.dart';
import 'meal_analysis_screen.dart';
import 'widgets/meal_review_comparison_card.dart';
import 'widgets/meal_review_validation_summary.dart';
import 'widgets/meal_ingredients_summary.dart';
import 'widgets/meal_photo_widget.dart';
import '../../depth_scan/domain/models/depth_scale_facts.dart';
import '../../depth_scan/platform/depth_scan_channel.dart';
import '../../ai_assistant/presentation/ai_global_cloud_visibility.dart';
import '../../depth_scan/data/depth_map_renderer.dart';
import '../../depth_scan/presentation/widgets/depth_legend.dart';

import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../widgets/common/common.dart';

import 'package:provider/provider.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../services/theme_service.dart';
import '../../../services/base_food_language_service.dart';
import '../../../widgets/common/app_button.dart';
import '../../../services/telemetry/telemetry_service.dart';

import 'dart:async';

/// Review screen for AI-suggested food items.
class AiMealReviewScreen extends StatefulWidget {
  final List<AiSuggestedItem> suggestions;
  final AiValidationResult? initialValidation;
  final Future<AiValidationResult>? validationFuture;
  final ValueListenable<AiValidationResult?>? progressiveValidation;
  final AiMealContext? mealContext;
  final List<File> originalImages;
  final DateTime? initialDate;
  final DateTime? timestampOverride;
  final String? initialMealType;
  final DepthCaptureResult? depthResult;
  final Map<String, DepthCaptureResult>? depthResultsByPath;
  final DepthScaleFacts? depthFacts;
  final String? sentPrompt;
  final String? rawResponse;
  final String? scanRequestId;
  final AiUsageCollector? usageCollector;
  final bool directNutritionMode;
  final bool appleProvider;
  final VoidCallback? onFailedScanRetry;
  final VoidCallback? onFailedScanEdit;

  /// Dictated description that accompanied the capture, kept so a later
  /// re-analysis can send the same context again.
  final String? voiceTranscript;

  const AiMealReviewScreen({
    super.key,
    required this.suggestions,
    this.initialValidation,
    this.validationFuture,
    this.progressiveValidation,
    this.mealContext,
    required this.originalImages,
    this.initialDate,
    this.timestampOverride,
    this.initialMealType,
    this.depthResult,
    this.depthResultsByPath,
    this.depthFacts,
    this.sentPrompt,
    this.rawResponse,
    this.scanRequestId,
    this.usageCollector,
    this.directNutritionMode = false,
    this.appleProvider = false,
    this.onFailedScanRetry,
    this.onFailedScanEdit,
    this.voiceTranscript,
  });

  @override
  State<AiMealReviewScreen> createState() => _AiMealReviewScreenState();
}

class _AiMealReviewScreenState extends State<AiMealReviewScreen> {
  late final AiGlobalCloudVisibilityLease _cloudVisibilityLease;
  bool _showDepthMap = false;
  bool _showDepthLegend = false;
  int _currentPhotoIndex = 0;
  final Map<int, ui.Image> _depthImages = {};
  final Map<int, DepthBandRender> _depthRenders = {};
  ui.Image? _depthImage;
  DepthBandRender? _depthRender;

  late List<_ReviewItem> _items;
  final _feedbackController = TextEditingController();
  bool _showFeedback = false;
  bool _isRetrying = false;
  bool _isSaving = false;
  bool _isMatching = true;
  bool _scanFailed = false;
  Object? _scanError;
  bool _scanTimedOut = false;
  bool _isEditing = false;
  bool _aiWaitingHapticActive = false;
  final ValueNotifier<double> _mealPhotoScrollOffset = ValueNotifier<double>(0);
  MealAnalysisController? _analysisController;
  Route<void>? _analysisRoute;
  AiCancellation? _activeCancellation;
  AiValidationResult? _validation;
  AiValidationResult? _portionUndoValidation;
  final Map<String, Map<String, int?>> _manuallySetPortions = {};
  late final AiMealReviewTelemetry _reviewTelemetry;
  bool _manualEdited = false;
  int _aiCorrectionRounds = 0;
  final AiUsageCollector _correctionUsage = AiUsageCollector();
  final ScrollController _reviewScrollController = ScrollController();
  double? _resolvedReviewPhotoHeight;
  bool _initialSummaryPositionScheduled = false;
  bool _userHasScrolledReview = false;

  void _markManualEdit() {
    _manualEdited = true;
    _portionUndoValidation = null;
  }

  void _scheduleInitialSummaryPosition() {
    if (_initialSummaryPositionScheduled ||
        _userHasScrolledReview ||
        _resolvedReviewPhotoHeight == null ||
        !_reviewScrollController.hasClients) {
      return;
    }
    _initialSummaryPositionScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initialSummaryPositionScheduled = false;
      if (!mounted ||
          _userHasScrolledReview ||
          !_reviewScrollController.hasClients ||
          _resolvedReviewPhotoHeight == null) {
        return;
      }
      final position = _reviewScrollController.position;
      final target =
          (_resolvedReviewPhotoHeight! +
                  DesignConstants.spacingL +
                  88 -
                  position.viewportDimension)
              .clamp(0.0, position.maxScrollExtent)
              .toDouble();
      if ((position.pixels - target).abs() > 1) {
        _reviewScrollController.jumpTo(target);
      }
    });
  }

  void _onUsageChanged() {
    if (mounted) setState(() {});
  }

  void _onProgressiveValidation() {
    final result = widget.progressiveValidation?.value;
    if (!mounted || !_isMatching || _scanFailed || result == null) return;
    setState(() => _applyValidationResult(result));
  }

  String? _tokenUsageLabel(AppLocalizations l10n) {
    if (widget.usageCollector == null) return null;
    final scan = widget.usageCollector!;
    final total = scan.totalTokens + _correctionUsage.totalTokens;
    // For local / unmetered models without token tracking, total is 0.
    // Do not show "wird aktualisiert..." or "0 Tokens".
    if (total <= 0 && scan.usageComplete && _correctionUsage.usageComplete) {
      return null;
    }
    final pending = scan.pendingCount + _correctionUsage.pendingCount;
    if (pending > 0) return l10n.aiReviewTokensPending;
    if (!scan.usageComplete || !_correctionUsage.usageComplete) {
      return null;
    }
    if (total <= 0) return null;
    return l10n.aiReviewTokensUsed(total);
  }

  void _trackReviewFinished(bool saved) {
    _reviewTelemetry.manualEdited = _manualEdited;
    _reviewTelemetry.correctionRounds = _aiCorrectionRounds;
    unawaited(_reviewTelemetry.finish(saved: saved));
    final id = widget.scanRequestId;
    if (id != null) {
      unawaited(
        AiMealScanLogService.instance.review(
          id,
          result: !saved
              ? AiMealScanLogResult.discarded
              : _aiCorrectionRounds > 0
              ? AiMealScanLogResult.savedAfterAiCorrection
              : _manualEdited
              ? AiMealScanLogResult.savedAfterManualEdit
              : AiMealScanLogResult.savedUnchanged,
          correctionRounds: _aiCorrectionRounds,
        ),
      );
    }
  }

  void _dismissAnalysisScreen() {
    final route = _analysisRoute;
    _analysisRoute = null;
    if (route != null && route.isActive) {
      route.navigator?.removeRoute(route);
    }
  }

  // Meal type selection
  late String _selectedMealType;
  late DateTime _selectedTimestamp;

  int get _totalKcal {
    if (widget.directNutritionMode) {
      return _items.fold<int>(
        0,
        (sum, item) => sum + item.nutrition.kcalRounded,
      );
    }
    if (_validation != null) return _validation!.totals.kcalRounded;
    int sum = 0;
    for (final item in _items) {
      sum += item.nutrition.kcalRounded;
    }
    return sum;
  }

  double get _totalProtein {
    if (_validation != null) return _validation!.totals.protein;
    double sum = 0;
    for (final item in _items) {
      sum += item.nutrition.protein;
    }
    return sum;
  }

  double get _totalCarbs {
    if (_validation != null) return _validation!.totals.carbs;
    double sum = 0;
    for (final item in _items) {
      sum += item.nutrition.carbs;
    }
    return sum;
  }

  double get _totalFat {
    if (_validation != null) return _validation!.totals.fat;
    double sum = 0;
    for (final item in _items) {
      sum += item.nutrition.fat;
    }
    return sum;
  }

  String _getDerivedMealTitle(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final dish =
        _validation?.candidate.context?.dishType ??
        widget.mealContext?.dishType;
    if (dish != null && dish.trim().isNotEmpty) return dish;
    final mealName = _validation?.candidate.mealName;
    if (mealName != null && mealName.trim().isNotEmpty) return mealName;
    if (_items.isNotEmpty && _items.first.suggestion.name.trim().isNotEmpty) {
      return _items.first.suggestion.name;
    }
    return l10n.mealFallbackTitle;
  }

  /// Lets the user correct when the meal happened before it is written.
  ///
  /// Nothing is in the diary yet at this point, so this only moves the
  /// timestamp the save will use — both the meal entry and its food entries
  /// are written from [_selectedTimestamp].
  Future<void> _pickTimestamp() async {
    final picked = await showAdaptiveDateTimePicker(
      context: context,
      initialDateTime: _selectedTimestamp,
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked == null || !mounted) return;
    HapticFeedbackService.instance.selectionFeedback();
    _markManualEdit();
    setState(() => _selectedTimestamp = picked);
  }

  Widget _buildMacroPill(String label, String value, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        '$label $value',
        style: TextStyle(
          fontFamily: 'Inter',
          fontWeight: FontWeight.w700,
          fontSize: 11.5,
          color: color,
        ),
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    _cloudVisibilityLease = AiGlobalCloudVisibility.suppress();
    _reviewTelemetry = AiMealReviewTelemetry(requestId: widget.scanRequestId);
    widget.usageCollector?.addListener(_onUsageChanged);
    _correctionUsage.addListener(_onUsageChanged);
    unawaited(
      TelemetryService.instance.trackScreenView(
        screenName: ScreenName.aiMealReview,
      ),
    );
    _selectedMealType =
        widget.initialMealType ??
        MealTypeTimeExtension.fromCurrentTime().toMealTypeKey;
    _selectedTimestamp =
        widget.timestampOverride ??
        (widget.initialDate ?? DateTime.now()).withCurrentTime;
    final initialValidation = widget.initialValidation;
    if (initialValidation != null) {
      _applyValidationResult(initialValidation);
      _isMatching = false;
    } else if (widget.validationFuture != null) {
      _items = widget.suggestions
          .map(
            (s) => _ReviewItem(
              suggestion: s,
              nutritionPer100g: s.nutritionPer100g,
            ),
          )
          .toList();
      _isMatching = true;
      widget.progressiveValidation?.addListener(_onProgressiveValidation);
      final preliminary = widget.progressiveValidation?.value;
      if (preliminary != null) _applyValidationResult(preliminary);
      widget.validationFuture!
          .then((result) {
            if (!mounted) return;
            setState(() {
              _applyValidationResult(result);
              _isMatching = false;
            });
          })
          .catchError((Object error) {
            if (!mounted) return;
            setState(() {
              _scanFailed = true;
              _scanError = error;
              _scanTimedOut =
                  error is AiTimeoutException || error is TimeoutException;
              _isMatching = false;
            });
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) unawaited(_showScanError(error));
            });
          });
    } else {
      _items = widget.suggestions
          .map(
            (s) => _ReviewItem(
              suggestion: s,
              nutritionPer100g: s.nutritionPer100g,
            ),
          )
          .toList();
      _validateCurrentItems();
    }
  }

  @override
  void dispose() {
    _reviewScrollController.dispose();
    _activeCancellation?.cancel();
    _mealPhotoScrollOffset.dispose();
    _cloudVisibilityLease.dispose();
    widget.progressiveValidation?.removeListener(_onProgressiveValidation);
    widget.usageCollector?.removeListener(_onUsageChanged);
    _correctionUsage.removeListener(_onUsageChanged);
    unawaited(
      _correctionUsage.whenIdle.then((_) => _correctionUsage.dispose()),
    );
    final scanUsage = widget.usageCollector;
    if (scanUsage != null) {
      unawaited(scanUsage.whenIdle.then((_) => scanUsage.dispose()));
    }
    _depthImage?.dispose();
    for (final img in _depthImages.values) {
      img.dispose();
    }
    _stopAiWaitingHaptics();
    _feedbackController.dispose();
    super.dispose();
  }

  void _startAiWaitingHaptics() {
    if (_aiWaitingHapticActive) return;
    _aiWaitingHapticActive = true;
    HapticFeedbackService.instance.startAiWaiting();
  }

  void _stopAiWaitingHaptics() {
    if (!_aiWaitingHapticActive) return;
    _aiWaitingHapticActive = false;
    HapticFeedbackService.instance.stopAiWaiting();
  }

  // ---------------------------------------------------------------------------
  // Validation
  // ---------------------------------------------------------------------------

  void _updateItemNutritionLocally(int index) {
    if (index < 0 || index >= _items.length) return;
    final item = _items[index];
    final values = _estimateForReviewItem(item);
    final food = item.matchedFood;
    if (widget.directNutritionMode && values != null) {
      final factor = item.suggestion.estimatedGrams / 100.0;
      final protein = values['protein'] ?? 0;
      final carbs = values['carbs'] ?? 0;
      final fat = values['fat'] ?? 0;
      item.nutrition = AiNutritionTotals(
        kcal: (protein * 4 + carbs * 4 + fat * 9) * factor,
        protein: protein * factor,
        carbs: carbs * factor,
        fat: fat * factor,
      );
    } else if (food != null) {
      final factor =
          AiMealValidationEngine.catalogGrams(
            AiMealCandidateItem(
              name: item.suggestion.name,
              grams: item.suggestion.estimatedGrams,
              servedGrams: item.suggestion.servedGrams,
              stateHint: item.suggestion.stateHint,
            ),
            food,
          ) /
          100.0;
      item.nutrition = AiNutritionTotals(
        kcal: food.calories * factor,
        protein: food.protein * factor,
        carbs: food.carbs * factor,
        fat: food.fat * factor,
      );
    }
  }

  Future<void> _editDirectNutrition(int index) async {
    if (index < 0 || index >= _items.length) return;
    final reviewItem = _items[index];
    final values = _estimateForReviewItem(reviewItem);
    if (values == null) return;
    final calculation = MacroEntryCalculator.calculate({
      'protein': values['protein'],
      'carbs': values['carbs'],
      'fat': values['fat'],
    });
    if (calculation == null) return;
    final formKey = GlobalKey<MacroEntryFormState>();
    final l10n = AppLocalizations.of(context)!;
    final initial = MacroEntry(
      id: const Uuid().v4(),
      timestamp: _selectedTimestamp,
      mealType: _selectedMealType,
      name: reviewItem.suggestion.name,
      amount: reviewItem.suggestion.estimatedGrams.toDouble(),
      amountUnit: reviewItem.suggestion.isFluid ? 'ml' : 'g',
      isFluid: reviewItem.suggestion.isFluid,
      calories: calculation.calories,
      protein: calculation.protein,
      carbs: calculation.carbs,
      fat: calculation.fat,
      sugar: values['sugar'],
      fiber: values['fiber'],
      salt: values['salt'],
      caffeine: values['caffeine'],
      calculatedNutrient: 'calories',
    );
    final updated = await showGlassBottomMenu<MacroEntry>(
      context: context,
      title: l10n.macroEntryTitle,
      contentBuilder: (sheetContext, close) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          MacroEntryForm(
            key: formKey,
            initialMealType: _selectedMealType,
            initialDate: _selectedTimestamp,
            initialEntry: initial,
            allowTimestampEditing: false,
            allowFluidLogging: false,
            requireAmount: true,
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
                  onPressed: () {
                    final value = formKey.currentState?.createEntry();
                    if (value == null) return;
                    Navigator.of(sheetContext).pop(value);
                  },
                  label: l10n.save,
                  tooltip: l10n.save,
                ),
              ),
            ],
          ),
        ],
      ),
    );
    if (updated == null || !mounted) return;
    final updatedNutrition = <String, double?>{
      'protein': updated.protein,
      'carbs': updated.carbs,
      'fat': updated.fat,
      if (updated.caffeine != null) 'caffeine': updated.caffeine,
      if (updated.sugar != null) 'sugar': updated.sugar,
      if (updated.fiber != null) 'fiber': updated.fiber,
      if (updated.salt != null) 'salt': updated.salt,
    };
    final synthetic = FoodItem(
      barcode: 'ai-review-$index-${const Uuid().v4()}',
      name: updated.name ?? reviewItem.suggestion.name,
      nameDe: updated.name ?? reviewItem.suggestion.name,
      calories: updated.calories.round(),
      protein: updated.protein,
      carbs: updated.carbs,
      fat: updated.fat,
      sugar: updated.sugar,
      fiber: updated.fiber,
      salt: updated.salt,
    );
    _markManualEdit();
    setState(() {
      reviewItem.suggestion.name = updated.name ?? reviewItem.suggestion.name;
      reviewItem.suggestion.estimatedGrams =
          updated.amount?.round() ?? reviewItem.suggestion.estimatedGrams;
      reviewItem.suggestion.servedGrams = reviewItem.suggestion.estimatedGrams;
      _rememberManualPortion(reviewItem.suggestion);
      reviewItem.nutritionPer100g = updatedNutrition;
      reviewItem.suggestion.nutritionPer100g = updatedNutrition;
      reviewItem.matchedFood = synthetic;
      _updateItemNutritionLocally(index);
    });
    _validateCurrentItems(showLoading: false);
  }

  Future<void> _validateCurrentItems({bool showLoading = false}) async {
    if (!mounted) return;
    if (showLoading) {
      setState(() => _isMatching = true);
    }
    final candidate = _candidateFromReviewItems();
    final result = await _validationEngine().validateMealCandidate(
      candidate: candidate,
      mode: AiValidationMode.capture,
    );
    if (!mounted) return;
    setState(() {
      _applyValidationResult(result);
      _isMatching = false;
    });
  }

  AiMealValidationEngine _validationEngine() => AiMealValidationEngine(
    matchLoader: widget.directNutritionMode
        ? (item) async =>
              item.selectedFood == null ? const [] : [item.selectedFood!]
        : null,
  );

  Map<String, double?>? _estimateForReviewItem(_ReviewItem item) {
    if (item.nutritionPer100g != null) return item.nutritionPer100g;
    final food = item.matchedFood;
    if (food == null) return null;
    return {
      'protein': food.protein,
      'carbs': food.carbs,
      'fat': food.fat,
      if (food.sugar != null) 'sugar': food.sugar,
      if (food.fiber != null) 'fiber': food.fiber,
      if (food.salt != null) 'salt': food.salt,
      if (food.effectiveCaffeinePer100ml != null)
        'caffeine': food.effectiveCaffeinePer100ml,
    };
  }

  AiMealCandidate _candidateFromReviewItems() {
    return AiMealCandidate(
      context: _validation?.candidate.context,
      items: _items
          .map(
            (item) => AiMealCandidateItem(
              name: item.suggestion.name,
              grams: item.suggestion.estimatedGrams,
              servedGrams: item.suggestion.servedGrams,
              isFluid: item.suggestion.isFluid,
              confidence: item.suggestion.confidence,
              matchedBarcode: widget.directNutritionMode
                  ? null
                  : item.matchedFood?.barcode ?? item.suggestion.matchedBarcode,
              stateHint: item.suggestion.stateHint,
              catalogSearchTerm: item.suggestion.catalogSearchTerm,
              packagedProductEvidence: item.suggestion.packagedProductEvidence,
              selectedFood: item.matchedFood,
              searchTerms: item.suggestion.searchTerms,
              nutritionPer100g: widget.directNutritionMode
                  ? _estimateForReviewItem(item)
                  : null,
            ),
          )
          .toList(growable: false),
    );
  }

  void _applyValidationResult(AiValidationResult result) {
    _validation = result;
    _items = result.items
        .map(
          (item) => _ReviewItem(
            suggestion: AiSuggestedItem(
              name: item.candidate.name,
              estimatedGrams: item.candidate.grams,
              servedGrams: item.candidate.servedGrams,
              isFluid: item.candidate.isFluid,
              confidence: item.candidate.confidence ?? 1.0,
              matchedBarcode: widget.directNutritionMode
                  ? null
                  : item.match.bestMatch?.barcode ??
                        item.candidate.matchedBarcode,
              stateHint: item.candidate.stateHint,
              catalogSearchTerm: item.candidate.catalogSearchTerm,
              packagedProductEvidence: item.candidate.packagedProductEvidence,
              searchTerms: item.candidate.searchTerms,
              nutritionPer100g: item.candidate.nutritionPer100g,
            ),
            matchedFood: item.match.bestMatch,
            issues: item.issues,
            nutrition: _nutritionForValidatedItem(item),
            nutritionPer100g: item.candidate.nutritionPer100g,
          ),
        )
        .toList();
  }

  AiNutritionTotals _nutritionForValidatedItem(AiValidatedMealItem item) {
    final values = item.candidate.nutritionPer100g;
    if (!widget.directNutritionMode || values == null) return item.nutrition;
    final protein = values['protein'] ?? 0;
    final carbs = values['carbs'] ?? 0;
    final fat = values['fat'] ?? 0;
    final factor = item.candidate.grams / 100.0;
    return AiNutritionTotals(
      kcal: (protein * 4 + carbs * 4 + fat * 9) * factor,
      protein: protein * factor,
      carbs: carbs * factor,
      fat: fat * factor,
    );
  }

  // ---------------------------------------------------------------------------
  // Actions
  // ---------------------------------------------------------------------------

  void _removeItem(int index) {
    _markManualEdit();
    _manuallySetPortions.remove(_items[index].suggestion.name);
    setState(() => _items.removeAt(index));
    _validateCurrentItems(showLoading: false);
  }

  void _adjustQuantityBy(int index, int delta) {
    final item = _items[index];
    final newGrams = (item.suggestion.estimatedGrams + delta).clamp(10, 5000);
    if (newGrams != item.suggestion.estimatedGrams) {
      _markManualEdit();
      setState(() {
        _scaleServedQuantity(item.suggestion, newGrams);
        item.suggestion.estimatedGrams = newGrams;
        _rememberManualPortion(item.suggestion);
        _updateItemNutritionLocally(index);
      });
      _validateCurrentItems(showLoading: false);
    }
  }

  void _rememberManualPortion(AiSuggestedItem item) {
    _manuallySetPortions[item.name] = {
      'estimatedGrams': item.estimatedGrams,
      'servedGrams': item.servedGrams,
    };
  }

  void _scaleServedQuantity(AiSuggestedItem suggestion, int newGrams) {
    final served = suggestion.servedGrams;
    if (served != null && suggestion.estimatedGrams > 0) {
      suggestion.servedGrams = (served * newGrams / suggestion.estimatedGrams)
          .round();
    }
  }

  void _editQuantity(int index) async {
    final item = _items[index];
    final l10n = AppLocalizations.of(context)!;
    final controller = TextEditingController(
      text: item.suggestion.estimatedGrams.toString(),
    );

    final result = await showGlassBottomMenu<int?>(
      context: context,
      title: item.suggestion.name,
      contentBuilder: (ctx, close) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: l10n.amount_in_grams,
                suffixText: l10n.unit_grams,
              ),
            ),
            const SizedBox(height: DesignConstants.spacingL),
            Row(
              children: [
                Expanded(
                  child: AppButton.secondary(
                    onPressed: () {
                      close();
                      Navigator.of(ctx).pop(null);
                    },
                    label: l10n.cancel,
                    tooltip: l10n.cancel,
                  ),
                ),
                const SizedBox(width: DesignConstants.spacingM),
                Expanded(
                  child: AppButton.primary(
                    onPressed: () {
                      final val = int.tryParse(controller.text);
                      if (val != null && val > 0) {
                        close();
                        Navigator.of(ctx).pop(val);
                      }
                    },
                    label: l10n.save,
                    tooltip: l10n.save,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );

    if (result != null && mounted) {
      _markManualEdit();
      setState(() {
        _scaleServedQuantity(item.suggestion, result);
        item.suggestion.estimatedGrams = result;
        _rememberManualPortion(item.suggestion);
        _updateItemNutritionLocally(index);
      });
      _validateCurrentItems(showLoading: false);
    }
  }

  Future<void> _replaceWithFood(int index) async {
    final selectedItem = await Navigator.of(context).push<FoodItem>(
      MaterialPageRoute(builder: (_) => const GeneralFoodSelectionScreen()),
    );
    if (selectedItem != null && mounted) {
      _markManualEdit();
      setState(() {
        _items[index].matchedFood = selectedItem;
        _items[index].suggestion.matchedBarcode = selectedItem.barcode;
        _items[index].suggestion.catalogSearchTerm = null;
        _items[index].suggestion.packagedProductEvidence = null;
        _items[index].suggestion.searchTerms = const [];
        _items[index].suggestion.name = (() {
          final themeService = Provider.of<ThemeService>(
            context,
            listen: false,
          );
          final baseFoodLang = BaseFoodLanguageService.resolveLanguageCode(
            choice: themeService.baseFoodLanguage,
            context: context,
          );
          return selectedItem.source == FoodItemSource.base
              ? selectedItem.getLocalizedName(
                  context,
                  languageCode: baseFoodLang,
                )
              : selectedItem.getLocalizedName(context);
        })();
      });
      _validateCurrentItems(showLoading: false);
    }
  }

  Future<void> _addManualItem() async {
    final selectedItem = await Navigator.of(context).push<FoodItem>(
      MaterialPageRoute(builder: (_) => const GeneralFoodSelectionScreen()),
    );
    if (selectedItem != null && mounted) {
      _markManualEdit();
      setState(() {
        _items.add(
          _ReviewItem(
            suggestion: AiSuggestedItem(
              name: (() {
                final themeService = Provider.of<ThemeService>(
                  context,
                  listen: false,
                );
                final baseFoodLang =
                    BaseFoodLanguageService.resolveLanguageCode(
                      choice: themeService.baseFoodLanguage,
                      context: context,
                    );
                return selectedItem.source == FoodItemSource.base
                    ? selectedItem.getLocalizedName(
                        context,
                        languageCode: baseFoodLang,
                      )
                    : selectedItem.getLocalizedName(context);
              })(),
              estimatedGrams: 100,
              confidence: 1.0,
              isFluid: selectedItem.isFluidOrLiquid,
              matchedBarcode: selectedItem.barcode,
            ),
            matchedFood: selectedItem,
          ),
        );
      });
      _validateCurrentItems(showLoading: false);
      HapticFeedbackService.instance.confirmationFeedback();
    }
  }

  // ---------------------------------------------------------------------------
  // Retry
  // ---------------------------------------------------------------------------

  Future<void> _showScanError(Object error) async {
    while (mounted) {
      final action = await showAiMealErrorMenu(
        context: context,
        error: error,
        apple: widget.appleProvider,
        canEdit: widget.onFailedScanEdit != null,
      );
      if (!mounted) return;
      if (action == AiMealErrorAction.settings) {
        await Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => const AiSettingsScreen()));
        continue;
      }
      if (action == AiMealErrorAction.retry) widget.onFailedScanRetry?.call();
      if (action == AiMealErrorAction.edit) widget.onFailedScanEdit?.call();
      return;
    }
  }

  Future<void> _showCorrectionError(
    Object error,
    bool apple,
    String? portionDirection,
  ) async {
    while (mounted) {
      final action = await showAiMealErrorMenu(
        context: context,
        error: error,
        apple: apple,
      );
      if (!mounted) return;
      if (action == AiMealErrorAction.settings) {
        await Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => const AiSettingsScreen()));
        continue;
      }
      if (action == AiMealErrorAction.retry) {
        unawaited(
          Future<void>(
            () => _retryWithFeedback(portionDirection: portionDirection),
          ),
        );
      }
      return;
    }
  }

  Future<void> _retryWithFeedback({String? portionDirection}) async {
    if (_isRetrying) return;
    final operation = AiCancellation();
    _activeCancellation = operation;
    await operation.run(
      () => _runCorrection(portionDirection: portionDirection),
    );
    if (identical(_activeCancellation, operation)) _activeCancellation = null;
  }

  Future<void> _runCorrection({String? portionDirection}) async {
    final operation = AiCancellation.current!;
    bool cancelled() =>
        operation.isCancelled || !identical(_activeCancellation, operation);
    Object? displayedError;
    final apple =
        await AiService.instance.getSelectedProvider() ==
        AiProvider.appleFoundation;
    if (!mounted || cancelled()) return;

    final beforeCorrection = _validation;
    final originalDescription = widget.voiceTranscript?.trim();
    final feedback = portionDirection == null
        ? _feedbackController.text.trim()
        : 'Reassess the visible portions: they may be $portionDirection. '
              'Estimate each amount from the available evidence, not a fixed percentage. '
              'Preserve explicitly stated quantities and their raw or served basis.'
              '${originalDescription == null || originalDescription.isEmpty ? '' : '\nOriginal meal description: $originalDescription'}'
              '${_manuallySetPortions.isEmpty ? '' : '\nPreserve these quantities manually set by the user: ${jsonEncode(_manuallySetPortions)}'}';
    if (feedback.isEmpty) return;
    _aiCorrectionRounds++;
    final scanId = widget.scanRequestId;
    if (scanId != null) {
      unawaited(
        AiMealScanLogService.instance.eventNow(
          scanId,
          AiMealScanLogStage.correctionStarted,
          round: _aiCorrectionRounds,
        ),
      );
    }
    final usageBefore = _correctionUsage.totalTokens;
    final inputBefore = _correctionUsage.inputTokens;
    final outputBefore = _correctionUsage.outputTokens;

    unawaited(
      TelemetryService.instance.trackFeatureUsed(
        featureKey: FeatureKey.aiMealCorrectionSubmitted,
      ),
    );

    setState(() => _isRetrying = true);
    _startAiWaitingHaptics();

    final controller = MealAnalysisController();
    _analysisController?.dispose();
    _analysisController = controller;
    final stopwatch = Stopwatch()..start();
    var correctionCompleted = false;

    _analysisRoute = MealAnalysisScreen.route(
      controller: controller,
      previewImage: widget.originalImages.isNotEmpty
          ? widget.originalImages.first
          : null,
      onCancel: () {
        operation.cancel();
        if (!correctionCompleted) {
          correctionCompleted = true;
          stopwatch.stop();
          if (scanId != null) {
            unawaited(
              AiMealScanLogService.instance.eventNow(
                scanId,
                AiMealScanLogStage.correctionFinished,
                durationMilliseconds: stopwatch.elapsedMilliseconds,
                result: AiMealScanLogResult.cancelled,
                round: _aiCorrectionRounds,
              ),
            );
          }
          unawaited(
            TelemetryService.instance.trackAiMealCorrectionCompleted(
              hasImages: widget.originalImages.isNotEmpty,
              durationSeconds: (stopwatch.elapsedMilliseconds / 1000).round(),
              success: false,
              errorCode: 'cancelled',
            ),
          );
        }
        _stopAiWaitingHaptics();
        _dismissAnalysisScreen();
        if (mounted) {
          setState(() => _isRetrying = false);
        }
      },
    );
    unawaited(Navigator.of(context).push(_analysisRoute!));

    controller.value = MealAnalysisPhase.analyzing;

    try {
      final matchingContext =
          await AiMatchingLanguageService.resolveMatchingContext(
            context: context,
          );
      if (!mounted || cancelled()) return;
      final candidate = widget.directNutritionMode
          ? await AiService.instance.retryDirectNutrition(
              previousItems: _candidateFromReviewItems().items,
              feedback: feedback,
              images: widget.originalImages.isNotEmpty
                  ? widget.originalImages
                  : null,
              languageCode: matchingContext.appLanguage,
              usageCollector: _correctionUsage,
            )
          : await AiService.instance.retry(
              previousResults: _items.map((e) => e.suggestion).toList(),
              feedback: feedback,
              images: widget.originalImages.isNotEmpty
                  ? widget.originalImages
                  : null,
              matchingContext: matchingContext,
              usageCollector: _correctionUsage,
            );

      if (!mounted || cancelled()) return;
      controller.value = MealAnalysisPhase.matching;

      final orchestrator = AiRepairOrchestrator(
        validationEngine: _validationEngine(),
      );
      final outcome = await orchestrator.run(
        initialCandidate: candidate,
        mode: AiValidationMode.capture,
        maxPasses: widget.directNutritionMode ? 0 : maxRepairPasses,
        repairer: (candidate, validation, attempt) {
          controller.value = MealAnalysisPhase.repairing;
          return widget.directNutritionMode
              ? AiService.instance.retryDirectNutrition(
                  previousItems: candidate.items,
                  feedback: validation.toRepairFeedback(),
                  images: widget.originalImages.isNotEmpty
                      ? widget.originalImages
                      : null,
                  languageCode: matchingContext.appLanguage,
                  usageCollector: _correctionUsage,
                )
              : AiService.instance.repairMealCaptureCandidate(
                  candidate: candidate,
                  validation: validation,
                  images: widget.originalImages.isNotEmpty
                      ? widget.originalImages
                      : null,
                  matchingContext: matchingContext,
                  mealContext: candidate.context,
                  usageCollector: _correctionUsage,
                );
        },
      );

      if (!mounted || cancelled()) return;

      stopwatch.stop();
      correctionCompleted = true;
      if (scanId != null) {
        unawaited(
          AiMealScanLogService.instance.eventNow(
            scanId,
            AiMealScanLogStage.correctionFinished,
            durationMilliseconds: stopwatch.elapsedMilliseconds,
            result: outcome.validation.passed
                ? AiMealScanLogResult.accepted
                : AiMealScanLogResult.needsRepair,
            round: _aiCorrectionRounds,
          ),
        );
      }
      unawaited(
        TelemetryService.instance.trackAiMealCorrectionCompleted(
          hasImages: widget.originalImages.isNotEmpty,
          durationSeconds: (stopwatch.elapsedMilliseconds / 1000).round(),
          success: true,
          repairAttemptsCount: outcome.repairPassesUsed,
          inputTokens: _correctionUsage.usageComplete
              ? _correctionUsage.inputTokens - inputBefore
              : null,
          outputTokens: _correctionUsage.usageComplete
              ? _correctionUsage.outputTokens - outputBefore
              : null,
          totalTokens: _correctionUsage.usageComplete
              ? _correctionUsage.totalTokens - usageBefore
              : null,
          usageComplete: _correctionUsage.usageComplete,
        ),
      );

      _stopAiWaitingHaptics();
      _dismissAnalysisScreen();

      if (mounted) {
        setState(() {
          _portionUndoValidation = portionDirection == null
              ? null
              : beforeCorrection;
          _applyValidationResult(outcome.validation);
          _feedbackController.clear();
          _showFeedback = false;
          _isMatching = false;
        });
      }
    } on AiServiceException catch (e) {
      if (cancelled()) return;
      stopwatch.stop();
      correctionCompleted = true;
      if (scanId != null) {
        unawaited(
          AiMealScanLogService.instance.eventNow(
            scanId,
            AiMealScanLogStage.correctionFinished,
            durationMilliseconds: stopwatch.elapsedMilliseconds,
            result: AiMealScanLogResult.failed,
            round: _aiCorrectionRounds,
          ),
        );
      }
      unawaited(
        TelemetryService.instance.trackAiMealCorrectionCompleted(
          hasImages: widget.originalImages.isNotEmpty,
          durationSeconds: (stopwatch.elapsedMilliseconds / 1000).round(),
          success: false,
          errorCode: aiServiceErrorCode(e),
        ),
      );
      _stopAiWaitingHaptics();
      _dismissAnalysisScreen();
      if (mounted) displayedError = e;
    } catch (error) {
      if (cancelled()) return;
      stopwatch.stop();
      correctionCompleted = true;
      if (scanId != null) {
        unawaited(
          AiMealScanLogService.instance.eventNow(
            scanId,
            AiMealScanLogStage.correctionFinished,
            durationMilliseconds: stopwatch.elapsedMilliseconds,
            result: AiMealScanLogResult.failed,
            round: _aiCorrectionRounds,
          ),
        );
      }
      unawaited(
        TelemetryService.instance.trackAiMealCorrectionCompleted(
          hasImages: widget.originalImages.isNotEmpty,
          durationSeconds: (stopwatch.elapsedMilliseconds / 1000).round(),
          success: false,
          errorCode: 'unexpected',
        ),
      );
      if (mounted) displayedError = error;
    } finally {
      if (cancelled() && !correctionCompleted) {
        unawaited(
          TelemetryService.instance.trackAiMealCorrectionCompleted(
            hasImages: widget.originalImages.isNotEmpty,
            durationSeconds: (stopwatch.elapsedMilliseconds / 1000).round(),
            success: false,
            errorCode: 'cancelled',
          ),
        );
      }
      if (identical(_activeCancellation, operation)) {
        _stopAiWaitingHaptics();
        _dismissAnalysisScreen();
        if (mounted) setState(() => _isRetrying = false);
      }
    }
    if (displayedError != null && mounted && !cancelled()) {
      await WidgetsBinding.instance.endOfFrame;
      if (mounted) {
        await _showCorrectionError(displayedError, apple, portionDirection);
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Save
  // ---------------------------------------------------------------------------

  Future<void> _saveToDiary() async {
    final l10n = AppLocalizations.of(context)!;
    if (_isSaving || _items.isEmpty) return;
    final validation =
        _validation ??
        await _validationEngine().validateMealCandidate(
          candidate: _candidateFromReviewItems(),
          mode: AiValidationMode.capture,
        );
    if (!validation.passed) {
      if (!mounted) return;
      setState(() => _isEditing = true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.aiValidationCandidateSelectionRequired),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    final savePlan = AiDiarySavePlan.fromValidation(validation);
    if (!savePlan.canSaveAny) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.aiValidationNoMatchedItemsSaveYet),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }
    if (savePlan.isPartial) {
      final confirmed = await _confirmPartialSave(savePlan);
      if (confirmed != true) return;
    }

    if (!mounted) return;
    setState(() => _isSaving = true);

    final diaryRepo = context.read<IDiaryRepository>();
    var saved = false;

    try {
      final mealEntryId = const Uuid().v4();
      final candidateDish =
          _validation?.candidate.context?.dishType ??
          _validation?.candidate.mealName ??
          (_items.isNotEmpty ? _items.first.suggestion.name : 'Mahlzeit');

      // The captured file lives in a temporary directory the system may purge,
      // so it has to be copied into durable storage before its path is stored.
      MealPhotoPaths? photoPaths;
      final extraPhotoPaths = <String>[];
      for (var i = 0; i < widget.originalImages.length; i++) {
        final saved = await MealPhotoStore.instance.save(
          widget.originalImages[i],
        );
        if (saved == null) continue;
        if (photoPaths == null) {
          photoPaths = saved;
        } else {
          extraPhotoPaths.add(saved.photoPath);
        }
      }
      final captureMeta = MealCaptureMeta(
        depthFacts: widget.depthFacts,
        extraPhotoPaths: extraPhotoPaths,
        nutritionEngine: widget.directNutritionMode
            ? 'directEstimate'
            : 'localCatalog',
      );

      final mealEntry = MealEntry(
        id: mealEntryId,
        title: candidateDish,
        consumedAt: _selectedTimestamp,
        mealType: _selectedMealType,
        photoPath: photoPaths?.photoPath,
        photoThumbPath: photoPaths?.thumbPath,
        voiceTranscript: widget.voiceTranscript,
        captureMeta: captureMeta.isEmpty ? null : captureMeta.toJson(),
        source: widget.originalImages.isEmpty ? 'aiText' : 'aiPhoto',
      );
      if (widget.directNutritionMode) {
        final macroEntries = savePlan.matchedItems
            .map((item) {
              final food = item.match.bestMatch!;
              final isFluid =
                  item.candidate.isFluid ||
                  food.isFluid ||
                  food.isLiquid == true;
              final values =
                  item.candidate.nutritionPer100g ??
                  {
                    'protein': food.protein,
                    'carbs': food.carbs,
                    'fat': food.fat,
                    'sugar': food.sugar,
                    'fiber': food.fiber,
                    'salt': food.salt,
                    'caffeine': food.effectiveCaffeinePer100ml,
                  };
              final protein = values['protein'] ?? food.protein;
              final carbs = values['carbs'] ?? food.carbs;
              final fat = values['fat'] ?? food.fat;
              return MacroEntry(
                id: const Uuid().v4(),
                mealEntryId: mealEntryId,
                timestamp: _selectedTimestamp,
                mealType: _selectedMealType,
                name: item.candidate.name,
                amount: item.candidate.grams.toDouble(),
                amountUnit: isFluid ? 'ml' : 'g',
                isFluid: isFluid,
                calories: protein * 4 + carbs * 4 + fat * 9,
                protein: protein,
                carbs: carbs,
                fat: fat,
                sugar: values['sugar'],
                fiber: values['fiber'],
                salt: values['salt'],
                caffeine: values['caffeine'],
                calculatedNutrient: 'calories',
              );
            })
            .toList(growable: false);
        await diaryRepo.insertMealEntryWithMacroEntries(
          mealEntry,
          macroEntries,
        );
      } else {
        final db = DatabaseHelper.instance;
        await diaryRepo.insertMealEntry(mealEntry);
        for (final item in savePlan.matchedItems) {
          final food = item.match.bestMatch!;

          if (item.candidate.isFluid || food.isFluid || food.isLiquid == true) {
            final values = item.candidate.nutritionPer100g;
            final protein = values?['protein'] ?? food.protein;
            final carbs = values?['carbs'] ?? food.carbs;
            final fat = values?['fat'] ?? food.fat;
            await db.insertMacroEntry(
              MacroEntry(
                id: const Uuid().v4(),
                mealEntryId: mealEntryId,
                timestamp: _selectedTimestamp,
                mealType: _selectedMealType,
                name: item.candidate.name,
                amount: item.candidate.grams.toDouble(),
                amountUnit: 'ml',
                isFluid: true,
                calories: protein * 4 + carbs * 4 + fat * 9,
                protein: protein,
                carbs: carbs,
                fat: fat,
                sugar: values?['sugar'] ?? food.sugar,
                fiber: values?['fiber'] ?? food.fiber,
                salt: values?['salt'] ?? food.salt,
                caffeine: values?['caffeine'] ?? food.effectiveCaffeinePer100ml,
                calculatedNutrient: 'calories',
              ),
            );
            continue;
          }

          final entry = FoodEntry(
            barcode: food.barcode,
            quantityInGrams: AiMealValidationEngine.catalogGrams(
              item.candidate,
              food,
            ),
            timestamp: _selectedTimestamp,
            mealType: _selectedMealType,
            mealEntryId: mealEntryId,
          );
          await db.insertFoodEntry(
            entry,
            telemetrySource: FoodLogSource.aiCapture,
          );
        }
      }
      saved = true;
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${l10n.error}: $error'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }

    if (!mounted || !saved) return;
    _trackReviewFinished(true);
    HapticFeedbackService.instance.confirmationFeedback();
    Navigator.of(context).pop(true);
  }

  Future<bool?> _confirmPartialSave(AiDiarySavePlan savePlan) {
    final l10n = AppLocalizations.of(context)!;
    return showGlassBottomMenu<bool>(
      context: context,
      title: l10n.aiValidationSomeItemsNeedReviewTitle,
      contentBuilder: (ctx, close) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.aiValidationPartialSaveItemsMessage(
              savePlan.unmatchedItems.length,
              savePlan.matchedItems.length,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: DesignConstants.spacingL),
          Row(
            children: [
              Expanded(
                child: AppButton.secondary(
                  onPressed: () {
                    close();
                    Navigator.of(ctx).pop(false);
                  },
                  label: AppLocalizations.of(context)!.cancel,
                  tooltip: AppLocalizations.of(context)!.cancel,
                ),
              ),
              const SizedBox(width: DesignConstants.spacingM),
              Expanded(
                child: AppButton.primary(
                  onPressed: () {
                    close();
                    Navigator.of(ctx).pop(true);
                  },
                  label: l10n.aiValidationSaveMatchedItemsButton,
                  tooltip: l10n.aiValidationSaveMatchedItemsButton,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Build
  // ---------------------------------------------------------------------------

  /// Asks before throwing an unsaved analysis away.
  ///
  /// Leaving this screen returns all the way to where the capture started, so
  /// a stray back swipe would otherwise silently discard a finished analysis
  /// with no way to get it back.
  // ---------------------------------------------------------------------------
  // Depth map
  // ---------------------------------------------------------------------------

  DepthCaptureResult? _getDepthCaptureFor(int index) {
    if (widget.originalImages.isEmpty ||
        index < 0 ||
        index >= widget.originalImages.length) {
      return widget.depthResult;
    }
    final path = widget.originalImages[index].path;
    return widget.depthResultsByPath?[path] ??
        (index == 0 ? widget.depthResult : null);
  }

  bool _hasDepthMapFor(int index) {
    final cap = _getDepthCaptureFor(index);
    return cap != null &&
        cap.depthBuffer != null &&
        cap.depthBuffer!.isNotEmpty &&
        cap.depthWidth > 0;
  }

  Future<void> _toggleDepthMap() async {
    if (!_showDepthMap) {
      unawaited(
        TelemetryService.instance.trackFeatureUsed(
          featureKey: FeatureKey.lidarDepthVisualized,
        ),
      );
      if (!_depthImages.containsKey(_currentPhotoIndex)) {
        await _renderDepthMapFor(_currentPhotoIndex);
        if (!mounted) return;
      }
    }
    HapticFeedbackService.instance.selectionFeedback();
    setState(() => _showDepthMap = !_showDepthMap);
  }

  /// Rendered on first use rather than up front: most reviews never open it,
  /// and decoding a depth map into an image costs a frame.
  Future<void> _renderDepthMapFor(int index) async {
    final capture = _getDepthCaptureFor(index);
    final buffer = capture?.depthBuffer;
    if (capture == null || buffer == null) return;
    if (_depthImages.containsKey(index)) return;

    try {
      final result = await DepthMapRenderer.createUiImage(
        depthBuffer: buffer,
        width: capture.depthWidth,
        height: capture.depthHeight,
      );
      if (!mounted) {
        result.image.dispose();
        return;
      }
      setState(() {
        _depthImages[index] = result.image;
        _depthRenders[index] = result.render;
        if (index == 0) {
          _depthImage = result.image;
          _depthRender = result.render;
        }
      });
    } catch (e) {
      debugPrint('[AiMealReview] depth render failed for image $index: $e');
    }
  }

  Future<bool> _confirmDiscard() async {
    if (_isSaving) return true;
    final l10n = AppLocalizations.of(context)!;
    final discard = await showGlassBottomMenu<bool>(
      context: context,
      title: l10n.aiReviewDiscardTitle,
      contentBuilder: (ctx, close) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.aiReviewDiscardBody,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Theme.of(ctx).colorScheme.onSurfaceVariant,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: DesignConstants.spacingL),
          Row(
            children: [
              // Only `pop` — never `close()` as well. `close()` is a
              // `maybePop`, whose async continuation lands after this frame
              // has already popped the sheet, so the pair could take the
              // review screen down with it while `onPopInvokedWithResult` was
              // still running its own pop.
              Expanded(
                child: AppButton.secondary(
                  onPressed: () => Navigator.of(ctx).pop(false),
                  label: l10n.cancel,
                  tooltip: l10n.cancel,
                ),
              ),
              const SizedBox(width: DesignConstants.spacingM),
              Expanded(
                child: AppButton.danger(
                  onPressed: () => Navigator.of(ctx).pop(true),
                  label: l10n.discard,
                  tooltip: l10n.discard,
                ),
              ),
            ],
          ),
        ],
      ),
    );
    return discard ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final bg = theme.scaffoldBackgroundColor;
    ThemeService? themeService;
    try {
      themeService = Provider.of<ThemeService>(context, listen: false);
    } catch (_) {}
    final baseFoodLang = BaseFoodLanguageService.resolveLanguageCode(
      choice: themeService?.baseFoodLanguage ?? BaseFoodLanguage.auto,
      context: context,
    );
    final isDark = theme.brightness == Brightness.dark;
    final titleColor = isDark ? Colors.white : const Color(0xFF12120F);
    final subtitleColor = isDark
        ? const Color(0xFF8A8A82)
        : const Color(0xFF6A6A62);
    final timeStr = formatMealMoment(
      _selectedTimestamp,
      locale: Localizations.localeOf(context).toString(),
    );
    final mealTitle = _getDerivedMealTitle(context);
    final tokenUsageText = _tokenUsageLabel(l10n);
    final photoHeight = (MediaQuery.sizeOf(context).height * 0.58)
        .clamp(300.0, 560.0)
        .toDouble();
    final pinnedSummary = RepaintBoundary(
      child: Material(
        color: bg,
        elevation: 3,
        shadowColor: Colors.black.withValues(alpha: 0.16),
        child: SizedBox(
          height: 96,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 5, 20, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  mealTitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                    color: titleColor,
                  ),
                ),
                Row(
                  children: [
                    Flexible(
                      child: InkWell(
                        key: const ValueKey(
                          'ai_review_pinned_timestamp_button',
                        ),
                        borderRadius: BorderRadius.circular(8),
                        onTap: _pickTimestamp,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 1),
                          child: Text(
                            timeStr,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w500,
                              fontSize: 13,
                              color: subtitleColor,
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (tokenUsageText != null)
                      Flexible(
                        child: Text(
                          ' · $tokenUsageText',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w500,
                            fontSize: 13,
                            color: subtitleColor,
                          ),
                        ),
                      ),
                  ],
                ),
                if (!_scanFailed)
                  Skeletonizer(
                    enabled: _isMatching && _validation == null,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          '${_isMatching && _validation == null && _totalKcal == 0 ? 550 : _totalKcal} kcal',
                          style: TextStyle(
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w800,
                            fontSize: 23,
                            color: titleColor,
                          ),
                        ),
                        const Spacer(),
                        _buildMacroPill(
                          'P',
                          '${_isMatching && _validation == null && _totalProtein == 0 ? 35 : _totalProtein.round()}g',
                          const Color(0xFFFF453A),
                        ),
                        const SizedBox(width: 8),
                        _buildMacroPill(
                          'C',
                          '${_isMatching && _validation == null && _totalCarbs == 0 ? 50 : _totalCarbs.round()}g',
                          const Color(0xFF30D158),
                        ),
                        const SizedBox(width: 8),
                        _buildMacroPill(
                          'F',
                          '${_isMatching && _validation == null && _totalFat == 0 ? 15 : _totalFat.round()}g',
                          const Color(0xFFBF5AF2),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirmDiscard() && mounted) {
          if (!context.mounted) return;
          _trackReviewFinished(false);
          Navigator.of(context).pop(false);
        }
      },
      child: Scaffold(
        appBar: GlobalAppBar(
          title: l10n.aiReviewTitle,
          actions: [
            IconButton(
              icon: Icon(
                _isEditing ? LucideIcons.eye : LucideIcons.pencil,
                size: 20,
              ),
              tooltip: _isEditing ? l10n.mealDetailViewMode : l10n.edit,
              onPressed: _isMatching || _scanFailed
                  ? null
                  : () => setState(() => _isEditing = !_isEditing),
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: NotificationListener<ScrollNotification>(
                onNotification: (notification) {
                  if (notification.depth == 0 &&
                      notification.metrics.axis == Axis.vertical &&
                      notification is UserScrollNotification &&
                      notification.direction != ScrollDirection.idle) {
                    _userHasScrolledReview = true;
                  }
                  if (notification.depth == 0 &&
                      notification.metrics.axis == Axis.vertical &&
                      (notification is ScrollUpdateNotification ||
                          notification is ScrollMetricsNotification)) {
                    final maxOffset =
                        (_resolvedReviewPhotoHeight ?? photoHeight) * 1.1;
                    final nextOffset = notification.metrics.pixels
                        .clamp(0.0, maxOffset)
                        .toDouble();
                    if (nextOffset != _mealPhotoScrollOffset.value) {
                      _mealPhotoScrollOffset.value = nextOffset;
                    }
                    if (!_userHasScrolledReview) {
                      _scheduleInitialSummaryPosition();
                    }
                  }
                  return false;
                },
                child: CustomScrollView(
                  controller: _reviewScrollController,
                  slivers: [
                    if (widget.originalImages.isNotEmpty) ...[
                      SliverToBoxAdapter(
                        child: MealPhotoWidget(
                          photoFiles: widget.originalImages,
                          photoFile: widget.originalImages.first,
                          depthImage: _showDepthMap
                              ? (_depthImages[0] ?? _depthImage)
                              : null,
                          depthImages: _showDepthMap ? _depthImages : null,
                          onPageChanged: (idx) {
                            setState(() => _currentPhotoIndex = idx);
                            if (_showDepthMap &&
                                !_depthImages.containsKey(idx) &&
                                _hasDepthMapFor(idx)) {
                              _renderDepthMapFor(idx);
                            }
                          },
                          overlayTrailing: _hasDepthMapFor(_currentPhotoIndex)
                              ? _DepthToggleButton(
                                  active: _showDepthMap,
                                  onTap: _toggleDepthMap,
                                )
                              : null,
                          height: photoHeight,
                          roundedTop: true,
                          roundedAll: true,
                          fadeBottom: true,
                          imageFit: BoxFit.contain,
                          scrollOffset: _mealPhotoScrollOffset,
                          matchSmallestPhotoAspectRatio: true,
                          onHeightChanged: (height) {
                            _resolvedReviewPhotoHeight = height;
                            _scheduleInitialSummaryPosition();
                          },
                        ),
                      ),
                      const SliverToBoxAdapter(
                        child: SizedBox(height: DesignConstants.spacingL),
                      ),
                      SliverPersistentHeader(
                        pinned: true,
                        delegate: _AiReviewSummaryDelegate(pinnedSummary),
                      ),
                    ] else ...[
                      const SliverToBoxAdapter(
                        child: SizedBox(height: DesignConstants.spacingS),
                      ),
                      SliverToBoxAdapter(child: pinnedSummary),
                    ],
                    SliverToBoxAdapter(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (_showDepthMap &&
                              (_depthRenders[_currentPhotoIndex] ??
                                      (_currentPhotoIndex == 0
                                          ? _depthRender
                                          : null)) !=
                                  null &&
                              _hasDepthMapFor(_currentPhotoIndex))
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              child: Align(
                                alignment: Alignment.centerRight,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(8),
                                  onTap: () => setState(
                                    () => _showDepthLegend = !_showDepthLegend,
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                      vertical: 2,
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          'Farbskala',
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w600,
                                            color: subtitleColor,
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        Icon(
                                          _showDepthLegend
                                              ? LucideIcons.chevron_up
                                              : LucideIcons.chevron_down,
                                          size: 15,
                                          color: subtitleColor,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          if (_showDepthMap &&
                              (_depthRenders[_currentPhotoIndex] ??
                                      (_currentPhotoIndex == 0
                                          ? _depthRender
                                          : null)) !=
                                  null &&
                              _showDepthLegend &&
                              _hasDepthMapFor(_currentPhotoIndex))
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              child: DepthLegend(
                                render:
                                    _depthRenders[_currentPhotoIndex] ??
                                    (_currentPhotoIndex == 0
                                        ? _depthRender!
                                        : _depthRenders[_currentPhotoIndex]!),
                              ),
                            ),
                          if (_isMatching && _validation != null)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              child: Text(
                                l10n.aiReviewPreliminaryNutrition,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: subtitleColor,
                                ),
                              ),
                            ),

                          const SizedBox(height: DesignConstants.spacingS),

                          if (_scanFailed)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              child: Text(
                                _scanTimedOut
                                    ? l10n.aiReviewScanTimedOut
                                    : l10n.aiReviewScanFailed,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.error,
                                ),
                              ),
                            ),

                          if (_scanFailed && _scanError != null)
                            TextButton(
                              onPressed: () => _showScanError(_scanError!),
                              child: Text(l10n.retry),
                            ),

                          if (!_scanFailed &&
                              _validation != null &&
                              (!_validation!.passed ||
                                  (_isEditing &&
                                      _validation!.allIssues.any(
                                        (i) =>
                                            i.severity !=
                                            AiValidationSeverity.info,
                                      )))) ...[
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              child: MealReviewValidationSummary(
                                validation: _validation!,
                                itemsCount: _items.length,
                              ),
                            ),
                            const SizedBox(height: DesignConstants.spacingM),
                          ],

                          if (!_scanFailed)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              child: _isEditing
                                  ? Column(
                                      children: [
                                        if (_isMatching)
                                          const Center(
                                            child: Padding(
                                              padding: EdgeInsets.all(
                                                DesignConstants.spacingXL,
                                              ),
                                              child:
                                                  CircularProgressIndicator(),
                                            ),
                                          )
                                        else
                                          ..._items.asMap().entries.map((
                                            entry,
                                          ) {
                                            final index = entry.key;
                                            final item = entry.value;
                                            return MealReviewComparisonCard(
                                              dismissibleKey: ValueKey(
                                                item.hashCode,
                                              ),
                                              name: item.suggestion.name,
                                              estimatedGrams: item
                                                  .suggestion
                                                  .estimatedGrams,
                                              servedGrams:
                                                  item.suggestion.servedGrams,
                                              isFluid: item.suggestion.isFluid,
                                              confidence:
                                                  item.suggestion.confidence,
                                              matchedFood: item.matchedFood,
                                              issues: item.issues,
                                              nutrition: item.nutrition,
                                              onDismissed: () =>
                                                  _removeItem(index),
                                              isAiEstimate:
                                                  widget.directNutritionMode,
                                              showReplace:
                                                  !widget.directNutritionMode,
                                              onTap: widget.directNutritionMode
                                                  ? () => _editDirectNutrition(
                                                      index,
                                                    )
                                                  : item.matchedFood != null
                                                  ? () => _inspectFood(index)
                                                  : () =>
                                                        _replaceWithFood(index),
                                              onReplace: () =>
                                                  _replaceWithFood(index),
                                              onEditQuantity: () =>
                                                  _editQuantity(index),
                                              onQuickAdjustQuantity: (delta) =>
                                                  _adjustQuantityBy(
                                                    index,
                                                    delta,
                                                  ),
                                            );
                                          }),

                                        const SizedBox(height: 8),

                                        // Add item button (compact, centered)
                                        Center(
                                          child: AppButton.secondary(
                                            onPressed: _addManualItem,
                                            label: l10n.aiReviewAddItem,
                                            tooltip: l10n.aiReviewAddItem,
                                            icon: LucideIcons.plus,
                                          ),
                                        ),
                                      ],
                                    )
                                  : Skeletonizer(
                                      enabled:
                                          _isMatching && _validation == null,
                                      child: MealIngredientsSummary(
                                        ingredients: _items.isNotEmpty
                                            ? _items
                                                  .map(
                                                    (
                                                      item,
                                                    ) => MealIngredientSummaryItem(
                                                      name:
                                                          (item.matchedFood !=
                                                                  null
                                                              ? (item.matchedFood!.source ==
                                                                        FoodItemSource
                                                                            .base
                                                                    ? item.matchedFood!.getLocalizedName(
                                                                        context,
                                                                        languageCode:
                                                                            baseFoodLang,
                                                                      )
                                                                    : item.matchedFood!
                                                                          .getLocalizedName(
                                                                            context,
                                                                          ))
                                                              : null) ??
                                                          item.suggestion.name,
                                                      grams: item
                                                          .suggestion
                                                          .estimatedGrams,
                                                      amountLabel:
                                                          item
                                                              .suggestion
                                                              .isFluid
                                                          ? '${item.suggestion.estimatedGrams} ml'
                                                          : null,
                                                      kcal:
                                                          item
                                                                  .nutrition
                                                                  .kcalRounded >
                                                              0
                                                          ? item
                                                                .nutrition
                                                                .kcalRounded
                                                          : _validation ==
                                                                    null &&
                                                                _isMatching
                                                          ? 150
                                                          : 0,
                                                    ),
                                                  )
                                                  .toList(growable: false)
                                            : const [
                                                MealIngredientSummaryItem(
                                                  name: 'Zutat',
                                                  grams: 150,
                                                  kcal: 200,
                                                ),
                                                MealIngredientSummaryItem(
                                                  name: 'Zutat',
                                                  grams: 200,
                                                  kcal: 300,
                                                ),
                                              ],
                                        onEdit: _isMatching
                                            ? () {}
                                            : () => setState(
                                                () => _isEditing = true,
                                              ),
                                        onIngredientTap: _isMatching
                                            ? null
                                            : (index) {
                                                final item = _items[index];
                                                if (item.matchedFood != null) {
                                                  _inspectFood(index);
                                                } else {
                                                  _replaceWithFood(index);
                                                }
                                              },
                                      ),
                                    ),
                            ),

                          if (!_scanFailed && _items.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.aiReviewAdjustPortions,
                                    style: theme.textTheme.titleSmall?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(
                                    height: DesignConstants.spacingS,
                                  ),
                                  LayoutBuilder(
                                    builder: (context, constraints) {
                                      final larger = AppButton.secondary(
                                        label: l10n.aiReviewPortionsLarger,
                                        tooltip: l10n.aiReviewPortionsLarger,
                                        icon: LucideIcons.plus,
                                        size: AppButtonSize.medium,
                                        onPressed:
                                            _isRetrying ||
                                                _isMatching ||
                                                _isSaving ||
                                                _validation == null
                                            ? null
                                            : () => _retryWithFeedback(
                                                portionDirection: 'larger',
                                              ),
                                      );
                                      final smaller = AppButton.secondary(
                                        label: l10n.aiReviewPortionsSmaller,
                                        tooltip: l10n.aiReviewPortionsSmaller,
                                        icon: LucideIcons.minus,
                                        size: AppButtonSize.medium,
                                        onPressed:
                                            _isRetrying ||
                                                _isMatching ||
                                                _isSaving ||
                                                _validation == null
                                            ? null
                                            : () => _retryWithFeedback(
                                                portionDirection: 'smaller',
                                              ),
                                      );
                                      if (constraints.maxWidth < 310 ||
                                          MediaQuery.textScalerOf(context)
                                                  .scale(1) >
                                              1.2) {
                                        return Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          children: [
                                            larger,
                                            const SizedBox(height: 8),
                                            smaller,
                                          ],
                                        );
                                      }
                                      return Row(
                                        children: [
                                          Expanded(child: larger),
                                          const SizedBox(width: 8),
                                          Expanded(child: smaller),
                                        ],
                                      );
                                    },
                                  ),
                                  if (_portionUndoValidation != null) ...[
                                    const SizedBox(height: 8),
                                    AppButton.secondary(
                                      label: l10n.undo,
                                      tooltip: l10n.undo,
                                      icon: LucideIcons.undo_2,
                                      size: AppButtonSize.small,
                                      onPressed:
                                          _isRetrying ||
                                              _isMatching ||
                                              _isSaving
                                          ? null
                                          : () {
                                              setState(() {
                                                _applyValidationResult(
                                                  _portionUndoValidation!,
                                                );
                                                _portionUndoValidation = null;
                                              });
                                            },
                                    ),
                                  ],
                                ],
                              ),
                            ),

                          // Matching diagnostics and retry controls are useful when a
                          // person explicitly edits, but overwhelm the normal result.
                          if (_isEditing)
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(
                                    height: DesignConstants.spacingM,
                                  ),
                                  InkWell(
                                    onTap: () => setState(
                                      () => _showFeedback = !_showFeedback,
                                    ),
                                    child: Row(
                                      children: [
                                        Icon(
                                          _showFeedback
                                              ? LucideIcons.chevron_up
                                              : LucideIcons.chevron_down,
                                          color: theme.colorScheme.primary,
                                        ),
                                        const SizedBox(
                                          width: DesignConstants.spacingS,
                                        ),
                                        Text(
                                          l10n.aiReviewFeedbackSection,
                                          style: theme.textTheme.titleSmall
                                              ?.copyWith(
                                                color:
                                                    theme.colorScheme.primary,
                                              ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  if (_showFeedback) ...[
                                    const SizedBox(
                                      height: DesignConstants.spacingS,
                                    ),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 6,
                                      children: [
                                        _buildFeedbackChip(
                                          theme,
                                          'Separate ingredients',
                                        ),
                                        _buildFeedbackChip(
                                          theme,
                                          'No sauce/dressing',
                                        ),
                                      ],
                                    ),
                                    const SizedBox(
                                      height: DesignConstants.spacingS,
                                    ),
                                    TextField(
                                      controller: _feedbackController,
                                      maxLines: 3,
                                      decoration: InputDecoration(
                                        hintText: l10n.aiReviewFeedbackHint,
                                        border: const OutlineInputBorder(),
                                      ),
                                    ),
                                    const SizedBox(
                                      height: DesignConstants.spacingS,
                                    ),
                                    AppButton.secondary(
                                      onPressed:
                                          _isRetrying ||
                                              _isMatching ||
                                              _scanFailed
                                          ? null
                                          : _retryWithFeedback,
                                      label: l10n.aiReviewRetryButton,
                                      tooltip: l10n.aiReviewRetryButton,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SliverToBoxAdapter(child: SizedBox(height: 80)),
                  ],
                ),
              ),
            ),
            // Fixed bottom bar: meal-type selector + save button
            Container(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 24),
              decoration: BoxDecoration(
                color: theme.scaffoldBackgroundColor,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.1),
                    blurRadius: 8,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  // Changing the diary meal is a logging decision, not an
                  // ingredient-editing decision. Keep it available after the
                  // scan is complete as well as while editing ingredients.
                  Expanded(
                    flex: 2,
                    child: PlatformAdaptiveDropdownFormField<String>(
                      initialValue: _selectedMealType,
                      decoration: InputDecoration(
                        border: const OutlineInputBorder(),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: DesignConstants.spacingS,
                        ),
                        isDense: true,
                      ),
                      items: [
                        DropdownMenuItem(
                          value: 'mealtypeBreakfast',
                          child: Text(
                            l10n.mealtypeBreakfast,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'mealtypeLunch',
                          child: Text(
                            l10n.mealtypeLunch,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'mealtypeDinner',
                          child: Text(
                            l10n.mealtypeDinner,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        DropdownMenuItem(
                          value: 'mealtypeSnack',
                          child: Text(
                            l10n.mealtypeSnack,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                      onChanged: (v) {
                        if (v != null) {
                          if (v != _selectedMealType) _markManualEdit();
                          setState(() => _selectedMealType = v);
                        }
                      },
                    ),
                  ),
                  const SizedBox(width: DesignConstants.spacingM),
                  Expanded(
                    flex: 3,
                    child: SizedBox(
                      height: 48,
                      child: Skeletonizer(
                        enabled: _isMatching,
                        child: AppButton.primary(
                          onPressed:
                              (_items.isNotEmpty &&
                                  !_isSaving &&
                                  !_isMatching &&
                                  !_scanFailed)
                              ? _saveToDiary
                              : null,
                          label: l10n.aiReviewSaveToDiary,
                          tooltip: l10n.aiReviewSaveToDiary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeedbackChip(ThemeData theme, String text) {
    return ActionChip(
      label: Text(text, style: const TextStyle(fontSize: 12)),
      visualDensity: VisualDensity.compact,
      onPressed: () {
        final current = _feedbackController.text.trim();
        if (current.isEmpty) {
          _feedbackController.text = text;
        } else if (!current.contains(text)) {
          _feedbackController.text = '$current, $text';
        }
      },
    );
  }

  /// Opens FoodDetailScreen in read-only mode to inspect the current match.
  void _inspectFood(int index) {
    final item = _items[index];
    if (item.matchedFood == null) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) =>
            FoodDetailScreen(foodItem: item.matchedFood, readOnly: true),
      ),
    );
  }
}

/// Internal wrapper around [AiSuggestedItem] that holds the matched food.
class _ReviewItem {
  AiSuggestedItem suggestion;
  FoodItem? matchedFood;
  Map<String, double?>? nutritionPer100g;
  List<AiValidationIssue> issues;
  AiNutritionTotals nutrition;

  _ReviewItem({
    required this.suggestion,
    this.matchedFood,
    this.nutritionPer100g,
    this.issues = const [],
    this.nutrition = AiNutritionTotals.zero,
  });
}

class _AiReviewSummaryDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;

  const _AiReviewSummaryDelegate(this.child);

  @override
  double get minExtent => 96;

  @override
  double get maxExtent => 96;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) => child;

  @override
  bool shouldRebuild(covariant _AiReviewSummaryDelegate oldDelegate) =>
      child != oldDelegate.child;
}

/// The LiDAR chip over the meal photo.
class _DepthToggleButton extends StatelessWidget {
  final bool active;
  final VoidCallback onTap;

  const _DepthToggleButton({required this.active, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final lime = Theme.of(context).colorScheme.primary;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: active
              ? lime.withValues(alpha: 0.9)
              : Colors.black.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: active ? lime : Colors.white.withValues(alpha: 0.5),
          ),
        ),
        child: Text(
          'LiDAR',
          style: TextStyle(
            fontFamily: 'monospace',
            fontWeight: FontWeight.w700,
            fontSize: 11,
            letterSpacing: 0.8,
            color: active ? const Color(0xFF12120F) : Colors.white,
          ),
        ),
      ),
    );
  }
}
