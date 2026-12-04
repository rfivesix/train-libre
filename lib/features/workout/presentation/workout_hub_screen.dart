import 'dart:async';
import 'dart:ui' show lerpDouble;

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:flutter_lucide/flutter_lucide.dart';

import '../data/sources/workout_local_data_source.dart';
import '../data/workout_repository.dart';
import '../../../generated/app_localizations.dart';
import '../domain/models/routine.dart';
import '../domain/models/routine_folder.dart';
import '../domain/repositories/workout_repository.dart';
import '../../../services/haptic_feedback_service.dart';
import '../../../services/telemetry/telemetry_service.dart';
import '../../sharing/share_service.dart';
import 'edit_routine_screen.dart';
import '../../exercise_catalog/presentation/exercise_catalog_screen.dart';
import '../../analytics/presentation/recovery_tracker_screen.dart';
import '../../analytics/presentation/statistics_hub_view_model.dart';
import '../../analytics/presentation/widgets/recovery_section_card.dart';
import '../../statistics/data/statistics_hub_data_adapter.dart';
import '../../statistics/domain/recovery_payload_models.dart';
import '../../statistics/domain/timeframe_block.dart';
import 'live_workout_screen.dart';
import 'live_workout_view_model.dart';
import '../data/manual_training_plan_repository.dart';
import '../domain/models/manual_training_plan.dart';
import 'manual_plan_screen.dart';
import 'curated_discovery_screen.dart';
import 'manual_plan_text.dart';
import 'widgets/manual_plan_ui.dart';
import 'widgets/routine_folder_sheet.dart';
import 'widgets/routine_folder_widgets.dart';
import '../../../util/design_constants.dart';
import '../../../widgets/common/app_button.dart';
import '../../../widgets/common/app_scrollbar.dart';
import '../../../widgets/common/bottom_content_spacer.dart';
import '../../../widgets/common/card_morph_route.dart';
import '../../../widgets/common/common.dart';
import '../../../widgets/common/summary_card.dart';
import '../../app/presentation/widgets/glass_bottom_menu.dart';

typedef _ManualPlanSummary = ({
  ManualTrainingPlan plan,
  PlannedCalendarDay? today,
  PlannedCalendarDay? next,
});

/// The central management screen for all workout-related activities.
///
/// Features the active manual training plan hero, muscle readiness / recovery,
/// quick actions for starting an empty workout or creating a routine, and the
/// full vertical list of routines with Hevy-style cards.
class WorkoutHubScreen extends StatefulWidget {
  const WorkoutHubScreen({super.key});

  @override
  State<WorkoutHubScreen> createState() => _WorkoutHubScreenState();
}

class _WorkoutHubScreenState extends State<WorkoutHubScreen> {
  final _manualPlans = ManualTrainingPlanRepository();
  late Future<_ManualPlanSummary?> _manualPlanFuture;
  late final RoutineFolderRepository _folderRepository;
  StreamSubscription<List<Routine>>? _routinesSub;
  StreamSubscription<List<RoutineFolder>>? _foldersSub;
  List<RoutineFolder> _folders = const [];
  List<Routine> _routines = const [];
  List<RoutineFolder>? _pendingFolders;
  List<Routine>? _pendingRoutines;
  bool _isLoadingRoutines = true;
  final Set<String> _collapsedFolderKeys = <String>{};
  int? _draggingRoutineId;
  int _activeReorderWrites = 0;
  late Future<RecoveryAnalyticsPayload> _recoveryFuture;
  late final l10n = AppLocalizations.of(context)!;
  static const ShareService _shareService = ShareService();
  final Set<int> _dismissedRoutineIds = {};

  @override
  void initState() {
    super.initState();
    final repo = Provider.of<IWorkoutRepository>(context, listen: false);
    _folderRepository = repo is RoutineFolderRepository
        ? repo as RoutineFolderRepository
        : WorkoutRepository(localDataSource: WorkoutLocalDataSource.instance);
    _routinesSub = repo.watchAllRoutinesWithDetails().listen((routines) {
      if (!mounted) return;
      if (_activeReorderWrites > 0) {
        _pendingRoutines = routines;
        return;
      }
      setState(() {
        _routines = routines;
        _isLoadingRoutines = false;
      });
    });
    _foldersSub = _folderRepository.watchRoutineFolders().listen((folders) {
      if (!mounted) return;
      if (_activeReorderWrites > 0) {
        _pendingFolders = folders;
        return;
      }
      setState(() {
        _folders = folders;
      });
    });
    _recoveryFuture = _loadRecovery();
    _manualPlanFuture = _loadManualPlanSummary();
  }

  @override
  void dispose() {
    _routinesSub?.cancel();
    _foldersSub?.cancel();
    super.dispose();
  }

  Future<RecoveryAnalyticsPayload> _loadRecovery() {
    return StatisticsHubDataAdapter(
      workoutDatabaseHelper: WorkoutLocalDataSource.instance,
    ).fetchRecovery(
      selectedBlockType: TimeframeBlock.week,
      anchorDate: DateTime.now(),
    );
  }

  void _retryRecovery() {
    setState(() => _recoveryFuture = _loadRecovery());
  }

  Future<_ManualPlanSummary?> _loadManualPlanSummary() async {
    final plan = await _manualPlans.activePlan();
    if (plan == null) return null;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final days = await _manualPlans.calendar(
      plan.id,
      today,
      DateTime(today.year, today.month, today.day + 28),
    );
    return (
      plan: plan,
      today: days
          .where((day) => DateUtils.isSameDay(day.date, today))
          .firstOrNull,
      next: days
          .where(
            (day) => !day.day.isRest && day.status == PlannedDayStatus.planned,
          )
          .firstOrNull,
    );
  }

  Future<bool> _checkAndHandleOngoingWorkout() async {
    final manager = Provider.of<LiveWorkoutViewModel>(context, listen: false);
    if (!manager.isActive) return true;

    final choice = await showActiveWorkoutConflictDialog(context);
    if (choice == ActiveWorkoutConflictResult.resume) {
      if (mounted && manager.workoutLog != null) {
        Navigator.of(context).push(
          CardMorphRoute(
            builder: (context) => LiveWorkoutScreen(
              workoutLog: manager.workoutLog!,
              routine: null,
            ),
          ),
        );
      }
      return false;
    } else if (choice == ActiveWorkoutConflictResult.discard) {
      final logId = manager.workoutLog?.id;
      if (logId != null) {
        await WorkoutLocalDataSource.instance.deleteWorkoutLog(logId);
      }
      await manager.clearLocalSessionState();
      return true;
    }

    return false;
  }

  void _startEmptyWorkout({
    BuildContext? sourceContext,
    WidgetBuilder? sourceBuilder,
    MorphSourceVisibilityCallback? onSourceVisibilityChanged,
  }) async {
    final sourceRect = CardMorphRoute.measureRect(sourceContext);
    final canProceed = await _checkAndHandleOngoingWorkout();
    if (!canProceed) return;
    if (!mounted) return;

    final newLog = await WorkoutLocalDataSource.instance.startWorkout(
      routineName: l10n.free_training,
    );
    if (mounted) {
      HapticFeedbackService.instance.confirmationFeedback();
      Navigator.of(context).push(
        CardMorphRoute(
          sourceRect: sourceRect,
          sourceBuilder: sourceBuilder,
          onSourceVisibilityChanged: onSourceVisibilityChanged,
          builder: (context) => LiveWorkoutScreen(workoutLog: newLog),
        ),
      );
    }
  }

  void _startRoutine(
    Routine routine, {
    BuildContext? sourceContext,
    WidgetBuilder? sourceBuilder,
    MorphSourceVisibilityCallback? onSourceVisibilityChanged,
  }) async {
    final sourceRect = CardMorphRoute.measureRect(sourceContext);
    final canProceed = await _checkAndHandleOngoingWorkout();
    if (!canProceed) return;
    if (!mounted) return;

    if (routine.id != null) {
      await WorkoutLocalDataSource.instance.touchRoutineLastUsed(routine.id!);
    }

    final detailedRoutine = await WorkoutLocalDataSource.instance
        .getRoutineById(routine.id!);
    if (detailedRoutine == null || !mounted) return;

    final newLog = await WorkoutLocalDataSource.instance.startWorkout(
      routineName: routine.name,
    );
    unawaited(
      TelemetryService.instance.trackFeatureUsed(
        featureKey: FeatureKey.routineStarted,
      ),
    );
    if (mounted) {
      HapticFeedbackService.instance.confirmationFeedback();
      Navigator.of(context).push(
        CardMorphRoute(
          sourceRect: sourceRect,
          sourceBuilder: sourceBuilder,
          onSourceVisibilityChanged: onSourceVisibilityChanged,
          builder: (context) =>
              LiveWorkoutScreen(routine: detailedRoutine, workoutLog: newLog),
        ),
      );
    }
  }

  Future<void> _createNewRoutine({
    String? folderId,
    BuildContext? sourceContext,
    WidgetBuilder? sourceBuilder,
    MorphSourceVisibilityCallback? onSourceVisibilityChanged,
  }) async {
    final created = await Navigator.of(context).push(
      CardMorphRoute(
        sourceContext: sourceContext,
        sourceBuilder: sourceBuilder,
        onSourceVisibilityChanged: onSourceVisibilityChanged,
        builder: (context) => EditRoutineScreen(initialFolderId: folderId),
      ),
    );
    if (created == true) {
      HapticFeedbackService.instance.confirmationFeedback();
    }
  }

  Future<void> _createFolder() async {
    final name = await showRoutineFolderEditorSheet(
      context: context,
      existingFolderNames: _folders.map((f) => f.name),
    );
    if (name == null || !mounted) return;
    await _folderRepository.createRoutineFolder(name);
    HapticFeedbackService.instance.confirmationFeedback();
  }

  Future<void> _renameFolder(RoutineFolder folder) async {
    final l10n = AppLocalizations.of(context)!;
    final name = await showRoutineFolderEditorSheet(
      context: context,
      existingFolderNames: _folders.map((f) => f.name),
      initialName: folder.name,
      title: l10n.workoutRenameFolderTitle,
    );
    if (name == null || name == folder.name || !mounted) return;
    await _folderRepository.renameRoutineFolder(folder.uuid, name);
    HapticFeedbackService.instance.confirmationFeedback();
  }

  Future<void> _deleteFolder(RoutineFolder folder) async {
    final confirmed = await showDeleteRoutineFolderConfirmation(context);
    if (!confirmed || !mounted) return;
    await _folderRepository.deleteRoutineFolder(folder.uuid);
    if (mounted) {
      setState(() {
        _collapsedFolderKeys.remove(folder.uuid);
      });
      HapticFeedbackService.instance.confirmationFeedback();
    }
  }

  void _toggleFolderCollapse(String folderKey) {
    setState(() {
      if (!_collapsedFolderKeys.add(folderKey)) {
        _collapsedFolderKeys.remove(folderKey);
      }
    });
  }

  Future<void> _handleRoutineReorder(
    List<RoutineHubItem> hubItems,
    int oldIndex,
    int newIndex,
  ) async {
    final drop = resolveRoutineDrop(
      items: hubItems,
      oldIndex: oldIndex,
      newIndex: newIndex,
    );
    if (drop == null || drop.routine.id == null) return;

    final targetFolderKey = drop.targetFolderId ?? kMyRoutinesFolderKey;
    HapticFeedbackService.instance.selectionFeedback();
    setState(() {
      _collapsedFolderKeys.remove(targetFolderKey);
      _routines = applyOptimisticRoutineMove(
        routines: _routines,
        routineId: drop.routine.id!,
        targetFolderId: drop.targetFolderId,
        targetIndex: drop.targetIndex,
      );
      _activeReorderWrites++;
    });

    try {
      await _folderRepository.moveRoutineToFolder(
        routineId: drop.routine.id!,
        targetFolderId: drop.targetFolderId,
        targetIndex: drop.targetIndex,
      );
    } finally {
      if (mounted) {
        setState(() {
          _activeReorderWrites = (_activeReorderWrites - 1).clamp(0, 999);
          if (_activeReorderWrites == 0) {
            if (_pendingRoutines != null) {
              _routines = _pendingRoutines!;
              _pendingRoutines = null;
            }
            if (_pendingFolders != null) {
              _folders = _pendingFolders!;
              _pendingFolders = null;
            }
          }
        });
      }
    }
  }

  Future<void> _openRoutineEditor(
    Routine routine, {
    BuildContext? sourceContext,
    WidgetBuilder? sourceBuilder,
    MorphSourceVisibilityCallback? onSourceVisibilityChanged,
  }) async {
    if (routine.id == null) return;
    final sourceRect = CardMorphRoute.measureRect(sourceContext);
    final fullRoutine = await WorkoutLocalDataSource.instance.getRoutineById(
      routine.id!,
    );
    if (!mounted || fullRoutine == null) return;

    final updated = await Navigator.of(context).push<bool>(
      CardMorphRoute(
        sourceRect: sourceRect,
        sourceBuilder: sourceBuilder,
        onSourceVisibilityChanged: onSourceVisibilityChanged,
        builder: (context) => EditRoutineScreen(routine: fullRoutine),
      ),
    );
    if (updated == true) {
      HapticFeedbackService.instance.confirmationFeedback();
    }
  }

  void _duplicateRoutine(int routineId) async {
    await WorkoutLocalDataSource.instance.duplicateRoutine(routineId);
    HapticFeedbackService.instance.confirmationFeedback();
  }

  Future<void> _shareRoutine(Routine routine) async {
    if (routine.id == null) return;
    final fullRoutine = await WorkoutLocalDataSource.instance.getRoutineById(
      routine.id!,
    );
    if (!mounted || fullRoutine == null) return;
    await _shareService.showRoutineShareSheet(
      context: context,
      routine: fullRoutine,
    );
  }

  void _deleteRoutine(BuildContext context, Routine routine) async {
    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showDeleteConfirmation(
      context,
      content: l10n.deleteRoutineConfirmContent(routine.name),
    );

    if (confirmed) {
      if (routine.id != null) {
        setState(() {
          _dismissedRoutineIds.add(routine.id!);
        });
        await WorkoutLocalDataSource.instance.deleteRoutine(routine.id!);
      }
    }
  }

  String _formatRoutineExercisesSubtitle(
    BuildContext context,
    Routine routine,
  ) {
    if (routine.exercises.isEmpty) {
      return AppLocalizations.of(context)!.editRoutineSubtitle;
    }
    final locale = Localizations.localeOf(context).languageCode;
    final names = routine.exercises
        .map((re) => re.exercise.localizedNameFor(locale))
        .where((name) => name.trim().isNotEmpty)
        .toList();
    if (names.isEmpty) {
      return AppLocalizations.of(context)!.editRoutineSubtitle;
    }
    return names.join(', ');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final double appBarHeight = MediaQuery.of(context).padding.top;
    final visibleRoutines = _routines
        .where((r) => !_dismissedRoutineIds.contains(r.id))
        .toList(growable: false);
    final hubItems = buildRoutineHubItems(
      folders: _folders,
      routines: visibleRoutines,
      collapsedFolderKeys: _collapsedFolderKeys,
    );

    return AppScrollbar(
      builder: (context, scrollController) => CustomScrollView(
        controller: scrollController,
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              DesignConstants.cardPaddingInternal,
              DesignConstants.cardPaddingInternal + appBarHeight,
              DesignConstants.cardPaddingInternal,
              0,
            ),
            sliver: SliverToBoxAdapter(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Trainingsplan (Hero)
                  AppSectionHeader(title: ManualPlanText(context).get('plan')),
                  FutureBuilder(
                    future: _manualPlanFuture,
                    builder: (context, snapshot) {
                      final summary = snapshot.data;
                      final plan = summary?.plan;
                      final today = summary?.today;
                      final next = summary?.next;
                      final text = ManualPlanText(context);
                      final locale = Localizations.localeOf(context).toString();
                      Future<void> openPlan({
                        BuildContext? sourceContext,
                        WidgetBuilder? sourceBuilder,
                        MorphSourceVisibilityCallback?
                        onSourceVisibilityChanged,
                      }) async {
                        await Navigator.of(context).push(
                          CardMorphRoute(
                            sourceContext: sourceContext,
                            sourceBuilder: sourceBuilder,
                            onSourceVisibilityChanged:
                                onSourceVisibilityChanged,
                            builder: (_) => const ManualPlanScreen(),
                          ),
                        );
                        if (mounted) {
                          setState(
                            () => _manualPlanFuture = _loadManualPlanSummary(),
                          );
                        }
                      }

                      if (plan == null) {
                        Widget buildCard({VoidCallback? onTap}) =>
                            WorkoutPlanHeroCard(
                              eyebrow: text.get('plan'),
                              title: text.get('noPlan'),
                              subtitle: text.get('hubNoPlanDescription'),
                              onTap: onTap,
                            );
                        return MorphSourceScope(
                          builder: (context, setHidden) => Builder(
                            builder: (cardContext) => buildCard(
                              onTap: () => openPlan(
                                sourceContext: cardContext,
                                sourceBuilder: (_) => buildCard(),
                                onSourceVisibilityChanged: setHidden,
                              ),
                            ),
                          ),
                        );
                      }

                      final displayDay = today ?? next;
                      final isTodayWorkout = today != null && !today.day.isRest;
                      String subtitle;
                      if (displayDay == null) {
                        subtitle = text.get('hubNoUpcomingWorkout');
                      } else if (today?.day.isRest == true && next != null) {
                        subtitle =
                            '${text.get('nextUp')}: ${next.day.routineName}'
                            '${DesignConstants.metadataSeparator}'
                            '${DateFormat.MMMEd(locale).format(next.date)}';
                      } else if (isTodayWorkout) {
                        subtitle = plannedDayMetadata(context, today.day);
                      } else {
                        final when =
                            DateUtils.isSameDay(displayDay.date, DateTime.now())
                            ? text.get('today')
                            : DateFormat.MMMEd(locale).format(displayDay.date);
                        subtitle =
                            '$when${DesignConstants.metadataSeparator}'
                            '${plannedDayMetadata(context, displayDay.day)}';
                      }

                      final canStart =
                          isTodayWorkout &&
                          today.status == PlannedDayStatus.planned;
                      Widget buildCard({
                        VoidCallback? onTap,
                        VoidCallback? onAction,
                      }) => WorkoutPlanHeroCard(
                        eyebrow: plan.name,
                        title: displayDay?.day.routineName ?? text.get('rest'),
                        subtitle: subtitle,
                        status: displayDay?.status,
                        onTap: onTap,
                        actionLabel: canStart ? text.get('start') : null,
                        onAction: onAction,
                      );

                      return MorphSourceScope(
                        builder: (context, setHidden) => Builder(
                          builder: (cardContext) => buildCard(
                            onTap: () => openPlan(
                              sourceContext: cardContext,
                              sourceBuilder: (_) =>
                                  buildCard(onAction: canStart ? () {} : null),
                              onSourceVisibilityChanged: setHidden,
                            ),
                            onAction: canStart
                                ? () async {
                                    await startManualPlanDay(
                                      context,
                                      plan,
                                      today,
                                      sourceRect: CardMorphRoute.measureRect(
                                        cardContext,
                                      ),
                                      sourceBuilder: (_) =>
                                          buildCard(onAction: () {}),
                                      onSourceVisibilityChanged: setHidden,
                                    );
                                    if (mounted) {
                                      setState(() {
                                        _manualPlanFuture =
                                            _loadManualPlanSummary();
                                      });
                                    }
                                  }
                                : null,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: DesignConstants.spacingXL),

                  // 2. Recovery (Muscle Readiness)
                  AppSectionHeader(title: l10n.sectionRecovery),
                  _buildRecoveryCard(context, l10n),
                  const SizedBox(height: DesignConstants.spacingXL),

                  // 3. Schnellstart (2x2 Grid)
                  AppSectionHeader(title: l10n.workoutSectionStart),
                  _buildQuickStartRow(context, l10n),
                  const SizedBox(height: DesignConstants.spacingXL),
                ],
              ),
            ),
          ),

          // 4. Ordner & Routinen (Vertikale Liste mit Drag & Drop)
          SliverPadding(
            padding: const EdgeInsets.symmetric(
              horizontal: DesignConstants.cardPaddingInternal,
            ),
            sliver: _isLoadingRoutines
                ? const SliverToBoxAdapter(
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.all(DesignConstants.spacingL),
                        child: CircularProgressIndicator(),
                      ),
                    ),
                  )
                : SliverReorderableList(
                    itemCount: hubItems.length,
                    onReorderStart: (index) {
                      HapticFeedbackService.mediumImpact();
                      if (index >= 0 && index < hubItems.length) {
                        final item = hubItems[index];
                        if (item is RoutineCardItem) {
                          setState(() => _draggingRoutineId = item.routine.id);
                        }
                      }
                    },
                    onReorderEnd: (_) {
                      if (_draggingRoutineId != null) {
                        setState(() => _draggingRoutineId = null);
                      }
                    },
                    onReorderItem: (oldIndex, newIndex) {
                      _handleRoutineReorder(hubItems, oldIndex, newIndex);
                    },
                    proxyDecorator: (child, index, animation) {
                      return AnimatedBuilder(
                        animation: animation,
                        builder: (context, child) {
                          final t = Curves.easeInOut.transform(animation.value);
                          return Transform.scale(
                            scale: lerpDouble(1.0, 1.02, t)!,
                            child: Material(
                              color: Colors.transparent,
                              elevation: lerpDouble(0.0, 8.0, t)!,
                              borderRadius: BorderRadius.circular(
                                DesignConstants.borderRadiusL,
                              ),
                              shadowColor: Theme.of(
                                context,
                              ).shadowColor.withValues(alpha: 0.35),
                              child: child,
                            ),
                          );
                        },
                        child: child,
                      );
                    },
                    itemBuilder: (context, index) {
                      final item = hubItems[index];
                      switch (item) {
                        case RoutineFolderHeaderItem():
                          final folder = item.folder;
                          return KeyedSubtree(
                            key: ValueKey('folder_header_${item.folderKey}'),
                            child: RoutineFolderHeader(
                              title: folder?.name ?? l10n.workoutMyRoutines,
                              routineCount: item.routineCount,
                              isCollapsed: item.isCollapsed,
                              isFirst: item.isFirst,
                              folder: folder,
                              onToggleCollapse: () =>
                                  _toggleFolderCollapse(item.folderKey),
                              onAddRoutine: folder == null
                                  ? null
                                  : () => _createNewRoutine(
                                      folderId: folder.uuid,
                                    ),
                              onRenameFolder: folder == null
                                  ? null
                                  : () => _renameFolder(folder),
                              onDeleteFolder: folder == null
                                  ? null
                                  : () => _deleteFolder(folder),
                            ),
                          );
                        case EmptyFolderSlotItem():
                          return KeyedSubtree(
                            key: ValueKey('folder_empty_${item.folderKey}'),
                            child: AnimatedCollapsibleHubItem(
                              isExpanded: !item.isCollapsed,
                              child: MorphSourceScope(
                                builder: (context, setHidden) => Builder(
                                  builder: (cardCtx) => EmptyFolderRoutineSlot(
                                    onTap: () => _createNewRoutine(
                                      folderId: item.folderId,
                                      sourceContext: cardCtx,
                                      sourceBuilder: (_) =>
                                          EmptyFolderRoutineSlot(onTap: () {}),
                                      onSourceVisibilityChanged: setHidden,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        case EmptyDefaultRoutinesItem():
                          return KeyedSubtree(
                            key: const ValueKey('empty_default_routines'),
                            child: AnimatedCollapsibleHubItem(
                              isExpanded: !item.isCollapsed,
                              child: _buildEmptyRoutinesCard(context, l10n),
                            ),
                          );
                        case RoutineCardItem():
                          return ReorderableDelayedDragStartListener(
                            key: ValueKey('routine_${item.routine.id}'),
                            index: index,
                            enabled: !item.isCollapsed,
                            child: AnimatedCollapsibleHubItem(
                              isExpanded: !item.isCollapsed,
                              child: _buildVerticalRoutineCard(
                                context,
                                item.routine,
                                l10n,
                                isDragging:
                                    _draggingRoutineId == item.routine.id,
                              ),
                            ),
                          );
                      }
                    },
                  ),
          ),

          // 5. Übungskatalog (Dezent am Ende unterhalb der Routinenliste)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(
              DesignConstants.cardPaddingInternal,
              DesignConstants.spacingL,
              DesignConstants.cardPaddingInternal,
              DesignConstants.cardPaddingInternal,
            ),
            sliver: SliverToBoxAdapter(
              child: Column(
                children: [
                  _buildNavigationTile(
                    context: context,
                    icon: LucideIcons.folder_open,
                    title: l10n.drawerExerciseCatalog,
                    destination: () => const ExerciseCatalogScreen(),
                  ),
                  const BottomContentSpacer(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecoveryCard(BuildContext context, AppLocalizations l10n) {
    return FutureBuilder<RecoveryAnalyticsPayload>(
      future: _recoveryFuture,
      builder: (context, snapshot) {
        final SectionLoadState<RecoveryAnalyticsPayload> state;
        if (snapshot.connectionState == ConnectionState.waiting) {
          state = const SectionLoadState(isLoading: true);
        } else if (snapshot.hasError) {
          state = SectionLoadState(
            error: snapshot.error,
            stackTrace: snapshot.stackTrace,
          );
        } else {
          state = SectionLoadState(data: snapshot.data);
        }

        Widget buildCard({required VoidCallback onTap}) => RecoverySectionCard(
          state: state,
          chipText: null,
          onRetry: _retryRecovery,
          onTap: onTap,
        );

        final card = MorphSourceScope(
          builder: (context, setHidden) => Builder(
            builder: (cardContext) => buildCard(
              onTap: () {
                Navigator.of(context).push(
                  CardMorphRoute(
                    sourceContext: cardContext,
                    sourceBuilder: (_) => buildCard(onTap: () {}),
                    onSourceVisibilityChanged: setHidden,
                    builder: (_) => const RecoveryTrackerScreen(),
                  ),
                );
              },
            ),
          ),
        );

        if (state.data?.hasData ?? false) return card;
        return CardEmptyStateOverlay(
          isEmpty: !state.isLoading,
          message: l10n.emptyStateActiveGapOverlay,
          child: card,
        );
      },
    );
  }

  Widget _buildQuickActionCard({
    required BuildContext context,
    required IconData icon,
    required String label,
    VoidCallback? onTap,
  }) {
    final child = Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 14.0,
        horizontal: DesignConstants.spacingM,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 20,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: DesignConstants.spacingS),
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );

    return SummaryCard(
      margin: EdgeInsets.zero,
      child: onTap == null
          ? child
          : InkWell(
              onTap: onTap,
              borderRadius: BorderRadius.circular(
                DesignConstants.borderRadiusM,
              ),
              child: child,
            ),
    );
  }

  Widget _buildQuickStartRow(BuildContext context, AppLocalizations l10n) {
    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: MorphSourceScope(
                builder: (context, setHidden) => Builder(
                  builder: (cardCtx) => _buildQuickActionCard(
                    context: context,
                    icon: LucideIcons.circle_plus,
                    label: l10n.startEmptyWorkoutButton,
                    onTap: () => _startEmptyWorkout(
                      sourceContext: cardCtx,
                      sourceBuilder: (_) => _buildQuickActionCard(
                        context: context,
                        icon: LucideIcons.circle_plus,
                        label: l10n.startEmptyWorkoutButton,
                      ),
                      onSourceVisibilityChanged: setHidden,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: DesignConstants.spacingM),
            Expanded(
              child: MorphSourceScope(
                builder: (context, setHidden) => Builder(
                  builder: (cardCtx) => _buildQuickActionCard(
                    context: context,
                    icon: LucideIcons.folder_plus,
                    label: l10n.addRoutineButton,
                    onTap: () => _createNewRoutine(
                      sourceContext: cardCtx,
                      sourceBuilder: (_) => _buildQuickActionCard(
                        context: context,
                        icon: LucideIcons.folder_plus,
                        label: l10n.addRoutineButton,
                      ),
                      onSourceVisibilityChanged: setHidden,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: DesignConstants.spacingM),
        Row(
          children: [
            Expanded(
              child: MorphSourceScope(
                builder: (context, setHidden) => Builder(
                  builder: (cardContext) => _buildQuickActionCard(
                    context: context,
                    icon: LucideIcons.book_open,
                    label: l10n.curatedDiscover,
                    onTap: () async {
                      await Navigator.of(context).push(
                        CardMorphRoute<void>(
                          sourceContext: cardContext,
                          sourceBuilder: (_) => _buildQuickActionCard(
                            context: context,
                            icon: LucideIcons.book_open,
                            label: l10n.curatedDiscover,
                          ),
                          onSourceVisibilityChanged: setHidden,
                          builder: (_) => const CuratedDiscoveryScreen(),
                        ),
                      );
                      if (mounted) {
                        setState(
                          () => _manualPlanFuture = _loadManualPlanSummary(),
                        );
                      }
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(width: DesignConstants.spacingM),
            Expanded(
              child: _buildQuickActionCard(
                context: context,
                icon: LucideIcons.folder_plus,
                label: l10n.workoutNewFolder,
                onTap: _createFolder,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildEmptyRoutinesCard(BuildContext context, AppLocalizations l10n) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(vertical: DesignConstants.spacingXS),
      padding: const EdgeInsets.symmetric(
        vertical: DesignConstants.spacingL,
        horizontal: DesignConstants.spacingM,
      ),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.03)
            : Colors.black.withValues(alpha: 0.02),
        borderRadius: BorderRadius.circular(DesignConstants.borderRadiusL),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.06)
              : Colors.black.withValues(alpha: 0.05),
          width: 1,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            LucideIcons.swatch_book,
            size: 24,
            color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
          ),
          const SizedBox(height: DesignConstants.spacingS),
          Text(
            l10n.emptyRoutinesTitle,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 2),
          Text(
            l10n.emptyRoutinesSubtitle,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildVerticalRoutineCard(
    BuildContext context,
    Routine routine,
    AppLocalizations l10n, {
    bool isDragging = false,
  }) {
    final exercisesSubtitle = _formatRoutineExercisesSubtitle(context, routine);

    Widget buildCardBody({VoidCallback? onStart}) => SummaryCard(
      margin: const EdgeInsets.symmetric(vertical: DesignConstants.spacingXS),
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
              DesignConstants.cardPaddingInternal,
              DesignConstants.cardPaddingInternal,
              DesignConstants.spacingS,
              DesignConstants.spacingXS,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        routine.name,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: DesignConstants.spacingS),
                    const Icon(LucideIcons.ellipsis_vertical, size: 20),
                  ],
                ),
                const SizedBox(height: DesignConstants.spacingXS),
                Text(
                  exercisesSubtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurface
                        .withValues(alpha: 0.65),
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              DesignConstants.cardPaddingInternal,
              DesignConstants.spacingS,
              DesignConstants.cardPaddingInternal,
              DesignConstants.cardPaddingInternal,
            ),
            child: AppButton.primary(
              onPressed: onStart ?? () {},
              label: l10n.startWorkout,
            ),
          ),
        ],
      ),
    );

    return MorphSourceScope(
      builder: (context, setHidden) => Builder(
        builder: (cardCtx) => SummaryCard(
          margin: const EdgeInsets.symmetric(
            vertical: DesignConstants.spacingXS,
          ),
          padding: EdgeInsets.zero,
          showShadow: isDragging,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top tappable area -> opens editor
              InkWell(
                onTap: () => _openRoutineEditor(
                  routine,
                  sourceContext: cardCtx,
                  sourceBuilder: (_) => buildCardBody(),
                  onSourceVisibilityChanged: setHidden,
                ),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(DesignConstants.borderRadiusL),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(
                    DesignConstants.cardPaddingInternal,
                    DesignConstants.cardPaddingInternal,
                    DesignConstants.spacingS,
                    DesignConstants.spacingXS,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Text(
                              routine.name,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.bold),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          PlatformAdaptivePopupMenu<String>(
                            icon: Icon(
                              LucideIcons.ellipsis_vertical,
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                              size: 20,
                            ),
                            onSelected: (value) {
                              if (value == 'duplicate') {
                                _duplicateRoutine(routine.id!);
                              } else if (value == 'share') {
                                _shareRoutine(routine);
                              } else if (value == 'delete') {
                                _deleteRoutine(context, routine);
                              }
                            },
                            items: [
                              PlatformAdaptivePopupMenuItem(
                                value: 'duplicate',
                                label: l10n.duplicate,
                                icon: LucideIcons.copy,
                              ),
                              PlatformAdaptivePopupMenuItem(
                                value: 'share',
                                label: l10n.share,
                                icon: DesignConstants.adaptiveShareIcon,
                              ),
                              PlatformAdaptivePopupMenuItem(
                                value: 'delete',
                                label: l10n.delete,
                                icon: LucideIcons.trash,
                                isDestructive: true,
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: DesignConstants.spacingXS),
                      Padding(
                        padding: const EdgeInsets.only(
                          right: DesignConstants.spacingS,
                        ),
                        child: Text(
                          exercisesSubtitle,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(
                                color: Theme.of(context).colorScheme.onSurface
                                    .withValues(alpha: 0.65),
                                height: 1.35,
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Bottom full-width start button
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  DesignConstants.cardPaddingInternal,
                  DesignConstants.spacingS,
                  DesignConstants.cardPaddingInternal,
                  DesignConstants.cardPaddingInternal,
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: AppButton.primary(
                    onPressed: () => _startRoutine(
                      routine,
                      sourceContext: cardCtx,
                      sourceBuilder: (_) => buildCardBody(),
                      onSourceVisibilityChanged: setHidden,
                    ),
                    label: l10n.startWorkout,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavigationTile({
    required BuildContext context,
    required IconData icon,
    required String title,
    required Widget Function() destination,
  }) {
    Widget buildTileContent() => SummaryCard(
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        trailing: const Icon(LucideIcons.chevron_right),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(DesignConstants.borderRadiusM),
        ),
      ),
    );

    return MorphSourceScope(
      builder: (context, setHidden) => Builder(
        builder: (cardCtx) => SummaryCard(
          child: ListTile(
            leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
            title: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            trailing: const Icon(LucideIcons.chevron_right),
            onTap: () => Navigator.of(context).push(
              CardMorphRoute(
                sourceContext: cardCtx,
                sourceBuilder: (_) => buildTileContent(),
                onSourceVisibilityChanged: setHidden,
                builder: (_) => destination(),
              ),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(
                DesignConstants.borderRadiusM,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
