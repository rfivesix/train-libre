import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../generated/app_localizations.dart';
import '../../../../util/design_constants.dart';
import '../../../../services/unit_service.dart';
import '../../domain/models/routine_exercise.dart';
import '../../domain/models/set_template.dart';
import '../../../exercise_catalog/presentation/exercise_detail_screen.dart';
import '../../../../widgets/common/card_morph_route.dart';
import '../../../../widgets/common/morph_source.dart';
import 'add_set_button.dart';
import 'workout_card.dart';
import '../../domain/classification/exercise_log_mask.dart';
import 'log_mask_labels.dart';
import 'reorderable_set_list.dart';
import 'routine_set_row_widget.dart';
import 'set_row_style.dart';

import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../../widgets/common/platform_adaptive_dropdown.dart';
import '../../../../util/time_util.dart';

String _formatPauseTime(int? seconds) => formatPauseDuration(seconds);

class EditRoutineExerciseCard extends StatelessWidget {
  final RoutineExercise routineExercise;
  final int index;
  final bool isCardio;
  final Map<int, TextEditingController> repsControllers;
  final Map<int, TextEditingController> repsMaxControllers;
  final Map<int, TextEditingController> weightControllers;
  final Map<int, TextEditingController> rirControllers;
  final RoutineRepInputMode repInputMode;
  final ValueChanged<RoutineRepInputMode>? onRepInputModeChanged;
  final VoidCallback onEditNotes;
  final Future<void> Function()? onDeleteNote;
  final VoidCallback onEditPauseTime;
  final VoidCallback onDeleteExercise;
  final VoidCallback onAddSet;
  final Function(SetTemplate) onShowSetTypePicker;
  final Function(SetTemplate, String)? onSetTypeChanged;
  final Function(SetTemplate, int listIndex) onRemoveSet;
  final void Function(int oldIndex, int newIndex)? onReorderSet;
  final bool isDragging;
  final bool isEditMode;
  final bool canDrag;
  final bool showPauseAction;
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

  const EditRoutineExerciseCard({
    super.key,
    required this.routineExercise,
    required this.index,
    required this.isCardio,
    required this.repsControllers,
    this.repsMaxControllers = const {},
    required this.weightControllers,
    required this.rirControllers,
    this.repInputMode = RoutineRepInputMode.reps,
    this.onRepInputModeChanged,
    required this.onEditNotes,
    this.onDeleteNote,
    required this.onEditPauseTime,
    required this.onDeleteExercise,
    required this.onAddSet,
    required this.onShowSetTypePicker,
    this.onSetTypeChanged,
    required this.onRemoveSet,
    this.onReorderSet,
    this.isDragging = false,
    this.isEditMode = true,
    this.canDrag = true,
    this.showPauseAction = true,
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

  Widget _buildDetailsSection(
    BuildContext context, {
    required AppLocalizations l10n,
    required ThemeData theme,
    required String? exerciseNote,
    required bool hasExerciseNote,
  }) {
    final pause =
        routineExercise.pauseSeconds != null &&
            routineExercise.pauseSeconds! > 0
        ? _formatPauseTime(routineExercise.pauseSeconds)
        : l10n.timerOffLabel;

    final noteContent = Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            LucideIcons.bookmark,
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
              _RoutineExerciseAction(
                icon: LucideIcons.timer,
                label: pause,
                onTap: isEditMode ? onEditPauseTime : null,
              ),
              if (isEditMode)
                _RoutineExerciseAction(
                  icon: LucideIcons.sticky_note_plus,
                  label: l10n.wbNote,
                  onTap: onEditNotes,
                ),
            ],
          ),
          if (hasExerciseNote)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: isEditMode
                  ? Dismissible(
                      key: ValueKey(
                        'routine_note_${routineExercise.id ?? index}_$exerciseNote',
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
                        onTap: onEditNotes,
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
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final exerciseNote = routineExercise.notes?.trim();
    final hasExerciseNote = exerciseNote?.isNotEmpty == true;

    return WorkoutCard(
      continuesSupersetAbove: continuesSupersetAbove,
      continuesSupersetBelow: continuesSupersetBelow,
      accentColor: supersetColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 2),
            child: Row(
              children: [
                Expanded(
                  child: isEditMode && canDrag
                      ? Listener(
                          onPointerDown: onPointerDown,
                          onPointerMove: onPointerMove,
                          onPointerUp: onPointerUp,
                          onPointerCancel: onPointerCancel,
                          child: ReorderableDelayedDragStartListener(
                            index: index,
                            child: _buildTitleContent(
                              context,
                              routineExercise,
                              textTheme,
                              colorScheme,
                            ),
                          ),
                        )
                      : _buildTitleContent(
                          context,
                          routineExercise,
                          textTheme,
                          colorScheme,
                        ),
                ),
                if (isEditMode && !isDragging)
                  PlatformAdaptivePopupMenu<String>(
                    key: ValueKey('routine_exercise_menu_$index'),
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
                              ? LucideIcons.unlink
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
                          onEditNotes();
                          break;
                        case 'timer':
                          onEditPauseTime();
                          break;
                        case 'superset':
                          onToggleSupersetBelow?.call();
                          break;
                        case 'remove':
                          onDeleteExercise();
                          break;
                      }
                    },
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
                      _buildDetailsSection(
                        context,
                        l10n: l10n,
                        theme: theme,
                        exerciseNote: exerciseNote,
                        hasExerciseNote: hasExerciseNote,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 0.0),
                        child: AnimatedSize(
                          duration: const Duration(milliseconds: 260),
                          curve: Curves.easeInOutCubic,
                          alignment: Alignment.topCenter,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildHeaderRow(context, routineExercise, l10n),
                              ReorderableSetList(
                                itemCount: routineExercise.setTemplates.length,
                                enabled: isEditMode && onReorderSet != null,
                                onReorderSet: onReorderSet,
                                itemBuilder: (context, setIndex) {
                                  final setTemplate =
                                      routineExercise.setTemplates[setIndex];

                                  int workingSetIndex = 0;
                                  for (int i = 0; i <= setIndex; i++) {
                                    if (routineExercise
                                            .setTemplates[i]
                                            .setType !=
                                        'warmup') {
                                      workingSetIndex++;
                                    }
                                  }

                                  return RoutineSetRowWidget(
                                    key: setTemplate.id != null
                                        ? ValueKey(
                                            'routine_set_${setTemplate.id}',
                                          )
                                        : ObjectKey(setTemplate),
                                    setIndex: workingSetIndex,
                                    routineExercise: routineExercise,
                                    template: setTemplate,
                                    listIndex: setIndex,
                                    mask: ExerciseLogMask.forExercise(
                                      routineExercise.exercise,
                                    ),
                                    repsController:
                                        repsControllers[setTemplate.id!]!,
                                    repsMaxController:
                                        repsMaxControllers[setTemplate.id!],
                                    repInputMode: repInputMode,
                                    weightController:
                                        weightControllers[setTemplate.id!]!,
                                    rirController:
                                        rirControllers[setTemplate.id!]!,
                                    onShowSetTypePicker: () =>
                                        onShowSetTypePicker(setTemplate),
                                    onSetTypeChanged: onSetTypeChanged != null
                                        ? (newType) => onSetTypeChanged!(
                                            setTemplate,
                                            newType,
                                          )
                                        : null,
                                    onRemoveSet: () =>
                                        onRemoveSet(setTemplate, setIndex),
                                    isEditMode: isEditMode,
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

  Widget _buildHeaderRow(
    BuildContext context,
    RoutineExercise re,
    AppLocalizations l10n,
  ) {
    // Same mask as the rows beneath it, so a timed exercise is not headed
    // "Reps" over a duration picker.
    final mask = ExerciseLogMask.forExercise(re.exercise);
    final unitService = context.read<UnitService>();
    final primary = LogMaskLabels.primaryHeader(mask, l10n, unitService);
    final secondary = LogMaskLabels.secondaryHeader(mask, l10n);
    final primaryFlex = mask.logsDuration ? 3 : 2;
    final secondaryFlex = mask.logsDuration
        ? 3
        : (repInputMode == RoutineRepInputMode.range ? 4 : 2);
    final showsIntensity = showsIntensityColumn(context, mask);
    final keepIntensitySpacer =
        isEditMode && keepsIntensityPlaceholder(context, mask);
    final headerStyle = TextStyle(
      color: Colors.grey[600],
      fontSize: 12,
      fontWeight: FontWeight.bold,
    );

    final Widget secondaryHeader;
    if (secondary == null) {
      secondaryHeader = Expanded(
        flex: secondaryFlex,
        child: const SizedBox.shrink(),
      );
    } else if (mask.logsReps && isEditMode && onRepInputModeChanged != null) {
      final labelText = repInputMode == RoutineRepInputMode.range
          ? l10n.repRangeShortLabel
          : secondary;
      secondaryHeader = Expanded(
        flex: secondaryFlex,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 3),
          child: PlatformAdaptivePopupMenu<RoutineRepInputMode>(
            key: ValueKey('routine_rep_mode_menu_$index'),
            selectedValue: repInputMode,
            menuWidth: 230,
            autoAdjustToScreen: true,
            onSelected: onRepInputModeChanged!,
            items: [
              PlatformAdaptivePopupMenuItem(
                value: RoutineRepInputMode.reps,
                label: l10n.repModeReps,
              ),
              PlatformAdaptivePopupMenuItem(
                value: RoutineRepInputMode.range,
                label: l10n.repModeRange,
              ),
            ],
            icon: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 2),
              child: Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        labelText,
                        maxLines: 1,
                        style: headerStyle,
                      ),
                      const SizedBox(width: 2),
                      Icon(
                        LucideIcons.chevron_down,
                        size: 14,
                        color: Colors.grey[600],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    } else {
      final labelText = (mask.logsReps && repInputMode == RoutineRepInputMode.range)
          ? l10n.repRangeShortLabel
          : secondary;
      secondaryHeader = _buildHeader(labelText, flex: secondaryFlex);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 44,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(left: 4),
                child: SizedBox(
                  width: 36,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(l10n.setLabel, style: headerStyle),
                  ),
                ),
              ),
            ),
          ),
          if (primary != null)
            _buildHeader(primary, flex: primaryFlex)
          else
            Expanded(flex: primaryFlex, child: const SizedBox.shrink()),
          secondaryHeader,
          if (showsIntensity)
            mask.logsDistance
                ? _buildHeader(l10n.cardioIntensityLabel, flex: 2)
                : SizedBox(
                    width: 44,
                    child: Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text('RPE', style: headerStyle),
                      ),
                    ),
                  )
          else if (keepIntensitySpacer)
            const SizedBox(width: 44),
          if (isEditMode) const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildHeader(String text, {required int flex}) => Expanded(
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

  Widget _buildTitleContent(
    BuildContext context,
    RoutineExercise routineExercise,
    TextTheme textTheme,
    ColorScheme colorScheme,
  ) {
    final title = Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Text(
        routineExercise.exercise.getLocalizedName(context),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
      ),
    );

    final linkedTitle = MorphSourceScope(
      builder: (context, setHidden) => Builder(
        builder: (titleCtx) => InkWell(
          onTap: () => Navigator.of(context).push(
            CardMorphRoute(
              sourceContext: titleCtx,
              sourceBorderRadius: 12.0,
              // Flies inside the container so the detail screen dissolves out
              // of the title rather than appearing over it right away.
              sourceBuilder: (_) => title,
              onSourceVisibilityChanged: setHidden,
              builder: (context) =>
                  ExerciseDetailScreen(exercise: routineExercise.exercise),
            ),
          ),
          child: title,
        ),
      ),
    );

    if (supersetLabel == null || supersetColor == null) return linkedTitle;
    return Row(
      children: [
        Container(
          key: ValueKey('superset_badge_$supersetLabel'),
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: supersetColor!.withValues(alpha: 0.18),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: supersetColor!.withValues(alpha: 0.7)),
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
        Expanded(child: linkedTitle),
      ],
    );
  }
}

class _RoutineExerciseAction extends StatelessWidget {
  const _RoutineExerciseAction({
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
