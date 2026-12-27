import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_body_highlighter/flutter_body_highlighter.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../generated/app_localizations.dart';
import '../../../services/profile_service.dart';
import '../../../services/telemetry/telemetry_service.dart';
import '../../../util/design_constants.dart';
import '../../../widgets/common/app_section_header.dart';
import '../../../widgets/common/app_scrollbar.dart';
import '../../../widgets/common/card_morph_route.dart';
import '../../../widgets/common/dual_body_highlighter.dart';
import '../../../widgets/common/global_app_bar.dart';
import '../../../widgets/common/morph_source.dart';
import '../../../widgets/common/platform_adaptive_dropdown.dart';
import '../../../widgets/common/summary_card.dart';
import '../../exercise_catalog/domain/body_slug_mapper.dart';
import '../../exercise_catalog/domain/models/exercise.dart';
import '../data/curated_library.dart';
import '../data/sources/workout_local_data_source.dart';
import 'curated_library_screen.dart';
import 'widgets/curated_author.dart';

class CuratedDiscoveryScreen extends StatefulWidget {
  const CuratedDiscoveryScreen({super.key});

  @override
  State<CuratedDiscoveryScreen> createState() => _CuratedDiscoveryScreenState();
}

class _CuratedDiscoveryScreenState extends State<CuratedDiscoveryScreen> {
  String _type = 'all';
  String _difficulty = 'all';
  final _equipment = <String>{};
  int _weekly = 0;
  late final Map<String, Set<String>> _setup;
  late final Future<Map<String, Exercise>> _exercises;
  Future<List<({String id, String name})>>? _equipmentNames;
  String? _language;

  @override
  void initState() {
    super.initState();
    unawaited(
      TelemetryService.instance.trackScreenView(
        screenName: ScreenName.curatedDiscovery,
      ),
    );
    _exercises = _loadExercises();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final language = Localizations.localeOf(context).languageCode;
    if (_language != language) {
      _language = language;
      _equipmentNames = WorkoutLocalDataSource.instance.getPrimaryEquipment(
        language,
        includeSetup: true,
      );
    }
  }

  Iterable<Map> _exerciseRows(CuratedTemplate template) {
    if (template.type == 'routine') {
      return (template.payload.data['exercises'] as List).whereType<Map>();
    }
    return (template.payload.data['days'] as List).whereType<Map>().expand((
      day,
    ) {
      final data = day['d'];
      if (data is! Map || data['exercises'] is! List) return <Map>[];
      return (data['exercises'] as List).whereType<Map>();
    });
  }

  Future<Map<String, Exercise>> _loadExercises() async {
    final ids = CuratedLibrary.templates
        .expand(_exerciseRows)
        .map((row) => row['uuid'])
        .whereType<String>()
        .toSet();
    _setup = await WorkoutLocalDataSource.instance.setupEquipmentFor(ids);
    final result = <String, Exercise>{};
    for (final id in ids) {
      final exercise = await WorkoutLocalDataSource.instance.getExerciseByUuid(
        id,
      );
      if (exercise != null) result[id] = exercise;
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final topInset = MediaQuery.paddingOf(context).top;
    final language = Localizations.localeOf(context).languageCode;
    final filterRowHeight = math.max(
      48.0,
      MediaQuery.textScalerOf(context).scale(20) + 24,
    );
    return FutureBuilder<Map<String, Exercise>>(
      future: _exercises,
      builder: (context, exerciseSnapshot) {
        final exercises = exerciseSnapshot.data ?? {};
        return FutureBuilder<List<({String id, String name})>>(
          future: _equipmentNames,
          builder: (context, equipmentSnapshot) {
            final equipmentLabels = {
              for (final item
                  in equipmentSnapshot.data ?? <({String id, String name})>[])
                item.id: item.name,
            };
            final usedEquipment =
                exercises.values
                    .map((exercise) => exercise.primaryEquipment)
                    .whereType<String>()
                    .followedBy(
                      exerciseSnapshot.hasData
                          ? _setup.values.expand((ids) => ids)
                          : const <String>[],
                    )
                    .where((id) => id.isNotEmpty)
                    .toSet()
                    .toList()
                  ..sort(
                    (a, b) => (equipmentLabels[a] ?? a).compareTo(
                      equipmentLabels[b] ?? b,
                    ),
                  );
            final visible = CuratedLibrary.templates.where((item) {
              if (_type != 'all' && item.type != _type) return false;
              if (_difficulty != 'all' &&
                  item.difficulty?.name != _difficulty) {
                return false;
              }
              if (_weekly != 0 &&
                  item.type == 'plan' &&
                  (item.payload.data['days'] as List).whereType<Map>().length !=
                      _weekly) {
                return false;
              }
              if (_equipment.isNotEmpty) {
                for (final row in _exerciseRows(item)) {
                  final id = row['uuid'];
                  final primary = exercises[id]?.primaryEquipment;
                  if (primary == null ||
                      (primary != 'bodyweight' &&
                          !_equipment.contains(primary)) ||
                      !_equipment.containsAll(_setup[id] ?? const <String>{})) {
                    return false;
                  }
                }
              }
              return true;
            }).toList();
            final entries = <Object>[
              if (visible.isEmpty)
                l10n.curatedEmpty
              else ...[
                for (final section in [
                  (
                    l10n.curatedPlans,
                    visible.where((item) => item.type == 'plan'),
                  ),
                  (
                    l10n.curatedRoutines,
                    visible.where((item) => item.type == 'routine'),
                  ),
                ])
                  if (section.$2.isNotEmpty) ...[section.$1, ...section.$2],
              ],
            ];

            final appBar = GlobalAppBar(
              title: l10n.curatedDiscover,
              bottomHeight: filterRowHeight,
              bottom: Align(
                alignment: Alignment.centerLeft,
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  clipBehavior: Clip.none,
                  padding: const EdgeInsets.symmetric(
                    horizontal: DesignConstants.cardPaddingInternal,
                  ),
                  child: Row(
                    children: [
                      PlatformAdaptiveChipDropdown<String>(
                        selectedValue: _type,
                        selectedLabel: _type == 'all'
                            ? l10n.curatedFilterType
                            : null,
                        isSelected: _type != 'all',
                        items: [
                          PlatformAdaptivePopupMenuItem(
                            value: 'all',
                            label: l10n.filterAll,
                          ),
                          PlatformAdaptivePopupMenuItem(
                            value: 'plan',
                            label: l10n.curatedPlans,
                          ),
                          PlatformAdaptivePopupMenuItem(
                            value: 'routine',
                            label: l10n.curatedRoutines,
                          ),
                        ],
                        onSelected: (value) => setState(() => _type = value),
                      ),
                      const SizedBox(width: DesignConstants.spacingS),
                      PlatformAdaptiveChipDropdown<String>(
                        selectedValue: _difficulty,
                        selectedLabel: _difficulty == 'all'
                            ? l10n.catalogFilterDifficulty
                            : null,
                        isSelected: _difficulty != 'all',
                        items: [
                          PlatformAdaptivePopupMenuItem(
                            value: 'all',
                            label: l10n.filterAll,
                          ),
                          PlatformAdaptivePopupMenuItem(
                            value: 'beginner',
                            label: l10n.exerciseDifficultyBeginner,
                          ),
                          PlatformAdaptivePopupMenuItem(
                            value: 'intermediate',
                            label: l10n.exerciseDifficultyIntermediate,
                          ),
                          PlatformAdaptivePopupMenuItem(
                            value: 'advanced',
                            label: l10n.exerciseDifficultyAdvanced,
                          ),
                        ],
                        onSelected: (value) =>
                            setState(() => _difficulty = value),
                      ),
                      const SizedBox(width: DesignConstants.spacingS),
                      ChoiceChip(
                        label: Text(
                          _equipment.isEmpty
                              ? l10n.catalogFilterEquipment
                              : '${l10n.catalogFilterEquipment} (${_equipment.length})',
                        ),
                        selected: _equipment.isNotEmpty,
                        onSelected: (_) => showModalBottomSheet<void>(
                          context: context,
                          useSafeArea: true,
                          builder: (_) => StatefulBuilder(
                            builder: (context, refresh) {
                              void toggle(String? id) {
                                setState(() {
                                  if (id == null) {
                                    _equipment.clear();
                                  } else if (!_equipment.add(id)) {
                                    _equipment.remove(id);
                                  }
                                });
                                refresh(() {});
                              }

                              return SafeArea(
                                child: ListView(
                                  shrinkWrap: true,
                                  children: [
                                    ListTile(
                                      title: Text(l10n.catalogFilterEquipment),
                                      trailing: IconButton(
                                        icon: const Icon(LucideIcons.check),
                                        onPressed: () => Navigator.pop(context),
                                      ),
                                    ),
                                    CheckboxListTile(
                                      value: _equipment.isEmpty,
                                      title: Text(l10n.filterAll),
                                      onChanged: (_) => toggle(null),
                                    ),
                                    for (final id in usedEquipment)
                                      CheckboxListTile(
                                        value: _equipment.contains(id),
                                        title: Text(
                                          equipmentLabels[id] ??
                                              id.replaceAll('_', ' '),
                                        ),
                                        onChanged: (_) => toggle(id),
                                      ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      const SizedBox(width: DesignConstants.spacingS),
                      PlatformAdaptiveChipDropdown<String>(
                        selectedValue: '$_weekly',
                        selectedLabel: _weekly == 0
                            ? l10n.workoutsPerWeekLabel
                            : '${l10n.workoutsPerWeekLabel}: $_weekly',
                        isSelected: _weekly != 0,
                        items: [
                          PlatformAdaptivePopupMenuItem(
                            value: '0',
                            label: l10n.filterAll,
                          ),
                          for (var i = 1; i <= 7; i++)
                            PlatformAdaptivePopupMenuItem(
                              value: '$i',
                              label: '$i',
                            ),
                        ],
                        onSelected: (value) =>
                            setState(() => _weekly = int.parse(value)),
                      ),
                    ],
                  ),
                ),
              ),
            );

            return Scaffold(
              extendBodyBehindAppBar: true,
              appBar: appBar,
              body: AppScrollbar(
                builder: (context, scrollController) => ListView.builder(
                  controller: scrollController,
                  padding: EdgeInsets.fromLTRB(
                    16,
                    topInset +
                        appBar.preferredSize.height +
                        DesignConstants.spacingS,
                    16,
                    32,
                  ),
                  itemCount: entries.length,
                  findChildIndexCallback: (key) {
                    if (key is! ValueKey<String>) return null;
                    final index = entries.indexWhere(
                      (entry) =>
                          entry is CuratedTemplate && entry.id == key.value,
                    );
                    return index < 0 ? null : index;
                  },
                  itemBuilder: (context, index) {
                    final entry = entries[index];
                    if (entry is String) {
                      if (visible.isEmpty) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 24),
                          child: Text(entry),
                        );
                      }
                      return AppSectionHeader(title: entry);
                    }
                    final item = entry as CuratedTemplate;
                    return MorphSourceScope(
                      key: ValueKey(item.id),
                      builder: (context, setHidden) => Builder(
                        builder: (cardContext) {
                          Widget buildCard({
                            VoidCallback? onTap,
                          }) => SummaryCard(
                            onTap: onTap,
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        item.title(language),
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleMedium
                                            ?.copyWith(
                                              fontWeight: FontWeight.bold,
                                            ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        item.description(language),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodyMedium
                                            ?.copyWith(
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .onSurfaceVariant,
                                            ),
                                      ),
                                      const SizedBox(height: 4),
                                      CuratedAuthor(
                                        author: item.author,
                                        authorId: item.authorId,
                                        style: Theme.of(context)
                                            .textTheme
                                            .bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                if (item.type == 'routine') ...[
                                  const SizedBox(width: 8),
                                  _RoutineMuscles(
                                    exercises: _exerciseRows(item)
                                        .map((row) => exercises[row['uuid']])
                                        .whereType<Exercise>()
                                        .toList(),
                                  ),
                                ],
                                const SizedBox(width: 8),
                                const Icon(LucideIcons.chevron_right, size: 20),
                              ],
                            ),
                          );
                          return buildCard(
                            onTap: () => Navigator.of(context).push(
                              CardMorphRoute<void>(
                                sourceContext: cardContext,
                                sourceBuilder: (_) => buildCard(),
                                onSourceVisibilityChanged: setHidden,
                                builder: (_) =>
                                    CuratedTemplateScreen(template: item),
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }
}

class _RoutineMuscles extends StatelessWidget {
  const _RoutineMuscles({required this.exercises});
  final List<Exercise> exercises;

  @override
  Widget build(BuildContext context) {
    final highlights = BodySlugMapper.mergedHighlights(
      primaryMuscles: exercises
          .expand((exercise) => exercise.primaryMuscles)
          .toList(),
      secondaryMuscles: exercises
          .expand((exercise) => exercise.secondaryMuscles)
          .toList(),
    );
    return SizedBox(
      width: 58,
      child: IgnorePointer(
        child: RepaintBoundary(
          child: CustomPaint(
            painter: const _BodyRasterCacheHint(),
            isComplex: true,
            child: DualBodyHighlighter(
              gender:
                  context.watch<ProfileService?>()?.gender.toBodyGender() ??
                  BodyGender.male,
              frontHighlights: BodySlugMapper.forSide(
                highlights,
                BodySide.front,
              ),
              backHighlights: BodySlugMapper.forSide(highlights, BodySide.back),
              height: 65,
              outlineWidth: 0.6,
            ),
          ),
        ),
      ),
    );
  }
}

// The silhouettes are made of many paths. Hint that their shared layer is
// worth raster-caching while each card moves through the viewport.
class _BodyRasterCacheHint extends CustomPainter {
  const _BodyRasterCacheHint();

  @override
  void paint(Canvas canvas, Size size) {}

  @override
  bool shouldRepaint(covariant _BodyRasterCacheHint oldDelegate) => false;
}
