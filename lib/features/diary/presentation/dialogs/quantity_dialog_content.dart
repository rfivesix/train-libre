// lib/features/diary/presentation/dialogs/quantity_dialog_content.dart

import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../../../generated/app_localizations.dart';
import '../../domain/models/food_item.dart';
import '../../../../util/design_constants.dart';
import '../../../../widgets/common/common.dart';

import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../../core/infrastructure/caffeine_catalog_resolver.dart';
import '../meal_editor_screen.dart';
import '../../../../theme/app_colors.dart';
import '../widgets/nutrition_metric_grid.dart';
import 'amount_selector_widgets.dart';

/// A dialog content widget for logging food and liquid quantities.
///
/// Provides fields for quantity (grams or milliliters), meal type,
/// and optional nutrient overrides for liquids.
class QuantityDialogContent extends StatefulWidget {
  final FoodItem item;
  final Widget Function(QuantityDialogContentState state, int? kcal)? actions;
  final int? initialQuantity;
  final DateTime? initialTimestamp;
  final String? initialMealType;
  final bool? initialIsLiquid;
  final double? initialSugar;
  final double? initialCaffeine;

  const QuantityDialogContent({
    super.key,
    required this.item,
    this.actions,
    this.initialQuantity,
    this.initialTimestamp,
    this.initialMealType,
    this.initialIsLiquid,
    this.initialSugar,
    this.initialCaffeine,
  });

  @override
  QuantityDialogContentState createState() => QuantityDialogContentState();
}

class QuantityDialogContentState extends State<QuantityDialogContent> {
  late final TextEditingController _quantityController;
  late final TextEditingController _caffeineController;
  late final TextEditingController _sugarController;
  late DateTime _selectedDateTime;
  final List<String> _mealTypes = [
    "mealtypeBreakfast",
    "mealtypeLunch",
    "mealtypeDinner",
    "mealtypeSnack",
  ];
  late String _selectedMealType;
  late bool _isLiquid;

  // Public Getters
  String get quantityText => _quantityController.text;
  String get caffeineText => _caffeineController.text;
  String get sugarText => _sugarController.text;
  DateTime get selectedDateTime => _selectedDateTime;
  String get selectedMealType => _selectedMealType;
  bool get isLiquid => _isLiquid;

  @override
  void initState() {
    super.initState();
    _quantityController = TextEditingController(
      text:
          widget.initialQuantity?.toString() ??
          widget.item.productQuantity?.round().toString() ??
          '100',
    );
    _sugarController = TextEditingController(
      text:
          widget.initialSugar?.toStringAsFixed(1).replaceAll('.0', '') ??
          widget.item.sugar?.toStringAsFixed(1).replaceAll('.0', '') ??
          '',
    );
    final defaultCaffeine =
        widget.item.effectiveCaffeinePer100ml ??
        widget.item.effectiveCaffeinePer100g ??
        CaffeineCatalogResolver.lookupCaffeine(
          widget.item.barcode,
          widget.item.nameDe.isNotEmpty ? widget.item.nameDe : widget.item.name,
        );
    final String caffeineText;
    if (widget.initialCaffeine != null) {
      caffeineText = widget.initialCaffeine!
          .toStringAsFixed(1)
          .replaceAll('.0', '');
    } else if (defaultCaffeine != null && defaultCaffeine > 0) {
      caffeineText = defaultCaffeine.toStringAsFixed(1).replaceAll('.0', '');
    } else {
      caffeineText = '';
    }
    _caffeineController = TextEditingController(text: caffeineText);
    _selectedDateTime = widget.initialTimestamp ?? DateTime.now();
    _selectedMealType =
        widget.initialMealType ??
        MealTypeTimeExtension.fromDateTime(_selectedDateTime).toMealTypeKey;
    _isLiquid =
        widget.initialIsLiquid ??
        (widget.item.isFluidOrLiquid ||
            (defaultCaffeine != null &&
                defaultCaffeine > 0 &&
                widget.item.category == 'beverages'));
  }

  @override
  void dispose() {
    _quantityController.dispose();
    _caffeineController.dispose();
    _sugarController.dispose();
    super.dispose();
  }

  void _setQuantity(int value) {
    _quantityController.text = '$value';
    FocusManager.instance.primaryFocus?.unfocus();
  }

  Future<void> _selectDate() async {
    final locale = Localizations.localeOf(context);
    final DateTime? picked = await showAdaptiveDatePicker(
      context: context,
      initialDate: _selectedDateTime,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      locale: locale,
    );
    if (picked != null && picked != _selectedDateTime) {
      setState(() {
        _selectedDateTime = DateTime(
          picked.year,
          picked.month,
          picked.day,
          _selectedDateTime.hour,
          _selectedDateTime.minute,
        );
      });
    }
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showAdaptiveTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDateTime),
    );
    if (picked != null) {
      setState(() {
        _selectedDateTime = DateTime(
          _selectedDateTime.year,
          _selectedDateTime.month,
          _selectedDateTime.day,
          picked.hour,
          picked.minute,
        );
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final formattedDate = DateFormat.yMd(locale).format(_selectedDateTime);
    final formattedTime = DateFormat.Hm(locale).format(_selectedDateTime);
    final unit = _isLiquid ? l10n.unit_milliliters : l10n.unit_grams;

    String getLocalizedMealName(String key) {
      switch (key) {
        case "mealtypeBreakfast":
          return l10n.mealtypeBreakfast;
        case "mealtypeLunch":
          return l10n.mealtypeLunch;
        case "mealtypeDinner":
          return l10n.mealtypeDinner;
        case "mealtypeSnack":
          return l10n.mealtypeSnack;
        default:
          return l10n.mealtypeSnack;
      }
    }

    final quantity = int.tryParse(quantityText);
    final factor = quantity != null && quantity > 0 ? quantity / 100 : null;
    final item = widget.item;
    final colors = Theme.of(context).extension<MacroColors>();
    final energy = factor == null ? null : item.calories * factor;
    final pack = item.productQuantity?.round();
    final sizes = _isLiquid
        ? (<int>{if (pack != null && pack > 0) pack, 250, 330, 500}.toList()
            ..sort())
        : (<int>{
            if (pack != null && pack > 0 && pack <= 1000) pack,
            50,
            100,
            150,
            200,
            250,
          }.toList()..sort());
    final step = _isLiquid ? 50 : 10;
    final current = quantity ?? 0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AmountPresetChips(
          options: [
            for (final size in sizes) (value: size, label: '$size $unit'),
          ],
          selectedValue: quantity,
          onSelected: (size) => setState(() => _setQuantity(size)),
        ),
        const SizedBox(height: DesignConstants.spacingS),
        AmountStepperField(
          controller: _quantityController,
          labelText: _isLiquid
              ? '${l10n.amount_in_milliliters} ($unit)'
              : l10n.amount_in_grams,
          keyboardType: TextInputType.number,
          onChanged: (_) => setState(() {}),
          decrementTooltip: '− $step $unit',
          incrementTooltip: '+ $step $unit',
          onDecrement: current > step
              ? () => setState(() => _setQuantity(current - step))
              : null,
          onIncrement: current < 5000
              ? () => setState(
                  () => _setQuantity((current + step).clamp(1, 5000)),
                )
              : null,
        ),
        const SizedBox(height: DesignConstants.spacingS),
        NutritionMetricGrid(
          metrics: [
            NutritionMetric(
              l10n.calories,
              energy,
              null,
              l10n.unit_kcal,
              colors?.calories ?? Colors.orange,
              decimals: 0,
            ),
            NutritionMetric(
              l10n.protein,
              factor == null ? null : item.protein * factor,
              null,
              l10n.unit_grams,
              colors?.protein ?? Colors.red,
            ),
            NutritionMetric(
              l10n.carbs,
              factor == null ? null : item.carbs * factor,
              null,
              l10n.unit_grams,
              colors?.carbs ?? Colors.green,
            ),
            NutritionMetric(
              l10n.fat,
              factor == null ? null : item.fat * factor,
              null,
              l10n.unit_grams,
              colors?.fat ?? Colors.purple,
            ),
          ],
        ),
        const SizedBox(height: DesignConstants.spacingL),
        PlatformAdaptiveDropdownFormField<String>(
          initialValue: _selectedMealType,
          decoration: InputDecoration(labelText: l10n.meal_label),
          items: _mealTypes.map((String key) {
            return DropdownMenuItem<String>(
              value: key,
              child: Text(getLocalizedMealName(key)),
            );
          }).toList(),
          onChanged: (String? newValue) {
            if (newValue != null) setState(() => _selectedMealType = newValue);
          },
        ),
        const SizedBox(height: DesignConstants.spacingL),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextButton.icon(
              icon: const Icon(LucideIcons.calendar, size: 20),
              label: Text(formattedDate, style: const TextStyle(fontSize: 16)),
              onPressed: _selectDate,
            ),
            TextButton.icon(
              icon: const Icon(LucideIcons.clock, size: 20),
              label: Text(formattedTime, style: const TextStyle(fontSize: 16)),
              onPressed: _selectTime,
            ),
          ],
        ),
        const Divider(height: 12),
        PlatformAdaptiveSwitchListTile(
          title: Text(l10n.add_to_water_intake),
          value: _isLiquid,
          onChanged: (bool value) => setState(() => _isLiquid = value),
          contentPadding: EdgeInsets.zero,
        ),
        if (_isLiquid) ...[
          const SizedBox(height: DesignConstants.spacingS),
          TextFormField(
            controller: _sugarController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: l10n.sugarPer100mlLabel,
              suffixText: l10n.unit_grams,
            ),
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: DesignConstants.spacingL),
          TextFormField(
            controller: _caffeineController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: l10n.caffeinePrompt,
              suffixText: l10n.caffeineUnit,
            ),
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) =>
                FocusManager.instance.primaryFocus?.unfocus(),
          ),
        ],
        if (widget.actions != null) ...[
          const SizedBox(height: DesignConstants.spacingM),
          widget.actions!(this, energy?.round()),
        ],
      ],
    );
  }
}
