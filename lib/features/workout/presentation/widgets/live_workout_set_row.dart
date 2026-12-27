import '../../../../widgets/common/platform_adaptive_pickers.dart'
    as adaptive_pickers;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../../generated/app_localizations.dart';
import '../../../../services/haptic_feedback_service.dart';
import '../../../../services/unit_service.dart';
import '../../../../services/theme_service.dart';
import '../../domain/classification/exercise_log_mask.dart';
import '../../domain/classification/workout_set_position.dart';
import 'log_mask_labels.dart';
import '../../domain/models/set_log.dart';
import '../../domain/models/set_template.dart';
import '../live_workout_view_model.dart';

import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../../util/time_util.dart';
import '../../../../util/design_constants.dart';
import 'generated_value_morph.dart';
import 'set_row_style.dart';
import 'rpe_picker.dart';
import 'set_type_chip.dart';
import 'set_type_menu.dart';
import 'pr_sparkle_burst.dart';
import 'workout_keyboard_accessory_bar.dart';

/// An interactive row representing a single set in an active workout session.
///
/// Supports text fields for weight/distance, reps/time, RIR/intensity, type selections,
/// personal record tags, last session copy shortcuts, and swipe-to-delete actions.
class LiveWorkoutSetRow extends StatelessWidget {
  final int setIndex;
  final int rowIndex;
  final int templateId;
  final SetLog setLog;
  final List<SetLog> lastPerfSets;
  final List<String> currentSetTypes;
  final SetTemplate template;
  final LiveWorkoutViewModel manager;

  /// Which two inputs this row shows, and what they mean. Replaces the single
  /// `isCardio` flag, which could only say "distance and time" or "weight and
  /// reps" and had no way to express a plank or a pull-up.
  final ExerciseLogMask mask;
  final bool hideAddedWeight;

  /// The user's current body weight, when recorded. See
  /// [WorkoutLogSetRow.bodyweightKg].
  final double? bodyweightKg;

  const LiveWorkoutSetRow({
    super.key,
    required this.setIndex,
    required this.rowIndex,
    required this.templateId,
    required this.setLog,
    required this.lastPerfSets,
    required this.currentSetTypes,
    required this.template,
    required this.manager,
    required this.mask,
    this.hideAddedWeight = false,
    this.bodyweightKg,
  });

  /// True where the old flag was: the row logs a distance and a duration.
  bool get isCardio => mask.logsDistance && mask.logsDuration;

  /// Column widths, shared with the heading above the row.
  SetRowFlex get flex => SetRowFlex.forMask(mask);

  Widget _buildInputColumn({required int flex, required Widget child}) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: child,
      ),
    );
  }

  void _removeSet(int templateId) {
    manager.removeSet(templateId);
  }

  void _changeSetType(int templateId, String newType) {
    manager.updateSet(templateId, setType: newType);
  }

  bool _isQualifyingSetForE1rm(
    SetLog setLog, {
    required bool requireCompleted,
  }) {
    final reps = setLog.reps;
    final weight = setLog.weightKg;
    final isWarmup = setLog.setType == 'warmup';
    final isCompleted = setLog.isCompleted == true;

    if (isWarmup) return false;
    if (requireCompleted && !isCompleted) return false;
    // A positive *effective* load, not a positive typed number: a pull-up
    // has no weight in the column and still lifts the user.
    final load = mask.effectiveLoadKg(weight, bodyweightKg);
    if (load == null || load <= 0) return false;
    if (reps == null || reps <= 0 || reps > 10) return false;

    return true;
  }

  double? _calculateBrzyckiE1rm(
    SetLog setLog, {
    required bool requireCompleted,
  }) {
    if (!_isQualifyingSetForE1rm(setLog, requireCompleted: requireCompleted)) {
      return null;
    }

    return mask.estimatedOneRepMax(
      loggedWeightKg: setLog.weightKg,
      reps: setLog.reps,
      bodyweightKg: bodyweightKg,
    );
  }

  Widget _buildPRBadge(SetLog setLog, BuildContext context) {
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
          "+${unitService.formatDisplayWeight(setLog.volumePRDiff!, fractionDigits: 0)} ${unitService.suffixFor(UnitDimension.weight)} (Vol)";
    }

    final badge = Tooltip(
      message: l10n.prBadgeTooltip,
      child: Container(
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
      ),
    );
    if (!manager.isCelebratingPr(templateId) ||
        MediaQuery.disableAnimationsOf(context)) {
      return badge;
    }
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 900),
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) => Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: PrSparkleBurst(
              progress: value,
              color: Colors.amber,
              accentColor: Theme.of(context).colorScheme.primary,
            ),
          ),
          Transform.scale(
            scale: 1 + 0.16 * (1 - (2 * value - 1).abs()),
            child: child,
          ),
        ],
      ),
      child: badge,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final log =
        context.select<LiveWorkoutViewModel, SetLog?>(
          (vm) => vm.setLogs[templateId],
        ) ??
        setLog;
    final timerState = context
        .select<LiveWorkoutViewModel, ({int? activeId, int elapsed})>(
          (vm) => (
            activeId: vm.activeSetTimerId,
            elapsed: vm.setTimerElapsedSeconds(templateId),
          ),
        );
    final mask = this.mask.withSnapshotMode(log.progression.loadMode?.name);
    final bool isCompleted = log.isCompleted ?? false;
    final bool setTimerRunning = timerState.activeId == templateId;
    final bool canTimeCurrentSet = manager.nextOpenTemplateId == templateId;
    final unitService = context.read<UnitService>();
    final showsIntensity = showsIntensityColumn(context, mask);

    Future<void> openRpe() async {
      FocusManager.instance.primaryFocus?.unfocus();
      final current = manager.setLogs[templateId] ?? log;
      final result = await showRpePicker(
        context,
        value:
            current.rpe ??
            (current.rir == null ? null : (10 - current.rir!).toDouble()),
        allowComplete: true,
      );
      if (result == null) return;
      await manager.updateSet(
        templateId,
        rpe: result.value,
        clearRpe: result.value == null,
        clearRir: true,
        isCompleted: result.complete ? true : null,
      );
    }

    final isLightMode = Theme.of(context).brightness == Brightness.light;
    final suggestionMorphColor = isLightMode ? Colors.black : Colors.white;
    final Color? textColor = isCompleted
        ? (isLightMode ? Colors.black : Colors.white)
        : null;
    final comparisonTextColor = setComparisonTextColor(context);

    // Hint Logic
    String weightHint = '0';
    String repHint = '0';
    final targetEffort = isCardio
        ? template.targetRir?.toDouble()
        : (template.targetRpe ??
              (template.targetRir == null
                  ? null
                  : (10 - template.targetRir!).toDouble()));
    final String rirHint = isCompleted || targetEffort == null
        ? '-'
        : formatRpe(targetEffort);

    final double tWeight = template.targetWeight ?? 0.0;
    weightHint = switch (mask.primary) {
      LogField.distance => '-',
      // An added-weight column starts empty, not at zero: empty means "just
      // me", and the set still counts with the user's full body weight. A
      // zero would claim the pull-up moved nothing.
      LogField.addedWeight =>
        tWeight > 0
            ? unitService.formatDisplayWeight(tWeight, fractionDigits: 2)
            : '–',
      LogField.assistance => '-0',
      _ =>
        tWeight > 0
            ? unitService
                  .convertDisplayValue(tWeight, UnitDimension.weight)
                  .toStringAsFixed(1)
                  .replaceAll('.0', '')
            : '0',
    };
    repHint = mask.logsDuration
        ? '00:00'
        : ((template.targetReps?.isNotEmpty == true)
              ? template.targetReps!
              : '0');

    final lastPerformanceIndex = WorkoutSetPositionMapper.matchingPreviousIndex(
      currentSetTypes: currentSetTypes,
      currentIndex: rowIndex,
      previousSetTypes: lastPerfSets.map((set) => set.setType).toList(),
    );
    final lastPerformance = lastPerformanceIndex == null
        ? null
        : lastPerfSets[lastPerformanceIndex];
    final suggestionKey = manager.suggestionAppearanceKey(templateId);

    final rowContent = Row(
      children: [
        // 1. SET NUMBER
        Expanded(
          flex: flex.index,
          child: Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.only(left: 4),
              child: SetTypeMenu(
                currentSetType: log.setType,
                enabled: !isCompleted,
                onSetTypeChanged: (newType) =>
                    _changeSetType(templateId, newType),
                child: SetTypeChip(
                  setType: log.setType,
                  setIndex: setIndex,
                  isCompleted: isCompleted,
                ),
              ),
            ),
          ),
        ),

        // 2. LAST PERFORMANCE (tap to apply)
        Expanded(
          flex: flex.lastTime,
          child: GestureDetector(
            onTap: (!isCompleted && lastPerformance != null)
                ? () {
                    final lastSet = lastPerformance;
                    double? metricWeight;
                    double? distance;
                    int? reps;
                    int? duration;

                    // Copies whatever this exercise actually logs. The
                    // cell now shows a duration for a plank, so tapping
                    // it has to apply one rather than a weight the row
                    // never had.
                    if (mask.logsDistance) {
                      if (lastSet.distanceKm != null) {
                        distance = lastSet.distanceKm;
                        manager.weightControllers[templateId]?.text = lastSet
                            .distanceKm!
                            .toStringAsFixed(3)
                            .replaceAll(RegExp(r'0*$'), '')
                            .replaceAll(RegExp(r'\.$'), '');
                      }
                    } else if (mask.showsPrimary && lastSet.weightKg != null) {
                      final displayWeight = unitService
                          .convertDisplayValue(
                            lastSet.weightKg!,
                            UnitDimension.weight,
                          )
                          .toStringAsFixed(1)
                          .replaceAll('.0', '');
                      manager.weightControllers[templateId]?.text =
                          displayWeight;
                      metricWeight = lastSet.weightKg;
                      if (manager.isSetSuggested(templateId)) {
                        manager.markSetOverridden(templateId);
                      }
                    }

                    if (mask.logsDuration) {
                      if (lastSet.durationSeconds != null) {
                        duration = lastSet.durationSeconds;
                        manager.repsControllers[templateId]?.text =
                            formatPauseDuration(duration);
                      }
                    } else if (mask.logsReps && lastSet.reps != null) {
                      manager.repsControllers[templateId]?.text = lastSet.reps
                          .toString();
                      reps = lastSet.reps;
                    }

                    // Explicitly propagate and bind to the underlying state model
                    manager.updateSet(
                      templateId,
                      weight: metricWeight,
                      reps: reps,
                      distance: distance,
                      duration: duration,
                    );

                    HapticFeedbackService.instance.selectionFeedback();
                  }
                : null,
            // Shrinks rather than truncates. Widening the column covers the
            // ordinary cardio row, but "12.5 km · 1:02:33" in an imperial
            // locale will outgrow any fixed width, and half a value with an
            // ellipsis after it is worse than the whole value set smaller.
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                LogMaskLabels.lastPerformance(
                  mask,
                  lastPerformance,
                  AppLocalizations.of(context)!,
                  unitService,
                ),
                textAlign: TextAlign.center,
                maxLines: 1,
                style: TextStyle(
                  color: comparisonTextColor,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ),

        // 3. INPUT 1: WEIGHT / ADDED WEIGHT / ASSISTANCE / DISTANCE
        if (!hideAddedWeight || mask.primary != LogField.addedWeight)
          _buildInputColumn(
            flex: flex.primary,
            child: !mask.showsPrimary
                // A plank has nothing to put here. An empty box invites a
                // number that would mean nothing.
                ? const SizedBox.shrink()
                : Builder(
                    builder: (context) {
                      final isSuggested =
                          manager.isSetSuggested(templateId) && !isCompleted;
                      return GeneratedValueMorph(
                        suggestionKey: suggestionKey,
                        value:
                            manager.weightControllers[templateId]?.text ?? '',
                        accentColor: suggestionMorphColor,
                        restingColor:
                            textColor ??
                            Theme.of(context).colorScheme.onSurface,
                        morphTextStyle: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        childBuilder: (generatedTextColor) => TextFormField(
                          controller: manager.weightControllers[templateId],
                          textAlign: TextAlign.center,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          textInputAction: TextInputAction.next,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: isSuggested ? generatedTextColor : textColor,
                          ),
                          decoration: setFieldDecoration(
                            context,
                            isEditable: !isCompleted,
                            hintText: weightHint,
                            hintStyle: TextStyle(
                              color: Colors.grey.withValues(alpha: 0.5),
                              fontSize: 18,
                            ),
                          ),
                          enabled: !isCompleted,
                          onChanged: (text) {
                            if (manager.isSetSuggested(templateId)) {
                              manager.markSetOverridden(templateId);
                            }
                            final String sanitized = text.replaceAll(',', '.');
                            final double? val;
                            if (sanitized.contains('-')) {
                              final parts = sanitized.split('-');
                              if (parts.length == 2) {
                                final min = double.tryParse(parts[0].trim());
                                final max = double.tryParse(parts[1].trim());
                                if (min != null && max != null) {
                                  val = (min + max) / 2;
                                } else {
                                  val = null;
                                }
                              } else {
                                val = null;
                              }
                            } else {
                              val = double.tryParse(sanitized);
                            }
                            final clearValue = val == null && text.isEmpty;

                            if (mask.logsDistance) {
                              if (val !=
                                      manager.setLogs[templateId]?.distanceKm ||
                                  clearValue) {
                                manager.updateSet(
                                  templateId,
                                  distance: val,
                                  clearDistance: clearValue,
                                );
                              }
                            } else {
                              final metricValue = val == null
                                  ? null
                                  : unitService.convertToMetric(
                                      val,
                                      UnitDimension.weight,
                                    );
                              if (metricValue !=
                                      manager.setLogs[templateId]?.weightKg ||
                                  clearValue) {
                                manager.updateSet(
                                  templateId,
                                  weight: metricValue,
                                  clearWeight: clearValue,
                                );
                              }
                            }
                          },
                        ),
                      );
                    },
                  ),
          ),

        // 4. INPUT 2: REPS / TIME
        _buildInputColumn(
          flex: flex.secondary,
          child: !mask.showsSecondary
              ? const SizedBox.shrink()
              : mask.logsDuration
              ? Container(
                  height: 36,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(
                      DesignConstants.borderRadiusS,
                    ),
                    border: isCompleted
                        ? null
                        : Border.all(
                            color: Theme.of(context).colorScheme.onSurface
                                .withValues(alpha: 0.28),
                          ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: !isCompleted && !setTimerRunning
                              ? () async {
                                  final currentSeconds =
                                      log.durationSeconds ?? 0;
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
                                    final clearDuration = seconds == 0;
                                    manager.repsControllers[templateId]?.text =
                                        formatPauseDuration(seconds);
                                    await manager.updateSet(
                                      templateId,
                                      duration: seconds,
                                      clearDuration: clearDuration,
                                    );
                                  }
                                }
                              : null,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                formatDuration(
                                  Duration(
                                    seconds: setTimerRunning
                                        ? timerState.elapsed
                                        : log.durationSeconds ?? 0,
                                  ),
                                ),
                                maxLines: 1,
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color:
                                      textColor ??
                                      Theme.of(context).colorScheme.onSurface,
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (!isCompleted)
                        Container(
                          width: 30,
                          height: 36,
                          decoration: BoxDecoration(
                            border: Border(
                              left: BorderSide(
                                color: Theme.of(context).colorScheme.onSurface
                                    .withValues(alpha: 0.28),
                              ),
                            ),
                          ),
                          child: IconButton(
                            padding: EdgeInsets.zero,
                            visualDensity: VisualDensity.compact,
                            tooltip: setTimerRunning
                                ? l10n.setTimerStop
                                : l10n.setTimerStart,
                            onPressed: !canTimeCurrentSet
                                ? null
                                : () {
                                    if (setTimerRunning) {
                                      manager.stopSetTimer(templateId);
                                    } else {
                                      manager.startSetTimer(templateId);
                                    }
                                  },
                            icon: Icon(
                              setTimerRunning
                                  ? Icons.stop_rounded
                                  : Icons.play_arrow_rounded,
                              size: 22,
                              color: setTimerRunning
                                  ? Theme.of(context).colorScheme.primary
                                  : Theme.of(context).colorScheme.primary,
                            ),
                          ),
                        ),
                    ],
                  ),
                )
              : GeneratedValueMorph(
                  suggestionKey: mask.logsDuration ? null : suggestionKey,
                  value: manager.repsControllers[templateId]?.text ?? '',
                  accentColor: suggestionMorphColor,
                  restingColor:
                      textColor ?? Theme.of(context).colorScheme.onSurface,
                  morphTextStyle: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  childBuilder: (generatedTextColor) =>
                      WorkoutKeyboardNextAction(
                        onNext:
                            showsIntensity &&
                                !isCardio &&
                                !mask.logsDuration &&
                                !isCompleted
                            ? openRpe
                            : null,
                        child: TextFormField(
                          controller: manager.repsControllers[templateId],
                          readOnly: mask.logsDuration,
                          textAlign: TextAlign.center,
                          keyboardType: TextInputType.number,
                          inputFormatters: mask.logsDuration
                              ? [TimerInputFormatter()]
                              : null,
                          textInputAction: TextInputAction.next,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: suggestionKey == null
                                ? textColor
                                : generatedTextColor,
                          ),
                          decoration: setFieldDecoration(
                            context,
                            isEditable: !isCompleted,
                            hintText: repHint,
                            hintStyle: TextStyle(
                              color: Colors.grey.withValues(alpha: 0.5),
                              fontSize: 18,
                            ),
                          ),
                          enabled: !isCompleted,
                          onTap: (mask.logsDuration && !isCompleted)
                              ? () async {
                                  final currentSeconds =
                                      manager
                                          .setLogs[templateId]
                                          ?.durationSeconds ??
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
                                    final clearDuration = seconds == 0;
                                    if (seconds !=
                                            manager
                                                .setLogs[templateId]
                                                ?.durationSeconds ||
                                        clearDuration) {
                                      manager
                                          .repsControllers[templateId]
                                          ?.text = formatPauseDuration(
                                        seconds,
                                      );
                                      manager.updateSet(
                                        templateId,
                                        duration: seconds,
                                        clearDuration: clearDuration,
                                      );
                                    }
                                  }
                                }
                              : null,
                          onChanged: (text) {
                            if (!mask.logsDuration &&
                                manager.isSetSuggested(templateId)) {
                              manager.markSetOverridden(templateId);
                            }
                            if (mask.logsDuration) {
                              final seconds = parsePauseDuration(text);
                              final clearDuration =
                                  seconds == null && text.isEmpty;
                              if (seconds !=
                                      manager
                                          .setLogs[templateId]
                                          ?.durationSeconds ||
                                  clearDuration) {
                                manager.updateSet(
                                  templateId,
                                  duration: seconds,
                                  clearDuration: clearDuration,
                                );
                              }
                            } else {
                              final int? val;
                              if (text.contains('-')) {
                                final parts = text.split('-');
                                if (parts.length == 2) {
                                  final min = int.tryParse(parts[0].trim());
                                  final max = int.tryParse(parts[1].trim());
                                  if (min != null && max != null) {
                                    val = ((min + max) / 2).round();
                                  } else {
                                    val = null;
                                  }
                                } else {
                                  val = null;
                                }
                              } else {
                                val = int.tryParse(text);
                              }
                              final clearValue = val == null && text.isEmpty;
                              if (val != manager.setLogs[templateId]?.reps ||
                                  clearValue) {
                                manager.updateSet(
                                  templateId,
                                  reps: val,
                                  clearReps: clearValue,
                                );
                              }
                            }
                          },
                        ),
                      ),
                ),
        ),

        // 5. INPUT 3: RIR / INTENSITY
        //
        // Absent where there are no reps to hold in reserve — a plank, a dead
        // hang — where the column holds its place for the checkbox below it.
        // Below "pro" it is gone from every card at once, placeholder
        // included, and the fields beside it widen.
        if (showsIntensity || keepsIntensityPlaceholder(context, mask))
          _buildInputColumn(
            flex: flex.intensity,
            child: !showsIntensity
                ? const SizedBox.shrink()
                : isCardio
                ? TextFormField(
                    controller: manager.rirControllers[templateId],
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    textInputAction: TextInputAction.done,
                    onFieldSubmitted: (_) =>
                        FocusManager.instance.primaryFocus?.unfocus(),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: textColor,
                    ),
                    decoration: setFieldDecoration(
                      context,
                      isEditable: !isCompleted,
                      hintText: rirHint,
                      hintStyle: TextStyle(
                        color: Colors.grey.withValues(alpha: 0.5),
                        fontSize: 18,
                      ),
                    ),
                    enabled: !isCompleted,
                    onChanged: (text) {
                      final val = int.tryParse(text);
                      final clearValue = val == null && text.isEmpty;
                      if (val != manager.setLogs[templateId]?.rir ||
                          clearValue) {
                        manager.updateSet(
                          templateId,
                          rir: val,
                          clearRir: clearValue,
                        );
                      }
                    },
                  )
                : Center(
                    child: Tooltip(
                      message: l10n.rpeEffortTitle,
                      child: Material(
                        color: isCompleted
                            ? Colors.black.withValues(
                                alpha: isLightMode ? 0.07 : 0.16,
                              )
                            : isLightMode
                            ? DesignConstants.summaryCardSecondaryLightMode
                            : DesignConstants.summaryCardDarkMode,
                        borderRadius: BorderRadius.circular(
                          DesignConstants.borderRadiusS,
                        ),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(
                            DesignConstants.borderRadiusS,
                          ),
                          onTap: isCompleted ? null : openRpe,
                          child: SizedBox(
                            width: 36,
                            height: 36,
                            child: Center(
                              child: log.rpe == null && log.rir == null
                                  ? const Icon(
                                      LucideIcons.gauge,
                                      size: 22,
                                      color: Colors.grey,
                                    )
                                  : Text(
                                      formatRpe(log.rpe ?? (10 - log.rir!)),
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: textColor,
                                      ),
                                    ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
          ),

        // 6. CHECKBOX
        SizedBox(
          width: 48,
          child: IconButton(
            padding: const EdgeInsets.only(right: 4),
            alignment: Alignment.centerRight,
            iconSize: 36,
            tooltip: isCompleted ? l10n.undo : l10n.doneButtonLabel,
            icon: Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isCompleted
                    ? Colors.green
                    : (isLightMode
                          ? DesignConstants.summaryCardSecondaryLightMode
                          : DesignConstants.summaryCardDarkMode),
                borderRadius: BorderRadius.circular(
                  DesignConstants.borderRadiusS,
                ),
              ),
              child: Icon(
                LucideIcons.check,
                size: 22,
                color: isCompleted ? Colors.white : Colors.grey,
              ),
            ),
            onPressed: () async {
              if (!isCompleted) {
                HapticFeedbackService.instance.confirmationFeedback();
              } else {
                HapticFeedbackService.instance.selectionFeedback();
              }
              // updateSet fills the input fields with the values it
              // resolved from the template, for every completion path.
              if (!isCompleted && mask.logsDuration) {
                await manager.completeTimedSet(templateId);
              } else {
                await manager.updateSet(templateId, isCompleted: !isCompleted);
              }
            },
          ),
        ),
      ],
    );

    final currentSetE1rm = _calculateBrzyckiE1rm(log, requireCompleted: false);
    final showCurrentSetE1rm =
        (context.watch<ThemeService?>()?.showWorkoutE1rm ?? false) &&
        !isCardio &&
        currentSetE1rm != null;

    final bool hasPR =
        isCompleted &&
        (log.isMaxWeightPR ||
            log.isMaxVolumePR ||
            log.isMaxEst1RMPR ||
            log.isMaxDistancePR ||
            log.isMaxDurationPR ||
            log.isFastestPacePR);

    final rowWithSubInfo = Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: rowContent,
        ),
        if (showCurrentSetE1rm || hasPR)
          Padding(
            padding: const EdgeInsets.only(right: 12.0, bottom: 4.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (hasPR) ...[
                  _buildPRBadge(log, context),
                  if (showCurrentSetE1rm) const SizedBox(width: 8),
                ],
                if (showCurrentSetE1rm)
                  Text(
                    l10n.liveWorkoutE1rmCurrentSet(
                      unitService.formatDisplayWeight(currentSetE1rm),
                      unitService.suffixFor(UnitDimension.weight),
                    ),
                    style: TextStyle(
                      color: comparisonTextColor,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ),
      ],
    );

    return Dismissible(
      key: ValueKey('set_$templateId'),
      direction: isCompleted
          ? DismissDirection.none
          : DismissDirection.endToStart,
      onDismissed: (_) => _removeSet(templateId),
      background: Container(
        color: DesignConstants.brandRedColor,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: const Icon(LucideIcons.trash, color: Colors.white),
      ),
      child: ColoredBox(
        color: isCompleted
            ? Colors.green.withValues(alpha: 0.3)
            : Colors.transparent,
        child: rowWithSubInfo,
      ),
    );
  }
}
