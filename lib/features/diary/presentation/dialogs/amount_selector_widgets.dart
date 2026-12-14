import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../services/haptic_feedback_service.dart';
import '../../../../util/design_constants.dart';

/// Pill-shaped quick-amount chips matching the drink grid and filter chip palette.
class AmountPresetChips extends StatelessWidget {
  const AmountPresetChips({
    super.key,
    required this.options,
    required this.selectedValue,
    required this.onSelected,
  });

  final List<({int value, String label})> options;
  final int? selectedValue;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: DesignConstants.spacingXS,
      runSpacing: DesignConstants.spacingXS,
      children: [
        for (final option in options)
          Builder(
            builder: (context) {
              final isSelected = selectedValue == option.value;
              return Semantics(
                selected: isSelected,
                button: true,
                child: Material(
                  color: isSelected
                      ? colors.primary.withValues(alpha: 0.18)
                      : colors.onSurface.withValues(alpha: 0.06),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(100),
                    side: isSelected
                        ? BorderSide(color: colors.primary)
                        : BorderSide.none,
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () {
                      HapticFeedbackService.instance.selectionFeedback();
                      onSelected(option.value);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      child: Text(
                        option.label,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colors.onSurface,
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

/// Full-width amount input with integrated `-` and `+` stepper buttons inside
/// the text field so the container aligns edge-to-edge with adjacent cards.
class AmountStepperField extends StatelessWidget {
  const AmountStepperField({
    super.key,
    required this.controller,
    required this.labelText,
    required this.onChanged,
    required this.onDecrement,
    required this.onIncrement,
    required this.decrementTooltip,
    required this.incrementTooltip,
    this.errorText,
    this.keyboardType = const TextInputType.numberWithOptions(decimal: true),
  });

  final TextEditingController controller;
  final String labelText;
  final ValueChanged<String> onChanged;
  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;
  final String decrementTooltip;
  final String incrementTooltip;
  final String? errorText;
  final TextInputType keyboardType;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      textAlign: TextAlign.center,
      keyboardType: keyboardType,
      textInputAction: TextInputAction.done,
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: labelText,
        errorMaxLines: 2,
        errorText: errorText,
        prefixIcon: IconButton(
          tooltip: decrementTooltip,
          onPressed: onDecrement,
          icon: const Icon(LucideIcons.minus, size: 20),
        ),
        suffixIcon: IconButton(
          tooltip: incrementTooltip,
          onPressed: onIncrement,
          icon: const Icon(LucideIcons.plus, size: 20),
        ),
      ),
    );
  }
}
