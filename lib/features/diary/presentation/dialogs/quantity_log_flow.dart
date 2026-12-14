// lib/features/diary/presentation/dialogs/quantity_log_flow.dart

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../data/database_helper.dart';
import '../../../../generated/app_localizations.dart';
import '../../../../services/base_food_language_service.dart';
import '../../../../services/haptic_feedback_service.dart';
import '../../../../services/theme_service.dart';
import '../../../../services/telemetry/telemetry_service.dart';
import '../../data/sources/product_local_data_source.dart';
import '../../../../util/date_util.dart';
import '../../../../util/design_constants.dart';
import '../../../../widgets/common/app_button.dart';
import '../../../app/presentation/widgets/glass_bottom_menu.dart';
import '../../domain/models/fluid_entry.dart';
import '../../domain/models/food_entry.dart';
import '../../domain/models/food_item.dart';
import '../../../supplements/domain/models/supplement.dart';
import '../../../supplements/domain/models/supplement_log.dart';
import 'quantity_dialog_content.dart';

/// What the quantity sheet hands back once the user confirms.
typedef QuantitySelection = ({
  int quantity,
  DateTime timestamp,
  String mealType,
  bool isLiquid,
  double? sugarPer100ml,
  double? caffeinePer100ml,
});

/// Asks for amount, meal type and time for [item].
///
/// Lives here rather than on a screen because more than one entry point needs
/// the same sheet — the diary, the add-food flow and the barcode a live capture
/// session picked up all end in the exact same question.
Future<QuantitySelection?> showQuantityMenu(
  BuildContext context,
  FoodItem item, {
  DateTime? initialDate,
  String? initialMealType,
  int? initialQuantity,
  bool? initialIsLiquid,
  double? initialSugar,
  double? initialCaffeine,
  bool editing = false,
  bool preserveTimestamp = false,
}) async {
  final portion =
      initialQuantity ??
      await ProductLocalDataSource.instance.lastPortion(item.barcode);
  if (!context.mounted) return null;
  final l10n = AppLocalizations.of(context)!;
  final action = editing ? l10n.save : l10n.add_button;
  final time = (editing || preserveTimestamp)
      ? initialDate
      : (initialDate ?? DateTime.now()).withCurrentTime;
  return showGlassBottomMenu<QuantitySelection>(
    context: context,
    title: _foodName(context, item),
    contentBuilder: (ctx, _) => QuantityDialogContent(
      item: item,
      initialTimestamp: time,
      initialQuantity: portion,
      initialMealType: initialMealType,
      initialIsLiquid: initialIsLiquid,
      initialSugar: initialSugar,
      initialCaffeine: initialCaffeine,
      actions: (state, kcal) {
        final label = kcal == null
            ? action
            : '$action · $kcal ${l10n.unit_kcal}';
        return Row(
          children: [
            AppButton.secondary(
              onPressed: () => Navigator.of(ctx).pop(),
              label: l10n.cancel,
              tooltip: l10n.cancel,
            ),
            const SizedBox(width: DesignConstants.spacingS),
            Expanded(
              child: AppButton.primary(
                label: label,
                tooltip: label,
                onPressed: kcal == null
                    ? null
                    : () {
                        final quantity = int.tryParse(state.quantityText);
                        if (quantity == null || quantity <= 0) return;
                        Navigator.of(ctx).pop((
                          quantity: quantity,
                          timestamp: state.selectedDateTime,
                          mealType: state.selectedMealType,
                          isLiquid: state.isLiquid,
                          sugarPer100ml: double.tryParse(
                            state.sugarText.replaceAll(',', '.'),
                          ),
                          caffeinePer100ml: double.tryParse(
                            state.caffeineText.replaceAll(',', '.'),
                          ),
                        ));
                      },
              ),
            ),
          ],
        );
      },
    ),
  );
}

String _foodName(BuildContext context, FoodItem item) {
  if (item.source != FoodItemSource.base) return item.getLocalizedName(context);
  final language = BaseFoodLanguageService.resolveLanguageCode(
    choice: context.read<ThemeService>().baseFoodLanguage,
    context: context,
  );
  return item.getLocalizedName(context, languageCode: language);
}

/// Asks for the amount and writes the entry. Returns true when something was
/// actually logged, so the caller knows whether to refresh.
Future<bool> logFoodItemWithQuantity(
  BuildContext context,
  FoodItem item, {
  DateTime? initialDate,
  String? initialMealType,
  required String telemetrySource,
  bool? initialIsLiquid,
  bool preserveTimestamp = false,
  bool suggestCompanion = true,
  VoidCallback? onCompanionLogged,
}) async {
  final selection = await showQuantityMenu(
    context,
    item,
    initialDate: initialDate,
    initialIsLiquid: initialIsLiquid,
    initialMealType: initialMealType,
    preserveTimestamp: preserveTimestamp,
  );
  if (selection == null || !context.mounted) return false;

  final entry = FoodEntry(
    barcode: item.barcode,
    timestamp: selection.timestamp,
    quantityInGrams: selection.quantity,
    mealType: selection.mealType,
  );

  await DatabaseHelper.instance.dbInstance.transaction(() async {
    final entryId = await DatabaseHelper.instance.insertFoodEntry(
      entry,
      telemetrySource: telemetrySource,
    );

    if (selection.isLiquid) {
      final fluidEntryId = await DatabaseHelper.instance.insertFluidEntry(
        FluidEntry(
          timestamp: selection.timestamp,
          quantityInMl: selection.quantity,
          name: item.name,
          kcal: (item.calories / 100 * selection.quantity).round(),
          sugarPer100ml: selection.sugarPer100ml,
          carbsPer100ml: item.carbs,
          caffeinePer100ml: selection.caffeinePer100ml,
          linkedFoodEntryId: entryId,
        ),
      );

      final caffeinePer100ml = selection.caffeinePer100ml;
      if (caffeinePer100ml != null && caffeinePer100ml > 0) {
        await logDrinkCaffeineDose(
          doseMg: caffeinePer100ml * selection.quantity / 100,
          timestamp: selection.timestamp,
          foodEntryId: entryId,
          fluidEntryId: fluidEntryId,
        );
      }
    }
  });
  HapticFeedbackService.instance.confirmationFeedback();
  if (context.mounted && suggestCompanion && !selection.isLiquid) {
    unawaited(
      _suggestCompanion(
        context,
        item,
        selection,
        onCompanionLogged: onCompanionLogged,
      ),
    );
  }
  return true;
}

/// A pairing is only a shortcut to the regular sheet. It never writes
/// anything without confirmation and never triggers a chain of suggestions.
Future<void> _suggestCompanion(
  BuildContext context,
  FoodItem item,
  QuantitySelection selection, {
  VoidCallback? onCompanionLogged,
}) async {
  try {
    final results = await ProductLocalDataSource.instance.getRelevantProducts(
      target: selection.timestamp,
      meal: selection.mealType,
      pairedWith: item.barcode,
    );
    if (!context.mounted ||
        results.isEmpty ||
        ModalRoute.of(context)?.isCurrent == false) {
      return;
    }
    final next = results.first;
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.maybeOf(context);
    messenger?.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(
          '${l10n.foodOftenPaired} · ${_foodName(context, next)}',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        action: SnackBarAction(
          label: l10n.foodViewSuggestion,
          onPressed: () async {
            if (!context.mounted ||
                ModalRoute.of(context)?.isCurrent == false) {
              return;
            }
            try {
              final logged = await logFoodItemWithQuantity(
                context,
                next,
                initialDate: selection.timestamp,
                initialMealType: selection.mealType,
                telemetrySource: FoodLogSource.manualSearch,
                preserveTimestamp: true,
                suggestCompanion: false,
              );
              if (logged) {
                onCompanionLogged?.call();
              }
            } catch (_) {
              if (context.mounted) {
                messenger.showSnackBar(SnackBar(content: Text(l10n.error)));
              }
            }
          },
        ),
      ),
    );
  } catch (_) {
    // Optional suggestions must not turn a successful write into an error.
    debugPrint('Food pairing unavailable');
  }
}

/// Records the caffeine represented by a logged liquid and links it to the
/// food/fluid entries so edits and deletions keep the diary total in sync.
Future<void> logDrinkCaffeineDose({
  required double doseMg,
  required DateTime timestamp,
  required int? foodEntryId,
  required int fluidEntryId,
}) async {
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
      sourceFluidEntryId: fluidEntryId,
    ),
  );
}
