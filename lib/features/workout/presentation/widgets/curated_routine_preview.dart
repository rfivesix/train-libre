import 'dart:convert';

import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../generated/app_localizations.dart';
import '../../../../services/unit_service.dart';
import '../../../../util/design_constants.dart';
import '../../../../widgets/common/app_section_header.dart';
import '../../../../widgets/common/app_scrollbar.dart';
import '../../../../widgets/common/card_morph_route.dart';
import '../../../../widgets/common/global_app_bar.dart';
import '../../../../widgets/common/morph_source.dart';
import '../../../exercise_catalog/domain/models/exercise.dart';
import '../../../sharing/share_link_codec.dart';
import '../../data/sources/workout_local_data_source.dart';
import '../../domain/models/manual_training_plan.dart';
import '../../domain/models/routine.dart';
import '../../domain/models/routine_exercise.dart';
import '../../domain/models/set_template.dart';
import '../../domain/parsers/rep_range_parser.dart';
import '../manual_plan_text.dart';
import 'edit_routine_exercise_card.dart';
import 'manual_plan_ui.dart';
import 'routine_set_row_widget.dart';

/// The same schedule and exercise cards used for personal plans and routines.
class CuratedPlanPreview extends StatelessWidget {
  const CuratedPlanPreview({super.key, required this.payload});

  final ShareLinkPayload payload;

  @override
  Widget build(BuildContext context) {
    final language = Localizations.localeOf(context).languageCode;
    final rawDays = payload.data['days'] as List;
    final days = <TrainingPlanDay>[];
    final routines = <ShareLinkPayload>[];
    final seen = <String>{};
    for (final raw in rawDays) {
      if (raw == null) {
        days.add(const TrainingPlanDay());
        continue;
      }
      final map = Map<String, dynamic>.from(raw as Map);
      final titles = map['titles'];
      if (titles is Map) {
        map['n'] = titles[language] ?? titles['en'] ?? map['n'];
      }
      final descriptions = map['descriptions'];
      if (descriptions is Map) {
        final description = descriptions[language] ?? descriptions['en'];
        if (description is String) {
          final data = Map<String, dynamic>.from(map['d'] as Map);
          data['description'] = description;
          map['d'] = data;
        }
      }
      final routine = ShareLinkPayload.fromJson(map);
      days.add(
        TrainingPlanDay(
          routineSnapshot: {'name': routine.name, 'exercises': <dynamic>[]},
        ),
      );
      if (seen.add(jsonEncode(raw))) routines.add(routine);
    }
    final plan = ManualTrainingPlan(
      id: '',
      name: payload.name,
      kind: payload.data['kind'] == 'week'
          ? TrainingPlanKind.week
          : TrainingPlanKind.sequence,
      days: days,
      revisionId: '',
      revisionNumber: 1,
      active: false,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: DesignConstants.screenPaddingHorizontal,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppSectionHeader(
                title: ManualPlanText(context).get('planOverview'),
              ),
              PlanOverviewCard(plan: plan),
            ],
          ),
        ),
        const SizedBox(height: DesignConstants.spacingL),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: DesignConstants.screenPaddingHorizontal,
          ),
          child: AppSectionHeader(
            title: AppLocalizations.of(context)!.curatedExercises,
          ),
        ),
        for (final routine in routines)
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: DesignConstants.screenPaddingHorizontal,
            ),
            child: _CuratedRoutineSummary(
              key: ValueKey(jsonEncode(routine.toJson())),
              routine: routine,
              plan: plan,
            ),
          ),
      ],
    );
  }
}

class _CuratedRoutineSummary extends StatefulWidget {
  const _CuratedRoutineSummary({
    super.key,
    required this.routine,
    required this.plan,
  });

  final ShareLinkPayload routine;
  final ManualTrainingPlan plan;

  @override
  State<_CuratedRoutineSummary> createState() => _CuratedRoutineSummaryState();
}

class _CuratedRoutineSummaryState extends State<_CuratedRoutineSummary> {
  late final Future<List<Exercise?>> _exercises;

  @override
  void initState() {
    super.initState();
    final rows = widget.routine.data['exercises'] as List;
    _exercises = Future.wait(
      rows.map((raw) {
        final id = (raw as Map)['uuid'] as String?;
        return id == null
            ? Future<Exercise?>.value(null)
            : WorkoutLocalDataSource.instance.getExerciseByUuid(id);
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final rows = widget.routine.data['exercises'] as List;
    return FutureBuilder<List<Exercise?>>(
      future: _exercises,
      builder: (context, snapshot) {
        final routine = Routine(
          name: widget.routine.name,
          exercises: [
            for (final (index, raw) in rows.indexed)
              RoutineExercise(
                exercise:
                    snapshot.data?[index] ??
                    Exercise.single(
                      languageCode: 'en',
                      name: (raw as Map)['name'] as String,
                      categoryName: 'Strength',
                      primaryMuscles: const [],
                      secondaryMuscles: const [],
                    ),
                setTemplates: [
                  for (final set in (raw as Map)['sets'] as List)
                    SetTemplate(setType: (set as Map)['type'] as String),
                ],
              ),
          ],
        );
        final day = TrainingPlanDay(routineSnapshot: routine.toMap());
        Widget buildCard({VoidCallback? onTap}) => PlanDayDetailCard(
          plan: widget.plan,
          day: PlannedCalendarDay(
            date: DateTime(2000),
            slotIndex: 0,
            day: day,
            status: PlannedDayStatus.planned,
          ),
          showStatus: false,
          onViewRoutine: onTap,
        );
        return MorphSourceScope(
          builder: (context, setHidden) => Builder(
            builder: (cardContext) => buildCard(
              onTap: () => Navigator.of(context).push(
                CardMorphRoute<void>(
                  sourceContext: cardContext,
                  sourceBuilder: (_) => buildCard(onTap: () {}),
                  onSourceVisibilityChanged: setHidden,
                  builder: (_) =>
                      _CuratedRoutineScreen(routine: widget.routine),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _CuratedRoutineScreen extends StatelessWidget {
  const _CuratedRoutineScreen({required this.routine});
  final ShareLinkPayload routine;

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlobalAppBar(title: routine.name),
      body: AppScrollbar(
        builder: (context, scrollController) => ListView(
          controller: scrollController,
          padding: EdgeInsets.fromLTRB(
            0,
            topInset + kToolbarHeight + 16,
            0,
            32,
          ),
          children: [
            CuratedRoutinePreview(routine: routine, showHeader: false),
          ],
        ),
      ),
    );
  }
}

class CuratedRoutinePreview extends StatefulWidget {
  const CuratedRoutinePreview({
    super.key,
    required this.routine,
    this.collapsible = false,
    this.showHeader = true,
    this.title,
  });

  final ShareLinkPayload routine;
  final bool collapsible;
  final bool showHeader;
  final String? title;

  @override
  State<CuratedRoutinePreview> createState() => _CuratedRoutinePreviewState();
}

class _CuratedRoutinePreviewState extends State<CuratedRoutinePreview>
    with SingleTickerProviderStateMixin {
  static const _animationDuration = Duration(milliseconds: 260);
  late final AnimationController _controller;
  late final Animation<double> _sizeAnimation;
  late final Animation<double> _fadeAnimation;
  bool _expanded = true;
  bool _renderBody = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: _animationDuration,
      value: 1.0,
    );
    final curved = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOutCubic,
      reverseCurve: Curves.easeInOutCubic,
    );
    _sizeAnimation = curved;
    _fadeAnimation = curved;
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.dismissed && mounted) {
        setState(() => _renderBody = false);
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _toggleExpanded() {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    _controller.duration = reduceMotion ? Duration.zero : _animationDuration;
    setState(() {
      _expanded = !_expanded;
      if (_expanded) _renderBody = true;
    });
    if (_expanded) {
      _controller.forward();
    } else {
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    final description = widget.routine.data['description'];
    final notes = widget.routine.data['notes'];
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final header = Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: DesignConstants.screenPaddingHorizontal,
      ),
      child: AppSectionHeader(
        title: widget.title ?? widget.routine.name,
        action: widget.collapsible
            ? AnimatedRotation(
                turns: _expanded ? 0.5 : 0.0,
                duration: reduceMotion ? Duration.zero : _animationDuration,
                curve: Curves.easeInOutCubic,
                child: Icon(
                  LucideIcons.chevron_down,
                  size: 20,
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              )
            : null,
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.collapsible)
          InkWell(
            onTap: _toggleExpanded,
            borderRadius: BorderRadius.circular(DesignConstants.borderRadiusS),
            child: header,
          )
        else if (widget.showHeader)
          header,
        ClipRect(
          child: SizeTransition(
            sizeFactor: _sizeAnimation,
            alignment: Alignment.topCenter,
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: _renderBody
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (description is String &&
                            description.trim().isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                            child: Text(description),
                          ),
                        if (notes is String && notes.trim().isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                            child: Text(notes),
                          ),
                        for (final (index, raw)
                            in (widget.routine.data['exercises'] as List)
                                .indexed)
                          _CuratedExerciseCard(
                            key: ValueKey('$index:${(raw as Map)['uuid']}'),
                            raw: Map<String, dynamic>.from(raw),
                            index: index,
                          ),
                      ],
                    )
                  : const SizedBox.shrink(),
            ),
          ),
        ),
      ],
    );
  }
}

class _CuratedExerciseCard extends StatefulWidget {
  const _CuratedExerciseCard({
    super.key,
    required this.raw,
    required this.index,
  });

  final Map<String, dynamic> raw;
  final int index;

  @override
  State<_CuratedExerciseCard> createState() => _CuratedExerciseCardState();
}

class _CuratedExerciseCardState extends State<_CuratedExerciseCard> {
  late final Future<Exercise?> _exercise;
  final _reps = <int, TextEditingController>{};
  final _repsMax = <int, TextEditingController>{};
  final _weights = <int, TextEditingController>{};
  final _rpe = <int, TextEditingController>{};
  late final List<SetTemplate> _sets;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    final id = widget.raw['uuid'] as String?;
    _exercise = id == null
        ? Future.value(null)
        : WorkoutLocalDataSource.instance.getExerciseByUuid(id);
    _sets = [
      for (final (index, value) in (widget.raw['sets'] as List).indexed)
        SetTemplate(
          id: index,
          setType: (value as Map)['type'] as String,
          targetReps: value['reps'] as String?,
          targetRepMin: value['repMin'] as int?,
          targetRepMax: value['repMax'] as int?,
          targetWeight: (value['weight'] as num?)?.toDouble(),
          targetRpe: (value['rpe'] as num?)?.toDouble(),
          targetRir: (value['rir'] as num?)?.toInt(),
        ),
    ];
  }

  void _initialize(Exercise exercise) {
    if (_initialized) return;
    _initialized = true;
    final units = context.read<UnitService>();
    for (final set in _sets) {
      final id = set.id!;
      final range = resolveRepRange(
        targetReps: set.targetReps,
        targetRepMin: set.targetRepMin,
        targetRepMax: set.targetRepMax,
      );
      _reps[id] = TextEditingController(
        text: range?.min.toString() ?? set.targetReps ?? '',
      );
      _repsMax[id] = TextEditingController(
        text: range != null && range.max != range.min ? '${range.max}' : '',
      );
      final weight = set.targetWeight;
      _weights[id] = TextEditingController(
        text: weight == null
            ? ''
            : exercise.isCardio
            ? units
                  .convertDisplayValue(weight, UnitDimension.distance)
                  .toStringAsFixed(3)
                  .replaceAll(RegExp(r'0*$'), '')
                  .replaceAll(RegExp(r'\.$'), '')
            : units.formatDisplayWeight(weight),
      );
      final target =
          set.targetRpe ??
          (set.targetRir == null ? null : (10 - set.targetRir!).toDouble());
      _rpe[id] = TextEditingController(
        text: target?.toString().replaceFirst(RegExp(r'\.0$'), '') ?? '',
      );
    }
  }

  @override
  void dispose() {
    for (final controllers in [_reps, _repsMax, _weights, _rpe]) {
      for (final controller in controllers.values) {
        controller.dispose();
      }
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Exercise?>(
      future: _exercise,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const SizedBox(height: 32);
        }
        final exercise =
            snapshot.data ??
            Exercise.single(
              languageCode: 'en',
              name: widget.raw['name'] as String,
              categoryName: widget.raw['category'] as String? ?? 'Strength',
              primaryMuscles:
                  (widget.raw['muscles'] as List?)?.cast<String>() ?? const [],
              secondaryMuscles:
                  (widget.raw['secondaryMuscles'] as List?)?.cast<String>() ??
                  const [],
              trackingType: widget.raw['tracking'] as String?,
              loadMode: widget.raw['loadMode'] as String?,
            );
        _initialize(exercise);
        final hasRange = _repsMax.values.any(
          (controller) => controller.text.isNotEmpty,
        );
        final routineExercise = RoutineExercise(
          exercise: exercise,
          setTemplates: _sets,
          pauseSeconds: (widget.raw['pause'] as num?)?.toInt(),
          notes:
              widget.raw['notes'] as String? ??
              _resolveLocalizedNote(
                widget.raw['localizedNotes'],
                Localizations.localeOf(context).languageCode,
              ),
        );
        return EditRoutineExerciseCard(
          routineExercise: routineExercise,
          index: widget.index,
          isCardio: exercise.isCardio,
          isEditMode: false,
          canDrag: false,
          repsControllers: _reps,
          repsMaxControllers: _repsMax,
          weightControllers: _weights,
          rirControllers: _rpe,
          repInputMode: hasRange
              ? RoutineRepInputMode.range
              : RoutineRepInputMode.reps,
          onEditNotes: () {},
          onEditPauseTime: () {},
          onDeleteExercise: () {},
          onAddSet: () {},
          onShowSetTypePicker: (_) {},
          onRemoveSet: (_, _) {},
        );
      },
    );
  }
}

String? _resolveLocalizedNote(Object? localized, String languageCode) {
  if (localized is! Map) return null;
  final value = localized[languageCode] ?? localized['en'];
  return value is String && value.trim().isNotEmpty ? value : null;
}
