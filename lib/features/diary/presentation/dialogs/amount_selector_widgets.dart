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

/// Full-width amount input with integrated `-` / `+` steppers and the unit
/// placed inline right next to the numeric value without a floating field label.
class AmountStepperField extends StatefulWidget {
  const AmountStepperField({
    super.key,
    required this.controller,
    required this.unit,
    required this.onChanged,
    required this.onDecrement,
    required this.onIncrement,
    required this.decrementTooltip,
    required this.incrementTooltip,
    this.errorText,
    this.keyboardType = const TextInputType.numberWithOptions(decimal: true),
  });

  final TextEditingController controller;
  final String unit;
  final ValueChanged<String> onChanged;
  final VoidCallback? onDecrement;
  final VoidCallback? onIncrement;
  final String decrementTooltip;
  final String incrementTooltip;
  final String? errorText;
  final TextInputType keyboardType;

  @override
  State<AmountStepperField> createState() => _AmountStepperFieldState();
}

class _AmountStepperFieldState extends State<AmountStepperField> {
  final FocusNode _focusNode = FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_onFocusChange)
      ..dispose();
    super.dispose();
  }

  void _onFocusChange() {
    if (mounted && _focused != _focusNode.hasFocus) {
      setState(() => _focused = _focusNode.hasFocus);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final fillColor =
        theme.inputDecorationTheme.fillColor ??
        (isDark ? const Color(0xFF2C2C2E) : const Color(0xFFF2F2F7));
    final hasError = widget.errorText != null;
    final border = hasError
        ? Border.all(color: theme.colorScheme.error, width: 1.5)
        : _focused
        ? Border.all(color: theme.colorScheme.primary, width: 2)
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          constraints: const BoxConstraints(minHeight: 48),
          decoration: BoxDecoration(
            color: fillColor,
            borderRadius: BorderRadius.circular(DesignConstants.borderRadiusM),
            border: border,
          ),
          child: Row(
            children: [
              IconButton(
                tooltip: widget.decrementTooltip,
                onPressed: widget.onDecrement,
                icon: const Icon(LucideIcons.minus, size: 20),
              ),
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _focusNode.requestFocus(),
                  child: Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Flexible(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minWidth: 28),
                            child: IntrinsicWidth(
                              child: TextField(
                                controller: widget.controller,
                                focusNode: _focusNode,
                                textAlign: TextAlign.center,
                                keyboardType: widget.keyboardType,
                                textInputAction: TextInputAction.done,
                                onChanged: widget.onChanged,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                ),
                                decoration: const InputDecoration(
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  errorBorder: InputBorder.none,
                                  focusedErrorBorder: InputBorder.none,
                                  filled: false,
                                  isDense: true,
                                  contentPadding: EdgeInsets.zero,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          widget.unit,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              IconButton(
                tooltip: widget.incrementTooltip,
                onPressed: widget.onIncrement,
                icon: const Icon(LucideIcons.plus, size: 20),
              ),
            ],
          ),
        ),
        if (widget.errorText != null)
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 12, right: 12),
            child: Text(
              widget.errorText!,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
              maxLines: 2,
            ),
          ),
      ],
    );
  }
}
