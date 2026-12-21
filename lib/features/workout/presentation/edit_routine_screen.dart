import '../../../services/unit_service.dart';

import 'package:provider/provider.dart';
// lib/screens/edit_routine_screen.dart
// FINAL: Cardio Clean-Up (1 Set, Cleaner Layout, Empty Defaults)

import 'package:material_ui/material_ui.dart';

import 'dart:async';

import '../data/sources/workout_local_data_source.dart';
import '../data/manual_training_plan_repository.dart';
import 'manual_plan_text.dart';
import '../domain/services/workout_plan_notification_orchestrator.dart';
import '../../sharing/share_service.dart';
import '../../sharing/share_import_sheet.dart';
import '../../exercise_catalog/presentation/exercise_mapping_screen.dart';
import '../../sharing/share_link_repository.dart';
import '../../../generated/app_localizations.dart';
import '../../exercise_catalog/domain/models/exercise.dart';
import '../domain/models/routine.dart';
import '../domain/models/routine_exercise.dart';
import '../domain/models/set_template.dart';
import '../domain/classification/exercise_log_mask.dart';
import '../domain/parsers/rep_range_parser.dart' as progression_parser;
import '../../../services/haptic_feedback_service.dart';
import '../../exercise_catalog/presentation/exercise_catalog_screen.dart';
import '../../../util/design_constants.dart';
import '../../app/presentation/widgets/glass_bottom_menu.dart';
import 'widgets/edit_routine_fab.dart';
import '../../../widgets/common/card_morph_route.dart';
import '../../../widgets/common/app_scrollbar.dart';
import '../../../widgets/common/global_app_bar.dart';
import 'reorder_scroll_anchor.dart';
import 'widgets/edit_routine_exercise_card.dart';
import 'widgets/exercise_notes_dialog.dart';
import 'widgets/reorder_drag_proxy.dart';
import 'widgets/routine_pause_time_dialog.dart';
import 'widgets/routine_set_row_widget.dart';
import 'widgets/workout_keyboard_accessory_bar.dart';
import 'widgets/set_type_menu.dart';

import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../widgets/common/app_button.dart';
import '../../../widgets/common/empty_states/cold_start_empty_state.dart';
import '../../../services/telemetry/telemetry_service.dart';

/// A screen for creating or modifying a [Routine].
///
/// Allows users to name their routine and manage a list of [RoutineExercise] items.
/// Each exercise can have multiple sets with target reps, weight, and RIR.
class EditRoutineScreen extends StatefulWidget {
  /// The [Routine] to be edited. If null, a new routine is created.
  final Routine? routine;
  final String? initialFolderId;
  final bool offerPlanUpdateOnSave;
  const EditRoutineScreen({
    super.key,
    this.routine,
    this.initialFolderId,
    this.offerPlanUpdateOnSave = true,
  });

  @override
  State<EditRoutineScreen> createState() => _EditRoutineScreenState();
}

class _EditRoutineScreenState extends State<EditRoutineScreen> {
  final _nameController = TextEditingController();
  List<RoutineExercise> _routineExercises = [];
  bool _isNewRoutine = true;
  bool _isEditMode = true;
  int? _routineId;
  String _originalName = '';
  bool _isLoading = false;
  bool _routineChangedInSession = false;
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
    if (!_isEditMode) return;
    _touchedAnchorId = anchorId;
    _pointerDownPosition = event.position;
    _collapseTimer?.cancel();
    _collapseTimer = Timer(const Duration(milliseconds: 180), () {
      if (mounted && !_isDragging && _isEditMode) {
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
      _trackReorderHover(event.position.dy);
    }
  }

  double? _lastDragPointerY;

  void _trackReorderHover(double pointerGlobalY) {
    _lastDragPointerY = pointerGlobalY;
    ReorderHapticFeedback.onPointerMove(
      pointerGlobalY: pointerGlobalY,
      anchor: _scrollAnchor,
      itemIds: [
        for (int i = 0; i < _routineExercises.length; i++)
          _routineExercises[i].id ?? i,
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

  final OverlayPortalController _fabOverlayController =
      OverlayPortalController();

  final Map<int, TextEditingController> _repsControllers = {};
  final Map<int, TextEditingController> _repsMaxControllers = {};
  final Map<int, TextEditingController> _weightControllers = {};
  final Map<int, TextEditingController> _rirControllers = {};
  final Map<Object, RoutineRepInputMode> _repModes = {};
  final Set<int> _promotedMaxOnlySetIds = <int>{};
  final Set<int> _deletingExerciseIds = <int>{};
  static const ShareService _shareService = ShareService();

  String _originalState = '';
  bool _canPop = false;

  Object _modeKey(RoutineExercise re) => re.id ?? identityHashCode(re);

  RoutineRepInputMode _inferInitialRepMode(RoutineExercise re) {
    if (ExerciseLogMask.forExercise(re.exercise).logsDuration) {
      return RoutineRepInputMode.reps;
    }
    for (final st in re.setTemplates) {
      final range = progression_parser.resolveRepRange(
        targetReps: st.targetReps,
        targetRepMin: st.targetRepMin,
        targetRepMax: st.targetRepMax,
      );
      if (range != null && range.min != range.max) {
        return RoutineRepInputMode.range;
      }
    }
    return RoutineRepInputMode.reps;
  }

  RoutineRepInputMode _repModeFor(RoutineExercise re) =>
      _repModes[_modeKey(re)] ?? _inferInitialRepMode(re);

  void _changeRepInputMode(RoutineExercise re, RoutineRepInputMode nextMode) {
    final key = _modeKey(re);
    final currentMode = _repModeFor(re);
    if (currentMode == nextMode) return;

    setState(() {
      _repModes[key] = nextMode;
      for (final st in re.setTemplates) {
        final id = st.id;
        if (id == null) continue;
        final minCtrl = _repsControllers[id];
        final maxCtrl = _repsMaxControllers[id];
        if (minCtrl == null || maxCtrl == null) continue;

        if (nextMode == RoutineRepInputMode.reps) {
          // Keep maxCtrl intact so switching back to range restores it.
          if (minCtrl.text.trim().isEmpty && maxCtrl.text.trim().isNotEmpty) {
            minCtrl.text = maxCtrl.text.trim();
            _promotedMaxOnlySetIds.add(id);
          }
        } else {
          if (_promotedMaxOnlySetIds.remove(id) &&
              minCtrl.text.trim() == maxCtrl.text.trim()) {
            minCtrl.clear();
          }
        }
      }
    });
  }

  String _serializeState() {
    final sb = StringBuffer();
    sb.write(_nameController.text.trim());
    sb.write('|');
    for (var re in _routineExercises) {
      sb.write(
        '${re.id}:${re.notes ?? ''}:${re.pauseSeconds ?? ''}:'
        '${re.supersetGroup ?? ''};',
      );
      final mask = ExerciseLogMask.forExercise(re.exercise);
      final mode = _repModeFor(re);
      for (var st in re.setTemplates) {
        final String reps;
        if (mask.logsDuration) {
          reps = _repsControllers[st.id]?.text ?? '';
        } else if (mode == RoutineRepInputMode.range) {
          final minRaw = _repsControllers[st.id]?.text.trim() ?? '';
          final maxRaw = _repsMaxControllers[st.id]?.text.trim() ?? '';
          if (minRaw.isEmpty && maxRaw.isEmpty) {
            reps = '';
          } else {
            final minVal = int.tryParse(minRaw);
            final maxVal = int.tryParse(maxRaw);
            reps =
                progression_parser.formatRepTarget(min: minVal, max: maxVal) ??
                '$minRaw-$maxRaw';
          }
        } else {
          reps = _repsControllers[st.id]?.text.trim() ?? '';
        }
        final weight = _weightControllers[st.id]?.text ?? '';
        final rir = _rirControllers[st.id]?.text ?? '';
        sb.write('${st.id}:${st.setType}:$reps:$weight:$rir,');
      }
      sb.write(';');
    }
    return sb.toString();
  }

  bool _hasUnsavedChanges() {
    return _serializeState() != _originalState;
  }

  void _handlePopAttempt([Object? result]) async {
    if (!_hasUnsavedChanges()) {
      await _offerPlanUpdate();
      if (!mounted) return;
      setState(() {
        _canPop = true;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).pop(result);
      });
      return;
    }

    final l10n = AppLocalizations.of(context)!;
    final confirmed = await showGlassBottomMenu<bool?>(
      context: context,
      title: l10n.unsavedChangesTitle,
      contentBuilder: (ctx, close) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: DesignConstants.spacingS,
              ),
              child: Text(
                l10n.unsavedChangesContent,
                textAlign: TextAlign.center,
                style: Theme.of(ctx).textTheme.bodyMedium,
              ),
            ),
            const SizedBox(height: DesignConstants.spacingXL),
            Row(
              children: [
                Expanded(
                  child: AppButton.secondary(
                    onPressed: () {
                      close();
                      Navigator.of(ctx).pop(false);
                    },
                    label: l10n.discardButton,
                    tooltip: l10n.discardButton,
                  ),
                ),
                const SizedBox(width: DesignConstants.spacingM),
                Expanded(
                  child: AppButton.primary(
                    onPressed: () {
                      close();
                      Navigator.of(ctx).pop(true);
                    },
                    label: l10n.save,
                    tooltip: l10n.save,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );

    if (confirmed == null) {
      return;
    }

    if (!confirmed) {
      if (mounted) {
        setState(() {
          _canPop = true;
        });
        Navigator.of(context).pop(false);
      }
    } else {
      final success = await _persistRoutineState();
      if (success && mounted) {
        await _offerPlanUpdate();
        if (!mounted) return;
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.snackbarRoutineSaved)));
        HapticFeedbackService.instance.confirmationFeedback();
        setState(() {
          _canPop = true;
        });
        Navigator.of(context).pop(true);
      }
    }
  }

  @override
  void initState() {
    super.initState();
    unawaited(
      TelemetryService.instance.trackScreenView(
        screenName: ScreenName.routineEditor,
      ),
    );
    _scrollController.addListener(_onScrollUpdated);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _fabOverlayController.show();
      }
    });
    if (widget.routine != null) {
      _isNewRoutine = false;
      _isEditMode = false;
      _routineId = widget.routine!.id;
      _nameController.text = widget.routine!.name;
      _originalName = widget.routine!.name;
      _loadExercisesForRoutine();
    } else {
      _originalState = _serializeState();
    }
  }

  void _onScrollUpdated() {
    if (_isDragActive && _lastDragPointerY != null) {
      _trackReorderHover(_lastDragPointerY!);
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScrollUpdated);
    _collapseTimer?.cancel();
    _expandTimer?.cancel();
    _scrollAnchor.discard();
    _scrollController.dispose();
    _nameController.dispose();
    for (var c in _repsControllers.values) {
      c.dispose();
    }
    for (var c in _repsMaxControllers.values) {
      c.dispose();
    }
    for (var c in _weightControllers.values) {
      c.dispose();
    }
    for (var c in _rirControllers.values) {
      c.dispose();
    }
    super.dispose();
  }

  bool _isCardio(RoutineExercise re) {
    return re.exercise.isCardio;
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

  Future<void> _loadExercisesForRoutine() async {
    if (_routineId == null) return;
    setState(() => _isLoading = true);
    final routineWithExercises = await WorkoutLocalDataSource.instance
        .getRoutineById(_routineId!);
    if (mounted && routineWithExercises != null) {
      for (var c in _repsControllers.values) {
        c.dispose();
      }
      for (var c in _repsMaxControllers.values) {
        c.dispose();
      }
      for (var c in _weightControllers.values) {
        c.dispose();
      }
      for (var c in _rirControllers.values) {
        c.dispose();
      }

      _repsControllers.clear();
      _repsMaxControllers.clear();
      _weightControllers.clear();
      _rirControllers.clear();
      _repModes.clear();
      _promotedMaxOnlySetIds.clear();

      for (var re in routineWithExercises.exercises) {
        final isCardio = _isCardio(re);
        final mask = ExerciseLogMask.forExercise(re.exercise);
        _repModes[_modeKey(re)] = _inferInitialRepMode(re);
        for (var st in re.setTemplates) {
          if (mask.logsDuration) {
            String repsText = st.targetReps ?? '';
            if (isCardio && repsText == '8-12') repsText = '';
            _repsControllers[st.id!] = TextEditingController(text: repsText);
            _repsMaxControllers[st.id!] = TextEditingController();
          } else {
            final range = progression_parser.resolveRepRange(
              targetReps: st.targetReps,
              targetRepMin: st.targetRepMin,
              targetRepMax: st.targetRepMax,
            );
            _repsControllers[st.id!] = TextEditingController(
              text: range?.min.toString() ?? '',
            );
            _repsMaxControllers[st.id!] = TextEditingController(
              text: (range != null && range.max != range.min)
                  ? range.max.toString()
                  : '',
            );
          }

          final unitService = context.read<UnitService>();
          final String weightText = (st.targetWeight == null)
              ? ''
              : (isCardio
                    ? unitService
                          .convertDisplayValue(
                            st.targetWeight!,
                            UnitDimension.distance,
                          )
                          .toStringAsFixed(3)
                          .replaceAll(RegExp(r'0*$'), '')
                          .replaceAll(RegExp(r'\.$'), '')
                    : unitService.formatDisplayWeight(st.targetWeight!));
          _weightControllers[st.id!] = TextEditingController(text: weightText);
          _rirControllers[st.id!] = TextEditingController(
            text: isCardio
                ? (st.targetRir?.toString() ?? '')
                : ((st.targetRpe ??
                              (st.targetRir == null
                                  ? null
                                  : (10 - st.targetRir!).toDouble()))
                          ?.toString()
                          .replaceFirst(RegExp(r'\.0$'), '') ??
                      ''),
          );
        }
      }

      setState(() {
        _routineExercises = routineWithExercises.exercises;
        _isLoading = false;
      });
      _originalState = _serializeState();
    } else if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _addExercises({
    BuildContext? sourceContext,
    WidgetBuilder? sourceBuilder,
    void Function(bool hidden)? onSourceVisibilityChanged,
  }) async {
    final measuredRect = CardMorphRoute.measureRect(sourceContext);
    if (_isNewRoutine) {
      final success = await _persistRoutineState(isAddingExercise: true);
      if (!success) return;
    }
    if (!mounted) return;
    final selectedExercise = await Navigator.of(context).push<Exercise>(
      CardMorphRoute(
        sourceRect: measuredRect,
        sourceBorderRadius: 28.0,
        sourceBuilder: sourceBuilder,
        onSourceVisibilityChanged: onSourceVisibilityChanged,
        builder: (context) =>
            const ExerciseCatalogScreen(isSelectionMode: true),
      ),
    );

    if (selectedExercise != null && _routineId != null) {
      // FIX: Check cardio before adding.
      final isCardio = selectedExercise.isCardio;
      final initialSetCount = isCardio ? 1 : 3;

      final newRoutineExercise = await WorkoutLocalDataSource.instance
          .addExerciseToRoutine(
            _routineId!,
            selectedExercise.id!,
            initialSetCount: initialSetCount,
          ); // Parameters

      if (newRoutineExercise != null) {
        if (!mounted) return;
        final unitService = context.read<UnitService>();
        final mask = ExerciseLogMask.forExercise(newRoutineExercise.exercise);
        _repModes[_modeKey(newRoutineExercise)] = _inferInitialRepMode(
          newRoutineExercise,
        );
        for (var st in newRoutineExercise.setTemplates) {
          if (mask.logsDuration) {
            final defaultReps = isCardio ? '' : (st.targetReps ?? '');
            _repsControllers[st.id!] = TextEditingController(text: defaultReps);
            _repsMaxControllers[st.id!] = TextEditingController();
          } else {
            final range = progression_parser.resolveRepRange(
              targetReps: st.targetReps,
              targetRepMin: st.targetRepMin,
              targetRepMax: st.targetRepMax,
            );
            _repsControllers[st.id!] = TextEditingController(
              text: range?.min.toString() ?? '',
            );
            _repsMaxControllers[st.id!] = TextEditingController(
              text: (range != null && range.max != range.min)
                  ? range.max.toString()
                  : '',
            );
          }

          final String weightText = (st.targetWeight == null)
              ? ''
              : (isCardio
                    ? unitService
                          .convertDisplayValue(
                            st.targetWeight!,
                            UnitDimension.distance,
                          )
                          .toStringAsFixed(3)
                          .replaceAll(RegExp(r'0*$'), '')
                          .replaceAll(RegExp(r'\.$'), '')
                    : unitService.formatDisplayWeight(st.targetWeight!));
          _weightControllers[st.id!] = TextEditingController(text: weightText);
          _rirControllers[st.id!] = TextEditingController(
            text: isCardio
                ? (st.targetRir?.toString() ?? '')
                : ((st.targetRpe ??
                              (st.targetRir == null
                                  ? null
                                  : (10 - st.targetRir!).toDouble()))
                          ?.toString()
                          .replaceFirst(RegExp(r'\.0$'), '') ??
                      ''),
          );
        }
        setState(() {
          _routineExercises = [..._routineExercises, newRoutineExercise];
        });
        HapticFeedbackService.instance.confirmationFeedback();
        _originalState = _serializeState();
        _routineChangedInSession = true;
      }
    }
  }

  Future<bool> _persistRoutineState({bool isAddingExercise = false}) async {
    final existingRoutineChanged = !_isNewRoutine && _hasUnsavedChanges();
    final l10n = AppLocalizations.of(context)!;
    FocusScope.of(context).unfocus();

    if (_nameController.text.trim().isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.validatorPleaseEnterRoutineName)),
        );
      }
      return false;
    }

    for (final exercise in _routineExercises) {
      final mask = ExerciseLogMask.forExercise(exercise.exercise);
      if (mask.logsReps && _repModeFor(exercise) == RoutineRepInputMode.range) {
        for (final set in exercise.setTemplates) {
          final minRaw = _repsControllers[set.id]?.text.trim() ?? '';
          final maxRaw = _repsMaxControllers[set.id]?.text.trim() ?? '';
          final minVal = int.tryParse(minRaw);
          final maxVal = int.tryParse(maxRaw);
          if (minVal != null && maxVal != null && minVal > maxVal) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.repRangeInvalidError)),
              );
            }
            return false;
          }
        }
      }
      if (exercise.exercise.isCardio) continue;
      for (final set in exercise.setTemplates) {
        final raw = _rirControllers[set.id]?.text.trim() ?? '';
        if (raw.isEmpty) continue;
        final value = double.tryParse(raw.replaceAll(',', '.'));
        final oldValue =
            set.targetRpe ??
            (set.targetRir == null ? null : (10 - set.targetRir!).toDouble());
        if (value != oldValue &&
            (value == null ||
                value < 6 ||
                value > 10 ||
                (value * 2).roundToDouble() != value * 2)) {
          if (mounted) {
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: Text(l10n.rpeInvalid)));
          }
          return false;
        }
      }
    }

    int? currentRoutineId = _routineId;

    if (_isNewRoutine) {
      final newRoutine = await WorkoutLocalDataSource.instance.createRoutine(
        _nameController.text.trim(),
        folderId: widget.initialFolderId,
      );
      unawaited(
        TelemetryService.instance.trackFeatureUsed(
          featureKey: FeatureKey.routineCreated,
        ),
      );
      currentRoutineId = newRoutine.id;
      if (mounted) {
        setState(() {
          _routineId = newRoutine.id;
          _isNewRoutine = false;
          _originalName = newRoutine.name;
        });
      }
      if (mounted && !isAddingExercise) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.snackbarRoutineCreated)));
      }
    } else {
      if (_nameController.text.trim() != _originalName) {
        await WorkoutLocalDataSource.instance.updateRoutineName(
          currentRoutineId!,
          _nameController.text.trim(),
        );
      }
    }

    final db = WorkoutLocalDataSource.instance;
    for (int i = 0; i < _routineExercises.length; i++) {
      final re = _routineExercises[i];
      final mask = ExerciseLogMask.forExercise(re.exercise);
      final mode = _repModeFor(re);
      final List<SetTemplate> currentTemplates = [];
      for (var set in re.setTemplates) {
        final rirText = _rirControllers[set.id!]?.text ?? '';
        final targetRpe = double.tryParse(rirText.replaceAll(',', '.'));
        final oldRpe =
            set.targetRpe ??
            (set.targetRir == null ? null : (10 - set.targetRir!).toDouble());
        final rpeChanged = !re.exercise.isCardio && targetRpe != oldRpe;

        final String? targetReps;
        final int? targetRepMin;
        final int? targetRepMax;
        if (mask.logsDuration) {
          final rawDuration = _repsControllers[set.id!]?.text.trim() ?? '';
          targetReps = rawDuration.isEmpty ? null : rawDuration;
          targetRepMin = null;
          targetRepMax = null;
        } else if (mode == RoutineRepInputMode.range) {
          final minVal = int.tryParse(
            _repsControllers[set.id!]?.text.trim() ?? '',
          );
          final maxVal = int.tryParse(
            _repsMaxControllers[set.id!]?.text.trim() ?? '',
          );
          final validMin = (minVal != null && minVal > 0) ? minVal : null;
          final validMax = (maxVal != null && maxVal > 0) ? maxVal : null;
          targetReps = progression_parser.formatRepTarget(
            min: validMin,
            max: validMax,
          );
          final resolved = progression_parser.resolveRepRange(
            targetReps: targetReps,
          );
          targetRepMin = resolved?.min;
          targetRepMax = resolved?.max;
        } else {
          final repVal = int.tryParse(
            _repsControllers[set.id!]?.text.trim() ?? '',
          );
          final validRep = (repVal != null && repVal > 0) ? repVal : null;
          targetReps = validRep?.toString();
          targetRepMin = validRep;
          targetRepMax = validRep;
          _repsMaxControllers[set.id!]?.clear();
          _promotedMaxOnlySetIds.remove(set.id);
        }

        final weightRawText = _weightControllers[set.id!]!.text.trim();
        final double? parsedWeight = weightRawText.isEmpty
            ? null
            : (() {
                final raw = double.tryParse(weightRawText.replaceAll(',', '.'));
                if (raw == null) return null;
                final unitService = context.read<UnitService>();
                return unitService.convertToMetric(
                  raw,
                  re.exercise.isCardio
                      ? UnitDimension.distance
                      : UnitDimension.weight,
                );
              })();

        currentTemplates.add(
          set.copyWith(
            targetReps: targetReps,
            clearTargetReps: targetReps == null,
            targetRepMin: targetRepMin,
            clearTargetRepMin: targetRepMin == null,
            targetRepMax: targetRepMax,
            clearTargetRepMax: targetRepMax == null,
            targetWeight: parsedWeight,
            clearTargetWeight: parsedWeight == null,
            targetRir: re.exercise.isCardio ? int.tryParse(rirText) : null,
            clearTargetRir: re.exercise.isCardio ? rirText.isEmpty : rpeChanged,
            targetRpe: rpeChanged ? targetRpe : null,
            clearTargetRpe: rpeChanged && targetRpe == null,
          ),
        );
      }
      await db.replaceSetTemplatesForExercise(re.id!, currentTemplates);
      await db.updateRoutineExerciseNotes(re.id!, re.notes);
      _routineExercises[i] = re.copyWith(setTemplates: currentTemplates);
    }

    _originalState = _serializeState();
    if (existingRoutineChanged) _routineChangedInSession = true;
    return true;
  }

  Future<void> _offerPlanUpdate() async {
    if (!widget.offerPlanUpdateOnSave ||
        !_routineChangedInSession ||
        _routineId == null ||
        !mounted) {
      return;
    }
    final plans = ManualTrainingPlanRepository();
    if (!await plans.isRoutineUsed(_routineId!)) {
      _routineChangedInSession = false;
      return;
    }
    if (!mounted) return;
    final text = ManualPlanText(context);
    final include = await showGlassBottomMenu<bool?>(
      context: context,
      title: text.get('routineChanged'),
      contentBuilder: (ctx, close) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppButton.secondary(
            label: text.get('routineOnly'),
            onPressed: () {
              close();
              Navigator.of(ctx).pop(false);
            },
          ),
          const SizedBox(height: DesignConstants.spacingM),
          AppButton.primary(
            label: text.get('updatePlan'),
            onPressed: () {
              close();
              Navigator.of(ctx).pop(true);
            },
          ),
        ],
      ),
    );
    if (include == null) return;
    if (include) {
      await plans.includeRoutineEdit(_routineId!);
      await WorkoutPlanNotificationOrchestrator().synchronize();
    }
    _routineChangedInSession = false;
  }

  Future<bool> _saveRoutine() async {
    final success = await _persistRoutineState();
    if (success && mounted) {
      if (_routineId != null) {
        await WorkoutLocalDataSource.instance.touchRoutineLastUsed(_routineId!);
      }
      await _offerPlanUpdate();
      if (!mounted) return success;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.snackbarRoutineSaved),
        ),
      );
      HapticFeedbackService.instance.confirmationFeedback();
      setState(() {
        _isEditMode = false;
        _canPop = true;
      });
    }
    return success;
  }

  void _addSet(RoutineExercise routineExercise) {
    setState(() {
      final mask = ExerciseLogMask.forExercise(routineExercise.exercise);
      final mode = _repModeFor(routineExercise);
      var syntheticId = DateTime.now().millisecondsSinceEpoch;
      while (_repsControllers.containsKey(syntheticId)) {
        syntheticId++;
      }

      String minText = '';
      String maxText = '';
      String? targetReps;
      int? targetRepMin;
      int? targetRepMax;

      if (mask.logsDuration) {
        targetReps = '';
      } else if (mode == RoutineRepInputMode.range) {
        if (routineExercise.setTemplates.isNotEmpty) {
          final lastSet = routineExercise.setTemplates.last;
          minText = _repsControllers[lastSet.id]?.text.trim() ?? '';
          maxText = _repsMaxControllers[lastSet.id]?.text.trim() ?? '';
        }
        if (minText.isEmpty && maxText.isEmpty) {
          minText = '8';
          maxText = '12';
        }
        targetRepMin = int.tryParse(minText);
        targetRepMax = int.tryParse(maxText);
        targetReps = progression_parser.formatRepTarget(
          min: targetRepMin,
          max: targetRepMax,
        );
      } else if (mask.logsReps) {
        if (routineExercise.setTemplates.isNotEmpty) {
          final lastSet = routineExercise.setTemplates.last;
          minText = _repsControllers[lastSet.id]?.text.trim() ?? '';
        }
        targetRepMin = int.tryParse(minText);
        targetRepMax = targetRepMin;
        targetReps = minText;
      }

      final newSet = SetTemplate(
        id: syntheticId,
        setType: 'normal',
        targetReps: targetReps,
        targetRepMin: targetRepMin,
        targetRepMax: targetRepMax,
      );

      final exerciseIndex = _routineExercises.indexOf(routineExercise);
      if (exerciseIndex == -1) return;

      final updatedTemplates = [...routineExercise.setTemplates, newSet];
      final updatedExercise = RoutineExercise(
        progressionData: routineExercise.progressionData,
        id: routineExercise.id,
        exercise: routineExercise.exercise,
        setTemplates: updatedTemplates,
        pauseSeconds: routineExercise.pauseSeconds,
        supersetGroup: routineExercise.supersetGroup,
        notes: routineExercise.notes,
      );
      _routineExercises[exerciseIndex] = updatedExercise;

      _repsControllers[newSet.id!] = TextEditingController(text: minText);
      _repsMaxControllers[newSet.id!] = TextEditingController(text: maxText);
      _weightControllers[newSet.id!] = TextEditingController();
      _rirControllers[newSet.id!] = TextEditingController();
    });
  }

  void _removeSet(RoutineExercise re, int setTemplateId, int index) {
    setState(() {
      final exerciseIndex = _routineExercises.indexOf(re);
      if (exerciseIndex == -1) return;

      final updatedTemplates = [...re.setTemplates];
      updatedTemplates.removeAt(index);

      final updatedExercise = re.copyWith(setTemplates: updatedTemplates);
      _routineExercises[exerciseIndex] = updatedExercise;

      _repsControllers.remove(setTemplateId)?.dispose();
      _repsMaxControllers.remove(setTemplateId)?.dispose();
      _promotedMaxOnlySetIds.remove(setTemplateId);
      _weightControllers.remove(setTemplateId)?.dispose();
      _rirControllers.remove(setTemplateId)?.dispose();
    });
  }

  Future<void> _deleteExerciseNote(RoutineExercise re) async {
    setState(() {
      final exerciseIndex = _routineExercises.indexOf(re);
      if (exerciseIndex != -1) {
        _routineExercises[exerciseIndex] = re.copyWith(clearNotes: true);
      }
    });
    if (re.id != null) {
      await WorkoutLocalDataSource.instance.updateRoutineExerciseNotes(
        re.id!,
        null,
      );
    }
    _originalState = _serializeState();
    _routineChangedInSession = true;
  }

  void _editExerciseNotes(BuildContext context, RoutineExercise re) async {
    final l10n = AppLocalizations.of(context)!;
    final result = await showGlassBottomMenu<String?>(
      context: context,
      title: l10n.pinnedRoutineNoteTitle,
      contentBuilder: (ctx, close) {
        return ExerciseNotesDialog(
          initialNotes: re.notes,
          onSave: (notes) {
            close();
            Navigator.of(ctx).pop(notes);
          },
          onDelete: () {
            close();
            Navigator.of(ctx).pop('');
          },
          onCancel: () {
            close();
            Navigator.of(ctx).pop(null);
          },
        );
      },
    );

    if (result != null) {
      setState(() {
        final exerciseIndex = _routineExercises.indexOf(re);
        if (exerciseIndex != -1) {
          _routineExercises[exerciseIndex] = re.copyWith(
            notes: result,
            clearNotes: result.isEmpty,
          );
        }
      });
      if (re.id != null) {
        await WorkoutLocalDataSource.instance.updateRoutineExerciseNotes(
          re.id!,
          result.isNotEmpty ? result : null,
        );
      }
      _originalState = _serializeState();
      _routineChangedInSession = true;
    }
  }

  void _changeSetType(SetTemplate setTemplate, String newType) {
    setState(() {
      final reIndex = _routineExercises.indexWhere(
        (re) => re.setTemplates.contains(setTemplate),
      );
      if (reIndex == -1) return;

      final routineExercise = _routineExercises[reIndex];
      final setIndex = routineExercise.setTemplates.indexOf(setTemplate);
      if (setIndex == -1) return;

      final updatedTemplates = [...routineExercise.setTemplates];
      updatedTemplates[setIndex] = setTemplate.copyWith(setType: newType);

      _routineExercises[reIndex] = routineExercise.copyWith(
        setTemplates: updatedTemplates,
      );
    });
  }

  void _reorderSet(
    RoutineExercise routineExercise,
    int oldIndex,
    int newIndex,
  ) {
    setState(() {
      final exerciseIndex = routineExercise.id != null
          ? _routineExercises.indexWhere((e) => e.id == routineExercise.id)
          : _routineExercises.indexOf(routineExercise);
      if (exerciseIndex == -1) return;

      final currentExercise = _routineExercises[exerciseIndex];
      final templates = List<SetTemplate>.of(currentExercise.setTemplates);
      if (oldIndex < 0 ||
          oldIndex >= templates.length ||
          newIndex < 0 ||
          newIndex >= templates.length ||
          oldIndex == newIndex) {
        return;
      }

      final moved = templates.removeAt(oldIndex);
      templates.insert(newIndex, moved);
      _routineExercises[exerciseIndex] = currentExercise.copyWith(
        setTemplates: templates,
      );
    });
  }

  void _showSetTypePicker(SetTemplate setTemplate) {
    showExplanationRichSetTypeSheet(
      context: context,
      onSelected: (newType) => _changeSetType(setTemplate, newType),
    );
  }

  void _editPauseTime(RoutineExercise re) async {
    final l10n = AppLocalizations.of(context)!;

    final result = await showGlassBottomMenu<({bool saved, int? value})>(
      context: context,
      title: l10n.editPauseTimeTitle,
      headerTrailing: (re.pauseSeconds != null && re.pauseSeconds! > 0)
          ? TextButton(
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(0, 0),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              onPressed: () {
                HapticFeedbackService.instance.selectionFeedback();
                Navigator.of(context).pop((saved: true, value: null));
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
          initialPauseSeconds: re.pauseSeconds,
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
      await WorkoutLocalDataSource.instance.updatePauseTime(
        re.id!,
        result.value,
      );
      setState(() {
        final exerciseIndex = _routineExercises.indexOf(re);
        if (exerciseIndex != -1) {
          _routineExercises[exerciseIndex] = re.copyWith(
            pauseSeconds: result.value,
            clearPauseSeconds: result.value == null,
          );
        }
      });
      _originalState = _serializeState();
      _routineChangedInSession = true;
    }
  }

  void _deleteSingleExercise(RoutineExercise ex) async {
    final l10n = AppLocalizations.of(context)!;

    final confirmed = await showDeleteConfirmation(
      context,
      title: l10n.deleteExerciseConfirmTitle,
      content: l10n.deleteExerciseConfirmContent(
        ex.exercise.getLocalizedName(context),
      ),
    );

    if (confirmed && _routineId != null) {
      // Deleting reloads the routine from the DB, so any edits that only live
      // in the text controllers (or freshly added sets) would be thrown away.
      // Persist them first and abort the delete if that fails.
      final persisted = await _persistRoutineState();
      if (!persisted || !mounted) return;

      final id = ex.id;
      if (id != null) {
        HapticFeedbackService.instance.selectionFeedback();
        setState(() {
          _deletingExerciseIds.add(id);
        });
        await Future.delayed(const Duration(milliseconds: 280));
        _deletingExerciseIds.remove(id);
      }
      await WorkoutLocalDataSource.instance.removeExerciseFromRoutine(ex.id!);
      _loadExercisesForRoutine();
    }
  }

  void _onReorderItem(int oldIndex, int newIndex) {
    setState(() {
      _routineExercises = reorderRoutineExercise(
        _routineExercises,
        oldIndex,
        newIndex,
      );
    });
    if (_routineId != null) {
      WorkoutLocalDataSource.instance.updateExerciseOrder(
        _routineId!,
        _routineExercises,
      );
    }
    _originalState = _serializeState();
    _routineChangedInSession = true;
  }

  Future<void> _toggleSupersetAfter(int upperIndex) async {
    if (upperIndex < 0 || upperIndex + 1 >= _routineExercises.length) return;
    // The action writes immediately. Preserve any controller-only edits in the
    // same transaction boundary before changing the group state.
    final persisted = await _persistRoutineState();
    if (!persisted || !mounted) return;
    setState(() {
      _routineExercises = toggleSupersetConnectionAfter(
        _routineExercises,
        upperIndex,
      );
    });

    if (_routineId != null) {
      await WorkoutLocalDataSource.instance.updateExerciseOrder(
        _routineId!,
        _routineExercises,
      );
    }
    _originalState = _serializeState();
    _routineChangedInSession = true;
  }

  void _shareCurrentRoutine() {
    final name = _nameController.text.trim();
    final routine = Routine(
      id: _routineId,
      name: name.isEmpty ? _originalName : name,
      exercises: _routineExercises,
    );
    _shareService.showRoutineShareSheet(context: context, routine: routine);
  }

  Future<void> _importRoutine() async {
    final l10n = AppLocalizations.of(context)!;
    final payload = await showShareImportSheet(
      context: context,
      expectedType: 'routine',
      warning: l10n.shareImportReplaceWarning,
    );
    if (payload == null || !mounted) return;
    try {
      final repository = ShareLinkRepository(
        reviewExercises: reviewWorkoutExercises(context),
      );
      if (_routineId == null) {
        final imported = await repository.importRoutine(payload);
        _routineId = imported.id;
        _isNewRoutine = false;
      } else {
        await repository.replaceRoutine(_routineId!, payload);
      }
      if (!mounted) return;
      _nameController.text = payload.name;
      _originalName = payload.name;
      _routineChangedInSession = true;
      setState(() {
        _isEditMode = true;
        _canPop = false;
      });
      await _loadExercisesForRoutine();
      await _offerPlanUpdate();
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.shareImportSuccess)));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.shareImportInvalid)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final double topPadding =
        MediaQuery.paddingOf(context).top + kToolbarHeight;

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: PopScope(
        canPop: _canPop,
        onPopInvokedWithResult: (didPop, result) async {
          if (didPop) return;
          _handlePopAttempt(result);
        },
        child: Scaffold(
          extendBodyBehindAppBar: true,
          extendBody: true,
          backgroundColor: colorScheme.surface,
          appBar: GlobalAppBar(
            automaticallyImplyLeading: false,
            leading: Navigator.of(context).canPop()
                ? IconButton(
                    tooltip: MaterialLocalizations.of(context)
                        .backButtonTooltip,
                    icon: const Icon(LucideIcons.arrow_left),
                    onPressed: () => _handlePopAttempt(),
                  )
                : null,
            title: _isEditMode
                ? (_isNewRoutine ? l10n.titleNewRoutine : l10n.titleEditRoutine)
                : (_nameController.text.isNotEmpty
                      ? _nameController.text
                      : l10n.titleEditRoutine),
            actions: [
              if (!_isNewRoutine)
                IconButton(
                  tooltip: l10n.share,
                  icon: Icon(DesignConstants.adaptiveShareIcon),
                  onPressed: _shareCurrentRoutine,
                ),
              if (_isEditMode)
                IconButton(
                  tooltip: l10n.shareImportSectionTitle,
                  icon: const Icon(LucideIcons.file_down),
                  onPressed: _importRoutine,
                ),
              if (_isEditMode)
                TextButton(
                  onPressed: () => _saveRoutine(),
                  child: Text(
                    l10n.save,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                )
              else
                IconButton(
                  icon: const Icon(LucideIcons.pencil),
                  tooltip: l10n.editRoutine,
                  onPressed: () => setState(() => _isEditMode = true),
                ),
            ],
          ),
          body: Stack(
            children: [
              // Layer 1 (Bottom): The full scrollable viewport container
              RepaintBoundary(
                child: Column(
                  children: [
                    if (_isEditMode) ...[
                      Padding(
                        padding: DesignConstants.cardPadding.copyWith(
                          top: DesignConstants.cardPadding.top + topPadding,
                        ),
                        child: TextFormField(
                          controller: _nameController,
                          decoration: InputDecoration(
                            labelText: l10n.formFieldRoutineName,
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return l10n.validatorPleaseEnterRoutineName;
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(height: DesignConstants.spacingXS),
                      Divider(
                        height: 1,
                        thickness: 1,
                        color: colorScheme.onSurfaceVariant.withValues(
                          alpha: 0.1,
                        ),
                      ),
                    ],
                    Expanded(
                      child: _isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : _routineExercises.isEmpty
                          ? Padding(
                              padding: EdgeInsets.only(
                                top: _isEditMode ? 0.0 : topPadding,
                              ),
                              child: ColdStartEmptyState(
                                icon: LucideIcons.circle_plus,
                                title: l10n.emptyStateAddFirstExercise,
                                subtitle:
                                    l10n.emptyStateAddFirstExerciseSubtitle,
                                callToAction: l10n.fabAddExercise,
                                targetCenter: false,
                                customEndXOffset: 110.0,
                                customTargetYOffset:
                                    100.0 +
                                    MediaQuery.paddingOf(context).bottom,
                              ),
                            )
                          : Listener(
                              onPointerMove: (e) {
                                if (_isDragActive) {
                                  _trackReorderHover(e.position.dy);
                                }
                              },
                              child: MediaQuery.removePadding(
                                context: context,
                                removeTop: _isEditMode,
                                child: AppScrollbar(
                                  controller: _scrollController,
                                  builder: (context, scrollController) => ReorderableListView.builder(
                                    scrollController: scrollController,
                                    buildDefaultDragHandles: false,
                                    scrollCacheExtent:
                                        const ScrollCacheExtent.pixels(1500.0),
                                    header: ReorderHeadroom(
                                      height: _isDragging
                                          ? _dynamicHeadroom
                                          : 0.0,
                                    ),
                                    itemCount: _routineExercises.length,
                                    padding: EdgeInsets.only(
                                      top: _isEditMode ? 0.0 : topPadding,
                                      bottom:
                                          DesignConstants.bottomContentSpacer +
                                          MediaQuery.paddingOf(context).bottom,
                                    ),
                                    proxyDecorator:
                                        (
                                          Widget child,
                                          int index,
                                          Animation<double> animation,
                                        ) {
                                          if (index >= 0 &&
                                              index <
                                                  _routineExercises.length) {
                                            final routineExercise =
                                                _routineExercises[index];
                                            final membership =
                                                supersetMembershipAt(
                                                  _routineExercises,
                                                  index,
                                                );
                                            final supersetColor =
                                                membership == null
                                                ? null
                                                : DesignConstants
                                                      .supersetColors[membership
                                                          .groupIndex %
                                                      DesignConstants
                                                          .supersetColors
                                                          .length];
                                            final proxyChild =
                                                EditRoutineExerciseCard(
                                                  routineExercise:
                                                      routineExercise,
                                                  index: index,
                                                  isCardio: _isCardio(
                                                    routineExercise,
                                                  ),
                                                  isDragging: true,
                                                  isEditMode: _isEditMode,
                                                  canDrag: true,
                                                  showPauseAction:
                                                      membership?.isLast ??
                                                      true,
                                                  supersetLabel:
                                                      membership?.label,
                                                  supersetColor: supersetColor,
                                                  repsControllers:
                                                      _repsControllers,
                                                  repsMaxControllers:
                                                      _repsMaxControllers,
                                                  weightControllers:
                                                      _weightControllers,
                                                  rirControllers:
                                                      _rirControllers,
                                                  repInputMode: _repModeFor(
                                                    routineExercise,
                                                  ),
                                                  onEditNotes: () {},
                                                  onEditPauseTime: () {},
                                                  onDeleteExercise: () {},
                                                  onAddSet: () {},
                                                  onShowSetTypePicker: (_) {},
                                                  onSetTypeChanged: (_, _) {},
                                                  onRemoveSet: (_, _) {},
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
                                    onReorderStart: (index) {
                                      if (!_isEditMode) return;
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
                                      WidgetsBinding.instance
                                          .addPostFrameCallback((_) {
                                            if (_fabOverlayController
                                                .isShowing) {
                                              _fabOverlayController.hide();
                                              _fabOverlayController.show();
                                            }
                                          });
                                    },
                                    onReorderEnd: (index) {
                                      _isDragActive = false;
                                      ReorderHapticFeedback.onDragEnd();
                                      _scheduleExpandAfterDrop();
                                    },
                                    onReorderItem: _onReorderItem,
                                    itemBuilder: (context, index) {
                                      final routineExercise =
                                          _routineExercises[index];
                                      final bool isCardio = _isCardio(
                                        routineExercise,
                                      );
                                      final membership = supersetMembershipAt(
                                        _routineExercises,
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
                                        child: Column(
                                          children: [
                                            AnimatedSize(
                                              duration:
                                                  kReorderCardResizeDuration,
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
                                                      opacity: isDeleting
                                                          ? 0.0
                                                          : 1.0,
                                                      child: RepaintBoundary(
                                                        key: ValueKey(
                                                          routineExercise.id,
                                                        ),
                                                        child: EditRoutineExerciseCard(
                                                          routineExercise:
                                                              routineExercise,
                                                          index: index,
                                                          isCardio: isCardio,
                                                          isDragging:
                                                              _isDragging,
                                                          isEditMode:
                                                              _isEditMode,
                                                          canDrag: true,
                                                          showPauseAction:
                                                              membership
                                                                  ?.isLast ??
                                                              true,
                                                          supersetLabel:
                                                              membership?.label,
                                                          supersetColor:
                                                              supersetColor,
                                                          continuesSupersetAbove:
                                                              !(membership
                                                                      ?.isFirst ??
                                                                  true),
                                                          continuesSupersetBelow:
                                                              !(membership
                                                                      ?.isLast ??
                                                                  true),
                                                          onToggleSupersetBelow:
                                                              index + 1 <
                                                                  _routineExercises
                                                                      .length
                                                              ? () =>
                                                                    _toggleSupersetAfter(
                                                                      index,
                                                                    )
                                                              : null,
                                                          isConnectedBelow:
                                                              index + 1 <
                                                                  _routineExercises
                                                                      .length &&
                                                              routineExercise
                                                                      .supersetGroup !=
                                                                  null &&
                                                              routineExercise
                                                                      .supersetGroup ==
                                                                  _routineExercises[index +
                                                                          1]
                                                                      .supersetGroup,
                                                          onPointerDown: (e) =>
                                                              _onDragPointerDown(
                                                                e,
                                                                routineExercise
                                                                        .id ??
                                                                    index,
                                                                index,
                                                              ),
                                                          onPointerMove:
                                                              _onDragPointerMove,
                                                          onPointerUp:
                                                              _onDragPointerUp,
                                                          onPointerCancel:
                                                              _onDragPointerCancel,
                                                          repsControllers:
                                                              _repsControllers,
                                                          repsMaxControllers:
                                                              _repsMaxControllers,
                                                          weightControllers:
                                                              _weightControllers,
                                                          rirControllers:
                                                              _rirControllers,
                                                          repInputMode:
                                                              _repModeFor(
                                                                routineExercise,
                                                              ),
                                                          onRepInputModeChanged:
                                                              (
                                                                mode,
                                                              ) => _changeRepInputMode(
                                                                routineExercise,
                                                                mode,
                                                              ),
                                                          onEditNotes: () =>
                                                              _editExerciseNotes(
                                                                context,
                                                                routineExercise,
                                                              ),
                                                          onDeleteNote: () =>
                                                              _deleteExerciseNote(
                                                                routineExercise,
                                                              ),
                                                          onEditPauseTime: () =>
                                                              _editPauseTime(
                                                                routineExercise,
                                                              ),
                                                          onDeleteExercise: () =>
                                                              _deleteSingleExercise(
                                                                routineExercise,
                                                              ),
                                                          onAddSet: () =>
                                                              _addSet(
                                                                routineExercise,
                                                              ),
                                                          onShowSetTypePicker:
                                                              _showSetTypePicker,
                                                          onSetTypeChanged:
                                                              _changeSetType,
                                                          onRemoveSet:
                                                              (
                                                                template,
                                                                listIndex,
                                                              ) => _removeSet(
                                                                routineExercise,
                                                                template.id!,
                                                                listIndex,
                                                              ),
                                                          onReorderSet:
                                                              (
                                                                oldIndex,
                                                                newIndex,
                                                              ) => _reorderSet(
                                                                routineExercise,
                                                                oldIndex,
                                                                newIndex,
                                                              ),
                                                        ),
                                                      ),
                                                    ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                            ),
                    ),
                  ],
                ),
              ),

              if (_isEditMode)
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

              if (_isEditMode)
                OverlayPortal(
                  controller: _fabOverlayController,
                  overlayChildBuilder: (context) {
                    return Positioned(
                      bottom: 12.0 + MediaQuery.paddingOf(context).bottom,
                      right: 16.0,
                      child: RepaintBoundary(
                        child: EditRoutineFab(onPressed: _addExercises),
                      ),
                    );
                  },
                  child: const SizedBox.shrink(),
                ),

              // --- Keyboard Done Accessory Bar ---
              const WorkoutKeyboardAccessoryBar(),
            ],
          ),
        ),
      ),
    );
  }
}
