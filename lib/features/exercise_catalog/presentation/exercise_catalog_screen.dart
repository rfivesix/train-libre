// lib/features/exercise_catalog/presentation/exercise_catalog_screen.dart
import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../domain/repositories/exercise_catalog_repository.dart';
import '../../../generated/app_localizations.dart';
import '../domain/models/exercise.dart';
import '../../workout/presentation/live_workout_view_model.dart';
import '../../workout/presentation/workout_clock.dart';
import 'exercise_detail_screen.dart';
import '../../../util/design_constants.dart';
import '../../../widgets/common/global_app_bar.dart';
import '../../../widgets/common/summary_card.dart';
import 'create_exercise_screen.dart';
import '../../../widgets/common/card_morph_route.dart';
import '../../../widgets/common/morph_source.dart';
import '../../../widgets/common/glass_fab.dart';

import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../core/infrastructure/basis_data_manager.dart';
import '../../../widgets/common/database_placeholder_widget.dart';
import '../../app/presentation/widgets/glass_bottom_menu.dart';
import '../domain/body_slug_mapper.dart';
import '../domain/exercise_classification_labels.dart';
import 'widgets/exercise_filter_sheet.dart';
import '../../../services/telemetry/telemetry_service.dart';

/// A searchable list of all available exercises in the database.
class ExerciseCatalogScreen extends StatefulWidget {
  /// Whether the screen is used to select an exercise to return to a caller.
  final bool isSelectionMode;
  final bool fromLiveWorkout;

  /// Optional callback for handling the selection manually instead of popping.
  final void Function(Exercise)? onExerciseSelected;
  final IExerciseCatalogRepository? repository;

  const ExerciseCatalogScreen({
    super.key,
    this.isSelectionMode = false,
    this.fromLiveWorkout = false,
    this.onExerciseSelected,
    this.repository,
  });

  @override
  State<ExerciseCatalogScreen> createState() => _ExerciseCatalogScreenState();
}

class _ExerciseCatalogScreenState extends State<ExerciseCatalogScreen> {
  late final IExerciseCatalogRepository _repository =
      widget.repository ?? context.read<IExerciseCatalogRepository>();
  List<Exercise> _foundExercises = [];
  bool _isLoading = true;
  bool _isFabHidden = false;
  final _searchController = TextEditingController();
  int _searchGeneration = 0;
  bool _onlyPerformed = false;
  List<String> _allCategories = [];
  final List<String> _selectedCategories = [];

  /// The load-bearing implement per exercise, from the catalog. Empty until a
  /// v2 catalog has been imported, which is what hides the filter entirely on
  /// an older one rather than showing an empty menu.
  List<({String id, String name})> _allEquipment = [];
  final List<String> _selectedEquipment = [];

  List<String> _allUsageTags = [];
  final List<String> _selectedUsageTags = [];

  /// The three annotation axes, in vocabulary order rather than alphabetical.
  /// Empty on a pre-v2 catalog, which hides the sections rather than showing
  /// three empty menus.
  List<String> _allDifficulties = [];
  final List<String> _selectedDifficulties = [];
  List<String> _allMechanics = [];
  final List<String> _selectedMechanics = [];
  List<String> _allLateralities = [];
  final List<String> _selectedLateralities = [];

  Timer? _searchDebounce;
  bool _suppressNextDebounce = false;
  bool _didStartInitialLoad = false;
  bool _promptedForMissingDb = false;

  bool? _isWgerDbInitialized;

  Future<void> _checkDbStatusAndLoad(String languageCode) async {
    final initialized = await BasisDataManager.instance
        .isExerciseCatalogInitialized();
    if (!mounted) return;
    if (initialized) {
      setState(() {
        _isWgerDbInitialized = true;
      });
      await _loadInitialData(languageCode);
      return;
    }

    setState(() {
      _isWgerDbInitialized = false;
    });
    if (!_promptedForMissingDb) {
      _promptedForMissingDb = true;
      await BasisDataManager.instance.promptOffDatabaseDownloadIfFirstTime(
        context,
      );
      if (!mounted) return;
      final rechecked = await BasisDataManager.instance
          .isExerciseCatalogInitialized();
      if (!mounted) return;
      if (rechecked) {
        setState(() {
          _isWgerDbInitialized = true;
        });
        await _loadInitialData(languageCode);
      }
    }
  }

  Future<void> _recheckDbStatusAfterManualDownload() async {
    final initialized = await BasisDataManager.instance
        .isExerciseCatalogInitialized();
    if (!mounted) return;
    setState(() {
      _isWgerDbInitialized = initialized;
    });
    if (initialized) {
      await _loadInitialData(Localizations.localeOf(context).languageCode);
    }
  }

  @override
  void initState() {
    super.initState();
    unawaited(
      TelemetryService.instance.trackScreenView(
        screenName: ScreenName.exerciseCatalog,
      ),
    );
    _isWgerDbInitialized =
        BasisDataManager.instance.isExerciseCatalogKnownInitialized
        ? true
        : null;
    _searchController.addListener(_onSearchChanged);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_didStartInitialLoad) {
      _didStartInitialLoad = true;
      final languageCode = Localizations.localeOf(context).languageCode;
      if (_isWgerDbInitialized == true) {
        unawaited(_loadInitialData(languageCode));
      } else {
        unawaited(_checkDbStatusAndLoad(languageCode));
      }
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchDebounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged() {
    if (_suppressNextDebounce) {
      _suppressNextDebounce = false;
      return;
    }
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 120), () {
      _runFilter(_searchController.text);
    });
  }

  void _clearSearch() {
    _searchDebounce?.cancel();
    if (_searchController.text.isEmpty) return;
    _suppressNextDebounce = true;
    _searchController.clear();
    _runFilter('');
  }

  Future<void> _loadInitialData(String languageCode) async {
    await Future.wait([
      _runFilter(_searchController.text, languageCode: languageCode),
      _loadFilterMetadata(languageCode),
    ]);
  }

  Future<void> _loadFilterMetadata(String languageCode) async {
    final results = await Future.wait([
      _repository.getAllCategories(),
      _repository.getPrimaryEquipment(languageCode),
      _repository.getUsageTags(),
      _repository.getClassificationAxes(),
    ]);
    if (!mounted) return;
    final axes =
        results[3]
            as ({
              List<String> difficulties,
              List<String> mechanics,
              List<String> lateralities,
            });
    setState(() {
      _allCategories = results[0] as List<String>;
      _allEquipment = results[1] as List<({String id, String name})>;
      _allUsageTags = results[2] as List<String>;
      _allDifficulties = axes.difficulties;
      _allMechanics = axes.mechanics;
      _allLateralities = axes.lateralities;
    });
  }

  Future<void> _runFilter(String enteredKeyword, {String? languageCode}) async {
    final generation = ++_searchGeneration;
    final effectiveLang =
        languageCode ?? Localizations.localeOf(context).languageCode;
    final results = await _repository.searchExercises(
      query: enteredKeyword,
      categories: _selectedCategories,
      equipmentIds: _selectedEquipment,
      usageTags: _selectedUsageTags,
      difficulties: _selectedDifficulties,
      mechanics: _selectedMechanics,
      lateralities: _selectedLateralities,
      languageCode: effectiveLang,
      onlyPerformed: _onlyPerformed,
    );
    if (mounted && generation == _searchGeneration) {
      setState(() {
        _foundExercises = results;
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final showShortcut =
        !widget.fromLiveWorkout ||
        context.select<LiveWorkoutViewModel?, bool>(
          (session) =>
              session != null &&
              WorkoutClock.fromSession(session).mode == WorkoutClockMode.rest,
        );

    if (_isWgerDbInitialized == null) {
      return Scaffold(
        appBar: GlobalAppBar(
          showWorkoutShortcut: showShortcut,
          title: l10n.exerciseCatalogTitle,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (_isWgerDbInitialized == false) {
      return Scaffold(
        appBar: GlobalAppBar(
          showWorkoutShortcut: showShortcut,
          title: l10n.shareExercisesLabel,
        ),
        body: DatabasePlaceholderWidget(
          title: l10n.offDownloadTitle,
          body: l10n.wgerPlaceholderText,
          icon: LucideIcons.dumbbell,
          onDownloadPressed: () async {
            await BasisDataManager.instance
                .promptOffDatabaseDownloadIfFirstTime(context);
            await _recheckDbStatusAfterManualDownload();
          },
        ),
      );
    }

    return Scaffold(
      appBar: GlobalAppBar(
        showWorkoutShortcut: showShortcut,
        title: l10n.exerciseCatalogTitle,
        actions: [
          if (widget.isSelectionMode)
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                l10n.doneButtonLabel,
                style: TextStyle(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: Stack(
        children: [
          Column(
            children: [
              Padding(
                padding: const EdgeInsets.only(
                  left: DesignConstants.spacingL,
                  right: DesignConstants.spacingL,
                  top: DesignConstants.spacingS,
                  bottom: DesignConstants.spacingS,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: ValueListenableBuilder<TextEditingValue>(
                            valueListenable: _searchController,
                            builder: (context, value, _) => TextField(
                              controller: _searchController,
                              decoration: InputDecoration(
                                hintText: l10n.searchHintText,
                                prefixIcon: Icon(
                                  LucideIcons.search,
                                  color: colorScheme.onSurfaceVariant,
                                  size: 20,
                                ),
                                suffixIcon: value.text.isNotEmpty
                                    ? IconButton(
                                        tooltip: l10n.clearSearch,
                                        icon: Icon(
                                          LucideIcons.x,
                                          color: colorScheme.onSurfaceVariant,
                                        ),
                                        onPressed: _clearSearch,
                                      )
                                    : null,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: DesignConstants.spacingM),
                        _buildFilterButton(context, l10n),
                      ],
                    ),
                  ],
                ),
              ),
              Divider(
                height: 1,
                thickness: 1,
                color: colorScheme.onSurfaceVariant.withValues(alpha: 0.1),
              ),
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : _foundExercises.isEmpty
                    ? Center(
                        child: Text(
                          _onlyPerformed
                              ? l10n.noTrainedExercisesFound
                              : l10n.noExercisesFound,
                          style: textTheme.titleMedium,
                        ),
                      )
                    : ListView.builder(
                        scrollCacheExtent: const ScrollCacheExtent.pixels(
                          1500.0,
                        ),
                        padding: EdgeInsets.fromLTRB(
                          DesignConstants.cardPaddingInternal,
                          DesignConstants.cardPaddingInternal,
                          DesignConstants.cardPaddingInternal,
                          widget.isSelectionMode
                              ? DesignConstants.cardPaddingInternal
                              : 100,
                        ),
                        itemCount: _foundExercises.length,
                        itemBuilder: (context, index) {
                          final exercise = _foundExercises[index];
                          return MorphSourceScope(
                            builder: (context, setHidden) => Builder(
                              builder: (cardCtx) {
                                // Handed to the morph route as the copy that flies with
                                // the container, so the card dissolves into the detail
                                // screen instead of the screen simply growing.
                                late final Widget card;
                                card = SummaryCard(
                                  margin: const EdgeInsets.symmetric(
                                    vertical: DesignConstants.spacingXS,
                                  ),
                                  padding: EdgeInsets.zero,
                                  child: ListTile(
                                    contentPadding:
                                        const EdgeInsetsDirectional.only(
                                          start: DesignConstants
                                              .cardPaddingInternal,
                                          end: DesignConstants.spacingS,
                                        ),
                                    minTileHeight: 64,
                                    minVerticalPadding:
                                        DesignConstants.spacingS,
                                    title: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                exercise.getLocalizedName(
                                                  context,
                                                ),
                                                style: textTheme.titleMedium
                                                    ?.copyWith(
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                              ),
                                            ),
                                            if (exercise.source == 'user') ...[
                                              const SizedBox(
                                                width: DesignConstants.spacingS,
                                              ),
                                              _buildSourceBadge(
                                                context,
                                                exercise.source,
                                              ),
                                            ],
                                          ],
                                        ),
                                        Text(
                                          _buildSubtitleText(
                                            context,
                                            exercise,
                                            l10n,
                                          ),
                                          style: textTheme.bodyMedium,
                                        ),
                                      ],
                                    ),
                                    trailing: widget.isSelectionMode
                                        ? IconButton(
                                            tooltip: l10n.add_button,
                                            icon: Icon(
                                              LucideIcons.plus,
                                              color: colorScheme.primary,
                                              size: 28,
                                            ),
                                            onPressed: () {
                                              if (widget.onExerciseSelected !=
                                                  null) {
                                                widget.onExerciseSelected!(
                                                  exercise,
                                                );
                                              } else {
                                                Navigator.of(context)
                                                    .pop(exercise);
                                              }
                                            },
                                          )
                                        : const Icon(LucideIcons.chevron_right),
                                    onTap: () {
                                      if (widget.onExerciseSelected != null) {
                                        widget.onExerciseSelected!(exercise);
                                      } else if (widget.isSelectionMode) {
                                        Navigator.of(context).pop(exercise);
                                      } else {
                                        Navigator.of(context)
                                            .push(
                                              CardMorphRoute(
                                                sourceContext: cardCtx,
                                                sourceBuilder: (_) => card,
                                                onSourceVisibilityChanged:
                                                    setHidden,
                                                builder: (context) =>
                                                    ExerciseDetailScreen(
                                                      exercise: exercise,
                                                      repository: _repository,
                                                    ),
                                              ),
                                            )
                                            .then((result) {
                                              if (result == 'deleted') {
                                                _runFilter(
                                                  _searchController.text,
                                                );
                                              }
                                            });
                                      }
                                    },
                                  ),
                                );
                                return card;
                              },
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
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
        ],
      ),
      floatingActionButton: widget.isSelectionMode
          ? null
          : Opacity(
              opacity: _isFabHidden ? 0.0 : 1.0,
              child: IgnorePointer(
                ignoring: _isFabHidden,
                child: Builder(
                  builder: (fabCtx) {
                    Widget buildFab({VoidCallback? onPressed}) => GlassFab(
                      label: l10n.create_exercise_screen_title,
                      onPressed: onPressed ?? () {},
                    );

                    return GlassFab(
                      label: l10n.create_exercise_screen_title,
                      onPressed: () {
                        Navigator.of(context)
                            .push(
                              CardMorphRoute(
                                sourceContext: fabCtx,
                                sourceBorderRadius: 28.0,
                                sourceBuilder: (_) => buildFab(),
                                onSourceVisibilityChanged: (hidden) {
                                  if (mounted) {
                                    setState(() => _isFabHidden = hidden);
                                  }
                                },
                                builder: (context) => CreateExerciseScreen(
                                  repository: _repository,
                                ),
                              ),
                            )
                            .then((wasCreated) {
                              if (wasCreated == true) {
                                _runFilter(_searchController.text);
                              }
                            });
                      },
                    );
                  },
                ),
              ),
            ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  Widget _buildFilterButton(BuildContext context, AppLocalizations l10n) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final activeCount =
        _selectedCategories.length +
        _selectedEquipment.length +
        _selectedUsageTags.length +
        _selectedDifficulties.length +
        _selectedMechanics.length +
        _selectedLateralities.length +
        (_onlyPerformed ? 1 : 0);
    final hasFilter = activeCount > 0;

    final fillColor = hasFilter
        ? colorScheme.primary
        : (theme.inputDecorationTheme.fillColor ??
              (theme.brightness == Brightness.dark
                  ? const Color(0xFF2C2C2E)
                  : const Color(0xFFF3F3F3)));

    final iconColor = hasFilter
        ? colorScheme.onPrimary
        : colorScheme.onSurfaceVariant;

    return Tooltip(
      message: l10n.catalogFilterTitle,
      excludeFromSemantics: true,
      child: Semantics(
        button: true,
        label: l10n.catalogFilterTitle,
        child: GestureDetector(
          onTap: () => _showFilterSheet(context, l10n),
          behavior: HitTestBehavior.opaque,
          child: Container(
            height: 48,
            width: 48,
            decoration: BoxDecoration(
              color: fillColor,
              borderRadius: BorderRadius.circular(
                DesignConstants.borderRadiusM,
              ),
            ),
            child: Center(
              child: hasFilter
                  ? Text(
                      '$activeCount',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: iconColor,
                        fontWeight: FontWeight.bold,
                      ),
                    )
                  : Icon(LucideIcons.list_filter, color: iconColor, size: 22),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _showFilterSheet(
    BuildContext context,
    AppLocalizations l10n,
  ) async {
    await showGlassBottomMenu<void>(
      context: context,
      title: l10n.catalogFilterTitle,
      contentBuilder: (sheetContext, close) => ExerciseFilterSheet(
        onlyPerformed: _onlyPerformed,
        onOnlyPerformedChanged: (val) {
          setState(() => _onlyPerformed = val);
        },
        sections: [
          ExerciseFilterSection(
            title: l10n.catalogFilterBodyRegion,
            selection: _selectedCategories,
            options: [
              for (final category in _allCategories)
                ExerciseFilterOption(
                  value: category,
                  label: BodySlugMapper.localize(sheetContext, category),
                ),
            ],
          ),
          ExerciseFilterSection(
            title: l10n.catalogFilterEquipment,
            selection: _selectedEquipment,
            options: [
              for (final equipment in _allEquipment)
                ExerciseFilterOption(
                  value: equipment.id,
                  label: equipment.name,
                ),
            ],
          ),
          ExerciseFilterSection(
            title: l10n.catalogFilterUsage,
            selection: _selectedUsageTags,
            options: [
              for (final tag in _allUsageTags)
                if (ExerciseClassificationLabels.usageTag(sheetContext, tag) !=
                    null)
                  ExerciseFilterOption(
                    value: tag,
                    label: ExerciseClassificationLabels.usageTag(
                      sheetContext,
                      tag,
                    )!,
                  ),
            ],
          ),
          ExerciseFilterSection(
            title: l10n.catalogFilterMechanic,
            selection: _selectedMechanics,
            options: [
              for (final value in _allMechanics)
                if (ExerciseClassificationLabels.mechanic(
                      sheetContext,
                      value,
                    ) !=
                    null)
                  ExerciseFilterOption(
                    value: value,
                    label: ExerciseClassificationLabels.mechanic(
                      sheetContext,
                      value,
                    )!,
                  ),
            ],
          ),
          ExerciseFilterSection(
            title: l10n.catalogFilterLaterality,
            selection: _selectedLateralities,
            options: [
              for (final value in _allLateralities)
                if (ExerciseClassificationLabels.laterality(
                      sheetContext,
                      value,
                    ) !=
                    null)
                  ExerciseFilterOption(
                    value: value,
                    label: ExerciseClassificationLabels.laterality(
                      sheetContext,
                      value,
                    )!,
                  ),
            ],
          ),
          ExerciseFilterSection(
            title: l10n.catalogFilterDifficulty,
            selection: _selectedDifficulties,
            options: [
              for (final value in _allDifficulties)
                if (ExerciseClassificationLabels.difficulty(
                      sheetContext,
                      value,
                    ) !=
                    null)
                  ExerciseFilterOption(
                    value: value,
                    label: ExerciseClassificationLabels.difficulty(
                      sheetContext,
                      value,
                    )!,
                  ),
            ],
          ),
        ],
        onChanged: () {
          // The chip count on the toolbar button lives in this state, and the
          // list behind the sheet has to follow the selection immediately.
          setState(() {});
          _runFilter(_searchController.text);
        },
      ),
    );
  }

  Widget _buildSourceBadge(BuildContext context, String source) {
    final theme = Theme.of(context);
    const color = Colors.orange;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: DesignConstants.spacingS,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        AppLocalizations.of(context)!.customLabel,
        style: theme.textTheme.labelSmall?.copyWith(
          color: color,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  String _buildSubtitleText(
    BuildContext context,
    Exercise exercise,
    AppLocalizations l10n,
  ) {
    final category = BodySlugMapper.localize(context, exercise.categoryName);
    if (exercise.lastPerformedAt != null) {
      final now = DateTime.now();
      final performed = exercise.lastPerformedAt!;
      final diffDays = DateTime(now.year, now.month, now.day)
          .difference(DateTime(performed.year, performed.month, performed.day))
          .inDays;

      final String timeText;
      if (diffDays <= 0) {
        timeText = l10n.catalogLastTrainedToday;
      } else if (diffDays == 1) {
        timeText = l10n.catalogLastTrainedYesterday;
      } else if (diffDays < 30) {
        timeText = l10n.catalogLastTrainedDaysAgo(diffDays);
      } else {
        final locale = Localizations.localeOf(context).toString();
        final formattedDate = DateFormat.yMMMd(locale).format(performed);
        timeText = l10n.catalogLastTrainedOn(formattedDate);
      }
      return '$category • $timeText';
    } else if (exercise.totalLoggedSets > 0) {
      return '$category • ${l10n.catalogTrainedBadge}';
    }
    return category;
  }
}
