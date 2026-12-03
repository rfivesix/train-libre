import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../../generated/app_localizations.dart';
import '../../../../services/unit_service.dart';
import '../../domain/models/routine_exercise.dart';
import '../../domain/models/set_template.dart';
import '../../domain/classification/exercise_log_mask.dart';
import 'set_row_style.dart';
import 'set_type_chip.dart';
import 'set_type_menu.dart';

import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../../util/time_util.dart';
import '../../../../widgets/common/platform_adaptive_pickers.dart'
    as adaptive_pickers;
import '../../../../util/design_constants.dart';
import 'log_mask_labels.dart';
import 'rpe_picker.dart';
import 'workout_keyboard_accessory_bar.dart';

enum RoutineRepInputMode { reps, range }

class RoutineSetRowWidget extends StatelessWidget {
  final int setIndex;
  final RoutineExercise routineExercise;
  final SetTemplate template;
  final int listIndex;
  final ExerciseLogMask mask;
  final TextEditingController repsController;
  final TextEditingController? repsMaxController;
  final RoutineRepInputMode repInputMode;
  final TextEditingController weightController;
  final TextEditingController rirController;
  final VoidCallback? onShowSetTypePicker;
  final ValueChanged<String>? onSetTypeChanged;
  final VoidCallback onRemoveSet;
  final bool isEditMode;

  const RoutineSetRowWidget({
    super.key,
    required this.setIndex,
    required this.routineExercise,
    required this.template,
    required this.listIndex,
    required this.mask,
    required this.repsController,
    this.repsMaxController,
    this.repInputMode = RoutineRepInputMode.reps,
    required this.weightController,
    required this.rirController,
    this.onShowSetTypePicker,
    this.onSetTypeChanged,
    required this.onRemoveSet,
    required this.isEditMode,
  });

  /// The layout still has two shapes; which one is now decided by whether the
  /// second column is a duration or a rep count, rather than by a single
  /// "is this cardio" flag that could not describe a plank.
  bool get isCardio => mask.logsDuration;

  Widget _buildInputColumn({required int flex, required Widget child}) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: child,
      ),
    );
  }

  String _formatViewRepRange() {
    final minText = repsController.text.trim();
    final maxText = repsMaxController?.text.trim() ?? '';
    if (minText.isEmpty && maxText.isEmpty) return '-';
    if (minText.isNotEmpty && maxText.isNotEmpty && minText != maxText) {
      return '$minText-$maxText';
    }
    return minText.isNotEmpty ? minText : maxText;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final showsIntensity = showsIntensityColumn(context, mask);
    final keepIntensitySpacer =
        isEditMode && keepsIntensityPlaceholder(context, mask);
    final isLightMode = Theme.of(context).brightness == Brightness.light;
    const inputTextStyle = TextStyle(fontSize: 18, fontWeight: FontWeight.bold);
    final hintStyle = TextStyle(
      color: Colors.grey.withValues(alpha: 0.5),
      fontSize: 18,
    );
    final primaryFlex = isCardio ? 3 : 2;
    final secondaryFlex = isCardio
        ? 3
        : (repInputMode == RoutineRepInputMode.range ? 4 : 2);

    Future<void> openRpe() async {
      FocusManager.instance.primaryFocus?.unfocus();
      final current = double.tryParse(
        rirController.text.trim().replaceAll(',', '.'),
      );
      final result = await showRpePicker(
        context,
        value: current,
        allowComplete: false,
      );
      if (result == null) return;
      rirController.text = result.value == null ? '' : formatRpe(result.value!);
    }

    final VoidCallback? nextToRpe =
        (showsIntensity && !isCardio && isEditMode) ? openRpe : null;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: Row(
        children: [
          SizedBox(
            width: 44,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(left: 4),
                child: SetTypeMenu(
                  currentSetType: template.setType,
                  enabled: isEditMode && onSetTypeChanged != null,
                  onSetTypeChanged: onSetTypeChanged ?? (_) {},
                  child: SetTypeChip(
                    setType: template.setType,
                    setIndex: (template.setType == 'warmup') ? null : setIndex,
                    onTap: (isEditMode && onSetTypeChanged == null)
                        ? onShowSetTypePicker
                        : null,
                  ),
                ),
              ),
            ),
          ),
          _buildInputColumn(
            flex: primaryFlex,
            child: !mask.showsPrimary
                ? const SizedBox.shrink()
                : TextFormField(
                    controller: weightController,
                    readOnly: !isEditMode,
                    textAlign: TextAlign.center,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    textInputAction: TextInputAction.next,
                    style: inputTextStyle,
                    decoration: setFieldDecoration(
                      context,
                      isEditable: isEditMode,
                      hintText: (isEditMode && !isCardio)
                          ? context.read<UnitService>().suffixFor(
                              UnitDimension.weight,
                            )
                          : '-',
                      hintStyle: hintStyle,
                    ),
                  ),
          ),
          if (isCardio) ...[
            _buildInputColumn(
              flex: secondaryFlex,
              child: TextFormField(
                controller: repsController,
                readOnly: !isEditMode || mask.logsDuration,
                textAlign: TextAlign.center,
                keyboardType: TextInputType.number,
                inputFormatters: mask.logsDuration
                    ? [TimerInputFormatter()]
                    : null,
                textInputAction: TextInputAction.next,
                style: inputTextStyle,
                decoration: setFieldDecoration(
                  context,
                  isEditable: isEditMode,
                  hintText: '00:00',
                  hintStyle: hintStyle,
                ),
                onTap: (mask.logsDuration && isEditMode)
                    ? () async {
                        final currentSeconds =
                            parsePauseDuration(repsController.text) ?? 0;
                        final newDuration = await adaptive_pickers
                            .showAdaptiveDurationPicker(
                              context: context,
                              initialDuration: Duration(
                                seconds: currentSeconds,
                              ),
                              title: l10n.durationLabel,
                              allowClear: true,
                            );
                        if (newDuration != null) {
                          final seconds = newDuration.inSeconds;
                          repsController.text = seconds > 0
                              ? formatPauseDuration(seconds)
                              : '';
                        }
                      }
                    : null,
              ),
            ),
          ] else ...[
            _buildInputColumn(
              flex: secondaryFlex,
              child: !mask.showsSecondary
                  ? const SizedBox.shrink()
                  : repInputMode == RoutineRepInputMode.range
                  ? (isEditMode
                        ? Row(
                            children: [
                              Expanded(
                                child: TextFormField(
                                  controller: repsController,
                                  textAlign: TextAlign.center,
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                  ],
                                  textInputAction: TextInputAction.next,
                                  style: inputTextStyle,
                                  decoration: setFieldDecoration(
                                    context,
                                    isEditable: true,
                                    hintText: '-',
                                    hintStyle: hintStyle,
                                  ),
                                ),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 3,
                                ),
                                child: Text(
                                  l10n.repRangeSeparator,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: WorkoutKeyboardNextAction(
                                  onNext: nextToRpe,
                                  child: TextFormField(
                                    controller: repsMaxController,
                                    textAlign: TextAlign.center,
                                    keyboardType: TextInputType.number,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                    ],
                                    textInputAction: TextInputAction.next,
                                    style: inputTextStyle,
                                    decoration: setFieldDecoration(
                                      context,
                                      isEditable: true,
                                      hintText: '-',
                                      hintStyle: hintStyle,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          )
                        : ListenableBuilder(
                            listenable: Listenable.merge([
                              repsController,
                              ?repsMaxController,
                            ]),
                            builder: (context, _) {
                              final text = _formatViewRepRange();
                              return SizedBox(
                                height: 36,
                                child: Center(
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      text,
                                      style: text == '-'
                                          ? hintStyle.copyWith(
                                              fontWeight: FontWeight.bold,
                                            )
                                          : inputTextStyle,
                                    ),
                                  ),
                                ),
                              );
                            },
                          ))
                  : WorkoutKeyboardNextAction(
                      onNext: nextToRpe,
                      child: TextFormField(
                        controller: repsController,
                        readOnly: !isEditMode,
                        textAlign: TextAlign.center,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        textInputAction: TextInputAction.next,
                        style: inputTextStyle,
                        decoration: setFieldDecoration(
                          context,
                          isEditable: isEditMode,
                          hintText: '-',
                          hintStyle: hintStyle,
                        ),
                      ),
                    ),
            ),
          ],
          if (showsIntensity || keepIntensitySpacer)
            if (isCardio && showsIntensity)
              _buildInputColumn(
                flex: 2,
                child: TextFormField(
                  controller: rirController,
                  readOnly: !isEditMode,
                  textAlign: TextAlign.center,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) =>
                      FocusManager.instance.primaryFocus?.unfocus(),
                  style: inputTextStyle,
                  decoration: setFieldDecoration(
                    context,
                    isEditable: isEditMode,
                    hintText: '-',
                    hintStyle: hintStyle,
                  ),
                ),
              )
            else
              SizedBox(
                width: 44,
                child: !showsIntensity
                    ? const SizedBox.shrink()
                    : Center(
                        child: ListenableBuilder(
                          listenable: rirController,
                          builder: (context, _) {
                            final raw = rirController.text.trim();
                            final parsed = double.tryParse(
                              raw.replaceAll(',', '.'),
                            );
                            final display = parsed != null
                                ? formatRpe(parsed)
                                : raw;
                            return Tooltip(
                              message: l10n.rpeEffortTitle,
                              child: Material(
                                color: isLightMode
                                    ? DesignConstants
                                          .summaryCardSecondaryLightMode
                                    : DesignConstants.summaryCardDarkMode,
                                borderRadius: BorderRadius.circular(
                                  DesignConstants.borderRadiusS,
                                ),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(
                                    DesignConstants.borderRadiusS,
                                  ),
                                  onTap: isEditMode ? openRpe : null,
                                  child: SizedBox(
                                    width: 36,
                                    height: 36,
                                    child: Center(
                                      child: display.isEmpty
                                          ? const Icon(
                                              LucideIcons.gauge,
                                              size: 22,
                                              color: Colors.grey,
                                            )
                                          : Text(
                                              display,
                                              style: const TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
              ),
          if (isEditMode)
            SizedBox(
              width: 48,
              child: IconButton(
                padding: const EdgeInsets.only(right: 4),
                alignment: Alignment.centerRight,
                tooltip: l10n.delete,
                icon: const Icon(
                  LucideIcons.trash,
                  color: DesignConstants.brandRedColor,
                ),
                onPressed: onRemoveSet,
              ),
            ),
        ],
      ),
    );
  }
}
