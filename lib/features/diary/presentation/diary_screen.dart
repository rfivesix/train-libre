import '../../../services/unit_service.dart';

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../util/util_convert.dart';

import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../../data/database_helper.dart';
import '../../../data/drift_database.dart' show WellbeingEntry;
import '../data/wellbeing_repository.dart';
import 'wellbeing_diary.dart';
import '../domain/models/daily_nutrition.dart';
import 'dialogs/fluid_dialog_content.dart';
import 'dialogs/macro_entry_form.dart';
import 'dialogs/quantity_dialog_content.dart';
import '../../../generated/app_localizations.dart';
import '../domain/repositories/diary_repository.dart';
import '../../supplements/domain/repositories/supplement_repository.dart';
import '../../workout/domain/repositories/workout_repository.dart';
import '../domain/models/fluid_entry.dart';
import '../domain/models/food_entry.dart';
import '../domain/models/food_item.dart';
import '../domain/models/macro_entry.dart';
import '../domain/models/tracked_food_item.dart';
import '../../supplements/domain/models/tracked_supplement.dart';
import '../../supplements/domain/models/supplement.dart';
import '../../supplements/domain/models/supplement_log.dart';
import '../../supplements/presentation/dialogs/log_supplement_menu.dart';
import 'add_food_screen.dart';
import 'add_food_navigation_result.dart';
import '../../supplements/presentation/supplement_hub_screen.dart';
import '../../../util/date_util.dart';
import '../../../util/design_constants.dart';
import '../../../widgets/common/common.dart';
import '../../../widgets/common/bottom_content_spacer.dart';
import '../../../widgets/common/card_morph_route.dart';
import '../../../widgets/common/summary_card.dart';
import '../../app/presentation/widgets/glass_bottom_menu.dart';
import 'widgets/nutrition_summary_widget.dart';
import '../../supplements/presentation/widgets/supplement_summary_widget.dart';
import '../../../widgets/common/macro_badge_row.dart';
import 'diary_view_model.dart';
import '../../../services/theme_service.dart';
import '../../../services/base_food_language_service.dart';
import '../../../services/haptic_feedback_service.dart';
import '../../workout/presentation/workout_history_screen.dart';
import '../../workout/presentation/workout_log_detail_screen.dart';
import '../../workout/domain/models/workout_log.dart';
import '../../workout/presentation/widgets/todays_workout_summary_card.dart';
import '../../workout/presentation/widgets/manual_plan_diary_card.dart';
import 'widgets/weight_card.dart';
import 'widgets/steps_summary_card.dart';
import 'widgets/diary_health_summary_card.dart';
import 'widgets/sleep_summary_card.dart';
import 'widgets/pulse_summary_card.dart';
import 'widgets/food_entry_tile.dart';
import 'widgets/fluid_entry_tile.dart';
import 'widgets/macro_entry_tile.dart';
import 'widgets/meal_entry_card.dart';
import 'dialogs/delete_meal_entry_bottom_sheet.dart';
import 'meal_entry_screen.dart';
import '../data/meal_photo_store.dart';
import '../domain/models/meal_entry.dart';
import 'widgets/pending_review_diary_card.dart';
import 'meal_screen.dart';
import '../../../core/infrastructure/share_service.dart';

import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../widgets/common/app_button.dart';

import 'package:skeletonizer/skeletonizer.dart';

/// The central hub for tracking and viewing daily nutritional and activity data.
///
/// Displays a comprehensive overview of calories, macros, supplements, and workouts
/// for a selected date. Allows users to manage food entries, fluid intake, and
/// view historical measurements like weight.
class DiaryScreen extends StatelessWidget {
  final DateTime? initialDate;
  final GlobalKey<DiaryScreenState>? contentKey;
  final VoidCallback? onNutritionDayStatusChanged;

  const DiaryScreen({
    super.key,
    this.initialDate,
    this.contentKey,
    this.onNutritionDayStatusChanged,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => DiaryViewModel(
        nutritionRepo: context.read<IDiaryRepository>(),
        supplementRepo: context.read<SupplementRepository>(),
        workoutRepo: context.read<IWorkoutRepository>(),
        initialDate: initialDate,
      ),
      child: _DiaryScreenContent(
        key: contentKey ?? key,
        onNutritionDayStatusChanged: onNutritionDayStatusChanged,
      ),
    );
  }
}

class _DiaryScreenContent extends StatefulWidget {
  const _DiaryScreenContent({super.key, this.onNutritionDayStatusChanged});

  final VoidCallback? onNutritionDayStatusChanged;

  @override
  State<_DiaryScreenContent> createState() => DiaryScreenState();
}

class DiaryScreenState extends State<_DiaryScreenContent> {
  final GlobalKey _macroSummaryKey = GlobalKey();
  final ShareService _shareService = const ShareService();
  final ScrollController _scrollController = ScrollController();
  DateTime? _nutritionStatusDate;
  Stream<bool>? _nutritionStatus;
  Stream<List<WellbeingEntry>>? _wellbeingDay;
  late final Stream<List<WellbeingEntry>> _wellbeingActive =
      WellbeingRepository().watchActive();
  bool _savingNutritionStatus = false;

  Future<void> _setIncompleteNutritionDay(
    DateTime date,
    bool incomplete,
  ) async {
    if (_savingNutritionStatus) return;
    final onChanged = widget.onNutritionDayStatusChanged;
    setState(() => _savingNutritionStatus = true);
    try {
      await DatabaseHelper.instance.setIncompleteNutritionDay(date, incomplete);
      onChanged?.call();
    } catch (error) {
      debugPrint('[Diary] Could not update nutrition day status: $error');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.error)),
        );
      }
    } finally {
      if (mounted) setState(() => _savingNutritionStatus = false);
    }
  }

  DiaryViewModel get viewModel => context.read<DiaryViewModel>();
  ValueNotifier<DateTime> get selectedDateNotifier =>
      viewModel.selectedDateNotifier;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> shareAsText() async {
    final l10n = AppLocalizations.of(context)!;
    try {
      await _shareService.shareDailyLogAsText(
        viewModel.selectedDate,
        l10n: l10n,
        unitService: context.read<UnitService>(),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.shareFailed)));
      }
    }
  }

  void setSelectedDate(DateTime date) {
    context.read<DiaryViewModel>().setSelectedDate(date);
  }

  Future<void> syncHealthData({bool forceStepsRefresh = false}) async {
    await context.read<DiaryViewModel>().syncHealthData(
      forceStepsRefresh: forceStepsRefresh,
    );
  }

  @Deprecated('Use setSelectedDate or syncHealthData instead')
  Future<void> loadDataForDate(
    DateTime date, {
    bool queueIfInFlight = false,
    bool forceStepsRefresh = false,
  }) async {
    setSelectedDate(date);
    if (forceStepsRefresh) {
      await syncHealthData(forceStepsRefresh: true);
    }
  }

  Future<void> _deleteFoodEntry(int id) async {
    final viewModel = context.read<DiaryViewModel>();
    await viewModel.deleteFoodEntry(id);
  }

  Future<void> _deleteFluidEntry(int id) async {
    final vm = context.read<DiaryViewModel>();
    final fluid = vm.fluidEntries.where((entry) => entry.id == id).firstOrNull;
    if (fluid?.linkedMacroEntryId case final macroId?) {
      await vm.deleteMacroEntry(macroId);
      return;
    }
    await vm.deleteFluidEntry(id);
  }

  Future<void> _deleteMacroEntry(String id) async {
    await context.read<DiaryViewModel>().deleteMacroEntry(id);
  }

  Future<void> _editMacroEntry(MacroEntry entry) async {
    final l10n = AppLocalizations.of(context)!;
    final formKey = GlobalKey<MacroEntryFormState>();
    final vm = viewModel;
    await showGlassBottomMenu<bool>(
      context: context,
      title: l10n.macroEntryTitle,
      contentBuilder: (sheetContext, close) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          MacroEntryForm(
            key: formKey,
            initialDate: entry.timestamp,
            initialMealType: entry.mealType,
            initialEntry: entry,
            allowTimestampEditing: entry.mealEntryId == null,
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
                    final updated = formKey.currentState?.createEntry();
                    if (updated == null) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.macroEntryInvalidValues)),
                      );
                      return;
                    }
                    try {
                      await vm.updateMacroEntry(
                        updated.copyWith(
                          id: entry.id,
                          mealEntryId: entry.mealEntryId,
                          timestamp: entry.mealEntryId == null
                              ? updated.timestamp
                              : (vm
                                        .mealEntriesById[entry.mealEntryId]
                                        ?.consumedAt ??
                                    entry.timestamp),
                          mealType: entry.mealEntryId == null
                              ? updated.mealType
                              : (vm
                                        .mealEntriesById[entry.mealEntryId]
                                        ?.mealType ??
                                    entry.mealType),
                        ),
                      );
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
  }

  void _showSupplementDetailSheet(
    BuildContext context,
    TrackedSupplement trackedSupplement,
  ) {
    final supplement = trackedSupplement.supplement;
    final vm = context.read<DiaryViewModel>();
    showGlassBottomMenu(
      context: context,
      title: null,
      contentBuilder: (sheetContext, closeSheet) {
        return ChangeNotifierProvider.value(
          value: vm,
          child: Consumer<DiaryViewModel>(
            builder: (context, vm, child) {
              final currentTracked = vm.trackedSupplements.firstWhere(
                (ts) => ts.supplement.id == supplement.id,
                orElse: () => TrackedSupplement(
                  supplement: supplement,
                  totalDosedToday: 0.0,
                ),
              );

              final logs = vm.supplementLogsForSupplement(supplement.id!);
              final timeSuffix = switch (Localizations.localeOf(context)
                  .languageCode) {
                'de' => ' Uhr',
                'nl' => ' uur',
                _ => '',
              };

              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Stack(
                    alignment: Alignment.center,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 64.0),
                        child: Text(
                          supplement.getLocalizedName(context),
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                      ),
                      Positioned(
                        right: 0,
                        child: Text(
                          '${formatSupplementDose(currentTracked.totalDosedToday)} ${supplement.unit}',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: DesignConstants.spacingM),
                  const Divider(),
                  const SizedBox(height: DesignConstants.spacingS),
                  if (logs.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: DesignConstants.spacingXL,
                      ),
                      child: Center(
                        child: Text(
                          AppLocalizations.of(context)!.emptySupplementLogs,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.onSurface
                                    .withValues(alpha: 0.5),
                              ),
                        ),
                      ),
                    )
                  else
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 280),
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: logs.length,
                        itemBuilder: (context, index) {
                          final log = logs[index];
                          final timeStr =
                              DateFormat.Hm().format(log.timestamp) +
                              timeSuffix;
                          final doseStr =
                              '${formatSupplementDose(log.dose)} ${log.unit}';

                          return Padding(
                            padding: const EdgeInsets.symmetric(
                              vertical: DesignConstants.spacingXS,
                            ),
                            child: GlassActionableCard(
                              dismissibleKey: Key('supplement_log_${log.id}'),
                              onEdit: () {
                                _editSupplementLog(
                                  context,
                                  vm,
                                  supplement,
                                  log,
                                );
                              },
                              onDelete: () => vm.deleteSupplement(log.id!),
                              confirmDelete: () async {
                                return await showDeleteConfirmation(
                                  context,
                                  title: AppLocalizations.of(context)!
                                      .deleteConfirmTitle,
                                  content: AppLocalizations.of(context)!
                                      .deleteSupplementLogConfirm,
                                );
                              },
                              margin: EdgeInsets.zero,
                              child: SummaryCard(
                                margin: EdgeInsets.zero,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: DesignConstants.spacingM,
                                  vertical: 16.0,
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Row(
                                      children: [
                                        const Icon(
                                          LucideIcons.clock,
                                          size: 16,
                                          color: Colors.grey,
                                        ),
                                        const SizedBox(
                                          width: DesignConstants.spacingS,
                                        ),
                                        Text(
                                          timeStr,
                                          style: Theme.of(context)
                                              .textTheme
                                              .bodyMedium
                                              ?.copyWith(
                                                fontWeight: FontWeight.w600,
                                              ),
                                        ),
                                      ],
                                    ),
                                    Text(
                                      doseStr,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyLarge
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                            color: Theme.of(context)
                                                .colorScheme
                                                .primary,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  const SizedBox(height: DesignConstants.spacingM),
                  Row(
                    children: [
                      Expanded(
                        child: AppButton.secondary(
                          onPressed: () {
                            closeSheet();
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) =>
                                    const SupplementHubScreen(),
                              ),
                            );
                          },
                          label: AppLocalizations.of(context)!
                              .manageSupplementsTitle,
                          tooltip: AppLocalizations.of(context)!
                              .manageSupplementsTitle,
                        ),
                      ),
                      const SizedBox(width: DesignConstants.spacingM),
                      Expanded(
                        child: AppButton.primary(
                          onPressed: closeSheet,
                          label: AppLocalizations.of(context)!.cancel,
                          tooltip: AppLocalizations.of(context)!.cancel,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: DesignConstants.spacingS),
                ],
              );
            },
          ),
        );
      },
    );
  }

  void _editSupplementLog(
    BuildContext context,
    DiaryViewModel vm,
    Supplement supplement,
    SupplementLog log,
  ) async {
    final l10n = AppLocalizations.of(context)!;
    final result = await showGlassBottomMenu<(double, DateTime)?>(
      context: context,
      title: l10n.editSupplementLogTitle,
      contentBuilder: (ctx, close) {
        return LogSupplementDoseBody(
          supplement: Supplement(
            id: supplement.id,
            code: supplement.code,
            name: supplement.name,
            defaultDose: supplement.defaultDose,
            unit: log.unit,
            dailyGoal: supplement.dailyGoal,
            dailyLimit: supplement.dailyLimit,
            notes: supplement.notes,
            isBuiltin: supplement.isBuiltin,
            isTracked: supplement.isTracked,
            isInOverview: supplement.isInOverview,
            schedule: supplement.schedule,
          ),
          initialDose: log.dose,
          initialTimestamp: log.timestamp,
          primaryLabel: l10n.save,
          onCancel: close,
          onSubmit: (dose, ts) {
            close();
            Navigator.of(ctx).pop((dose, ts));
          },
        );
      },
    );

    if (result != null) {
      await vm.updateSupplementAmount(
        log.id!,
        result.$1,
        newTimestamp: result.$2,
      );
    }
  }

  Future<void> _editFluidEntry(FluidEntry entry) async {
    if (entry.linkedMacroEntryId case final macroId?) {
      final macro = viewModel.macroEntriesByMeal.values
          .expand((items) => items)
          .where((item) => item.id == macroId)
          .firstOrNull;
      if (macro != null) {
        await _editMacroEntry(macro);
        return;
      }
    }

    if (entry.linkedFoodEntryId != null) {
      TrackedFoodItem? trackedItem;
      // Search in all meals for the linked food entry
      for (var mealList in viewModel.entriesByMeal.values) {
        for (var item in mealList) {
          if (item.entry.id == entry.linkedFoodEntryId) {
            trackedItem = item;
            break;
          }
        }
        if (trackedItem != null) break;
      }

      if (trackedItem != null) {
        // Reuse the existing food edit logic
        await _editFoodEntry(trackedItem);
        return;
      }
    }

    // Standalone fluid entry edit (e.g. water added via FAB)
    final l10n = AppLocalizations.of(context)!;
    final key = GlobalKey<FluidDialogContentState>();

    await showGlassBottomMenu(
      context: context,
      title: l10n.add_liquid_title, // Reuse the same title or similar
      contentBuilder: (ctx, close) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FluidDialogContent(
              key: key,
              initialQuantity: entry.quantityInMl,
              initialTimestamp: entry.timestamp,
              initialName: entry.name,
              initialSugar: entry.sugarPer100ml,
              initialCaffeine: entry.caffeinePer100ml,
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
                      final vm = viewModel;
                      final state = key.currentState;
                      if (state == null) return;
                      final quantity = state.quantityInMl;
                      if (quantity == null || quantity <= 0) return;

                      final name = state.nameText;
                      final sugar = double.tryParse(
                        state.sugarText.replaceAll(',', '.'),
                      );
                      final caffeine = double.tryParse(
                        state.caffeineText.replaceAll(',', '.'),
                      );
                      final kcal = (sugar != null)
                          ? ((sugar / 100) * quantity * 4).round()
                          : null;

                      final updated = FluidEntry(
                        id: entry.id,
                        timestamp: state.selectedDateTime,
                        quantityInMl: quantity,
                        name: name,
                        kcal: kcal,
                        sugarPer100ml: sugar,
                        carbsPer100ml: sugar,
                        caffeinePer100ml: caffeine,
                        linkedFoodEntryId: entry.linkedFoodEntryId,
                      );

                      try {
                        await vm.updateFluidEntry(updated);

                        // Update caffeine dose
                        await vm.logCaffeineDose(
                          (caffeine ?? 0) * (quantity / 100.0),
                          state.selectedDateTime,
                          fluidEntryId: entry.id,
                        );

                        close();
                      } catch (e) {
                        if (!mounted) return;
                        ScaffoldMessenger.of(context)
                            .showSnackBar(SnackBar(content: Text(l10n.error)));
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
  }

  Future<void> _editFoodEntry(TrackedFoodItem trackedItem) async {
    final l10n = AppLocalizations.of(context)!;
    final GlobalKey<QuantityDialogContentState> dialogStateKey = GlobalKey();
    final vm = viewModel;

    final result =
        await showGlassBottomMenu<
          ({
            int quantity,
            DateTime timestamp,
            String mealType,
            bool isLiquid,
            double? sugarPer100ml,
            double? caffeinePer100ml,
          })?
        >(
          context: context,
          title: trackedItem.item.getLocalizedName(context),
          contentBuilder: (ctx, close) {
            final linkedFluid = vm.fluidEntries
                .where((f) => f.linkedFoodEntryId == trackedItem.entry.id)
                .firstOrNull;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Dialog content, now used as bottom-sheet content
                QuantityDialogContent(
                  key: dialogStateKey,
                  item: trackedItem.item,
                  initialQuantity: trackedItem.entry.quantityInGrams,
                  initialTimestamp: trackedItem.entry.timestamp,
                  initialMealType: trackedItem.entry.mealType,
                  initialIsLiquid: linkedFluid != null ? true : null,
                  initialSugar: linkedFluid?.sugarPer100ml,
                  initialCaffeine: linkedFluid?.caffeinePer100ml,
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
                          final state = dialogStateKey.currentState;
                          if (state != null) {
                            final quantity = int.tryParse(state.quantityText);
                            final caffeine = double.tryParse(
                              state.caffeineText.replaceAll(',', '.'),
                            );
                            final sugar = double.tryParse(
                              state.sugarText.replaceAll(',', '.'),
                            );

                            if (quantity != null && quantity > 0) {
                              close();
                              // Return the correct anonymous tuple here.
                              Navigator.of(ctx).pop((
                                quantity: quantity,
                                timestamp: state.selectedDateTime,
                                mealType: state.selectedMealType,
                                isLiquid: state.isLiquid,
                                sugarPer100ml: sugar,
                                caffeinePer100ml: caffeine,
                              ));
                            }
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

    // Continue processing the result data.
    if (result != null) {
      if (!mounted) return;
      final updatedEntry = FoodEntry(
        id: trackedItem.entry.id,
        barcode: trackedItem.item.barcode,
        quantityInGrams: result.quantity,
        timestamp: result.timestamp,
        mealType: result.mealType,
      );
      await vm.updateFoodEntry(updatedEntry);

      // 1. Delete FluidEntry if linked.
      if (trackedItem.entry.id != null) {
        await vm.deleteFluidEntryByLinkedFoodId(trackedItem.entry.id!);
      }
      // 2. Recreate FluidEntry if it is now liquid.
      if (result.isLiquid) {
        final newFluidEntry = FluidEntry(
          timestamp: result.timestamp,
          quantityInMl: result.quantity,
          name: trackedItem.item.name,
          kcal: (trackedItem.item.calories / 100 * result.quantity).round(),
          sugarPer100ml: result.sugarPer100ml,
          carbsPer100ml: result.sugarPer100ml, // Spiegeln
          caffeinePer100ml: result.caffeinePer100ml,
          linkedFoodEntryId: trackedItem.entry.id, // Preserve the link
        );
        await vm.insertFluidEntry(newFluidEntry);
      }

      // 3. Update/delete caffeine log in every case.
      await vm.logCaffeineDose(
        (result.caffeinePer100ml ?? 0) * (result.quantity / 100.0),
        result.timestamp,
        foodEntryId: trackedItem.entry.id,
      );
      // No manual reload needed, state is reactive
    }
  }

  /// Creates a blank meal stub in the DB and routes to [MealScreen] with the
  /// filtered solid diary entries pre-populated so the user can author their
  /// own template title before committing.
  Future<void> _saveAsMealTemplate(
    List<TrackedFoodItem> solidItems,
    AppLocalizations l10n,
  ) async {
    // Create a temporary meal row (name will be set by the user in MealScreen).
    final newMealId = await DatabaseHelper.instance.insertMeal(
      name: '', // intentionally blank — user must fill it in
      notes: '',
    );

    // Convert TrackedFoodItem list to the raw map format MealScreen expects.
    final prefill = solidItems
        .map(
          (ti) => <String, dynamic>{
            'barcode': ti.item.barcode,
            'quantity_in_grams': ti.entry.quantityInGrams,
          },
        )
        .toList();

    if (!mounted) return;

    final meal = <String, dynamic>{'id': newMealId, 'name': '', 'notes': ''};

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MealScreen(meal: meal, prefillItems: prefill),
      ),
    );

    // If the user saved with an empty name and no items the stub should be
    // cleaned up. DatabaseHelper.insertMeal creates a row regardless, so we
    // attempt a best-effort delete when the result is still empty.
    try {
      final savedItems = await DatabaseHelper.instance.getMealItems(newMealId);
      final meals = await DatabaseHelper.instance.getMeals();
      final created = meals.cast<Map<String, dynamic>?>().firstWhere(
        (m) => m?['id'] == newMealId,
        orElse: () => null,
      );
      if (created != null &&
          (created['name'] as String).isEmpty &&
          savedItems.isEmpty) {
        await DatabaseHelper.instance.deleteMeal(newMealId);
      }
    } catch (_) {
      // cleanup is best-effort
    }
  }

  Future<void> _addFoodToMeal(String mealType) async {
    final vm = viewModel;
    final routeResult = await Navigator.of(context).push<Object?>(
      MaterialPageRoute(
        builder: (context) => AddFoodScreen(
          initialDate: vm.selectedDate, // <--- Pass-through
          initialMealType: mealType, // <--- Pass-through
        ),
      ),
    );

    if (!mounted) return;

    final addFoodResult = AddFoodNavigationResult.fromRouteResult(routeResult);
    if (addFoodResult.shouldRefresh) {
      return;
    }

    final selectedFoodItem = addFoodResult.selectedFoodItem;
    if (selectedFoodItem == null) return;

    // FIX: Pass the date to the helper menu.
    final result = await _showQuantityMenu(
      selectedFoodItem,
      mealType,
      initialDate: vm.selectedDate, // <--- Add parameter (see point C)
    );

    if (result == null || !mounted) return;

    // ... (rest of the logic stays the same, uses result.timestamp) ...
    final int quantity = result.quantity;
    final DateTime timestamp = result.timestamp;
    final String resultMealType = result.mealType;
    final bool isLiquid = result.isLiquid;
    final double? caffeinePer100 = result.caffeinePer100ml;

    final newFoodEntry = FoodEntry(
      barcode: selectedFoodItem.barcode,
      timestamp: timestamp,
      quantityInGrams: quantity,
      mealType: resultMealType,
    );
    final newFoodEntryId = await vm.insertFoodEntry(
      newFoodEntry,
      telemetrySource: addFoodResult.source,
    );

    if (!mounted) return;

    if (isLiquid) {
      final newFluidEntry = FluidEntry(
        timestamp: timestamp,
        quantityInMl: quantity,
        name: selectedFoodItem.name,
        kcal: (selectedFoodItem.calories / 100 * quantity).round(),
        sugarPer100ml: result.sugarPer100ml,
        carbsPer100ml: result.sugarPer100ml,
        caffeinePer100ml: result.caffeinePer100ml,
        linkedFoodEntryId: newFoodEntryId,
      );
      await vm.insertFluidEntry(newFluidEntry);
    }

    if (isLiquid && caffeinePer100 != null && caffeinePer100 > 0) {
      final totalCaffeine = (caffeinePer100 / 100.0) * quantity;
      await vm.logCaffeineDose(
        totalCaffeine,
        timestamp,
        foodEntryId: newFoodEntryId,
      );
    }
  }

  // Add these two new methods to the class.
  // In lib/screens/diary_screen.dart

  Future<
    ({
      int quantity,
      DateTime timestamp,
      String mealType,
      bool isLiquid,
      double? sugarPer100ml,
      double? caffeinePer100ml,
    })?
  >
  _showQuantityMenu(
    FoodItem item,
    String mealType, {
    DateTime? initialDate, // <--- New parameter
  }) async {
    final l10n = AppLocalizations.of(context)!;
    final GlobalKey<QuantityDialogContentState> dialogStateKey = GlobalKey();

    return showGlassBottomMenu(
      context: context,
      title: () {
        final themeService = Provider.of<ThemeService>(context, listen: false);
        final baseFoodLang = BaseFoodLanguageService.resolveLanguageCode(
          choice: themeService.baseFoodLanguage,
          context: context,
        );
        return item.source == FoodItemSource.base
            ? item.getLocalizedName(context, languageCode: baseFoodLang)
            : item.getLocalizedName(context);
      }(),
      contentBuilder: (ctx, close) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            QuantityDialogContent(
              key: dialogStateKey,
              item: item,
              initialMealType: mealType,
              initialTimestamp:
                  (initialDate ?? viewModel.selectedDate).withCurrentTime,
            ),
            // ... (rest of the method: buttons, etc. stays the same) ...
            const SizedBox(height: DesignConstants.spacingM),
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
                      final state = dialogStateKey.currentState;
                      if (state != null) {
                        final quantity = int.tryParse(state.quantityText);
                        // ... parsing ...
                        final sugar = double.tryParse(
                          state.sugarText.replaceAll(',', '.'),
                        );
                        final caffeine = double.tryParse(
                          state.caffeineText.replaceAll(',', '.'),
                        );

                        if (quantity != null && quantity > 0) {
                          close();
                          Navigator.of(ctx).pop((
                            quantity: quantity,
                            timestamp: state.selectedDateTime,
                            mealType: state.selectedMealType,
                            isLiquid: state.isLiquid,
                            sugarPer100ml: sugar,
                            caffeinePer100ml: caffeine,
                          ));
                        }
                      }
                    },
                    label: l10n.add_button,
                    tooltip: l10n.add_button,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Future<void> pickDate() async {
    final viewModel = context.read<DiaryViewModel>();
    final picked = await showAdaptiveDatePicker(
      context: context,
      initialDate: viewModel.selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      initialView: AdaptiveDatePickerView.calendar,
    );
    if (picked != null) {
      viewModel.pickDate(picked);
    }
  }

  void navigateDay(bool forward) {
    context.read<DiaryViewModel>().navigateDay(forward);
  }

  void selectDate(DateTime date) {
    context.read<DiaryViewModel>().pickDate(date);
  }

  @override
  Widget build(BuildContext context) {
    final selectedDate = context.select<DiaryViewModel, DateTime>(
      (vm) => vm.selectedDate,
    );
    if (_nutritionStatusDate != selectedDate) {
      _nutritionStatusDate = selectedDate;
      _nutritionStatus = DatabaseHelper.instance.watchIncompleteNutritionDay(
        selectedDate,
      );
      _wellbeingDay = WellbeingRepository().watchDay(selectedDate);
    }
    return StreamBuilder<bool>(
      stream: _nutritionStatus,
      builder: (context, snapshot) => StreamBuilder<List<WellbeingEntry>>(
        stream: _wellbeingDay,
        builder: (context, daySnapshot) => StreamBuilder<List<WellbeingEntry>>(
          stream: _wellbeingActive,
          builder: (context, activeSnapshot) => _buildDay(
            context,
            selectedDate,
            snapshot.connectionState == ConnectionState.active
                ? snapshot.data
                : null,
            // StreamBuilder retains the previous stream's data while waiting.
            daySnapshot.connectionState == ConnectionState.active
                ? daySnapshot
                : const AsyncSnapshot.nothing(),
            activeSnapshot,
          ),
        ),
      ),
    );
  }

  Widget _buildDay(
    BuildContext context,
    DateTime selectedDate,
    bool? incomplete,
    AsyncSnapshot<List<WellbeingEntry>> wellbeingEntries,
    AsyncSnapshot<List<WellbeingEntry>> activeComplaints,
  ) {
    final isLoading = context.select<DiaryViewModel, bool>(
      (vm) => vm.isLoading,
    );
    final stepsEnabled = context.select<DiaryViewModel, bool>(
      (vm) => vm.stepsTrackingEnabled,
    );
    final sleepEnabled = context.select<DiaryViewModel, bool>(
      (vm) => vm.sleepTrackingEnabled,
    );
    final pulseEnabled = context.select<DiaryViewModel, bool>(
      (vm) => vm.pulseTrackingEnabled,
    );
    final hasWorkoutSummary = context.select<DiaryViewModel, bool>(
      (vm) => vm.workoutSummary != null,
    );
    final l10n = AppLocalizations.of(context)!;
    final double appBarHeight = MediaQuery.paddingOf(context)
        .top; // + kToolbarHeight;

    // 2. Get your base padding from your design constants
    const EdgeInsets basePadding = DesignConstants
        .cardPadding; // This is EdgeInsets.all(DesignConstants.spacingL)

    final hasEverLoggedData = context.select<DiaryViewModel, bool?>(
      (vm) => vm.hasEverLoggedData,
    );
    final hasDataForSelectedDate = context.select<DiaryViewModel, bool>(
      (vm) => vm.hasDataForSelectedDate,
    );

    final isToday = selectedDate.isSameDate(DateTime.now());
    Widget weightCard() => WeightCard(date: selectedDate);

    // Empty days remain editable so entries can also be added retrospectively.
    final bool showSkeleton = isLoading || hasEverLoggedData == null;
    final hasOverviewAction = !showSkeleton && incomplete != null;
    final hasNoLeadingComplaints =
        activeComplaints.hasData && activeComplaints.data!.isEmpty;
    // The 44px overview action is bottom-aligned with its 20px title. When it
    // is the first section, compensate for that extra height so its title
    // lines up with the first section in the other hubs.
    final headerOffset = hasOverviewAction && hasNoLeadingComplaints
        ? 24.0
        : 0.0;
    final EdgeInsets finalPadding = basePadding.copyWith(
      top: (basePadding.top + appBarHeight - headerOffset).clamp(
        0.0,
        double.infinity,
      ),
    );

    Widget content = Skeletonizer(
      enabled: showSkeleton,
      child: CustomScrollView(
        controller: _scrollController,
        slivers: [
          SliverPadding(
            padding: finalPadding.copyWith(bottom: 0),
            sliver: SliverToBoxAdapter(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  WellbeingEntriesState(
                    snapshot: activeComplaints,
                    builder: (entries) => WellbeingActiveCard(entries: entries),
                  ),
                  Selector<
                    DiaryViewModel,
                    ({
                      DailyNutrition? dailyNutrition,
                      DateTime selectedDate,
                      String overviewExtraNutrient,
                    })
                  >(
                    selector: (context, vm) => (
                      dailyNutrition: showSkeleton
                          ? DailyNutrition(
                              targetCalories: 2000,
                              targetProtein: 150,
                              targetCarbs: 200,
                              targetFat: 60,
                            )
                          : vm.dailyNutrition,
                      selectedDate: vm.selectedDate,
                      overviewExtraNutrient: vm.overviewExtraNutrient,
                    ),
                    builder: (context, data, child) {
                      final dailyNutrition = data.dailyNutrition;
                      return Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (data.selectedDate.isSameDate(DateTime.now()))
                            const PendingReviewDiaryCard(),
                          AnimatedSize(
                            duration: MediaQuery.disableAnimationsOf(context)
                                ? Duration.zero
                                : const Duration(milliseconds: 250),
                            curve: Curves.easeInOut,
                            alignment: Alignment.topCenter,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                AppSectionHeader(
                                  title: l10n.today_overview_text,
                                  actionAlignment: CrossAxisAlignment.end,
                                  padding: incomplete == true
                                      ? DesignConstants.sectionHeaderPadding
                                            .copyWith(bottom: 0)
                                      : null,
                                  action: !showSkeleton && incomplete != null
                                      ? PlatformAdaptivePopupMenu<bool>(
                                          autoAdjustToScreen: true,
                                          enabled: !_savingNutritionStatus,
                                          icon: Tooltip(
                                            message:
                                                l10n.diaryNutritionDayOptions,
                                            child: const SizedBox.square(
                                              dimension: 44,
                                              child: Align(
                                                alignment:
                                                    Alignment.bottomCenter,
                                                child: Icon(
                                                  LucideIcons.ellipsis,
                                                  size: 20,
                                                ),
                                              ),
                                            ),
                                          ),
                                          items: [
                                            PlatformAdaptivePopupMenuItem(
                                              value: !incomplete,
                                              label: incomplete
                                                  ? l10n.diaryIncludeNutritionDay
                                                  : l10n.diaryMarkNutritionDayIncomplete,
                                            ),
                                          ],
                                          onSelected: (value) =>
                                              _setIncompleteNutritionDay(
                                                selectedDate,
                                                value,
                                              ),
                                        )
                                      : null,
                                ),
                                if (incomplete == true) ...[
                                  Semantics(
                                    liveRegion: true,
                                    child: DiaryHealthSummaryCard(
                                      title: l10n.diaryIncompleteDayTitle,
                                      subtitle: l10n.diaryIncompleteDayDetail,
                                      subtitleMaxLines: 1,
                                      borderColor: Colors.orange.withValues(
                                        alpha:
                                            Theme.of(context).brightness ==
                                                Brightness.dark
                                            ? 0.35
                                            : 0.25,
                                      ),
                                      trailing: Tooltip(
                                        message: l10n.diaryIncludeNutritionDay,
                                        child: FilledButton(
                                          onPressed: _savingNutritionStatus
                                              ? null
                                              : () =>
                                                    _setIncompleteNutritionDay(
                                                      selectedDate,
                                                      false,
                                                    ),
                                          style: FilledButton.styleFrom(
                                            backgroundColor: Colors.orange,
                                            foregroundColor: Colors.black,
                                            minimumSize: const Size(44, 44),
                                            padding: EdgeInsets.zero,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(
                                                    DesignConstants
                                                        .borderRadiusM,
                                                  ),
                                            ),
                                          ),
                                          child: const Icon(
                                            LucideIcons.rotate_ccw,
                                            size: 20,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(
                                    height: DesignConstants.spacingXS,
                                  ),
                                ],
                              ],
                            ),
                          ),
                          if (dailyNutrition != null)
                            RepaintBoundary(
                              key: _macroSummaryKey,
                              child: NutritionSummaryWidget(
                                nutritionData: dailyNutrition,
                                l10n: l10n,
                                isExpandedView: false,
                                extraNutrient: data.overviewExtraNutrient,
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: DesignConstants.spacingXS),
                  Selector<
                    DiaryViewModel,
                    ({
                      List<TrackedSupplement> trackedSupplements,
                      DateTime selectedDate,
                    })
                  >(
                    selector: (context, vm) => (
                      trackedSupplements:
                          (showSkeleton && vm.trackedSupplements.isEmpty)
                          ? [
                              TrackedSupplement(
                                supplement: Supplement(
                                  name: 'Whey Protein',
                                  defaultDose: 30,
                                  dailyLimit: 100,
                                  unit: 'g',
                                ),
                                totalDosedToday: 30,
                              ),
                            ]
                          : vm.trackedSupplements,
                      selectedDate: vm.selectedDate,
                    ),
                    builder: (context, data, child) {
                      return SupplementSummaryWidget(
                        trackedSupplements: data.trackedSupplements,
                        onTapSupplement: (ts) =>
                            _showSupplementDetailSheet(context, ts),
                      );
                    },
                  ),
                  if (hasDataForSelectedDate || isToday || showSkeleton)
                    weightCard(),
                  if (stepsEnabled)
                    const StepsSummaryCard(showEmptySkeleton: false),
                  if (sleepEnabled)
                    const SleepSummaryCard(showEmptySkeleton: false),
                  if (pulseEnabled)
                    const PulseSummaryCard(showEmptySkeleton: false),
                  ManualPlanDiaryCard(
                    date: selectedDate,
                    fallback: hasWorkoutSummary || showSkeleton
                        ? Selector<DiaryViewModel, Map<String, dynamic>?>(
                            selector: (context, vm) => showSkeleton
                                ? {
                                    'duration': const Duration(minutes: 45),
                                    'volume': 10000.0,
                                    'sets': 15,
                                    'count': 1,
                                    'workouts': <WorkoutLog>[],
                                  }
                                : vm.workoutSummary,
                            builder: (context, workoutSummary, child) {
                              return AnimatedSize(
                                duration: const Duration(milliseconds: 250),
                                curve: Curves.fastOutSlowIn,
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 250),
                                  child: workoutSummary == null
                                      ? const SizedBox.shrink(
                                          key: ValueKey('no_summary'),
                                        )
                                      : Builder(
                                          key: const ValueKey('has_summary'),
                                          builder: (cardCtx) {
                                            Widget buildSummaryCard({
                                              VoidCallback? onTap,
                                            }) => RepaintBoundary(
                                              child: TodaysWorkoutSummaryCard(
                                                duration:
                                                    workoutSummary['duration']
                                                        as Duration,
                                                volume:
                                                    workoutSummary['volume']
                                                        as double,
                                                sets:
                                                    workoutSummary['sets']
                                                        as int,
                                                workoutCount:
                                                    workoutSummary['count']
                                                        as int,
                                                workoutNames:
                                                    (workoutSummary['workouts']
                                                            as List<WorkoutLog>)
                                                        .map(
                                                          (log) =>
                                                              log.routineName,
                                                        )
                                                        .toList(),
                                                onTap: onTap ?? () {},
                                              ),
                                            );

                                            return MorphSourceScope(
                                              builder: (context, setHidden) => buildSummaryCard(
                                                onTap: () {
                                                  Navigator.of(context).push(
                                                    CardMorphRoute(
                                                      sourceContext: cardCtx,
                                                      sourceBuilder: (_) =>
                                                          buildSummaryCard(),
                                                      onSourceVisibilityChanged:
                                                          setHidden,
                                                      builder: (context) {
                                                        final logs =
                                                            workoutSummary['workouts']
                                                                as List<
                                                                  WorkoutLog
                                                                >;
                                                        return logs.length ==
                                                                    1 &&
                                                                logs
                                                                        .single
                                                                        .id !=
                                                                    null
                                                            ? WorkoutLogDetailScreen(
                                                                logId: logs
                                                                    .single
                                                                    .id!,
                                                              )
                                                            : WorkoutHistoryScreen(
                                                                date:
                                                                    selectedDate,
                                                              );
                                                      },
                                                    ),
                                                  );
                                                },
                                              ),
                                            );
                                          },
                                        ),
                                ),
                              );
                            },
                          )
                        : null,
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.symmetric(horizontal: finalPadding.left),
            sliver: SliverToBoxAdapter(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: DesignConstants.spacingXL),
                  AppSectionHeader(title: l10n.protocol_today_capslock),
                  _buildTodaysLog(l10n),
                  const SizedBox(height: DesignConstants.spacingXL),
                  WellbeingEntriesState(
                    snapshot: wellbeingEntries,
                    builder: (entries) => WellbeingDiaryCard(
                      date: selectedDate,
                      entries: entries,
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.only(
              left: finalPadding.left,
              right: finalPadding.right,
              bottom: finalPadding.bottom,
            ),
            sliver: SliverToBoxAdapter(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [const BottomContentSpacer()],
              ),
            ),
          ),
        ],
      ),
    );

    return RefreshIndicator(
      onRefresh: () => syncHealthData(forceStepsRefresh: true),
      child: content,
    );
  }

  // Section headers now use the centralized AppSectionHeader widget.

  // lib/screens/diary_screen.dart
  // In lib/screens/diary_screen.dart

  Future<void> _showAddFluidMenu() async {
    final l10n = AppLocalizations.of(context)!;
    final key = GlobalKey<FluidDialogContentState>();

    await showGlassBottomMenu(
      context: context,
      title: l10n.add_liquid_title,
      contentBuilder: (ctx, close) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FluidDialogContent(
              key: key,
              initialTimestamp: viewModel.selectedDate.withCurrentTime,
            ),
            const SizedBox(height: DesignConstants.spacingM),
            // ... (rest of the method stays the same: buttons row, etc.)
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
                      final vm = viewModel;
                      final state = key.currentState;
                      if (state == null) return;
                      final diaryDate = vm.selectedDate;
                      final quantity = state.quantityInMl;
                      if (quantity == null || quantity <= 0) return;

                      final name = state.nameText;
                      final sugarPer100ml = double.tryParse(
                        state.sugarText.replaceAll(',', '.'),
                      );
                      final caffeinePer100ml = double.tryParse(
                        state.caffeineText.replaceAll(',', '.'),
                      );
                      final kcal = (sugarPer100ml != null)
                          ? ((sugarPer100ml / 100) * quantity * 4).round()
                          : null;

                      final newEntry = FluidEntry(
                        timestamp: state.selectedDateTime, // This is now initialized correctly.
                        quantityInMl: quantity,
                        name: name,
                        kcal: kcal,
                        sugarPer100ml: sugarPer100ml,
                        carbsPer100ml: sugarPer100ml,
                        caffeinePer100ml: caffeinePer100ml,
                      );

                      try {
                        final newId = await DatabaseHelper.instance
                            .insertFluidEntry(newEntry);

                        if (!mounted) return;

                        if (caffeinePer100ml != null && caffeinePer100ml > 0) {
                          final totalCaffeine =
                              (caffeinePer100ml / 100.0) * quantity;
                          await vm.logCaffeineDose(
                            totalCaffeine,
                            state.selectedDateTime,
                            fluidEntryId: newId,
                          );
                        }
                      } catch (_) {
                        if (!mounted) return;
                        ScaffoldMessenger.of(context)
                            .showSnackBar(SnackBar(content: Text(l10n.error)));
                        return;
                      }

                      close();
                      if (!mounted) return;
                      vm.loadDataForDate(diaryDate, queueIfInFlight: true);
                    },
                    label: l10n.add_button,
                    tooltip: l10n.add_button,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildTodaysLog(AppLocalizations l10n) {
    const mealOrder = [
      "fluids", // In first position
      "mealtypeBreakfast",
      "mealtypeLunch",
      "mealtypeDinner",
      "mealtypeSnack",
    ];

    return Column(
      children: [
        _FluidsCard(
          onAddFluid: _showAddFluidMenu,
          onEditFluid: _editFluidEntry,
          onDeleteFluid: _deleteFluidEntry,
        ),
        for (final mealKey in mealOrder)
          if (mealKey != "fluids")
            _MealCard(
              key: ValueKey(mealKey),
              title: _getLocalizedMealName(l10n, mealKey),
              mealKey: mealKey,
              onAddFood: () => _addFoodToMeal(mealKey),
              onEditFood: _editFoodEntry,
              onDeleteFood: _deleteFoodEntry,
              onEditMacroEntry: _editMacroEntry,
              onDeleteMacroEntry: _deleteMacroEntry,
              onSaveAsTemplate: _saveAsMealTemplate,
            ),
      ],
    );
  }

  String _getLocalizedMealName(AppLocalizations l10n, String key) {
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
        return key;
    }
  }
}

class _MealMacros {
  double calories = 0;
  double protein = 0;
  double carbs = 0;
  double fat = 0;
  double caffeine = 0;
}

class DiaryAppBar extends StatefulWidget {
  final GlobalKey<DiaryScreenState> diaryKey;
  const DiaryAppBar({super.key, required this.diaryKey});

  @override
  State<DiaryAppBar> createState() => _DiaryAppBarState();
}

class _DiaryAppBarState extends State<DiaryAppBar> {
  ValueNotifier<DateTime>? _notifier;

  @override
  void initState() {
    super.initState();
    _checkNotifier();
  }

  void _checkNotifier() {
    final notifier = widget.diaryKey.currentState?.selectedDateNotifier;
    if (notifier != null) {
      setState(() => _notifier = notifier);
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _checkNotifier();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_notifier == null) {
      return Padding(
        padding: const EdgeInsets.only(
          left: DesignConstants.cardPaddingInternal,
        ),
        child: _DiaryDateStrip(
          selectedDate: DateTime.now().dateOnly,
          onSelectDay: (date) => widget.diaryKey.currentState?.selectDate(date),
          onPickDate: () => widget.diaryKey.currentState?.pickDate(),
        ),
      );
    }

    return ValueListenableBuilder<DateTime>(
      valueListenable: _notifier!,
      builder: (context, selectedDate, child) {
        return Padding(
          padding: const EdgeInsets.only(
            left: DesignConstants.cardPaddingInternal,
          ),
          child: _DiaryDateStrip(
            selectedDate: selectedDate,
            onSelectDay: (date) =>
                widget.diaryKey.currentState?.selectDate(date),
            onPickDate: () => widget.diaryKey.currentState?.pickDate(),
          ),
        );
      },
    );
  }
}

class _DiaryDateStrip extends StatefulWidget {
  const _DiaryDateStrip({
    required this.selectedDate,
    required this.onSelectDay,
    required this.onPickDate,
  });

  final DateTime selectedDate;
  final ValueChanged<DateTime> onSelectDay;
  final VoidCallback onPickDate;

  @override
  State<_DiaryDateStrip> createState() => _DiaryDateStripState();
}

class _DiaryDateStripState extends State<_DiaryDateStrip> {
  static const double _dayItemExtent = 48;
  static const double _fourDayStripWidth = _dayItemExtent * 4;
  static const double _scrollPreviewWidth = _dayItemExtent * 0.5;
  static final DateTime _firstDate = DateTime(2020);
  double _currentItemExtent = _dayItemExtent;
  // The strip reserves a half-card preview on the right. Keeping the target
  // one slot earlier leaves the selected card fully outside that fade.
  int _rightmostVisibleOffset = 2;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _centerSelectedDay());
  }

  @override
  void didUpdateWidget(covariant _DiaryDateStrip oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.selectedDate.isSameDate(widget.selectedDate)) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _centerSelectedDay(animated: true),
      );
    }
  }

  void _centerSelectedDay({bool animated = false}) {
    if (!_scrollController.hasClients) return;
    final today = DateTime.now().dateOnly;
    final selected = widget.selectedDate.dateOnly;
    final daysFromToday = today.difference(selected).inDays;
    final rightmostDate = !selected.isAfter(today) && daysFromToday <= 3
        ? today
        : selected;
    final rightmostIndex = rightmostDate.difference(_firstDate).inDays;
    final targetOffset =
        (rightmostIndex - _rightmostVisibleOffset) * _currentItemExtent;
    final clampedOffset = targetOffset.clamp(
      _scrollController.position.minScrollExtent,
      _scrollController.position.maxScrollExtent,
    );
    if (animated) {
      _scrollController.animateTo(
        clampedOffset,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      );
    } else {
      _scrollController.jumpTo(clampedOffset);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final locale = Localizations.localeOf(context).toString();
    final colorScheme = Theme.of(context).colorScheme;
    final today = DateTime.now().dateOnly;

    return SizedBox(
      height: kToolbarHeight,
      child: Row(
        children: [
          _DiaryCalendarButton(
            colorScheme: colorScheme,
            tooltip: AppLocalizations.of(context)!.selectDateTitle,
            onPressed: () {
              HapticFeedbackService.instance.selectionFeedback();
              widget.onPickDate();
            },
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final requestedWidth = _fourDayStripWidth + _scrollPreviewWidth;
                final fitsPreview = constraints.maxWidth >= requestedWidth;
                final stripWidth = fitsPreview
                    ? requestedWidth
                    : constraints.maxWidth;
                final itemExtent = fitsPreview
                    ? _dayItemExtent
                    : stripWidth / 4.5;
                _currentItemExtent = itemExtent;
                _rightmostVisibleOffset = 2;

                return Align(
                  alignment: Alignment.centerLeft,
                  child: SizedBox(
                    width: stripWidth,
                    child: ShaderMask(
                      shaderCallback: (bounds) => LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          Colors.transparent,
                          Colors.black,
                          Colors.black,
                          Colors.transparent,
                        ],
                        stops: [0, 0.04, 0.9, 1],
                      ).createShader(bounds),
                      blendMode: BlendMode.dstIn,
                      child: ListView.builder(
                        controller: _scrollController,
                        scrollDirection: Axis.horizontal,
                        physics: const BouncingScrollPhysics(),
                        itemExtent: itemExtent,
                        itemCount: null,
                        itemBuilder: (context, index) {
                          final date = _firstDate.add(Duration(days: index));
                          return _DiaryDayButton(
                            date: date,
                            locale: locale,
                            isSelected: date.isSameDate(widget.selectedDate),
                            isToday: date.isSameDate(today),
                            onTap: () {
                              if (date.isSameDate(widget.selectedDate)) return;
                              HapticFeedbackService.instance
                                  .selectionFeedback();
                              widget.onSelectDay(date);
                            },
                          );
                        },
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _DiaryCalendarButton extends StatelessWidget {
  const _DiaryCalendarButton({
    required this.colorScheme,
    required this.tooltip,
    required this.onPressed,
  });

  final ColorScheme colorScheme;
  final String tooltip;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final background = isDark
        ? DesignConstants.summaryCardDarkMode
        : Colors.white;

    return Tooltip(
      message: tooltip,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
        child: Material(
          color: background,
          borderRadius: BorderRadius.circular(DesignConstants.borderRadiusM),
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(DesignConstants.borderRadiusM),
            child: SizedBox(
              width: 44,
              height: 48,
              child: Icon(
                LucideIcons.calendar_days,
                color: colorScheme.onSurface,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DiaryDayButton extends StatelessWidget {
  const _DiaryDayButton({
    required this.date,
    required this.locale,
    required this.isSelected,
    required this.isToday,
    required this.onTap,
  });

  final DateTime date;
  final String locale;
  final bool isSelected;
  final bool isToday;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final weekday = DateFormat.E(locale).format(date).toUpperCase();
    final dateLabel = DateFormat.yMMMMEEEEd(locale).format(date);
    final foreground = isSelected
        ? colorScheme.onPrimary
        : colorScheme.onSurface;

    return Semantics(
      button: true,
      selected: isSelected,
      label: dateLabel,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 4),
        child: Material(
          color: isSelected ? colorScheme.primary : Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(DesignConstants.borderRadiusM),
            side: isToday && !isSelected
                ? BorderSide(color: colorScheme.primary, width: 1.5)
                : BorderSide.none,
          ),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(DesignConstants.borderRadiusM),
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    weekday,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    DateFormat.d(locale).format(date),
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: foreground,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _MealCard extends StatefulWidget {
  final String title;
  final String mealKey;
  final VoidCallback onAddFood;
  final Future<void> Function(TrackedFoodItem) onEditFood;
  final Future<void> Function(int) onDeleteFood;
  final Future<void> Function(MacroEntry) onEditMacroEntry;
  final Future<void> Function(String) onDeleteMacroEntry;
  final Future<void> Function(List<TrackedFoodItem>, AppLocalizations)
  onSaveAsTemplate;

  const _MealCard({
    super.key,
    required this.title,
    required this.mealKey,
    required this.onAddFood,
    required this.onEditFood,
    required this.onDeleteFood,
    required this.onEditMacroEntry,
    required this.onDeleteMacroEntry,
    required this.onSaveAsTemplate,
  });

  @override
  State<_MealCard> createState() => _MealCardState();
}

class _MealCardState extends State<_MealCard> {
  bool _isOpen = false;

  /// The meal entry a morph route is currently flying a copy of, if any. The
  /// card itself is hidden by its [MorphSourceScope]; this only tells it to
  /// fold its sub-item list away while it is off screen.
  String? _morphingMealEntryId;

  bool _listEquals(List<TrackedFoodItem> a, List<TrackedFoodItem> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i].entry.id != b[i].entry.id ||
          a[i].entry.quantityInGrams != b[i].entry.quantityInGrams ||
          a[i].entry.timestamp != b[i].entry.timestamp ||
          a[i].item.barcode != b[i].item.barcode ||
          a[i].item.calories != b[i].item.calories) {
        return false;
      }
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Selector<DiaryViewModel, List<TrackedFoodItem>>(
      selector: (context, vm) {
        return vm.entriesByMeal[widget.mealKey] ?? const [];
      },
      shouldRebuild: (prev, next) => !_listEquals(prev, next),
      builder: (context, items, child) {
        final macroItems = context.select<DiaryViewModel, List<MacroEntry>>(
          (vm) => vm.macroEntriesByMeal[widget.mealKey] ?? const [],
        );
        final mealMacros = _MealMacros();
        final solidItems = <TrackedFoodItem>[];

        for (var item in items) {
          final factor = item.entry.quantityInGrams / 100.0;
          mealMacros.calories += (item.item.calories * factor).toDouble();
          mealMacros.protein += (item.item.protein * factor).toDouble();
          mealMacros.carbs += (item.item.carbs * factor).toDouble();
          mealMacros.fat += (item.item.fat * factor).toDouble();
          mealMacros.caffeine +=
              (item.item.effectiveCaffeinePer100g ?? 0) * factor;

          final fi = item.item;
          if (fi.isLiquid != true && !fi.isFluid) {
            solidItems.add(item);
          }
        }
        for (final item in macroItems) {
          mealMacros.calories += item.totalCalories;
          mealMacros.protein += item.totalProtein;
          mealMacros.carbs += item.totalCarbs;
          mealMacros.fat += item.totalFat;
          mealMacros.caffeine += item.totalCaffeine ?? 0;
        }

        return RepaintBoundary(
          child: AppCardContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                InkWell(
                  onTap: () => setState(() {
                    _isOpen = !_isOpen;
                  }),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          widget.title,
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      Icon(
                        _isOpen
                            ? LucideIcons.chevron_up
                            : LucideIcons.chevron_down,
                      ),
                      const SizedBox(width: DesignConstants.spacingXS),
                      IconButton(
                        icon: const Icon(LucideIcons.plus),
                        color: theme.colorScheme.primary,
                        onPressed: widget.onAddFood,
                        tooltip: l10n.addFoodOption,
                      ),
                    ],
                  ),
                ),
                if (items.isNotEmpty || macroItems.isNotEmpty) ...[
                  const SizedBox(height: DesignConstants.spacingXS),
                  MacroBadgeRow(
                    kcal: mealMacros.calories.round(),
                    protein: mealMacros.protein,
                    carbs: mealMacros.carbs,
                    fat: mealMacros.fat,
                    caffeine: mealMacros.caffeine,
                    useBadges: context
                        .read<ThemeService>()
                        .useColorfulMacroBadges,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
                AnimatedCrossFade(
                  crossFadeState: _isOpen
                      ? CrossFadeState.showFirst
                      : CrossFadeState.showSecond,
                  duration: DesignConstants.expandCollapseDuration,
                  firstChild: Builder(
                    builder: (context) {
                      final mealEntriesById = context
                          .select<DiaryViewModel, Map<String, MealEntry>>(
                            (vm) => vm.mealEntriesById,
                          );

                      // Group items with a valid mealEntryId
                      final groupedByMealEntry =
                          <String, List<TrackedFoodItem>>{};
                      final standaloneItems = <TrackedFoodItem>[];
                      final groupedMacrosByMealEntry =
                          <String, List<MacroEntry>>{};
                      final standaloneMacros = <MacroEntry>[];

                      for (final item in items) {
                        final mId = item.entry.mealEntryId;
                        if (mId != null && mealEntriesById.containsKey(mId)) {
                          groupedByMealEntry
                              .putIfAbsent(mId, () => [])
                              .add(item);
                        } else {
                          standaloneItems.add(item);
                        }
                      }
                      for (final macro in macroItems) {
                        final mealId = macro.mealEntryId;
                        if (mealId != null &&
                            mealEntriesById.containsKey(mealId)) {
                          groupedMacrosByMealEntry
                              .putIfAbsent(mealId, () => [])
                              .add(macro);
                        } else {
                          standaloneMacros.add(macro);
                        }
                      }

                      // Everything inside a meal type is ordered by energy,
                      // largest first — meals and standalone entries alike, and
                      // the ingredients within a meal too. What contributed
                      // most is what the user is looking for.
                      int kcalOf(TrackedFoodItem item) =>
                          item.calculatedCalories;
                      int kcalOfGroup(List<TrackedFoodItem> group) =>
                          group.fold(0, (sum, item) => sum + kcalOf(item));
                      int kcalOfMacroGroup(List<MacroEntry> group) =>
                          group.fold(
                            0,
                            (sum, item) => sum + item.totalCalories.round(),
                          );
                      int kcalOfMeal(String id) =>
                          kcalOfGroup(groupedByMealEntry[id] ?? const []) +
                          kcalOfMacroGroup(
                            groupedMacrosByMealEntry[id] ?? const [],
                          );

                      for (final group in groupedByMealEntry.values) {
                        group.sort((a, b) => kcalOf(b).compareTo(kcalOf(a)));
                      }
                      standaloneItems.sort(
                        (a, b) => kcalOf(b).compareTo(kcalOf(a)),
                      );
                      standaloneMacros.sort(
                        (a, b) => b.totalCalories.compareTo(a.totalCalories),
                      );

                      final orderedMealIds =
                          {
                            ...groupedByMealEntry.keys,
                            ...groupedMacrosByMealEntry.keys,
                          }.toList()..sort(
                            (a, b) => kcalOfMeal(b).compareTo(kcalOfMeal(a)),
                          );

                      bool entryHasPhoto(MealEntry? entry) {
                        if (entry == null) return false;
                        for (final path in [
                          entry.photoThumbPath,
                          entry.photoPath,
                        ]) {
                          final file = MealPhotoStore.instance.resolveSync(
                            path,
                          );
                          if (file != null && file.existsSync()) return true;
                        }
                        return false;
                      }

                      final sectionItems = <({bool hasPhoto, int kcal, Widget widget})>[
                        for (final entryId in orderedMealIds)
                          (
                            hasPhoto: entryHasPhoto(mealEntriesById[entryId]),
                            kcal: kcalOfMeal(entryId),
                            widget: Builder(
                              builder: (cardCtx) {
                                Widget buildMealCard({
                                  VoidCallback? onTapDetail,
                                  bool collapsed = false,
                                }) => MealEntryCard(
                                  key: ValueKey(entryId),
                                  collapsed: collapsed,
                                  mealEntry: mealEntriesById[entryId]!,
                                  items:
                                      groupedByMealEntry[entryId] ?? const [],
                                  macroEntries:
                                      groupedMacrosByMealEntry[entryId] ??
                                      const [],
                                  onTapDetail: onTapDetail,
                                  onConfirmDeleteMeal: () async {
                                    final meal = mealEntriesById[entryId]!;
                                    final childItems =
                                        groupedByMealEntry[entryId] ??
                                        const <TrackedFoodItem>[];
                                    final childMacros =
                                        groupedMacrosByMealEntry[entryId] ??
                                        const <MacroEntry>[];
                                    final mealKcal = kcalOfMeal(entryId);
                                    return await DeleteMealEntryBottomSheet.show(
                                      context,
                                      mealTitle: meal.title ?? 'Mahlzeit',
                                      itemCount:
                                          childItems.length +
                                          childMacros.length,
                                      totalKcal: mealKcal,
                                    );
                                  },
                                  onDeleteMeal: (choice) {
                                    final meal = mealEntriesById[entryId];
                                    if (meal == null) return;
                                    final viewModel = context
                                        .read<DiaryViewModel>();
                                    viewModel.deleteMealEntry(
                                      meal.id,
                                      deleteFoodLogs:
                                          choice == DeleteMealChoice.deleteAll,
                                    );
                                  },
                                  onEditItem: widget.onEditFood,
                                  onDeleteItem: widget.onDeleteFood,
                                  onEditMacroEntry: widget.onEditMacroEntry,
                                  onDeleteMacroEntry: widget.onDeleteMacroEntry,
                                );

                                return MorphSourceScope(
                                  builder: (context, setHidden) => buildMealCard(
                                    // The flying copy is a fresh card and
                                    // therefore collapsed. Folding the
                                    // original away for the flight keeps the
                                    // two identical, so nothing flashes in the
                                    // frames where they overlap.
                                    collapsed: _morphingMealEntryId == entryId,
                                    onTapDetail: () async {
                                      await Navigator.of(context).push<bool>(
                                        CardMorphRoute(
                                          sourceContext: cardCtx,
                                          sourceBuilder: (_) => buildMealCard(),
                                          onSourceVisibilityChanged: (hidden) {
                                            setHidden(hidden);
                                            if (mounted) {
                                              setState(
                                                () => _morphingMealEntryId =
                                                    hidden ? entryId : null,
                                              );
                                            }
                                          },
                                          builder: (_) => MealEntryScreen(
                                            mealEntry:
                                                mealEntriesById[entryId]!,
                                            initialItems:
                                                groupedByMealEntry[entryId] ??
                                                const [],
                                            initialMacroEntries:
                                                groupedMacrosByMealEntry[entryId] ??
                                                const [],
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                );
                              },
                            ),
                          ),
                        for (final item in standaloneItems)
                          (
                            hasPhoto: false,
                            kcal: kcalOf(item),
                            widget: FoodEntryTile(
                              trackedItem: item,
                              onEdit: widget.onEditFood,
                              onDelete: widget.onDeleteFood,
                            ),
                          ),
                        for (final entry in standaloneMacros)
                          (
                            hasPhoto: false,
                            kcal: entry.totalCalories.round(),
                            widget: MacroEntryTile(
                              entry: entry,
                              onEdit: widget.onEditMacroEntry,
                              onDelete: widget.onDeleteMacroEntry,
                            ),
                          ),
                      ];
                      sectionItems.sort((a, b) => b.kcal.compareTo(a.kcal));

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (items.isNotEmpty || macroItems.isNotEmpty)
                            const SizedBox(height: DesignConstants.spacingS),
                          for (int i = 0; i < sectionItems.length; i++) ...[
                            if (i > 0 &&
                                !sectionItems[i - 1].hasPhoto &&
                                !sectionItems[i].hasPhoto)
                              const Divider(height: 1),
                            sectionItems[i].widget,
                          ],
                          if (solidItems.isNotEmpty) ...[
                            const SizedBox(height: DesignConstants.spacingXS),
                            TextButton(
                              style: TextButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 0,
                                  vertical: DesignConstants.spacingXS,
                                ),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                foregroundColor: theme.colorScheme.primary,
                                textStyle: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              onPressed: () =>
                                  widget.onSaveAsTemplate(solidItems, l10n),
                              child: Text(l10n.saveMealTemplateShortcut),
                            ),
                          ],
                        ],
                      );
                    },
                  ),
                  secondChild: const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _FluidsCard extends StatefulWidget {
  final VoidCallback onAddFluid;
  final Future<void> Function(FluidEntry) onEditFluid;
  final Future<void> Function(int) onDeleteFluid;

  const _FluidsCard({
    required this.onAddFluid,
    required this.onEditFluid,
    required this.onDeleteFluid,
  });

  @override
  State<_FluidsCard> createState() => _FluidsCardState();
}

class _FluidsCardState extends State<_FluidsCard> {
  bool _isOpen = false;

  bool _fluidListEquals(List<FluidEntry> a, List<FluidEntry> b) {
    if (identical(a, b)) return true;
    if (a.length != b.length) return false;
    for (int i = 0; i < a.length; i++) {
      if (a[i].id != b[i].id ||
          a[i].quantityInMl != b[i].quantityInMl ||
          a[i].timestamp != b[i].timestamp ||
          a[i].name != b[i].name ||
          a[i].kcal != b[i].kcal ||
          a[i].sugarPer100ml != b[i].sugarPer100ml ||
          a[i].caffeinePer100ml != b[i].caffeinePer100ml) {
        return false;
      }
    }
    return true;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;

    return Selector<DiaryViewModel, List<FluidEntry>>(
      selector: (context, vm) {
        return vm.fluidEntries;
      },
      shouldRebuild: (prev, next) => !_fluidListEquals(prev, next),
      builder: (context, fluids, child) {
        return RepaintBoundary(
          child: AppCardContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                InkWell(
                  onTap: () => setState(() {
                    _isOpen = !_isOpen;
                  }),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.waterHeader,
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      Icon(
                        _isOpen
                            ? LucideIcons.chevron_up
                            : LucideIcons.chevron_down,
                      ),
                      const SizedBox(width: DesignConstants.spacingXS),
                      IconButton(
                        icon: const Icon(LucideIcons.plus),
                        color: theme.colorScheme.primary,
                        onPressed: widget.onAddFluid,
                        tooltip: l10n.addLiquidOption,
                      ),
                    ],
                  ),
                ),
                if (fluids.isNotEmpty) ...[
                  const SizedBox(height: DesignConstants.spacingXS),
                  Builder(
                    builder: (ctx) {
                      int totalMl = 0;
                      int totalKcal = 0;
                      double totalSugar = 0;
                      double totalCaffeine = 0;
                      for (var entry in fluids) {
                        totalMl += entry.quantityInMl;
                        if (entry.kcal != null) totalKcal += entry.kcal!;
                        if (entry.sugarPer100ml != null) {
                          totalSugar +=
                              (entry.sugarPer100ml! / 100) * entry.quantityInMl;
                        }
                        if (entry.caffeinePer100ml != null) {
                          totalCaffeine +=
                              (entry.caffeinePer100ml! / 100) *
                              entry.quantityInMl;
                        }
                      }
                      return MacroBadgeRow(
                        kcal: totalKcal.round(),
                        sugar: totalSugar,
                        caffeine: totalCaffeine,
                        waterMl: totalMl,
                        useBadges: ctx
                            .read<ThemeService>()
                            .useColorfulMacroBadges,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w500,
                        ),
                      );
                    },
                  ),
                ],
                AnimatedCrossFade(
                  crossFadeState: _isOpen
                      ? CrossFadeState.showFirst
                      : CrossFadeState.showSecond,
                  duration: DesignConstants.expandCollapseDuration,
                  firstChild: Builder(
                    builder: (context) {
                      final sortedFluids = List<FluidEntry>.from(fluids)
                        ..sort((a, b) {
                          final kcalA = a.kcal ?? 0;
                          final kcalB = b.kcal ?? 0;
                          if (kcalA != kcalB) return kcalB.compareTo(kcalA);
                          return b.quantityInMl.compareTo(a.quantityInMl);
                        });

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (sortedFluids.isNotEmpty)
                            const SizedBox(height: DesignConstants.spacingS),
                          ...sortedFluids.asMap().entries.expand((entry) {
                            final index = entry.key;
                            final fluid = entry.value;
                            return [
                              if (index > 0) const Divider(height: 1),
                              FluidEntryTile(
                                entry: fluid,
                                onEdit: widget.onEditFluid,
                                onDelete: widget.onDeleteFluid,
                              ),
                            ];
                          }),
                        ],
                      );
                    },
                  ),
                  secondChild: const SizedBox.shrink(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
