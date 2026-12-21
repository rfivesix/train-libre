import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../generated/app_localizations.dart';
import '../../../../services/unit_service.dart';
import '../../../../util/design_constants.dart';
import '../../domain/models/set_log.dart';
import '../../../exercise_catalog/domain/models/exercise.dart';
import '../../../exercise_catalog/presentation/exercise_detail_screen.dart';
import '../../../../widgets/common/card_morph_route.dart';
import '../../../../widgets/common/morph_source.dart';
import 'add_set_button.dart';
import 'workout_card.dart';
import '../../domain/classification/exercise_log_mask.dart';
import 'log_mask_labels.dart';
import 'reorderable_set_list.dart';
import 'set_row_style.dart';
import 'workout_log_set_row.dart';

import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../../widgets/common/platform_adaptive_dropdown.dart';
import '../../../../util/time_util.dart';

String _formatPauseTime(int? seconds) => formatPauseDuration(seconds);

/// A card widget grouping all set logs for a single exercise.
/// Displays headers, exercise notes, set lists, and drag handle for reordering.
class WorkoutExerciseLogCard extends StatelessWidget {
  final String exerciseName;
  final Exercise? exercise;
  final List<SetLog> sets;
  final bool isEditMode;
  final bool isCardio;
  final bool showExerciseHeader;

  /// Which inputs each set row shows. Derived from the exercise by the caller,
  /// which is the only place that has it.
  final ExerciseLogMask mask;

  /// Body weight on the day of this workout, when recorded.
  final double? bodyweightKg;
  final Map<int, TextEditingController> weightControllers;
  final Map<int, TextEditingController> repsControllers;
  final Map<int, TextEditingController> rirControllers;
  final String? exerciseNote;
  final int? pauseSeconds;
  final Function(String exerciseName) onEditNotes;
  final Future<void> Function()? onDeleteNote;
  final VoidCallback? onEditPauseTime;
  final Function(String exerciseName) onDeleteExercise;
  final VoidCallback onAddSet;
  final Function(int setLogId) onDeleteSet;
  final void Function(int oldIndex, int newIndex)? onReorderSet;
  final Function(int setLogId)? onSetTypeTap;
  final void Function(int setLogId, String newType)? onSetTypeChanged;
  final int index;
  final bool isDragging;
  final String? supersetLabel;
  final Color? supersetColor;
  final bool continuesSupersetAbove;
  final bool continuesSupersetBelow;

  /// Connects or disconnects this exercise and the one below it. Null when
  /// there is no exercise below.
  final VoidCallback? onToggleSupersetBelow;

  /// Whether this exercise already shares a superset with the one below.
  final bool isConnectedBelow;
  final void Function(PointerDownEvent)? onPointerDown;
  final void Function(PointerMoveEvent)? onPointerMove;
  final void Function(PointerUpEvent)? onPointerUp;
  final void Function(PointerCancelEvent)? onPointerCancel;

  const WorkoutExerciseLogCard({
    super.key,
    required this.exerciseName,
    required this.exercise,
    required this.sets,
    required this.isEditMode,
    required this.isCardio,
    this.showExerciseHeader = true,
    required this.mask,
    this.bodyweightKg,
    required this.weightControllers,
    required this.repsControllers,
    required this.rirControllers,
    required this.exerciseNote,
    this.pauseSeconds,
    required this.onEditNotes,
    this.onDeleteNote,
    this.onEditPauseTime,
    required this.onDeleteExercise,
    required this.onAddSet,
    required this.onDeleteSet,
    this.onReorderSet,
    this.onSetTypeTap,
    this.onSetTypeChanged,
    required this.index,
    this.isDragging = false,
    this.supersetLabel,
    this.supersetColor,
    this.continuesSupersetAbove = false,
    this.continuesSupersetBelow = false,
    this.onToggleSupersetBelow,
    this.isConnectedBelow = false,
    this.onPointerDown,
    this.onPointerMove,
    this.onPointerUp,
    this.onPointerCancel,
  });

  int? get _effectivePauseSeconds {
    if (pauseSeconds != null) return pauseSeconds;
    for (final s in sets) {
      if (s.restTimeSeconds != null && s.restTimeSeconds! > 0) {
        return s.restTimeSeconds;
      }
    }
    return null;
  }

  Widget _buildDetailsSection(
    BuildContext context, {
    required int? pauseSeconds,
    required AppLocalizations l10n,
    required ThemeData theme,
    required String? exerciseNote,
    required bool hasExerciseNote,
  }) {
    final pause = pauseSeconds != null && pauseSeconds > 0
        ? _formatPauseTime(pauseSeconds)
        : l10n.timerOffLabel;

    final noteContent = Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            LucideIcons.sticky_note,
            size: 20,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              exerciseNote ?? '',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.brightness == Brightness.dark
                    ? Colors.white
                    : Colors.black,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _HistoryExerciseAction(
                icon: LucideIcons.timer,
                label: pause,
                onTap: isEditMode ? onEditPauseTime : null,
              ),
              if (isEditMode)
                _HistoryExerciseAction(
                  icon: LucideIcons.sticky_note_plus,
                  label: l10n.wbNote,
                  onTap: () => onEditNotes(exerciseName),
                ),
            ],
          ),
          if (hasExerciseNote)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: isEditMode
                  ? Dismissible(
                      key: ValueKey(
                        'history_note_${index}_${exerciseName}_$exerciseNote',
                      ),
                      direction: DismissDirection.endToStart,
                      confirmDismiss: (_) async {
                        await onDeleteNote?.call();
                        return false;
                      },
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        decoration: BoxDecoration(
                          color: DesignConstants.brandRedColor,
                          borderRadius: BorderRadius.circular(
                            DesignConstants.borderRadiusS,
                          ),
                        ),
                        child: Text(
                          l10n.delete,
                          style: const TextStyle(color: Colors.white),
                        ),
                      ),
                      child: InkWell(
                        onTap: () => onEditNotes(exerciseName),
                        borderRadius: BorderRadius.circular(
                          DesignConstants.borderRadiusS,
                        ),
                        child: noteContent,
                      ),
                    )
                  : noteContent,
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final trimmedNote = exerciseNote?.trim();
    final hasExerciseNote = trimmedNote?.isNotEmpty == true;
    final effectivePause = _effectivePauseSeconds;

    // Shared by the edit and the read-only branch below, and handed to the
    // morph route as the copy that flies inside the growing container — the
    // detail screen then dissolves out of the title instead of being drawn
    // over it from the first frame.
    final exerciseTitle = Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Text(
        exercise?.getLocalizedName(context) ?? exerciseName,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
      ),
    );
    final title = supersetLabel == null || supersetColor == null
        ? exerciseTitle
        : Row(
            children: [
              Container(
                key: ValueKey('history_superset_badge_$supersetLabel'),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: supersetColor!.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: supersetColor!.withValues(alpha: 0.7),
                  ),
                ),
                child: Text(
                  supersetLabel!,
                  style: textTheme.labelLarge?.copyWith(
                    color: supersetColor,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(child: exerciseTitle),
            ],
          );

    void openDetail(
      BuildContext titleCtx,
      MorphSourceVisibilityCallback setHidden,
    ) {
      final targetExercise =
          exercise ??
          Exercise(
            texts: {'en': ExerciseText(name: exerciseName)},
            categoryName: isCardio ? 'Cardio' : '',
            primaryMuscles: const [],
            secondaryMuscles: const [],
            trackingType: mask.trackingType,
            loadMode: mask.loadMode,
          );
      Navigator.of(titleCtx).push(
        CardMorphRoute(
          sourceContext: titleCtx,
          sourceBorderRadius: 12.0,
          sourceBuilder: (_) => title,
          onSourceVisibilityChanged: setHidden,
          builder: (context) => ExerciseDetailScreen(exercise: targetExercise),
        ),
      );
    }

    final linkedTitle = MorphSourceScope(
      builder: (context, setHidden) => Builder(
        builder: (titleCtx) =>
            InkWell(onTap: () => openDetail(titleCtx, setHidden), child: title),
      ),
    );

    return WorkoutCard(
      key: isEditMode ? ValueKey(exerciseName) : null,
      accentColor: supersetColor,
      continuesSupersetAbove: continuesSupersetAbove,
      continuesSupersetBelow: continuesSupersetBelow,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showExerciseHeader)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 2),
              child: Row(
                children: [
                  Expanded(
                    child: isEditMode
                        ? Listener(
                            onPointerDown: onPointerDown,
                            onPointerMove: onPointerMove,
                            onPointerUp: onPointerUp,
                            onPointerCancel: onPointerCancel,
                            child: ReorderableDelayedDragStartListener(
                              index: index,
                              child: linkedTitle,
                            ),
                          )
                        : linkedTitle,
                  ),
                  if (isEditMode && !isDragging)
                    PlatformAdaptivePopupMenu<String>(
                      key: ValueKey('history_exercise_menu_$index'),
                      icon: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Icon(
                          LucideIcons.ellipsis_vertical,
                          color: colorScheme.onSurface,
                        ),
                      ),
                      items: [
                        PlatformAdaptivePopupMenuItem(
                          value: 'notes',
                          label: l10n.editExerciseNotes,
                          icon: LucideIcons.pencil,
                        ),
                        if (onEditPauseTime != null)
                          PlatformAdaptivePopupMenuItem(
                            value: 'timer',
                            label: l10n.editPauseTime,
                            icon: LucideIcons.timer,
                          ),
                        if (onToggleSupersetBelow != null)
                          PlatformAdaptivePopupMenuItem(
                            value: 'superset',
                            label: isConnectedBelow
                                ? l10n.disconnectSuperset
                                : l10n.connectSuperset,
                            icon: isConnectedBelow
                                ? LucideIcons.link_off
                                : LucideIcons.link,
                          ),
                        PlatformAdaptivePopupMenuItem(
                          value: 'remove',
                          label: l10n.removeExercise,
                          icon: LucideIcons.trash,
                          isDestructive: true,
                        ),
                      ],
                      onSelected: (action) {
                        switch (action) {
                          case 'notes':
                            onEditNotes(exerciseName);
                            break;
                          case 'timer':
                            onEditPauseTime?.call();
                            break;
                          case 'superset':
                            onToggleSupersetBelow?.call();
                            break;
                          case 'remove':
                            onDeleteExercise(exerciseName);
                            break;
                        }
                      },
                    )
                  else if (!isEditMode)
                    const Padding(
                      padding: EdgeInsets.all(8),
                      child: Icon(LucideIcons.info),
                    ),
                ],
              ),
            ),
          isDragging
              ? const SizedBox.shrink()
              : AnimatedSize(
                  duration: const Duration(milliseconds: 250),
                  curve: Curves.easeInOut,
                  alignment: Alignment.topCenter,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (showExerciseHeader)
                        _buildDetailsSection(
                          context,
                          pauseSeconds: effectivePause,
                          l10n: l10n,
                          theme: theme,
                          exerciseNote: trimmedNote,
                          hasExerciseNote: hasExerciseNote,
                        ),

                      // Header Row
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 0.0),
                        child: AnimatedSize(
                          duration: const Duration(milliseconds: 260),
                          curve: Curves.easeInOutCubic,
                          alignment: Alignment.topCenter,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Headed by the same mask the rows use.
                              Builder(
                                builder: (context) {
                                  final unitService = context
                                      .read<UnitService>();
                                  final primary = LogMaskLabels.primaryHeader(
                                    mask,
                                    l10n,
                                    unitService,
                                  );
                                  final secondary =
                                      LogMaskLabels.secondaryHeader(mask, l10n);
                                  final primaryFlex = mask.logsDuration ? 3 : 2;
                                  final secondaryFlex = mask.logsDuration
                                      ? 3
                                      : 2;
                                  final showsIntensity = showsIntensityColumn(
                                    context,
                                    mask,
                                  );
                                  final keepIntensitySpacer =
                                      isEditMode &&
                                      keepsIntensityPlaceholder(context, mask);
                                  final headerStyle = TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  );
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        SizedBox(
                                          width: 44,
                                          child: Align(
                                            alignment: Alignment.centerLeft,
                                            child: Padding(
                                              padding: const EdgeInsets.only(
                                                left: 4,
                                              ),
                                              child: SizedBox(
                                                width: 36,
                                                child: FittedBox(
                                                  fit: BoxFit.scaleDown,
                                                  child: Text(
                                                    l10n.setLabel,
                                                    style: headerStyle,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        if (primary != null)
                                          _buildHeader(
                                            primary,
                                            flex: primaryFlex,
                                          )
                                        else
                                          Expanded(
                                            flex: primaryFlex,
                                            child: const SizedBox.shrink(),
                                          ),
                                        if (secondary != null)
                                          _buildHeader(
                                            secondary,
                                            flex: secondaryFlex,
                                          )
                                        else
                                          Expanded(
                                            flex: secondaryFlex,
                                            child: const SizedBox.shrink(),
                                          ),
                                        if (showsIntensity)
                                          mask.logsDistance
                                              ? _buildHeader(
                                                  l10n.cardioIntensityShortLabel,
                                                  flex: 2,
                                                )
                                              : SizedBox(
                                                  width: 44,
                                                  child: Center(
                                                    child: FittedBox(
                                                      fit: BoxFit.scaleDown,
                                                      child: Text(
                                                        'RPE',
                                                        style: headerStyle,
                                                      ),
                                                    ),
                                                  ),
                                                )
                                        else if (keepIntensitySpacer)
                                          const SizedBox(width: 44),
                                        if (isEditMode)
                                          const SizedBox(width: 48),
                                      ],
                                    ),
                                  );
                                },
                              ),

                              // Set Rows
                              ReorderableSetList(
                                itemCount: sets.length,
                                enabled: isEditMode && onReorderSet != null,
                                onReorderSet: onReorderSet,
                                itemBuilder: (context, rowIndex) {
                                  final setLog = sets[rowIndex];
                                  int workingSetIndex = 0;
                                  for (int i = 0; i <= rowIndex; i++) {
                                    if (sets[i].setType != 'warmup') {
                                      workingSetIndex++;
                                    }
                                  }

                                  return WorkoutLogSetRow(
                                    key: setLog.id != null
                                        ? ValueKey('log_set_${setLog.id}')
                                        : ObjectKey(setLog),
                                    setLog: setLog,
                                    workingSetIndex: workingSetIndex,
                                    exerciseName: exerciseName,
                                    isEditMode: isEditMode,
                                    mask: mask,
                                    bodyweightKg: bodyweightKg,
                                    weightController:
                                        weightControllers[setLog.id],
                                    repsController: repsControllers[setLog.id],
                                    rirController: rirControllers[setLog.id],
                                    onDelete: () => onDeleteSet(setLog.id!),
                                    onSetTypeTap: onSetTypeTap != null
                                        ? () => onSetTypeTap!(setLog.id!)
                                        : null,
                                    onSetTypeChanged: onSetTypeChanged != null
                                        ? (newType) => onSetTypeChanged!(
                                            setLog.id!,
                                            newType,
                                          )
                                        : null,
                                  );
                                },
                              ),

                              if (isEditMode) ...[
                                const SizedBox(
                                  height: DesignConstants.spacingS,
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16.0,
                                  ),
                                  child: AddSetButton(
                                    labelStyle: workoutActionTextStyle(context),
                                    onPressed: onAddSet,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
        ],
      ),
    );
  }

  Widget _buildHeader(String text, {required int flex}) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              text,
              textAlign: TextAlign.center,
              maxLines: 1,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HistoryExerciseAction extends StatelessWidget {
  const _HistoryExerciseAction({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final tile = SetRowTile(
      width: null,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 20),
            const SizedBox(width: 8),
            Text(label, style: workoutActionTextStyle(context)),
          ],
        ),
      ),
    );
    if (onTap == null) return tile;
    return GestureDetector(onTap: onTap, child: tile);
  }
}
