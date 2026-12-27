// lib/screens/live_workout_screen.dart
// FINAL: Cardio fix + null safety + header logic

import 'dart:async';

import 'package:flutter/rendering.dart' show RenderAbstractViewport;
import 'package:material_ui/material_ui.dart';

import '../../../util/design_constants.dart';
import '../../app/presentation/widgets/glass_bottom_menu.dart';
import '../../../widgets/common/card_morph_route.dart';
import '../../../widgets/common/global_app_bar.dart';
import '../../../widgets/common/morph_source.dart';
import '../data/sources/workout_local_data_source.dart';
import '../../../generated/app_localizations.dart';
import '../../exercise_catalog/domain/models/exercise.dart';
import '../domain/models/routine.dart';
import '../domain/models/routine_exercise.dart';
import '../domain/models/set_log.dart';
import '../../../services/haptic_feedback_service.dart';
import '../domain/live_activity/workout_live_activity_strings.dart';
import 'live_workout_view_model.dart';
import 'workout_morph_route.dart';
import '../../app/presentation/widgets/running_workout_overlay.dart';
import 'reorder_scroll_anchor.dart';
import '../domain/detect_personal_record_use_case.dart';
import '../../../services/unit_service.dart';
import 'widgets/live_workout_summary_bar.dart';
import 'widgets/finish_workout_menu.dart';
import '../../exercise_catalog/presentation/exercise_catalog_screen.dart';
import '../../exercise_catalog/presentation/exercise_detail_screen.dart';

import 'package:provider/provider.dart';

import 'workout_summary_screen.dart';
import 'widgets/add_set_button.dart';
import 'widgets/set_row_style.dart';
import 'widgets/workout_card.dart';
import 'widgets/reorder_drag_proxy.dart';
import 'widgets/reorderable_set_list.dart';
import 'widgets/pr_celebration_banner.dart';
import '../domain/classification/exercise_log_mask.dart';
import '../domain/classification/workout_set_position.dart';
import 'widgets/exercise_e1rm_summary.dart';
import 'widgets/log_mask_labels.dart';
import 'widgets/live_workout_set_row.dart';
import 'widgets/workout_keyboard_accessory_bar.dart';
import 'widgets/workout_exercise_notes_editor.dart';
import 'widgets/live_workout_exercise_details.dart';
import 'widgets/live_workout_fab.dart';
import 'widgets/live_workout_rest_bar.dart';
import 'widgets/routine_pause_time_dialog.dart';

import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../widgets/common/platform_adaptive_dropdown.dart';

import '../../../widgets/common/app_button.dart';
import '../../../widgets/common/empty_states/cold_start_empty_state.dart';
import '../../../services/telemetry/telemetry_service.dart';
import '../../../services/training_autonomy_service.dart';
import '../domain/models/prescription_enums.dart';
import '../../diary/presentation/widgets/ai_neural_cloud_orb_widget.dart';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/models/workout_log.dart';
import '../domain/models/workout_exercise_notes.dart';

/// The active workout tracking screen, managing the real-time session state.
///
/// Handles input for sets, reps, weight, RPE/RIR, and cardio metrics. Coordinates
/// with [LiveWorkoutViewModel] to persist progress and provide rest timers.
class LiveWorkoutScreen extends StatefulWidget {
  /// Optional [Routine] used to initialize the workout exercises.
  final Routine? routine;

  /// The [WorkoutLog] representing the current active session.
  final WorkoutLog workoutLog;

  /// Optional initial action to run when opened via deep link (e.g. 'add_exercise').
  final String? initialAction;

  /// Whether this workout session was initiated from a training plan.
  final bool isFromTrainingPlan;

  const LiveWorkoutScreen({
    super.key,
    this.routine,
    required this.workoutLog,
    this.initialAction,
    this.isFromTrainingPlan = false,
  });

  /// The route this screen currently occupies, if it is on the stack at all.
  ///
  /// The Live Activity deep link uses it to return to an already open screen
  /// instead of pushing a second copy on top of the first — otherwise every
  /// tap on the Dynamic Island stacks another instance.
  static Route<dynamic>? activeRoute;

  /// Invoked when the Live Activity deep link returns to an already open
  /// screen. `initState` does not run again in that case, so the screen would
  /// otherwise stay wherever the user last scrolled it.
  static VoidCallback? onDeepLinkReturn;

  @override
  State<LiveWorkoutScreen> createState() => _LiveWorkoutScreenState();
}

class _LiveWorkoutScreenState extends State<LiveWorkoutScreen>
    with TickerProviderStateMixin, WidgetsBindingObserver {
  bool _canPop = false;
  final _expandedWeights = <int>{};
  bool _isDragging = false;
  bool _isDragActive = false;
  double _dynamicHeadroom = 0.0;
  Timer? _collapseTimer;
  Timer? _expandTimer;
  Offset? _pointerDownPosition;
  Object? _touchedAnchorId;
  final ScrollController _scrollController = ScrollController();
  late final ReorderScrollAnchor _scrollAnchor = ReorderScrollAnchor(
    _scrollController,
  );

  void _onDragPointerDown(PointerDownEvent event, Object anchorId, int index) {
    _touchedAnchorId = anchorId;
    _pointerDownPosition = event.position;
    _collapseTimer?.cancel();
    _collapseTimer = Timer(const Duration(milliseconds: 180), () {
      if (mounted && !_isDragging) {
        final headroom = calculateDynamicReorderHeadroom(
          context: context,
          scrollController: _scrollController,
          pointerGlobalY: event.position.dy,
          itemIndex: index,
        );
        setState(() {
          _dynamicHeadroom = headroom;
        });
        _scrollAnchor.pin(
          _touchedAnchorId,
          () => setState(() => _isDragging = true),
        );
      }
    });
  }

  void _onDragPointerMove(PointerMoveEvent event) {
    if (_pointerDownPosition != null) {
      final distance = (event.position - _pointerDownPosition!).distance;
      if (distance > 4.0) {
        _collapseTimer?.cancel();
        if (!_isDragActive && _isDragging) {
          _scrollAnchor.pin(
            _touchedAnchorId,
            () => setState(() {
              _isDragging = false;
              _dynamicHeadroom = 0.0;
            }),
          );
        }
      }
    }
    if (_isDragActive) {
      final manager = Provider.of<LiveWorkoutViewModel>(context, listen: false);
      _trackReorderHover(event.position.dy, manager.exercises);
    }
  }

  double? _lastDragPointerY;

  void _trackReorderHover(
    double pointerGlobalY,
    List<RoutineExercise> exercises,
  ) {
    _lastDragPointerY = pointerGlobalY;
    ReorderHapticFeedback.onPointerMove(
      pointerGlobalY: pointerGlobalY,
      anchor: _scrollAnchor,
      itemIds: [
        for (int i = 0; i < exercises.length; i++) exercises[i].id ?? i,
      ],
    );
  }

  void _onDragPointerUp(PointerUpEvent event) {
    _collapseTimer?.cancel();
    if (!_isDragActive && _isDragging) {
      _scheduleExpandAfterDrop();
    }
  }

  void _onDragPointerCancel(PointerCancelEvent event) {
    _collapseTimer?.cancel();
    if (!_isDragActive && _isDragging) {
      _scheduleExpandAfterDrop();
    }
  }

  /// How many frames the scroll may spend hunting for its target before it
  /// gives up. Each attempt advances one viewport.
  static const int _maxScrollAttempts = 24;
  int _scrollRequest = 0;

  /// Brings the exercise holding the next open set to the top of the list.
  ///
  /// Called after loading the exercises. The list is lazy, so an offscreen
  /// card has no context until it has been built. Step towards it across
  /// frames, but give control back immediately when the user touches the list.
  void _scrollToActiveExercise({int attempt = 0, int? request}) {
    final currentRequest = request ?? ++_scrollRequest;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted ||
          currentRequest != _scrollRequest ||
          !_scrollController.hasClients) {
        return;
      }

      final manager = Provider.of<LiveWorkoutViewModel>(context, listen: false);
      final exercises = manager.exercises;
      if (exercises.isEmpty) return;

      final activeIndex = manager.nextOpenExerciseIndex ?? 0;

      final targetExercise = exercises[activeIndex];
      final targetContext = _scrollAnchor
          .keyFor(targetExercise.id ?? activeIndex)
          .currentContext;

      if (targetContext == null) {
        // The target can be above us when the user inspected a later exercise.
        // Walk towards it, materializing one viewport at a time.
        final position = _scrollController.position;
        int firstMountedIndex = -1;
        for (var i = 0; i < exercises.length; i++) {
          if (_scrollAnchor.keyFor(exercises[i].id ?? i).currentContext !=
              null) {
            firstMountedIndex = i;
            break;
          }
        }
        final direction = firstMountedIndex > activeIndex ? -1 : 1;
        final nextOffset =
            (position.pixels + direction * position.viewportDimension).clamp(
              position.minScrollExtent,
              position.maxScrollExtent,
            );
        if (nextOffset == position.pixels) return;
        _scrollController.jumpTo(nextOffset);
        _retryScroll(attempt: attempt, request: currentRequest);
        return;
      }

      // The list extends behind the app bar, so reveal the exercise below
      // both the toolbar and the workout summary rather than at viewport zero.
      final renderObject = targetContext.findRenderObject();
      if (renderObject == null) return;
      final viewport = RenderAbstractViewport.maybeOf(renderObject);
      if (viewport == null) return;
      final position = _scrollController.position;
      final headerHeight =
          MediaQuery.paddingOf(context).top +
          kToolbarHeight +
          LiveWorkoutSummaryBar.preferredHeight +
          DesignConstants.spacingS;
      final offset =
          (viewport.getOffsetToReveal(renderObject, 0).offset - headerHeight)
              .clamp(position.minScrollExtent, position.maxScrollExtent);
      _scrollController.jumpTo(offset);
    });
    // A post-frame callback does not request a frame on its own. On resume,
    // retries must not wait for the next one-second workout timer tick.
    WidgetsBinding.instance.ensureVisualUpdate();
  }

  void _retryScroll({required int attempt, required int request}) {
    if (attempt >= _maxScrollAttempts) return;
    _scrollToActiveExercise(attempt: attempt + 1, request: request);
  }

  void _handleBack({bool minimize = true}) {
    if (_canPop) return;
    setState(() {
      _canPop = true;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final route = ModalRoute.of(context);
      if (minimize && route is WorkoutMinimization) {
        route.minimize(RunningWorkoutOverlay.inFlight);
      } else {
        Navigator.of(context).pop();
      }
    });
  }

  // PR Celebration State
  StreamSubscription<PRAlert>? _prEventsSubscription;
  final List<PRAlert> _prQueue = [];
  bool _isShowingPR = false;
  PRAlert? _currentPR;
  late final AnimationController _prAnimationController;
  late final Animation<Offset> _prSlideAnimation;

  /// This screen's own route, captured while the element is still active so
  /// `dispose()` can compare against it without an inherited-widget lookup.
  Route<dynamic>? _ownRoute;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(
      TelemetryService.instance.trackScreenView(
        screenName: ScreenName.liveWorkout,
      ),
    );
    _scrollController.addListener(_onScrollUpdated);
    _prAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _prSlideAnimation =
        Tween<Offset>(begin: const Offset(0, -1.5), end: Offset.zero).animate(
          CurvedAnimation(
            parent: _prAnimationController,
            curve: Curves.elasticOut,
            reverseCurve: Curves.easeInBack,
          ),
        );

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final manager = Provider.of<LiveWorkoutViewModel>(context, listen: false);
      _prEventsSubscription = manager.prEvents.listen((event) {
        _prQueue.add(event);
        _processPRQueue();
      });

      if (widget.isFromTrainingPlan) {
        manager.isFromTrainingPlan = true;
      }

      // Await the load: it starts the workout and fetches previous
      // performances, and until it finishes there are no exercises to scroll
      // to at all. Scrolling before it returned was the whole reason the
      // screen always opened at the top.
      await manager.loadInitialData(
        widget.workoutLog,
        widget.routine?.exercises,
      );
      if (!mounted) return;

      // A Live Activity command can be queued before this screen exists at
      // all (e.g. tapped while the app was on another screen, or cold) — the
      // lifecycle-based drain in didChangeAppLifecycleState only fires while
      // this screen is already mounted, so it would otherwise sit stranded
      // and greyed out until some unrelated resume happens to fire later.
      await manager.applyPendingLiveActivityCommands();
      if (!mounted) return;

      _scrollToActiveExercise();

      if (widget.initialAction == 'add_exercise') {
        _addExercise();
      } else {
        _checkAndPromptProgressionEngine();
      }
    });
  }

  void _onScrollUpdated() {
    if (_isDragActive && _lastDragPointerY != null) {
      final manager = Provider.of<LiveWorkoutViewModel>(context, listen: false);
      _trackReorderHover(_lastDragPointerY!, manager.exercises);
    }
  }

  void _processPRQueue() async {
    if (_isShowingPR || _prQueue.isEmpty) return;

    _isShowingPR = true;
    _currentPR = _prQueue.removeAt(0);
    if (mounted) setState(() {});

    await _prAnimationController.forward();
    await Future.delayed(const Duration(milliseconds: 3500));
    if (mounted) {
      await _prAnimationController.reverse();
      _isShowingPR = false;
      _currentPR = null;
      setState(() {});
      _processPRQueue();
    }
  }

  @override
  void dispose() {
    // Compare against the cached reference, never `ModalRoute.of(context)`:
    // looking up an inherited widget in dispose() is illegal, because the
    // element is already deactivated by then.
    if (identical(LiveWorkoutScreen.activeRoute, _ownRoute)) {
      LiveWorkoutScreen.activeRoute = null;
      LiveWorkoutScreen.onDeepLinkReturn = null;
    }
    WidgetsBinding.instance.removeObserver(this);
    _scrollController.removeListener(_onScrollUpdated);
    _collapseTimer?.cancel();
    _expandTimer?.cancel();
    _scrollAnchor.discard();
    _scrollController.dispose();
    _prEventsSubscription?.cancel();
    _prAnimationController.dispose();
    super.dispose();
  }

  /// The Live Activity has no string catalog of its own — everything it shows
  /// is formatted here and shipped across the channel.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _ownRoute = ModalRoute.of(context);
    LiveWorkoutScreen.activeRoute = _ownRoute;
    LiveWorkoutScreen.onDeepLinkReturn = () {
      // Tapping the Live Activity body itself returns here via URL deep link
      // rather than an app-lifecycle resume, so it needs its own drain too.
      () async {
        await Provider.of<LiveWorkoutViewModel>(
          context,
          listen: false,
        ).applyPendingLiveActivityCommands();
        if (!mounted) return;
        _scrollToActiveExercise();
      }();
    };
    final l10n = AppLocalizations.of(context)!;
    final unitService = Provider.of<UnitService>(context);
    Provider.of<LiveWorkoutViewModel>(
      context,
      listen: false,
    ).configureLiveActivity(
      localeName: Localizations.localeOf(context).toLanguageTag(),
      strings: WorkoutLiveActivityStrings(
        setPosition: (index, total) =>
            l10n.liveActivitySetPosition(index, total),
        weightUnit: unitService.isMetric
            ? l10n.unit_kilograms
            : l10n.unit_pounds,
        distanceUnit: unitService.isMetric
            ? l10n.unit_kilometers
            : l10n.unit_miles,
        repsShort: l10n.repsShort,
        rirLabel: l10n.liveActivityRirLabel,
        rpeLabel: l10n.liveActivityRpeLabel,
        addExercise: l10n.liveActivityAddExercise,
        openApp: l10n.liveActivityOpenApp,
        // Short form on purpose: the button is 58pt wide, and longer translations
        // (such as German "Überspringen") would wrap to two lines.
        skip: l10n.liveActivitySkipShort,
        overduePrefix: l10n.liveActivityOverdueLabel,
        startTimer: l10n.setTimerStart,
        stopTimer: l10n.setTimerStop,
        timerRunning: l10n.setTimerRunning,
        restDoneTitle: l10n.restTimerNotificationTitle,
        restDoneBody: l10n.restTimerNotificationBody,
      ),
    );
  }

  /// Buttons in the Live Activity run in another process; their commands are
  /// queued in the App Group and applied here once the app is back.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    super.didChangeAppLifecycleState(state);
    if (state != AppLifecycleState.resumed || !mounted) return;
    () async {
      await Provider.of<LiveWorkoutViewModel>(
        context,
        listen: false,
      ).applyPendingLiveActivityCommands();
      if (!mounted) return;
      _scrollToActiveExercise();
    }();
  }

  // --- Cardio check helper ---
  bool _isCardio(RoutineExercise re) {
    return re.exercise.isCardio;
  }

  Widget _buildExerciseCardHeader(
    BuildContext context,
    RoutineExercise routineExercise,
    int index,
    AppLocalizations l10n,
    TextTheme textTheme,
    ColorScheme colorScheme, {
    required void Function(RoutineExercise)? onEditPauseTime,
    bool isProxy = false,
  }) {
    final manager = context.read<LiveWorkoutViewModel>();
    final exercises = manager.exercises;
    final membership = supersetMembershipAt(exercises, index);
    final hasNextExercise = index + 1 < exercises.length;
    final isConnectedBelow =
        hasNextExercise &&
        routineExercise.supersetGroup != null &&
        routineExercise.supersetGroup == exercises[index + 1].supersetGroup;
    final supersetColor = membership == null
        ? null
        : DesignConstants.supersetColors[membership.groupIndex %
              DesignConstants.supersetColors.length];
    final exerciseTitle = Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Text(
        routineExercise.exercise.getLocalizedName(context),
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
      ),
    );
    final titleContent = membership == null
        ? exerciseTitle
        : Row(
            children: [
              Container(
                key: ValueKey('live_superset_badge_${membership.label}'),
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: supersetColor!.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: supersetColor.withValues(alpha: 0.7),
                  ),
                ),
                child: Text(
                  membership.label,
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

    final draggableTitle = isProxy
        ? Expanded(child: titleContent)
        : Expanded(
            child: Listener(
              onPointerDown: (e) =>
                  _onDragPointerDown(e, routineExercise.id ?? index, index),
              onPointerMove: _onDragPointerMove,
              onPointerUp: _onDragPointerUp,
              onPointerCancel: _onDragPointerCancel,
              child: ReorderableDelayedDragStartListener(
                index: index,
                child: MorphSourceScope(
                  builder: (context, setHidden) => Builder(
                    builder: (titleCtx) => InkWell(
                      onTap: () => Navigator.of(context).push(
                        CardMorphRoute(
                          sourceContext: titleCtx,
                          sourceBorderRadius: 12.0,
                          sourceBuilder: (_) => titleContent,
                          onSourceVisibilityChanged: setHidden,
                          builder: (context) => ExerciseDetailScreen(
                            exercise: routineExercise.exercise,
                          ),
                        ),
                      ),
                      child: titleContent,
                    ),
                  ),
                ),
              ),
            ),
          );
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 2),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              draggableTitle,
              if (!isProxy)
                PlatformAdaptivePopupMenu<String>(
                  key: ValueKey('live_exercise_menu_$index'),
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
                    if (hasNextExercise)
                      PlatformAdaptivePopupMenuItem(
                        value: 'superset',
                        label: isConnectedBelow
                            ? l10n.disconnectSuperset
                            : l10n.connectSuperset,
                        icon: isConnectedBelow
                            ? LucideIcons.link_off
                            : LucideIcons.link,
                      ),
                    if (routineExercise.id != null)
                      PlatformAdaptivePopupMenuItem(
                        value: 'replace',
                        label: l10n.liveReplaceExercise,
                        icon: LucideIcons.arrow_left_right,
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
                        _editExerciseNotes(context, routineExercise);
                        break;
                      case 'timer':
                        if (onEditPauseTime != null) {
                          onEditPauseTime(routineExercise);
                        }
                        break;
                      case 'superset':
                        manager.toggleSupersetAfter(index);
                        break;
                      case 'replace':
                        _addExercise(replacing: routineExercise);
                        break;
                      case 'remove':
                        _removeExercise(routineExercise);
                        break;
                    }
                  },
                ),
            ],
          ),
        ],
      ),
    );
  }

  /// Expands the cards once the drop animation and the reorder have finished.
  void _scheduleExpandAfterDrop() {
    _expandTimer?.cancel();
    _expandTimer = Timer(kReorderDropSettleDuration, () {
      if (mounted && _isDragging && !_isDragActive) {
        _scrollAnchor.pin(
          _touchedAnchorId,
          () => setState(() {
            _isDragging = false;
            _dynamicHeadroom = 0.0;
          }),
        );
      }
    });
  }

  bool _isFinishingWorkout = false;

  Future<void> _finishWorkout() async {
    if (_isFinishingWorkout) return;
    _isFinishingWorkout = true;
    try {
      final l10n = AppLocalizations.of(context)!;
      final manager = Provider.of<LiveWorkoutViewModel>(context, listen: false);

      // Pre-fill the title with the routine name or "Free Workout"
      final defaultTitle =
          manager.workoutLog?.routineName ?? l10n.freeWorkoutTitle;
      final result = await showFinishWorkoutMenu(context, defaultTitle);

      if (result != null && mounted) {
        final logId = manager.workoutLog?.id;
        if (result.discard) {
          if (logId != null) {
            await WorkoutLocalDataSource.instance.deleteWorkoutLog(logId);
          }
          await manager.clearLocalSessionState(recordDiscardTelemetry: true);
          if (mounted) _handleBack(minimize: false);
          return;
        }
        await manager.finishWorkout(
          title: result.title.isNotEmpty ? result.title : null,
          notes: result.notes.isNotEmpty ? result.notes : null,
        );
        if (mounted && logId != null) {
          HapticFeedbackService.instance.confirmationFeedback();
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => WorkoutSummaryScreen(logId: logId),
            ),
          );
        }
      }
    } finally {
      _isFinishingWorkout = false;
    }
  }

  void _onReorderItem(int oldIndex, int newIndex) {
    Provider.of<LiveWorkoutViewModel>(
      context,
      listen: false,
    ).reorderExercise(oldIndex, newIndex);
  }

  final Set<int> _deletingExerciseIds = <int>{};

  void _removeExercise(RoutineExercise exerciseToRemove) {
    final id = exerciseToRemove.id;
    if (id == null || _deletingExerciseIds.contains(id)) return;
    HapticFeedbackService.instance.selectionFeedback();
    setState(() {
      _deletingExerciseIds.add(id);
    });
    Future.delayed(const Duration(milliseconds: 280), () {
      if (mounted) {
        _deletingExerciseIds.remove(id);
        Provider.of<LiveWorkoutViewModel>(
          context,
          listen: false,
        ).removeExercise(id);
      }
    });
  }

  Future<void> _editExerciseNotes(
    BuildContext context,
    RoutineExercise exercise, {
    int? index,
  }) async {
    final manager = context.read<LiveWorkoutViewModel>();
    final notes = manager.workoutNotesFor(exercise);
    final items = manager.workoutNoteItemsFor(exercise);
    if (index != null && (index < 0 || index >= notes.length)) return;
    final existing = index == null ? null : notes[index];
    final l10n = AppLocalizations.of(context)!;
    final result = await showWorkoutExerciseNoteEditor(
      context,
      initialNote: existing,
      validate: (value) {
        final updated = List<String>.of(notes);
        if (index == null) {
          if (value.isNotEmpty) updated.add(value);
        } else if (value.isEmpty) {
          updated.removeAt(index);
        } else {
          updated[index] = value;
        }
        final encoded = WorkoutExerciseNotes.encode(updated);
        return encoded != null && encoded.length > 10000
            ? l10n.workoutExerciseNotesLimit
            : null;
      },
    );
    if (result == null) return;
    if (index == null) {
      await manager.addWorkoutExerciseNote(exercise, result);
    } else {
      final type = items[index].type;
      if (type == 'exercise' && exercise.exercise.pinnedNote == existing) {
        await manager.updatePinnedExerciseNote(exercise, result);
      } else if (type == 'routine' && exercise.notes == existing) {
        await manager.updateRoutineExerciseNote(exercise, result);
      }
      await manager.editWorkoutExerciseNote(
        exercise,
        index,
        result,
        expected: existing,
      );
    }
  }

  Future<void> _deleteExerciseNote(
    LiveWorkoutViewModel manager,
    RoutineExercise exercise,
    int index,
    String note,
  ) async {
    final items = manager.workoutNoteItemsFor(exercise);
    if (index < items.length && items[index].text == note) {
      if (items[index].type == 'exercise' &&
          exercise.exercise.pinnedNote == note) {
        await manager.updatePinnedExerciseNote(exercise, null);
      } else if (items[index].type == 'routine' && exercise.notes == note) {
        await manager.updateRoutineExerciseNote(exercise, null);
      }
    }
    await manager.deleteWorkoutExerciseNote(exercise, index, expected: note);
  }

  Future<void> _changeExerciseNoteType(
    BuildContext context,
    RoutineExercise exercise,
    int index,
  ) async {
    final manager = context.read<LiveWorkoutViewModel>();
    final items = manager.workoutNoteItemsFor(exercise);
    if (index >= items.length) return;
    final item = items[index];
    final pinned = exercise.exercise.pinnedNote?.trim();
    final routine = exercise.notes?.trim();
    final scope = await showWorkoutExerciseNoteTypeMenu(
      context,
      currentType: item.type,
      canPinExercise: exercise.exercise.uuid != null,
      canPinRoutine: manager.canEditRoutineNoteFor(exercise),
      exerciseAvailable:
          pinned == null || pinned.isEmpty || pinned == item.text,
      routineAvailable:
          routine == null || routine.isEmpty || routine == item.text,
    );
    if (scope == null || scope == item.type) return;
    if (scope == 'exercise') {
      await manager.updatePinnedExerciseNote(exercise, item.text);
    }
    if (scope == 'routine') {
      await manager.updateRoutineExerciseNote(exercise, item.text);
    }
    if (item.type == 'exercise' && pinned == item.text) {
      await manager.updatePinnedExerciseNote(exercise, null);
    }
    if (item.type == 'routine' && routine == item.text) {
      await manager.updateRoutineExerciseNote(exercise, null);
    }
    await manager.setWorkoutNoteType(exercise, index, item.text, scope);
  }

  void _addExercise({
    RoutineExercise? replacing,
    BuildContext? sourceContext,
    WidgetBuilder? sourceBuilder,
    void Function(bool hidden)? onSourceVisibilityChanged,
  }) async {
    final manager = Provider.of<LiveWorkoutViewModel>(context, listen: false);
    final workout = manager.currentWorkout?.id;
    final selectedExercise = await Navigator.of(context).push<Exercise>(
      CardMorphRoute(
        sourceContext: sourceContext,
        sourceBorderRadius: 28.0,
        sourceBuilder: sourceBuilder,
        onSourceVisibilityChanged: onSourceVisibilityChanged,
        builder: (context) => const ExerciseCatalogScreen(
          isSelectionMode: true,
          fromLiveWorkout: true,
        ),
      ),
    );

    if (selectedExercise != null &&
        mounted &&
        manager.currentWorkout?.id == workout) {
      final lastSets = await WorkoutLocalDataSource.instance
          .getLastSetsForExercise(
            exerciseId: selectedExercise.uuid,
            exerciseNameSnapshot: selectedExercise.canonicalName,
          );
      if (!mounted || manager.currentWorkout?.id != workout) return;
      manager.lastPerformances[selectedExercise.canonicalName] = lastSets;
      if (replacing != null) {
        try {
          await manager.replaceExercise(replacing.id!, selectedExercise);
        } catch (error) {
          debugPrint('[LiveWorkout] Could not replace exercise: $error');
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(AppLocalizations.of(context)!.error)),
            );
          }
        }
        return;
      }
      await manager.addExercise(selectedExercise);
      if (mounted) {
        _checkAndPromptProgressionEngine();
      }
    }
  }

  static const String _progressionEnginePromptKey =
      'has_prompted_progression_engine';
  bool _isCheckingProgressionPrompt = false;

  Future<void> _checkAndPromptProgressionEngine() async {
    if (_isCheckingProgressionPrompt || !mounted) return;
    _isCheckingProgressionPrompt = true;

    try {
      final prefs = await SharedPreferences.getInstance();
      if (!mounted) return;
      if (prefs.getBool(_progressionEnginePromptKey) == true) return;

      final trainingAutonomyService = Provider.of<TrainingAutonomyService?>(
        context,
        listen: false,
      );
      if (trainingAutonomyService == null ||
          trainingAutonomyService.level != AutonomyLevel.off) {
        return;
      }

      final manager = Provider.of<LiveWorkoutViewModel>(context, listen: false);
      // Check if any exercise has prior working set data and supports load-rep progression
      bool hasEligibleHistoricalData = false;
      for (final re in manager.exercises) {
        final mask = ExerciseLogMask.forExercise(re.exercise);
        if (!mask.supportsLoadRepProgression) continue;

        final priorSets = manager.lastPerformances[re.exercise.canonicalName];
        if (priorSets != null &&
            priorSets.any(
              (s) => WorkoutSetPositionMapper.isWorking(s.setType),
            )) {
          hasEligibleHistoricalData = true;
          break;
        }
      }

      if (!hasEligibleHistoricalData || !mounted) return;

      // Mark prompted before showing to prevent duplicate concurrent prompts
      await prefs.setBool(_progressionEnginePromptKey, true);
      if (!mounted) return;

      final l10n = AppLocalizations.of(context)!;
      final theme = Theme.of(context);

      final accepted = await showGlassBottomMenu<bool>(
        context: context,
        title: l10n.progressionPromptTitle,
        contentBuilder: (sheetContext, close) {
          return Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: DesignConstants.spacingM,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: theme.colorScheme.primary.withValues(alpha: 0.12),
                    ),
                    child: const Center(
                      child: AiNeuralCloudOrbWidget(
                        size: 54,
                        morph: 1.0,
                        showAmbientGlow: true,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: DesignConstants.spacingL),
                Text(
                  l10n.progressionPromptDescription,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: DesignConstants.spacingL),
                Container(
                  padding: const EdgeInsets.all(DesignConstants.spacingM),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest.withValues(
                      alpha: 0.35,
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            LucideIcons.trending_up,
                            size: 20,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: DesignConstants.spacingM),
                          Expanded(
                            child: Text(
                              l10n.progressionPromptFeatureSmartWeights,
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: DesignConstants.spacingM),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(
                            LucideIcons.sliders_horizontal,
                            size: 20,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: DesignConstants.spacingM),
                          Expanded(
                            child: Text(
                              l10n.progressionPromptFeatureStayInControl,
                              style: theme.textTheme.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: DesignConstants.spacingXL),
                Row(
                  children: [
                    Expanded(
                      child: AppButton.secondary(
                        onPressed: () {
                          close();
                          Navigator.of(sheetContext).pop(false);
                        },
                        label: l10n.progressionPromptDismissAction,
                        tooltip: l10n.progressionPromptDismissAction,
                      ),
                    ),
                    const SizedBox(width: DesignConstants.spacingM),
                    Expanded(
                      child: AppButton.primary(
                        onPressed: () {
                          close();
                          Navigator.of(sheetContext).pop(true);
                        },
                        label: l10n.progressionPromptEnableAction,
                        tooltip: l10n.progressionPromptEnableAction,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: DesignConstants.spacingS),
              ],
            ),
          );
        },
      );

      if (accepted == true && mounted) {
        await trainingAutonomyService.setLevel(AutonomyLevel.suggest);
        unawaited(
          TelemetryService.instance.trackSettingToggled(
            settingKey: 'training_autonomy_level',
            value: AutonomyLevel.suggest.name,
          ),
        );
      }
    } finally {
      _isCheckingProgressionPrompt = false;
    }
  }

  void _addSet(RoutineExercise re) {
    Provider.of<LiveWorkoutViewModel>(
      context,
      listen: false,
    ).addSetToExercise(re.id!);
  }

  // --- HEADER HELPER ---
  Widget _buildHeaderRow(
    ExerciseLogMask mask,
    AppLocalizations l10n,
    bool hideAddedWeight,
  ) {
    final unitService = context.read<UnitService>();

    final primary = LogMaskLabels.primaryHeader(mask, l10n, unitService);
    final secondary = LogMaskLabels.secondaryHeader(mask, l10n);
    final flex = SetRowFlex.forMask(mask);
    final showsIntensity = showsIntensityColumn(context, mask);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: flex.index,
            child: Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.only(left: 4),
                child: SizedBox(
                  width: 36,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      l10n.setLabel,
                      style: TextStyle(
                        color: Colors.grey[600],
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          _buildHeader(l10n.lastTimeLabel, flex: flex.lastTime),
          if (!hideAddedWeight)
            if (primary != null)
              _buildHeader(primary, flex: flex.primary)
            else
              Expanded(flex: flex.primary, child: const SizedBox.shrink()),
          if (secondary != null)
            _buildHeader(secondary, flex: flex.secondary)
          else
            Expanded(flex: flex.secondary, child: const SizedBox.shrink()),
          if (showsIntensity)
            _buildHeader(
              mask.logsDistance ? l10n.cardioIntensityLabel : 'RPE',
              flex: flex.intensity,
            )
          else if (keepsIntensityPlaceholder(context, mask))
            Expanded(flex: flex.intensity, child: const SizedBox.shrink()),
          const SizedBox(width: 48),
        ],
      ),
    );
  }

  Widget _buildHeader(String text, {required int flex}) {
    return Expanded(
      flex: flex,
      child: Center(
        // Same treatment as the cell below it: a heading that has to name a
        // unit — "Distanz (km)" — is the widest thing in its column, and it
        // should shrink rather than lose its second half.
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
    );
  }

  String _getLocalizedRecordType(String recordType) {
    final l10n = AppLocalizations.of(context)!;
    switch (recordType) {
      case "Best Max Weight":
        return l10n.prBannerBestMaxWeight;
      case "Best Volume Set":
        return l10n.prBannerBestVolumeSet;
      case "Best 1-Rep Max":
        return l10n.prBannerBest1RM;
      default:
        return recordType;
    }
  }

  Widget _buildPRCelebrationBanner() {
    final pr = _currentPR;
    if (pr == null) return const SizedBox.shrink();

    final localizedRecordType = _getLocalizedRecordType(pr.recordType);
    final unitService = context.read<UnitService>();
    final String achievementText = _formatDisplayWeightText(
      pr.achievementValue,
      unitService,
    );
    final String diffText = pr.diff != null
        ? " (+${unitService.formatDisplayWeight(pr.diff!)} ${unitService.suffixFor(UnitDimension.weight)})"
        : "";

    return PrCelebrationBanner(
      slideAnimation: MediaQuery.disableAnimationsOf(context)
          ? const AlwaysStoppedAnimation(Offset.zero)
          : _prSlideAnimation,
      celebrationAnimation: _prAnimationController,
      celebrate: pr.celebrate && !MediaQuery.disableAnimationsOf(context),
      exerciseName: pr.exerciseName,
      localizedRecordType: localizedRecordType,
      achievementText: achievementText,
      diffText: diffText,
    );
  }

  Widget _buildEmptyState(BuildContext context, AppLocalizations l10n) {
    // The top of the FAB from the bottom of the screen is:
    // 24.0 (bottom offset) + safeAreaBottom + 64.0 (FAB height) = 88.0 + safeAreaBottom
    // We add 12px so the arrow head points just above the button.
    final fabTopOffset = 100.0 + MediaQuery.paddingOf(context).bottom;

    return Padding(
      padding: const EdgeInsets.only(top: 32.0),
      child: ColdStartEmptyState(
        icon: LucideIcons.circle_plus,
        title: l10n.emptyStateAddFirstExercise,
        subtitle: l10n.emptyStateAddFirstExerciseSubtitle,
        callToAction: l10n.fabAddExercise,
        targetCenter: false,
        customEndXOffset: 110.0, // Center of the wide right-aligned FAB
        customTargetYOffset: fabTopOffset,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    context.watch<UnitService>();
    final textTheme = Theme.of(context).textTheme;
    final colorScheme = Theme.of(context).colorScheme;
    final manager = Provider.of<LiveWorkoutViewModel>(context, listen: false);

    final isLoading = context.select<LiveWorkoutViewModel, bool>(
      (vm) => vm.isLoading,
    );
    final isActive = context.select<LiveWorkoutViewModel, bool>(
      (vm) => vm.isActive,
    );
    final routineName = context.select<LiveWorkoutViewModel, String?>(
      (vm) => vm.workoutLog?.routineName,
    );
    final exercises = context
        .select<LiveWorkoutViewModel, List<RoutineExercise>>(
          (vm) => vm.exercises,
        );
    final workoutNotes = context.select<LiveWorkoutViewModel, Map<int, String>>(
      (vm) => vm.workoutExerciseNotes,
    );
    final showRestBar = context.select<LiveWorkoutViewModel, bool>(
      (vm) => vm.remainingRestSeconds > 0 || vm.showRestDone,
    );
    final showSetTimerBar = context.select<LiveWorkoutViewModel, bool>(
      (vm) => vm.activeSetTimerId != null,
    );

    // If the workout was just finished, the manager state is cleared.
    // We return a blank scaffold to avoid any errors during the Navigator transition.
    if (!isActive && !isLoading) {
      return Scaffold(backgroundColor: colorScheme.surface);
    }

    // Edit rest helper
    void editPauseTime(RoutineExercise routineExercise) async {
      final currentPause = manager.pauseTimes[routineExercise.id!];

      final result = await showGlassBottomMenu<({bool saved, int? value})>(
        context: context,
        title: l10n.editPauseTimeTitle,
        headerTrailing: (currentPause != null && currentPause > 0)
            ? TextButton(
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 0),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: () {
                  HapticFeedbackService.instance.selectionFeedback();
                  Navigator.of(context).pop((saved: true, value: 0));
                },
                child: Text(
                  l10n.removeTimer,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Colors.amber,
                  ),
                ),
              )
            : null,
        contentBuilder: (ctx, close) {
          return RoutinePauseTimeDialog(
            initialPauseSeconds: currentPause,
            onSave: (seconds) {
              close();
              Navigator.of(ctx).pop((saved: true, value: seconds));
            },
            onCancel: () {
              close();
              Navigator.of(ctx).pop((saved: false, value: null));
            },
          );
        },
      );

      if (result != null && result.saved) {
        manager.updatePauseTime(routineExercise.id!, result.value ?? 0);
      }
    }

    if (!isLoading) {
      manager.syncControllers();
    }

    final double topPadding =
        MediaQuery.paddingOf(context).top +
        kToolbarHeight +
        LiveWorkoutSummaryBar.preferredHeight +
        DesignConstants.spacingS;

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: PopScope(
        canPop: _canPop,
        onPopInvokedWithResult: (didPop, _) async {
          if (didPop) return;
          // The system back swipe won't pop the route automatically because canPop is false.
        },
        child: Scaffold(
          backgroundColor: colorScheme.surface,
          extendBody: true,
          extendBodyBehindAppBar: true,
          appBar: GlobalAppBar(
            showWorkoutShortcut: false,
            automaticallyImplyLeading: false,
            // Down, not back: this does not leave the workout, it minimizes
            // it into the running workout bar above the bottom navigation.
            leading: IconButton(
              tooltip: l10n.minimizeWorkoutButton,
              icon: const Icon(LucideIcons.chevron_down),
              onPressed: _handleBack,
            ),
            title: routineName ?? l10n.freeWorkoutTitle,
            actions: [
              TextButton(
                onPressed: _finishWorkout,
                child: Text(
                  l10n.finishWorkoutButton,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
            bottomHeight: LiveWorkoutSummaryBar.preferredHeight,
            bottom: LiveWorkoutSummaryBar(workout: manager),
          ),
          body: isLoading
              ? const Center(child: CircularProgressIndicator())
              : Stack(
                  children: [
                    // Layer 1 (Bottom): The full scrollable viewport container
                    RepaintBoundary(
                      child: exercises.isEmpty
                          ? Padding(
                              padding: EdgeInsets.only(top: topPadding),
                              child: _buildEmptyState(context, l10n),
                            )
                          : Listener(
                              // A pending auto-scroll must never cancel
                              // the user's tap or fight their drag.
                              onPointerDown: (_) => _scrollRequest++,
                              onPointerMove: (e) {
                                if (_isDragActive) {
                                  final manager =
                                      Provider.of<LiveWorkoutViewModel>(
                                        context,
                                        listen: false,
                                      );
                                  _trackReorderHover(
                                    e.position.dy,
                                    manager.exercises,
                                  );
                                }
                              },
                              child: ReorderableListView.builder(
                                scrollController: _scrollController,
                                buildDefaultDragHandles: false,
                                scrollCacheExtent:
                                    const ScrollCacheExtent.pixels(1500.0),
                                header: ReorderHeadroom(
                                  height: _isDragging ? _dynamicHeadroom : 0.0,
                                ),
                                padding: EdgeInsets.only(
                                  top: topPadding,
                                  bottom:
                                      (showRestBar || showSetTimerBar
                                          ? 220.0 +
                                                (showRestBar && showSetTimerBar
                                                    ? DesignConstants
                                                              .workoutOverlayHeight +
                                                          8.0
                                                    : 0.0)
                                          : DesignConstants
                                                .bottomContentSpacer) +
                                      MediaQuery.paddingOf(context).bottom,
                                ),
                                onReorderStart: (index) {
                                  _isDragActive = true;
                                  ReorderHapticFeedback.onDragStart(index);
                                  _scrollAnchor.discard();
                                  _collapseTimer?.cancel();
                                  _expandTimer?.cancel();
                                  if (!_isDragging) {
                                    setState(() {
                                      _isDragging = true;
                                    });
                                  }
                                },
                                onReorderEnd: (index) {
                                  _isDragActive = false;
                                  ReorderHapticFeedback.onDragEnd();
                                  _scheduleExpandAfterDrop();
                                },
                                proxyDecorator:
                                    (
                                      Widget child,
                                      int index,
                                      Animation<double> animation,
                                    ) {
                                      final l10n = AppLocalizations.of(
                                        context,
                                      )!;
                                      final theme = Theme.of(context);
                                      if (index >= 0 &&
                                          index < exercises.length) {
                                        final routineExercise =
                                            exercises[index];
                                        final membership = supersetMembershipAt(
                                          exercises,
                                          index,
                                        );
                                        final supersetColor = membership == null
                                            ? null
                                            : DesignConstants
                                                  .supersetColors[membership
                                                      .groupIndex %
                                                  DesignConstants
                                                      .supersetColors
                                                      .length];
                                        final proxyChild = WorkoutCard(
                                          accentColor: supersetColor,
                                          child: _buildExerciseCardHeader(
                                            context,
                                            routineExercise,
                                            index,
                                            l10n,
                                            theme.textTheme,
                                            theme.colorScheme,
                                            onEditPauseTime: null,
                                            isProxy: true,
                                          ),
                                        );
                                        return buildReorderDragProxy(
                                          context,
                                          proxyChild,
                                          animation,
                                        );
                                      }
                                      return buildReorderDragProxy(
                                        context,
                                        child,
                                        animation,
                                      );
                                    },
                                onReorderItem: _onReorderItem,
                                itemCount: exercises.length,
                                itemBuilder: (context, index) {
                                  final routineExercise = exercises[index];
                                  final mask =
                                      ExerciseLogMask.forExercise(
                                        routineExercise.exercise,
                                      ).withSnapshotMode(
                                        routineExercise
                                            .progression
                                            .loadMode
                                            ?.name,
                                      );
                                  final blockId = routineExercise.id ?? index;
                                  final optional =
                                      mask.primary == LogField.addedWeight;
                                  final expanded = _expandedWeights.contains(
                                    blockId,
                                  );
                                  bool hasLoad(Map<int, SetLog> logs) =>
                                      routineExercise.setTemplates.any(
                                        (t) =>
                                            (logs[t.id]?.weightKg ?? 0) > 0 ||
                                            (t.targetWeight ?? 0) > 0,
                                      );

                                  final showE1rmSummary = !_isCardio(
                                    routineExercise,
                                  );
                                  final membership = supersetMembershipAt(
                                    exercises,
                                    index,
                                  );
                                  final supersetColor = membership == null
                                      ? null
                                      : DesignConstants
                                            .supersetColors[membership
                                                .groupIndex %
                                            DesignConstants
                                                .supersetColors
                                                .length];

                                  final isDeleting = _deletingExerciseIds
                                      .contains(routineExercise.id);

                                  return KeyedSubtree(
                                    key: _scrollAnchor.keyFor(
                                      routineExercise.id ?? index,
                                    ),
                                    child: AnimatedSize(
                                      duration: kReorderCardResizeDuration,
                                      curve: Curves.easeInOutCubic,
                                      alignment: Alignment.topCenter,
                                      child: isDeleting
                                          ? const SizedBox(
                                              width: double.infinity,
                                              height: 0,
                                            )
                                          : AnimatedOpacity(
                                              duration: const Duration(
                                                milliseconds: 180,
                                              ),
                                              curve: Curves.easeOut,
                                              opacity: isDeleting ? 0.0 : 1.0,
                                              child: RepaintBoundary(
                                                key: ValueKey(
                                                  routineExercise.id,
                                                ),
                                                child: WorkoutCard(
                                                  accentColor: supersetColor,
                                                  continuesSupersetAbove:
                                                      !(membership?.isFirst ??
                                                          true),
                                                  continuesSupersetBelow:
                                                      !(membership?.isLast ??
                                                          true),
                                                  child: Column(
                                                    crossAxisAlignment:
                                                        CrossAxisAlignment
                                                            .start,
                                                    children: [
                                                      _buildExerciseCardHeader(
                                                        context,
                                                        routineExercise,
                                                        index,
                                                        l10n,
                                                        textTheme,
                                                        colorScheme,
                                                        onEditPauseTime:
                                                            editPauseTime,
                                                      ),
                                                      if (!_isDragging)
                                                        Selector<
                                                          LiveWorkoutViewModel,
                                                          ({
                                                            int? pause,
                                                            bool locked,
                                                          })
                                                        >(
                                                          selector: (_, vm) => (
                                                            pause:
                                                                vm.pauseTimes[routineExercise
                                                                    .id],
                                                            locked:
                                                                optional &&
                                                                hasLoad(
                                                                  vm.setLogs,
                                                                ),
                                                          ),
                                                          builder: (context, controls, _) => LiveWorkoutExerciseDetails(
                                                            weightToggle:
                                                                optional &&
                                                                    !controls
                                                                        .locked
                                                                ? (
                                                                    unit: context
                                                                        .read<
                                                                          UnitService
                                                                        >()
                                                                        .suffixFor(
                                                                          UnitDimension
                                                                              .weight,
                                                                        ),
                                                                    expanded:
                                                                        expanded,
                                                                    toggle: () => setState(() {
                                                                      if (expanded) {
                                                                        _expandedWeights.remove(
                                                                          blockId,
                                                                        );
                                                                      } else {
                                                                        _expandedWeights.add(
                                                                          blockId,
                                                                        );
                                                                      }
                                                                    }),
                                                                  )
                                                                : null,
                                                            pauseSeconds:
                                                                controls.pause,
                                                            notes: manager
                                                                .workoutNotesFor(
                                                                  routineExercise,
                                                                  workoutNotes,
                                                                ),
                                                            noteTypes: manager
                                                                .workoutNoteItemsFor(
                                                                  routineExercise,
                                                                  workoutNotes,
                                                                )
                                                                .map(
                                                                  (note) =>
                                                                      note.type,
                                                                )
                                                                .toList(),
                                                            onChangeNoteType:
                                                                (
                                                                  index,
                                                                ) => _changeExerciseNoteType(
                                                                  context,
                                                                  routineExercise,
                                                                  index,
                                                                ),
                                                            onEditPause: () =>
                                                                editPauseTime(
                                                                  routineExercise,
                                                                ),
                                                            onAddNote: () =>
                                                                _editExerciseNotes(
                                                                  context,
                                                                  routineExercise,
                                                                ),
                                                            onEditNote: (index) =>
                                                                _editExerciseNotes(
                                                                  context,
                                                                  routineExercise,
                                                                  index: index,
                                                                ),
                                                            onDeleteNote:
                                                                (
                                                                  index,
                                                                  note,
                                                                ) => _deleteExerciseNote(
                                                                  manager,
                                                                  routineExercise,
                                                                  index,
                                                                  note,
                                                                ),
                                                          ),
                                                        ),
                                                      _isDragging
                                                          ? const SizedBox.shrink()
                                                          : AnimatedSize(
                                                              duration:
                                                                  const Duration(
                                                                    milliseconds:
                                                                        250,
                                                                  ),
                                                              curve: Curves
                                                                  .easeInOut,
                                                              alignment:
                                                                  Alignment
                                                                      .topCenter,
                                                              child: Column(
                                                                crossAxisAlignment:
                                                                    CrossAxisAlignment
                                                                        .start,
                                                                children: [
                                                                  if (showE1rmSummary)
                                                                    ExerciseE1rmSummary(
                                                                      routineExercise:
                                                                          routineExercise,
                                                                      manager:
                                                                          manager,
                                                                    ),
                                                                  Padding(
                                                                    padding: const EdgeInsets.symmetric(
                                                                      horizontal:
                                                                          0.0,
                                                                    ),
                                                                    child: Selector<LiveWorkoutViewModel, Map<int, SetLog>>(
                                                                      selector: (context, vm) {
                                                                        final map =
                                                                            <
                                                                              int,
                                                                              SetLog
                                                                            >{};
                                                                        for (final template
                                                                            in routineExercise.setTemplates) {
                                                                          final log =
                                                                              vm.setLogs[template.id];
                                                                          if (log !=
                                                                              null) {
                                                                            map[template.id!] =
                                                                                log;
                                                                          }
                                                                        }
                                                                        return map;
                                                                      },
                                                                      shouldRebuild: (prev, next) {
                                                                        if (prev.length !=
                                                                            next.length) {
                                                                          return true;
                                                                        }
                                                                        for (final entry
                                                                            in prev.entries) {
                                                                          final prevLog =
                                                                              entry.value;
                                                                          final nextLog =
                                                                              next[entry.key];
                                                                          if (nextLog ==
                                                                              null) {
                                                                            return true;
                                                                          }
                                                                          if (prevLog.setType != nextLog.setType ||
                                                                              prevLog.isCompleted != nextLog.isCompleted ||
                                                                              prevLog.weightKg != nextLog.weightKg ||
                                                                              prevLog.reps != nextLog.reps ||
                                                                              prevLog.prescribedWeight != nextLog.prescribedWeight ||
                                                                              prevLog.prescribedRepMin != nextLog.prescribedRepMin ||
                                                                              prevLog.progressionData != nextLog.progressionData) {
                                                                            return true;
                                                                          }
                                                                        }
                                                                        return false;
                                                                      },
                                                                      builder: (context, selection, child) {
                                                                        final exerciseSetLogs =
                                                                            selection;
                                                                        final hideAddedWeight =
                                                                            optional &&
                                                                            !expanded &&
                                                                            !hasLoad(
                                                                              exerciseSetLogs,
                                                                            );
                                                                        return AnimatedSize(
                                                                          duration: const Duration(
                                                                            milliseconds:
                                                                                260,
                                                                          ),
                                                                          curve:
                                                                              Curves.easeInOutCubic,
                                                                          alignment:
                                                                              Alignment.topCenter,
                                                                          child: Column(
                                                                            crossAxisAlignment:
                                                                                CrossAxisAlignment.start,
                                                                            children: [
                                                                              // FIX: Insert header row dynamically.
                                                                              _buildHeaderRow(
                                                                                mask,
                                                                                l10n,
                                                                                hideAddedWeight,
                                                                              ),

                                                                              // Set Rows
                                                                              ReorderableSetList(
                                                                                itemCount: routineExercise.setTemplates.length,
                                                                                enabled: routineExercise.id != null,
                                                                                onReorderSet: routineExercise.id == null
                                                                                    ? null
                                                                                    : (oldIndex, newIndex) => manager.reorderSet(routineExercise.id!, oldIndex, newIndex),
                                                                                itemBuilder: (context, setIndex) {
                                                                                  final template = routineExercise.setTemplates[setIndex];
                                                                                  final templateId = template.id!;
                                                                                  final setLog = exerciseSetLogs[templateId];

                                                                                  if (setLog == null) {
                                                                                    return SizedBox.shrink(key: ValueKey('live_set_$templateId'));
                                                                                  }
                                                                                  final currentSetTypes = routineExercise.setTemplates
                                                                                      .map(
                                                                                        (currentTemplate) => exerciseSetLogs[currentTemplate.id]?.setType ?? currentTemplate.setType,
                                                                                      )
                                                                                      .toList();
                                                                                  final position = WorkoutSetPositionMapper.positionAt(currentSetTypes, setIndex);

                                                                                  return LiveWorkoutSetRow(
                                                                                    key: ValueKey('live_set_$templateId'),
                                                                                    setIndex: position.ordinal,
                                                                                    rowIndex: setIndex,
                                                                                    templateId: templateId,
                                                                                    setLog: setLog,
                                                                                    lastPerfSets: manager.lastPerformances[routineExercise.exercise.canonicalName] ?? [],
                                                                                    currentSetTypes: currentSetTypes,
                                                                                    template: template,
                                                                                    manager: manager,
                                                                                    mask: mask,
                                                                                    hideAddedWeight: hideAddedWeight,
                                                                                    bodyweightKg: manager.bodyweightKg,
                                                                                  );
                                                                                },
                                                                              ),
                                                                              Padding(
                                                                                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                                                                                child: AddSetButton(
                                                                                  labelStyle: workoutActionTextStyle(context),
                                                                                  onPressed: () => _addSet(routineExercise),
                                                                                ),
                                                                              ),
                                                                            ],
                                                                          ),
                                                                        );
                                                                      },
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                    ],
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

                    // Soft bottom fade-out vignette shadow underneath rest timer, FAB & attribution
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      height: DesignConstants.bottomVignetteHeight,
                      child: IgnorePointer(
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: DesignConstants.bottomVignetteGradient(
                              Theme.of(context).brightness == Brightness.dark,
                            ),
                          ),
                        ),
                      ),
                    ),
                    // Layer 2 (Top): Floating/sticky Liquid Glass bar, FAB, and attribution
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: RepaintBoundary(
                        child: SafeArea(
                          top: false,
                          bottom: false,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 12.0),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                HiddenWhileKeyboardVisible(
                                  child:
                                      Selector<
                                        LiveWorkoutViewModel,
                                        ({
                                          int? activeTimerId,
                                          int setTimerElapsed,
                                          int remainingRest,
                                          bool showRestDone,
                                        })
                                      >(
                                        selector: (_, vm) {
                                          final activeTimerId =
                                              vm.activeSetTimerId;
                                          return (
                                            activeTimerId: activeTimerId,
                                            setTimerElapsed:
                                                activeTimerId != null
                                                ? vm.setTimerElapsedSeconds(
                                                    activeTimerId,
                                                  )
                                                : 0,
                                            remainingRest:
                                                vm.remainingRestSeconds,
                                            showRestDone: vm.showRestDone,
                                          );
                                        },
                                        builder: (context, state, _) {
                                          final activeTimerId =
                                              state.activeTimerId;
                                          final isRestRunning =
                                              state.remainingRest > 0;
                                          final showRest =
                                              isRestRunning ||
                                              state.showRestDone;
                                          return AnimatedSize(
                                            duration: const Duration(
                                              milliseconds: 320,
                                            ),
                                            curve: Curves.easeInOutCubic,
                                            alignment: Alignment.bottomCenter,
                                            child: Column(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                if (activeTimerId != null)
                                                  LiveWorkoutRestBar(
                                                    key: const ValueKey(
                                                      'live_set_timer_bar',
                                                    ),
                                                    isRunning: true,
                                                    isDoneBanner: false,
                                                    remainingRestSeconds:
                                                        state.setTimerElapsed,
                                                    onAdjustRestTime:
                                                        manager.adjustSetTimer,
                                                    onCancelRest: () =>
                                                        manager.stopSetTimer(
                                                          activeTimerId,
                                                        ),
                                                    actionLabel:
                                                        l10n.setTimerStop,
                                                    actionIcon:
                                                        Icons.stop_rounded,
                                                    formatAsStopwatch: true,
                                                  ),
                                                if (showRest)
                                                  LiveWorkoutRestBar(
                                                    key: const ValueKey(
                                                      'live_rest_timer_bar',
                                                    ),
                                                    isRunning: isRestRunning,
                                                    isDoneBanner:
                                                        !isRestRunning,
                                                    remainingRestSeconds:
                                                        state.remainingRest,
                                                    onAdjustRestTime:
                                                        manager.adjustRestTime,
                                                    onCancelRest:
                                                        manager.cancelRest,
                                                  ),
                                              ],
                                            ),
                                          );
                                        },
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    Selector<LiveWorkoutViewModel, int>(
                      selector: (_, vm) =>
                          (vm.remainingRestSeconds > 0 || vm.showRestDone
                              ? 1
                              : 0) +
                          (vm.activeSetTimerId != null ? 1 : 0),
                      builder: (context, barCount, child) {
                        return AnimatedPositioned(
                          duration: const Duration(milliseconds: 320),
                          curve: Curves.easeInOutCubic,
                          bottom: barCount > 0
                              ? 20.0 +
                                    barCount *
                                        (DesignConstants.workoutOverlayHeight +
                                            8.0)
                              : (12.0 + MediaQuery.paddingOf(context).bottom),
                          right: 16.0,
                          child: child!,
                        );
                      },
                      child: RepaintBoundary(
                        child: HiddenWhileKeyboardVisible(
                          child: LiveWorkoutFab(onPressed: _addExercise),
                        ),
                      ),
                    ),

                    // --- Top Celebration Banner ---
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: RepaintBoundary(
                        child: _buildPRCelebrationBanner(),
                      ),
                    ),

                    // --- Keyboard Done Accessory Bar ---
                    const WorkoutKeyboardAccessoryBar(
                      showProgressionToggle: true,
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  String _formatDisplayWeightText(
    String metricText,
    UnitService unitService, {
    int fractionDigits = 1,
  }) {
    final value = _extractNumericValue(metricText);
    if (value == null) return metricText;
    return '${unitService.formatDisplayWeight(value, fractionDigits: fractionDigits)} ${unitService.suffixFor(UnitDimension.weight)}';
  }

  double? _extractNumericValue(String text) {
    final match = RegExp(r'[-+]?\d+(?:[.,]\d+)?').firstMatch(text);
    if (match == null) return null;
    return double.tryParse(match.group(0)!.replaceAll(',', '.'));
  }
}
