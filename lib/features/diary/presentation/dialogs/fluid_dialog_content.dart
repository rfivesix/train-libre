import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../generated/app_localizations.dart';
import '../../../../services/base_food_language_service.dart';
import '../../../../services/haptic_feedback_service.dart';
import '../../../../services/theme_service.dart';
import '../../../../services/unit_service.dart';
import '../../../../theme/app_colors.dart';
import '../../../../util/design_constants.dart';
import '../../../../widgets/common/app_button.dart';
import '../../../../widgets/common/common.dart';
import '../../../app/presentation/widgets/glass_bottom_menu.dart';
import '../../data/sources/product_local_data_source.dart';
import '../../domain/drink_preset.dart';
import '../../domain/models/fluid_entry.dart';
import '../../domain/models/food_item.dart';
import '../widgets/nutrition_metric_grid.dart';
import 'amount_selector_widgets.dart';
import 'drink_log_flow.dart';

Future<bool> showDrinkMenu(
  BuildContext context, {
  required DateTime timestamp,
  FluidEntry? editing,
}) async {
  final ids = DrinkPreset.values
      .map((p) => p.barcode)
      .whereType<String>()
      .toList();
  final foods = await ProductLocalDataSource.instance.getProductsByBarcodes(
    ids,
  );
  if (!context.mounted) return false;
  final l10n = AppLocalizations.of(context)!;
  final catalog = {
    for (final item in foods)
      if (item.source == FoodItemSource.base && item.isFluidOrLiquid)
        item.barcode: item,
  };
  return await showGlassBottomMenu<bool>(
        context: context,
        title: editing == null ? l10n.add_liquid_title : l10n.drinkEdit,
        contentBuilder: (_, _) => FluidDialogContent(
          timestamp: timestamp,
          editing: editing,
          catalog: catalog,
        ),
      ) ??
      false;
}

extension on DrinkPreset {
  String label(AppLocalizations l) => switch (this) {
    DrinkPreset.water => l.water,
    DrinkPreset.sparkling => l.drinkSparkling,
    DrinkPreset.tea => l.drinkTea,
    DrinkPreset.coffee => l.drinkCoffee,
    DrinkPreset.soda => l.drinkSoda,
    DrinkPreset.zero => l.drinkZero,
    DrinkPreset.juice => l.drinkJuice,
    DrinkPreset.energy => l.drinkEnergy,
    DrinkPreset.beer => l.drinkBeer,
    DrinkPreset.wine => l.drinkWine,
    DrinkPreset.spirits => l.drinkSpirits,
    DrinkPreset.custom => l.drinkCustom,
  };

  (IconData, Color) get symbol => switch (this) {
    DrinkPreset.water => (LucideIcons.glass_water, Colors.blue),
    DrinkPreset.sparkling => (LucideIcons.bubbles, Colors.teal),
    DrinkPreset.tea => (LucideIcons.leaf, Colors.green),
    DrinkPreset.coffee => (LucideIcons.coffee, const Color(0xffbf865b)),
    DrinkPreset.soda => (LucideIcons.cup_soda, Colors.red),
    DrinkPreset.zero => (LucideIcons.circle_dashed, Colors.blueGrey),
    DrinkPreset.juice => (LucideIcons.citrus, Colors.orange),
    DrinkPreset.energy => (LucideIcons.zap, Colors.amber),
    DrinkPreset.beer => (LucideIcons.beer, Colors.orange),
    DrinkPreset.wine => (LucideIcons.wine, Colors.pink),
    DrinkPreset.spirits => (LucideIcons.martini, Colors.purple),
    DrinkPreset.custom => (LucideIcons.pencil, Colors.indigo),
  };
}

class FluidDialogContent extends StatefulWidget {
  const FluidDialogContent({
    super.key,
    required this.timestamp,
    this.catalog = const {},
    this.editing,
  });

  final DateTime timestamp;
  final Map<String, FoodItem> catalog;
  final FluidEntry? editing;

  @override
  State<FluidDialogContent> createState() => _FluidDialogContentState();
}

class _FluidDialogContentState extends State<FluidDialogContent> {
  late final _name = TextEditingController(text: widget.editing?.name);
  late final _sugar = TextEditingController(
    text: widget.editing?.sugarPer100ml?.toString(),
  );
  late final _caffeine = TextEditingController(
    text:
        widget.editing?.caffeinePer100ml != null &&
            widget.editing!.caffeinePer100ml! > 0
        ? widget.editing!.caffeinePer100ml!.toString().replaceFirst(
            RegExp(r'\.0$'),
            '',
          )
        : '',
  );
  final _quantity = TextEditingController();
  late DateTime _selectedDateTime = widget.timestamp;
  late DrinkPreset _preset;
  late int? _ml = widget.editing?.quantityInMl ?? 250;
  UnitSystem? _units;
  bool _busy = false;
  bool _failed = false;
  bool _preserveOriginal = true;

  bool get _custom => _preset == DrinkPreset.custom;
  FoodItem? get _product => widget.editing != null && _preserveOriginal
      ? null
      : widget.catalog[_preset.barcode];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final units = context.watch<UnitService>();
    if (_units == null) {
      final original = widget.editing;
      final l = AppLocalizations.of(context)!;
      _preset = original == null
          ? DrinkPreset.water
          : DrinkPreset.values
                    .where(
                      (p) => p.label(l) == original.name && p.matches(original),
                    )
                    .firstOrNull ??
                DrinkPreset.custom;
    }
    if (_units != units.unitSystem) {
      _units = units.unitSystem;
      if (_ml != null) _quantity.text = _amount(_ml!);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _quantity.dispose();
    _sugar.dispose();
    _caffeine.dispose();
    super.dispose();
  }

  String _amount(int ml) => _units == UnitSystem.metric
      ? '$ml'
      : UnitService.mlToFluidOunces(ml.toDouble())
            .toStringAsFixed(2)
            .replaceFirst(RegExp(r'\.?0+$'), '');

  void _setMl(int ml) {
    _ml = ml;
    _quantity.text = _amount(ml);
    FocusManager.instance.primaryFocus?.unfocus();
  }

  void _choose(DrinkPreset preset) {
    if (preset == _preset) return;
    setState(() {
      _preset = preset;
      _preserveOriginal = false;
      if (!_custom && _preset != DrinkPreset.zero) {
        _caffeine.clear();
      }
      _setMl(_custom ? _ml ?? 250 : preset.initialMl(_ml));
    });
  }

  double? _number(String text) {
    final value = double.tryParse(text.trim().replaceAll(',', '.'));
    return value != null && value.isFinite && value >= 0 ? value : null;
  }

  void _readQuantity(String text) {
    final amount = _number(text);
    final ml = amount == null
        ? null
        : context.read<UnitService>().convertToMetric(
            amount,
            UnitDimension.liquid,
          );
    setState(
      () => _ml = ml != null && ml <= 5000.5 && ml >= 0.5 ? ml.round() : null,
    );
  }

  FluidEntry? _draft(AppLocalizations l) {
    final ml = _ml;
    if (ml == null || ml <= 0 || ml > 5000) return null;
    final original = widget.editing;
    final values = _preset.nutrition(_product);
    final hasCaffeineField = _custom || _preset == DrinkPreset.zero;
    final sugar = _custom ? _number(_sugar.text) : values.sugar;
    final parsedCaffeine = hasCaffeineField
        ? _number(_caffeine.text)
        : values.caffeine;
    final name = _custom ? _name.text.trim() : _preset.label(l);
    if (_custom &&
        (name.isEmpty ||
            (_sugar.text.trim().isNotEmpty &&
                (sugar == null || sugar > 100)))) {
      return null;
    }
    if (hasCaffeineField &&
        _caffeine.text.trim().isNotEmpty &&
        (parsedCaffeine == null || parsedCaffeine > 100000)) {
      return null;
    }
    final caffeine = _preset == DrinkPreset.zero
        ? (parsedCaffeine ?? values.caffeine)
        : parsedCaffeine;
    final keepCustomNutrition =
        original != null && _custom && original.sugarPer100ml == sugar;
    final kcal = !_custom
        ? (values.kcal * ml / 100).round()
        : keepCustomNutrition && original.kcal != null
        ? (original.kcal! * ml / original.quantityInMl).round()
        : sugar == null
        ? null
        : (sugar * ml / 100 * 4).round();
    return FluidEntry(
      id: original?.id,
      timestamp: _selectedDateTime,
      name: name,
      quantityInMl: ml,
      kcal: kcal,
      sugarPer100ml: sugar,
      carbsPer100ml: !_custom
          ? values.carbs
          : keepCustomNutrition
          ? original.carbsPer100ml
          : sugar,
      caffeinePer100ml: caffeine,
    );
  }

  Future<void> _submit(FluidEntry entry) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _failed = false;
    });
    try {
      await saveDrink(entry, product: _product);
      HapticFeedbackService.instance.confirmationFeedback();
      if (mounted && ModalRoute.of(context)?.isCurrent == true) {
        Navigator.of(context).pop(true);
      }
    } catch (error) {
      if (mounted) setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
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
    if (mounted && picked != null && picked != _selectedDateTime) {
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
    if (mounted && picked != null) {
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
    final l = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final unit = context.watch<UnitService>().suffixFor(UnitDimension.liquid);
    final entry = _draft(l);
    final ml = _ml ?? 0;
    final step = _units == UnitSystem.imperial
        ? UnitService.fluidOuncesToMl(1).round()
        : _preset.stepMl;
    final invalid = ml <= 0 || ml > 5000;
    final label = widget.editing != null
        ? l.save
        : invalid
        ? l.add_button
        : l.drinkLogAmount('${_amount(ml)} $unit');

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _DrinkGrid(selected: _preset, onSelect: _choose),
        const SizedBox(height: DesignConstants.spacingM),
        if (_custom) ...[
          TextField(
            controller: _name,
            decoration: InputDecoration(labelText: l.fluidNameLabel),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: DesignConstants.spacingS),
        ],
        AmountPresetChips(
          options: [
            for (final size in _preset.sizes)
              (value: size, label: '${_amount(size)} $unit'),
          ],
          selectedValue: _ml,
          onSelected: (size) => setState(() => _setMl(size)),
        ),
        const SizedBox(height: DesignConstants.spacingS),
        AmountStepperField(
          controller: _quantity,
          unit: unit,
          onChanged: _readQuantity,
          decrementTooltip:
              '− ${_units == UnitSystem.imperial ? 1 : step} $unit',
          incrementTooltip:
              '+ ${_units == UnitSystem.imperial ? 1 : step} $unit',
          onDecrement: ml > step
              ? () => setState(() => _setMl(ml - step))
              : null,
          onIncrement: ml < 5000
              ? () => setState(() => _setMl((ml + step).clamp(1, 5000)))
              : null,
          errorText: invalid
              ? l.drinkInvalidVolume('${_amount(5000)} $unit')
              : null,
        ),
        if (_custom) ...[
          const SizedBox(height: DesignConstants.spacingM),
          TextField(
            controller: _sugar,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: l.sugarPer100mlLabel),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: DesignConstants.spacingM),
          TextField(
            controller: _caffeine,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: l.caffeinePrompt,
              suffixText: l.caffeineUnit,
            ),
            onChanged: (_) => setState(() {}),
          ),
        ] else if (_preset == DrinkPreset.zero) ...[
          const SizedBox(height: DesignConstants.spacingM),
          TextField(
            controller: _caffeine,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: l.caffeinePrompt,
              suffixText: l.caffeineUnit,
            ),
            onChanged: (_) => setState(() {}),
          ),
        ],
        if (entry != null &&
            _preset != DrinkPreset.water &&
            _preset != DrinkPreset.sparkling) ...[
          const SizedBox(height: DesignConstants.spacingM),
          _DrinkPreview(
            entry: entry,
            alcohol: _preset.alcohol,
            product: _product,
          ),
        ],
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextButton.icon(
              icon: const Icon(LucideIcons.calendar, size: 18),
              label: Text(DateFormat.yMd(locale).format(_selectedDateTime)),
              onPressed: _selectDate,
            ),
            TextButton.icon(
              icon: const Icon(LucideIcons.clock, size: 18),
              label: Text(
                TimeOfDay.fromDateTime(_selectedDateTime).format(context),
              ),
              onPressed: _selectTime,
            ),
          ],
        ),
        if (_failed)
          Text(
            l.error,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        AppButton.primary(
          icon: _preset.symbol.$1,
          label: label,
          tooltip: label,
          isLoading: _busy,
          onPressed: entry == null || _busy ? null : () => _submit(entry),
        ),
        const SizedBox(height: DesignConstants.spacingS),
      ],
    );
  }
}

class _DrinkGrid extends StatelessWidget {
  const _DrinkGrid({required this.selected, required this.onSelect});
  final DrinkPreset selected;
  final ValueChanged<DrinkPreset> onSelect;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final scale = MediaQuery.textScalerOf(context).scale(12) / 12;
    const gap = DesignConstants.spacingXS;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth / scale;
        final columns = width >= 304
            ? 4
            : width >= 220
            ? 3
            : 2;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final kind in DrinkPreset.values)
              SizedBox(
                width: (constraints.maxWidth - gap * (columns - 1)) / columns,
                child: Semantics(
                  selected: selected == kind,
                  button: true,
                  child: Material(
                    color: selected == kind
                        ? colors.primary.withValues(alpha: 0.18)
                        : colors.onSurface.withValues(alpha: 0.06),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        DesignConstants.borderRadiusM,
                      ),
                      side: selected == kind
                          ? BorderSide(color: colors.primary)
                          : BorderSide.none,
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: InkWell(
                      onTap: () => onSelect(kind),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 9,
                          horizontal: 3,
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              kind.symbol.$1,
                              size: 22,
                              color: selected == kind
                                  ? colors.primary
                                  : Color.lerp(
                                      kind.symbol.$2,
                                      colors.onSurface,
                                      0.22,
                                    ),
                            ),
                            const SizedBox(height: gap),
                            Text(
                              kind.label(l),
                              textAlign: TextAlign.center,
                              style: theme.textTheme.labelMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _DrinkPreview extends StatelessWidget {
  const _DrinkPreview({
    required this.entry,
    required this.alcohol,
    required this.product,
  });
  final FluidEntry entry;
  final double alcohol;
  final FoodItem? product;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colors = theme.extension<MacroColors>();
    final factor = entry.quantityInMl / 100;
    final sugarGrams = (entry.sugarPer100ml ?? 0) * factor;
    final caffeineMg = (entry.caffeinePer100ml ?? 0) * factor;
    final alcoholGrams = alcohol * factor;
    final metrics = <NutritionMetric>[
      NutritionMetric(
        l.calories,
        (entry.kcal ?? 0).toDouble(),
        null,
        l.unit_kcal,
        colors?.calories ?? Colors.orange,
        decimals: 0,
      ),
      if (sugarGrams > 0 || (alcoholGrams <= 0 && caffeineMg <= 0))
        NutritionMetric(
          l.sugar,
          sugarGrams,
          null,
          l.unit_grams,
          colors?.sugar ?? Colors.pink.shade200,
        ),
      if (alcoholGrams > 0)
        NutritionMetric(
          l.drinkAlcohol,
          alcoholGrams,
          null,
          l.unit_grams,
          colors?.fat ?? Colors.purple.shade300,
        )
      else if (caffeineMg > 0)
        NutritionMetric(
          l.caffeine,
          caffeineMg,
          null,
          'mg',
          colors?.caffeine ?? Colors.brown,
          decimals: 0,
        ),
    ];
    return Column(
      children: [
        NutritionMetricGrid(metrics: metrics),
        if (product != null) ...[
          const SizedBox(height: DesignConstants.spacingXS),
          Text(
            'BLS · ${_localizedProductName(context, product!)}',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }

  String _localizedProductName(BuildContext context, FoodItem item) {
    ThemeService? themeService;
    try {
      themeService = Provider.of<ThemeService>(context, listen: false);
    } catch (_) {}
    final languageCode = BaseFoodLanguageService.resolveLanguageCode(
      choice: themeService?.baseFoodLanguage ?? BaseFoodLanguage.auto,
      context: context,
    );
    return item.getLocalizedName(context, languageCode: languageCode);
  }
}
