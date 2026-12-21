import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../generated/app_localizations.dart';
import '../../../../services/unit_service.dart';
import '../../../../services/theme_service.dart';
import '../../domain/classification/exercise_log_mask.dart';
import '../../domain/models/set_log.dart';

import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../../util/time_util.dart';
import '../../../../widgets/common/platform_adaptive_pickers.dart'
    as adaptive_pickers;
import '../../../../util/design_constants.dart';
import 'log_mask_labels.dart';
import 'rpe_picker.dart';
import 'set_row_style.dart';
import 'set_type_chip.dart';
import 'set_type_menu.dart';
import 'workout_keyboard_accessory_bar.dart';

/// A single row representing a set within an exercise log.
/// Supports both view mode and edit mode (via nullable text controllers).
class WorkoutLogSetRow extends StatelessWidget {
  final SetLog setLog;
  final int workingSetIndex;
  final String exerciseName;
  final bool isEditMode;
  final ExerciseLogMask mask;

  /// The user's body weight on the day of this workout, when recorded. Only
  /// used to value body-weight and assisted sets; null shows no e1RM for
  /// those rather than a wrong one.
  final double? bodyweightKg;
  final TextEditingController? weightController;
  final TextEditingController? repsController;
  final TextEditingController? rirController;
  final VoidCallback? onDelete;
  final VoidCallback? onSetTypeTap;
  final ValueChanged<String>? onSetTypeChanged;

  const WorkoutLogSetRow({
    super.key,
    required this.setLog,
    required this.workingSetIndex,
    required this.exerciseName,
    required this.isEditMode,
    required this.mask,
    this.bodyweightKg,
    this.weightController,
    this.repsController,
    this.rirController,
    this.onDelete,
    this.onSetTypeTap,
    this.onSetTypeChanged,
  });

  /// True where the old flag was: distance in one column, duration in the other.
  bool get isCardio => mask.logsDistance && mask.logsDuration;

  Widget _buildInputColumn({required int flex, required Widget child}) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final mask = this.mask.withSnapshotMode(setLog.progression.loadMode?.name);
    final setType = setLog.setType;
    final unitService = context.read<UnitService>();
    final showsIntensity = showsIntensityColumn(context, mask);
    final keepIntensitySpacer =
        isEditMode && keepsIntensityPlaceholder(context, mask);
    final isLightMode = Theme.of(context).brightness == Brightness.light;
    final primaryFlex = mask.logsDuration ? 3 : 2;
    final secondaryFlex = mask.logsDuration ? 3 : 2;
    const inputTextStyle = TextStyle(fontSize: 18, fontWeight: FontWeight.bold);
    final hintStyle = TextStyle(
      color: Colors.grey.withValues(alpha: 0.5),
      fontSize: 18,
    );

    Future<void> openRpe() async {
      final ctrl = rirController;
      if (ctrl == null) return;
      FocusManager.instance.primaryFocus?.unfocus();
      final current = double.tryParse(ctrl.text.trim().replaceAll(',', '.'));
      final result = await showRpePicker(
        context,
        value: current,
        allowComplete: false,
      );
      if (result == null) return;
      ctrl.text = result.value == null ? '' : formatRpe(result.value!);
    }

    final VoidCallback? nextToRpe =
        (showsIntensity &&
            !mask.logsDistance &&
            isEditMode &&
            rirController != null)
        ? openRpe
        : null;

    // View Values
    String val1Display, val2Display;
    if (mask.logsDistance) {
      val1Display = setLog.distanceKm == null
          ? '-'
          : setLog.distanceKm!
                .toStringAsFixed(3)
                .replaceAll(RegExp(r'0*$'), '')
                .replaceAll(RegExp(r'\.$'), '');
    } else if (mask.showsPrimary) {
      val1Display = setLog.weightKg == null
          ? '-'
          : unitService.formatDisplayWeight(setLog.weightKg!);
    } else {
      val1Display = '';
    }

    if (mask.logsDuration) {
      final sec = setLog.durationSeconds ?? 0;
      val2Display = sec > 0 ? formatPauseDuration(sec) : '-';
    } else if (mask.showsSecondary) {
      val2Display = setLog.reps?.toString() ?? '-';
    } else {
      val2Display = '';
    }

    final currentSetE1rm = _calculateBrzyckiE1rm(setLog);
    final showCurrentSetE1rm =
        (context.watch<ThemeService?>()?.showWorkoutE1rm ?? false) &&
        mask.logsWeight &&
        mask.logsReps &&
        currentSetE1rm != null;
    final bool hasPR =
        setLog.isMaxWeightPR ||
        setLog.isMaxVolumePR ||
        setLog.isMaxEst1RMPR ||
        setLog.isMaxDistancePR ||
        setLog.isMaxDurationPR ||
        setLog.isFastestPacePR;

    Widget buildRpeTile(String display) => Tooltip(
      message: l10n.rpeEffortTitle,
      child: Material(
        color: isLightMode
            ? DesignConstants.summaryCardSecondaryLightMode
            : DesignConstants.summaryCardDarkMode,
        borderRadius: BorderRadius.circular(DesignConstants.borderRadiusS),
        child: InkWell(
          borderRadius: BorderRadius.circular(DesignConstants.borderRadiusS),
          onTap: (isEditMode && rirController != null) ? openRpe : null,
          child: SizedBox(
            width: 36,
            height: 36,
            child: Center(
              child: display.isEmpty
                  ? const Icon(LucideIcons.gauge, size: 22, color: Colors.grey)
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

    final rowContent = Row(
      children: [
        // 1. SET NUMBER
        SizedBox(
          width: 44,
          child: Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.only(left: 4),
              child: onSetTypeChanged != null
                  ? SetTypeMenu(
                      currentSetType: setType,
                      enabled: isEditMode,
                      onSetTypeChanged: onSetTypeChanged!,
                      child: SetTypeChip(
                        setType: setType,
                        setIndex: workingSetIndex,
                      ),
                    )
                  : SetTypeChip(
                      setType: setType,
                      setIndex: workingSetIndex,
                      onTap: isEditMode ? onSetTypeTap : null,
                    ),
            ),
          ),
        ),

        // 2. INPUT 1: WEIGHT / ADDED WEIGHT / ASSISTANCE / DISTANCE
        _buildInputColumn(
          flex: primaryFlex,
          child: !mask.showsPrimary
              ? const SizedBox.shrink()
              : isEditMode
              ? TextFormField(
                  key: ValueKey('weight_input_${setLog.id}'),
                  controller: weightController,
                  textAlign: TextAlign.center,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  textInputAction: TextInputAction.next,
                  style: inputTextStyle,
                  decoration: setFieldDecoration(
                    context,
                    isEditable: true,
                    hintText: '-',
                    hintStyle: hintStyle,
                  ),
                )
              : Text(
                  val1Display,
                  textAlign: TextAlign.center,
                  style: inputTextStyle,
                ),
        ),

        // 3. INPUT 2: REPS / TIME
        _buildInputColumn(
          flex: secondaryFlex,
          child: !mask.showsSecondary
              ? const SizedBox.shrink()
              : isEditMode
              ? WorkoutKeyboardNextAction(
                  onNext: nextToRpe,
                  child: TextFormField(
                    controller: repsController,
                    readOnly: mask.logsDuration,
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    inputFormatters: mask.logsDuration
                        ? [TimerInputFormatter()]
                        : [FilteringTextInputFormatter.digitsOnly],
                    textInputAction: TextInputAction.next,
                    style: inputTextStyle,
                    decoration: setFieldDecoration(
                      context,
                      isEditable: true,
                      hintText: mask.logsDuration ? '00:00' : '-',
                      hintStyle: hintStyle,
                    ),
                    onTap: mask.logsDuration
                        ? () async {
                            final currentSeconds =
                                parsePauseDuration(
                                  repsController?.text ?? '',
                                ) ??
                                0;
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
                              repsController?.text = seconds > 0
                                  ? formatPauseDuration(seconds)
                                  : '';
                            }
                          }
                        : null,
                  ),
                )
              : Text(
                  val2Display,
                  textAlign: TextAlign.center,
                  style: inputTextStyle,
                ),
        ),

        // 4. INPUT 3: RPE / CARDIO INTENSITY
        if (showsIntensity || keepIntensitySpacer)
          if (mask.logsDistance && showsIntensity)
            _buildInputColumn(
              flex: 2,
              child: isEditMode
                  ? TextFormField(
                      controller: rirController,
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted: (_) =>
                          FocusManager.instance.primaryFocus?.unfocus(),
                      style: inputTextStyle,
                      decoration: setFieldDecoration(
                        context,
                        isEditable: true,
                        hintText: '-',
                        hintStyle: hintStyle,
                      ),
                    )
                  : Text(
                      setLog.rir?.toString() ?? '-',
                      textAlign: TextAlign.center,
                      style: inputTextStyle.copyWith(color: Colors.grey),
                    ),
            )
          else
            SizedBox(
              width: 44,
              child: !showsIntensity
                  ? const SizedBox.shrink()
                  : Center(
                      child: (isEditMode && rirController != null)
                          ? ListenableBuilder(
                              listenable: rirController!,
                              builder: (context, _) {
                                final raw = rirController!.text.trim();
                                final parsed = double.tryParse(
                                  raw.replaceAll(',', '.'),
                                );
                                final display = parsed != null
                                    ? formatRpe(parsed)
                                    : raw;
                                return buildRpeTile(display);
                              },
                            )
                          : buildRpeTile(
                              setLog.rpe != null
                                  ? formatRpe(setLog.rpe!)
                                  : (setLog.rir != null
                                        ? formatRpe(10 - setLog.rir!)
                                        : ''),
                            ),
                    ),
            ),

        // 5. DELETE (edit mode only)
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
              onPressed: onDelete,
            ),
          ),
      ],
    );

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: rowContent,
        ),
        if (showCurrentSetE1rm || hasPR)
          Padding(
            padding: const EdgeInsets.only(right: 12.0, bottom: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (hasPR) ...[
                  _buildPRBadge(context, setLog),
                  if (showCurrentSetE1rm) const SizedBox(width: 8),
                ],
                if (showCurrentSetE1rm)
                  Text(
                    '${unitService.formatDisplayWeight(currentSetE1rm)} ${unitService.suffixFor(UnitDimension.weight)}',
                    style: TextStyle(
                      color: setComparisonTextColor(context),
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  bool _isQualifyingSetForE1rm(SetLog setLog) {
    final reps = setLog.reps;
    final weight = setLog.weightKg;
    final isWarmup = setLog.setType == 'warmup';
    final isCompleted = setLog.isCompleted == true;

    if (isWarmup) return false;
    if (!isCompleted) return false;
    // A positive *effective* load, not a positive typed number: a pull-up
    // has no weight in the column and still lifts the user.
    final load = mask.effectiveLoadKg(weight, bodyweightKg);
    if (load == null || load <= 0) return false;
    if (reps == null || reps <= 0 || reps > 10) return false;

    return true;
  }

  double? _calculateBrzyckiE1rm(SetLog setLog) {
    if (!_isQualifyingSetForE1rm(setLog)) {
      return null;
    }

    // Through the mask, so an assistance machine is read as body weight minus
    // the number entered rather than as the number itself. Null when there is
    // no body weight to work back from, which shows nothing instead of a
    // figure that moves the wrong way.
    return mask.estimatedOneRepMax(
      loggedWeightKg: setLog.weightKg,
      reps: setLog.reps,
      bodyweightKg: bodyweightKg,
    );
  }

  Widget _buildPRBadge(BuildContext context, SetLog setLog) {
    final l10n = AppLocalizations.of(context)!;
    final unitService = context.read<UnitService>();
    String label = l10n.newPersonalRecordLabel;

    if (setLog.isMaxWeightPR && setLog.weightPRDiff != null) {
      label =
          "+${unitService.formatDisplayWeight(setLog.weightPRDiff!)} ${unitService.suffixFor(UnitDimension.weight)}";
    } else if (setLog.isMaxEst1RMPR && setLog.est1rmPRDiff != null) {
      label =
          "+${unitService.formatDisplayWeight(setLog.est1rmPRDiff!)} ${unitService.suffixFor(UnitDimension.weight)} (1RM)";
    } else if (setLog.isMaxVolumePR && setLog.volumePRDiff != null) {
      label =
          "+${setLog.volumePRDiff!.toStringAsFixed(0)} ${unitService.suffixFor(UnitDimension.weight)} (Vol)";
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.amber.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.amber.withValues(alpha: 0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(LucideIcons.trophy, color: Colors.amber, size: 14),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              color: Colors.amber,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}
