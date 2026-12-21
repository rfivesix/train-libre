// lib/screens/create_food_screen.dart (Final & De-Materialisiert)

import 'package:material_ui/material_ui.dart';

import '../../../util/decimal_input.dart';
import '../data/sources/product_local_data_source.dart';
import '../../../generated/app_localizations.dart';
import '../domain/models/food_item.dart';
import '../../../services/haptic_feedback_service.dart';
import '../../../util/design_constants.dart';
import '../../../widgets/common/common.dart';
import '../../../widgets/common/global_app_bar.dart';

import 'package:flutter_lucide/flutter_lucide.dart';

import 'dart:async';

import '../../../services/telemetry/telemetry_service.dart';

/// A screen providing a form to create a new custom [FoodItem] or edit an existing one.
///
/// Users can input nutrient values (calories, protein, carbs, fat, etc.)
/// and basic information like name and brand.
class CreateFoodScreen extends StatefulWidget {
  /// Optional existing [FoodItem] to populate the form for editing.
  final FoodItem? foodItemToEdit;
  const CreateFoodScreen({super.key, this.foodItemToEdit});

  @override
  State<CreateFoodScreen> createState() => _CreateFoodScreenState();
}

class _CreateFoodScreenState extends State<CreateFoodScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _brandController = TextEditingController();
  final _caloriesController = TextEditingController();
  final _proteinController = TextEditingController();
  final _carbsController = TextEditingController();
  final _fatController = TextEditingController();
  final _sugarController = TextEditingController();
  final _fiberController = TextEditingController();
  final _saltController = TextEditingController();
  final _caffeineController = TextEditingController();

  bool get _isEditing => widget.foodItemToEdit != null;

  @override
  void initState() {
    super.initState();
    unawaited(
      TelemetryService.instance.trackScreenView(
        screenName: ScreenName.createFood,
      ),
    );
    if (_isEditing) {
      final item = widget.foodItemToEdit!;
      _nameController.text = item.name;
      _brandController.text = item.brand;
      _caloriesController.text = item.calories.toString();
      _proteinController.text = item.protein.toString();
      _carbsController.text = item.carbs.toString();
      _fatController.text = item.fat.toString();
      _sugarController.text = item.sugar?.toString() ?? '';
      _fiberController.text = item.fiber?.toString() ?? '';
      _saltController.text = item.salt?.toString() ?? '';
      _caffeineController.text =
          (item.caffeineMgPer100g ?? item.caffeineMgPer100ml)?.toString() ?? '';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _brandController.dispose();
    _caloriesController.dispose();
    _proteinController.dispose();
    _carbsController.dispose();
    _fatController.dispose();
    _sugarController.dispose();
    _fiberController.dispose();
    _saltController.dispose();
    _caffeineController.dispose();
    super.dispose();
  }

  void _calculateCaloriesFromMacros() {
    HapticFeedbackService.instance.selectionFeedback();
    final protein = parseDecimalInput(_proteinController.text) ?? 0.0;
    final carbs = parseDecimalInput(_carbsController.text) ?? 0.0;
    final fat = parseDecimalInput(_fatController.text) ?? 0.0;
    final calories = (protein * 4) + (carbs * 4) + (fat * 9);
    _caloriesController.text = calories.round().toString();
  }

  Future<void> _saveFoodItem() async {
    if (_formKey.currentState?.validate() ?? false) {
      final l10n = AppLocalizations.of(context)!;
      final isLiquidOrFluid =
          widget.foodItemToEdit?.isLiquid == true ||
          widget.foodItemToEdit?.isFluid == true;
      final caffeineVal = parseDecimalInput(_caffeineController.text);

      final original = widget.foodItemToEdit;
      // Some catalog reads fill missing translations with the original name.
      // Keep genuine translations while updating those fallback names.
      String updatedName(String? value) =>
          original != null && value == original.name
          ? _nameController.text
          : value ?? '';
      final foodData = FoodItem(
        id: original?.id,
        nameDe: updatedName(original?.nameDe),
        nameEn: updatedName(original?.nameEn),
        nameFr: updatedName(original?.nameFr),
        nameIt: updatedName(original?.nameIt),
        nameJa: updatedName(original?.nameJa),
        category: original?.category,
        productQuantity: original?.productQuantity,
        productQuantityUnit: original?.productQuantityUnit,
        ingredientsText: original?.ingredientsText,
        ingredientsAnalysisTags: original?.ingredientsAnalysisTags,
        additivesTags: original?.additivesTags,
        nameEs: updatedName(original?.nameEs),
        nameNl: updatedName(original?.nameNl),
        nameSv: updatedName(original?.nameSv),
        barcode: _isEditing
            ? widget.foodItemToEdit!.barcode
            : "user_created_${DateTime.now().millisecondsSinceEpoch}",
        name: _nameController.text,
        brand: _brandController.text,
        calories: parseDecimalInput(_caloriesController.text)?.round() ?? 0,
        protein: parseDecimalInput(_proteinController.text) ?? 0.0,
        carbs: parseDecimalInput(_carbsController.text) ?? 0.0,
        fat: parseDecimalInput(_fatController.text) ?? 0.0,
        sugar: parseDecimalInput(_sugarController.text),
        fiber: parseDecimalInput(_fiberController.text),
        salt: parseDecimalInput(_saltController.text),
        caffeineMgPer100g: isLiquidOrFluid ? null : caffeineVal,
        caffeineMgPer100ml: isLiquidOrFluid ? caffeineVal : null,
        isLiquid: widget.foodItemToEdit?.isLiquid,
        isFluid: widget.foodItemToEdit?.isFluid ?? false,
        source: FoodItemSource.user,
      );

      if (_isEditing) {
        await ProductLocalDataSource.instance.updateProduct(foodData);
      } else {
        await ProductLocalDataSource.instance.insertProduct(foodData);
        unawaited(
          TelemetryService.instance.trackFeatureUsed(
            featureKey: FeatureKey.customFoodCreated,
          ),
        );
      }

      if (mounted) {
        HapticFeedbackService.instance.confirmationFeedback();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.snackbarSaveSuccess(foodData.name))),
        );
        Navigator.of(context).pop(foodData);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final double topPadding =
        MediaQuery.of(context).padding.top + kToolbarHeight;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      extendBodyBehindAppBar: true,
      // FIX: Added an AppBar containing the title and save button.
      appBar: GlobalAppBar(
        title: l10n.createFoodScreenTitle,
        actions: [
          TextButton(
            onPressed: _saveFoodItem,
            // Ensure the text uses the primary color here.
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.primary,
            ),

            child: Text(
              l10n.buttonSave,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: DesignConstants.cardPadding.copyWith(
          top: DesignConstants.cardPadding.top + topPadding,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // FIX: Removed the old header from the body.

              // Form fields (unchanged)
              _buildFoodInputField(
                controller: _nameController,
                label: l10n.formFieldName,
                isRequired: true,
                isNumeric: false, // Fix
              ),
              _buildFoodInputField(
                controller: _brandController,
                label: l10n.formFieldBrand,
                isNumeric: false, // Fix
              ),

              const SizedBox(height: DesignConstants.spacingXL),
              AppSectionHeader(title: l10n.formSectionMainNutrients),
              const SizedBox(height: DesignConstants.spacingL),
              _buildFoodInputField(
                controller: _caloriesController,
                label: l10n.formFieldCalories,
                isNumeric: true, // Fix
                suffixIcon: IconButton(
                  tooltip: l10n.adaptiveRecommendationRecalculateNowAction,
                  icon: const Icon(LucideIcons.refresh_cw, size: 20),
                  onPressed: _calculateCaloriesFromMacros,
                ),
              ),
              _buildFoodInputField(
                controller: _proteinController,
                label: l10n.formFieldProtein,
                isNumeric: true, // Fix
              ),
              _buildFoodInputField(
                controller: _carbsController,
                label: l10n.formFieldCarbs,
                isNumeric: true, // Fix
              ),
              _buildFoodInputField(
                controller: _fatController,
                label: l10n.formFieldFat,
                isNumeric: true, // Fix
              ),

              const SizedBox(height: DesignConstants.spacingXL),
              AppSectionHeader(title: l10n.formSectionOptionalNutrients),
              const SizedBox(height: DesignConstants.spacingL),
              _buildFoodInputField(
                controller: _sugarController,
                label: l10n.formFieldSugar,
                isNumeric: true, // Fix
              ),
              _buildFoodInputField(
                controller: _fiberController,
                label: l10n.formFieldFiber,
                isNumeric: true, // Fix
              ),
              _buildFoodInputField(
                controller: _saltController,
                label: l10n.formFieldSalt,
                isNumeric: true, // Fix
              ),
              _buildFoodInputField(
                controller: _caffeineController,
                label: '${l10n.caffeine} (mg)',
                isNumeric: true,
              ),

              const SizedBox(height: DesignConstants.spacingXXL),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFoodInputField({
    required TextEditingController controller,
    required String label,
    bool isRequired = false,
    bool isNumeric = false, // FIX: New parameter
    Widget? suffixIcon,
  }) {
    final l10n = AppLocalizations.of(context)!;
    return Padding(
      padding: const EdgeInsets.only(bottom: DesignConstants.spacingM),
      child: TextFormField(
        controller: controller,
        decoration: InputDecoration(labelText: label, suffixIcon: suffixIcon),
        // FIX: Keyboard type is now controlled.
        keyboardType: isNumeric
            ? const TextInputType.numberWithOptions(decimal: true)
            : TextInputType.text,
        validator: (value) {
          if (isRequired && (value == null || value.isEmpty)) {
            return l10n.validatorPleaseEnterName;
          }
          // FIX: Validation only for numeric fields.
          if (isNumeric &&
              value != null &&
              value.isNotEmpty &&
              parseDecimalInput(value) == null) {
            return l10n.validatorPleaseEnterNumber;
          }
          return null;
        },
      ),
    );
  }
}
