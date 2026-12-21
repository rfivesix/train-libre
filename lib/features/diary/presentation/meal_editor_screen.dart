import 'package:material_ui/material_ui.dart';

import '../../../util/design_constants.dart';

import '../../../generated/app_localizations.dart';

import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../widgets/common/common.dart';
import '../../../widgets/common/app_button.dart';
import '../../../widgets/common/global_app_bar.dart';
import '../../../widgets/common/summary_card.dart';

import 'dart:async';

import '../../../services/telemetry/telemetry_service.dart';

enum MealType { breakfast, lunch, dinner, snack }

extension MealTypeTimeExtension on MealType {
  /// Maps the current device hour to the most logical meal type.
  ///
  /// * 05:00 - 10:59 -> MealType.breakfast
  /// * 11:00 - 15:59 -> MealType.lunch
  /// * 16:00 - 20:59 -> MealType.dinner
  /// * 21:00 - 04:59 -> MealType.snack
  static MealType fromCurrentTime() => fromDateTime(DateTime.now());

  static MealType fromDateTime(DateTime time) {
    final hour = time.hour;
    if (hour >= 5 && hour < 11) {
      return MealType.breakfast;
    } else if (hour >= 11 && hour < 16) {
      return MealType.lunch;
    } else if (hour >= 16 && hour < 21) {
      return MealType.dinner;
    } else {
      return MealType.snack;
    }
  }

  /// Converts the enum to its database/localization identifier key.
  String get toMealTypeKey {
    switch (this) {
      case MealType.breakfast:
        return 'mealtypeBreakfast';
      case MealType.lunch:
        return 'mealtypeLunch';
      case MealType.dinner:
        return 'mealtypeDinner';
      case MealType.snack:
        return 'mealtypeSnack';
    }
  }
}

/// A screen for creating or editing the basic metadata of a meal.
///
/// Allows users to specify a name and categorise the meal by [MealType].
class MealEditorScreen extends StatefulWidget {
  /// Initial name for the meal if editing.
  final String? initialName;

  /// The type of meal (e.g., breakfast, lunch).
  final MealType initialType;

  const MealEditorScreen({
    super.key,
    this.initialName,
    this.initialType = MealType.lunch,
  });

  @override
  State<MealEditorScreen> createState() => _MealEditorScreenState();
}

class _MealEditorScreenState extends State<MealEditorScreen> {
  late final TextEditingController _nameCtrl;
  late MealType _type;
  bool _saving = false;

  bool get _canSave =>
      !_saving && _nameCtrl.text.trim().isNotEmpty; // simpel & robust

  @override
  void initState() {
    super.initState();
    unawaited(
      TelemetryService.instance.trackScreenView(
        screenName: ScreenName.mealEditor,
      ),
    );
    _nameCtrl = TextEditingController(text: widget.initialName ?? '');
    _type = widget.initialType;
    _nameCtrl.addListener(() => setState(() {})); // Update button state
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  Future<void> _onSave() async {
    if (!_canSave) return;
    setState(() => _saving = true);

    try {
      // Later: repo/DB call (insert/update).
      // For now: simulate success and return.
      await Future.delayed(const Duration(milliseconds: 150));
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      debugPrint('Error saving meal: $e');
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.error)));
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlobalAppBar(
        title: l10n.mealsEdit,
        actions: [
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: DesignConstants.spacingS,
              vertical: 6,
            ),
            child: AppButton.primary(
              onPressed: _canSave ? _onSave : null,
              label: l10n.save,
              tooltip: l10n.save,
              isLoading: _saving,
            ),
          ),
        ],
      ),
      body: ListView(
        padding: EdgeInsets.fromLTRB(
          DesignConstants.spacingL,
          MediaQuery.paddingOf(context).top +
              kToolbarHeight +
              DesignConstants.spacingL,
          DesignConstants.spacingL,
          DesignConstants.spacingL,
        ),
        children: [
          TextField(
            controller: _nameCtrl,
            textInputAction: TextInputAction.done,
            decoration: InputDecoration(
              labelText: l10n.mealNameLabel,
              hintText: l10n.mealEditorHintExample,
            ),
            onSubmitted: (_) => _onSave(),
          ),
          const SizedBox(height: DesignConstants.spacingM),
          PlatformAdaptiveDropdownFormField<MealType>(
            initialValue: _type,
            onChanged: (v) => setState(() => _type = v ?? _type),
            decoration: InputDecoration(labelText: l10n.mealTypeLabel),
            items: MealType.values
                .map(
                  (t) =>
                      DropdownMenuItem(value: t, child: Text(_label(t, l10n))),
                )
                .toList(),
          ),
          const SizedBox(height: DesignConstants.spacingXL),
          // Placeholder: later ingredients/per-ingredient display
          SummaryCard(
            padding: EdgeInsets.zero,
            child: ListTile(
              title: Text(l10n.mealIngredientsTitle),
              subtitle: Text(l10n.mealEditorNoIngredientsYet),
              trailing: IconButton(
                tooltip: l10n.add_button,
                icon: const Icon(LucideIcons.plus),
                onPressed: () {
                  // Later: open product picker
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String _label(MealType t, AppLocalizations l10n) {
  switch (t) {
    case MealType.breakfast:
      return l10n.mealtypeBreakfast;
    case MealType.lunch:
      return l10n.mealtypeLunch;
    case MealType.dinner:
      return l10n.mealtypeDinner;
    case MealType.snack:
      return l10n.mealtypeSnack;
  }
}
