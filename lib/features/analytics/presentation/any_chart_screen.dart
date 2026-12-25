import 'dart:async';

import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../../generated/app_localizations.dart';
import '../../../services/haptic_feedback_service.dart';
import '../../../services/telemetry/telemetry_service.dart';
import '../../../services/unit_service.dart';
import '../../../util/design_constants.dart';
import '../../../util/timeframe_label_formatter.dart';
import '../../../widgets/common/common.dart';
import '../../../widgets/common/global_app_bar.dart';
import '../../../widgets/common/period_page_view.dart';
import '../../../widgets/common/platform_adaptive_pickers.dart'
    as adaptive_pickers;
import '../../../widgets/common/summary_card.dart';
import '../../statistics/data/any_chart/any_chart_data_repository.dart';
import '../../statistics/data/any_chart/any_chart_metric_catalog.dart';
import '../../statistics/domain/any_chart/any_chart_models.dart';
import '../../statistics/domain/any_chart/any_chart_profile_repository.dart';
import '../../statistics/domain/calendar_period_sequence.dart';
import '../../statistics/domain/timeframe_block.dart';
import '../../statistics/presentation/any_chart/any_chart_canvas.dart';
import '../../statistics/presentation/any_chart/any_chart_l10n.dart';
import '../../statistics/presentation/any_chart/any_chart_sheets.dart';

typedef AnyChartComparisonLoader =
    Future<AnyChartComparisonResult> Function({
      required AnyChartProfile profile,
      required DateTimeRange range,
      required String languageCode,
    });

/// Full-screen Any-Chart explorer allowing users to compare any two tracked
/// metrics across timeframes, chart styles, lag shifts, and saved profiles.
class AnyChartScreen extends StatefulWidget {
  const AnyChartScreen({
    super.key,
    this.initialBlock = TimeframeBlock.month,
    this.initialAnchorDate,
    this.initialIsRolling = true,
    this.dataRepository,
    this.profileRepository,
    this.comparisonLoader,
    this.catalogLoader,
  }) : _embedded = false,
       _embeddedProfile = null,
       _embeddedCatalog = const [],
       _embeddedRevision = 0,
       _onPickMetric = null,
       _onSwapMetrics = null,
       _onOpenOptions = null;

  const AnyChartScreen._page({
    required this.initialBlock,
    required this.initialAnchorDate,
    required this.initialIsRolling,
    required this.dataRepository,
    required this.profileRepository,
    required this.comparisonLoader,
    required this.catalogLoader,
    required this._embeddedProfile,
    required this._embeddedCatalog,
    required this._embeddedRevision,
    required this._onPickMetric,
    required this._onSwapMetrics,
    required this._onOpenOptions,
  }) : _embedded = true;

  final TimeframeBlock initialBlock;
  final DateTime? initialAnchorDate;
  final bool initialIsRolling;
  final AnyChartDataRepository? dataRepository;
  final AnyChartProfileRepository? profileRepository;
  final AnyChartComparisonLoader? comparisonLoader;
  final Future<List<AnyChartMetricDescriptor>> Function(String languageCode)?
  catalogLoader;

  final bool _embedded;
  final AnyChartProfile? _embeddedProfile;
  final List<AnyChartMetricDescriptor> _embeddedCatalog;
  final int _embeddedRevision;
  final ValueChanged<bool>? _onPickMetric;
  final VoidCallback? _onSwapMetrics;
  final VoidCallback? _onOpenOptions;

  @override
  State<AnyChartScreen> createState() => _AnyChartScreenState();
}

class _AnyChartScreenState extends State<AnyChartScreen> {
  static const List<TimeframeBlock> _validBlocks = <TimeframeBlock>[
    TimeframeBlock.week,
    TimeframeBlock.month,
    TimeframeBlock.threeMonths,
    TimeframeBlock.sixMonths,
    TimeframeBlock.year,
    TimeframeBlock.maxBlock,
  ];

  late final AnyChartDataRepository _dataRepository =
      widget.dataRepository ?? AnyChartDataRepository();
  late final AnyChartProfileRepository _profileRepository =
      widget.profileRepository ?? AnyChartProfileRepository();

  TimeframeBlock _activeBlock = TimeframeBlock.month;
  DateTime _anchorDate = DateTime.now();
  bool _isRolling = true;

  AnyChartProfileState? _profileState;
  List<AnyChartMetricDescriptor> _catalog =
      AnyChartMetricCatalog.builtInMetrics;
  AnyChartComparisonResult? _comparison;
  DateTime _earliestAvailableDay = DateTime(2020);
  bool _isLoading = true;
  int _loadEpoch = 0;
  int _pageRevision = 0;
  String? _lastLanguageCode;

  AnyChartProfile get _activeProfile =>
      widget._embeddedProfile ??
      _profileState?.activeProfile ??
      AnyChartProfileRepository.defaultProfiles().first;

  @override
  void initState() {
    super.initState();
    _activeBlock = _validBlocks.contains(widget.initialBlock)
        ? widget.initialBlock
        : TimeframeBlock.month;
    _anchorDate = widget.initialAnchorDate ?? DateTime.now();
    _isRolling =
        widget.initialIsRolling && _activeBlock != TimeframeBlock.maxBlock;
    if (widget._embedded) {
      _catalog = widget._embeddedCatalog;
    } else {
      unawaited(
        TelemetryService.instance.trackScreenView(
          screenName: ScreenName.anyChart,
        ),
      );
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final lang = Localizations.localeOf(context).languageCode;
    if (_lastLanguageCode != lang) {
      _lastLanguageCode = lang;
      if (widget._embedded) {
        unawaited(_loadComparisonOnly(lang));
      } else {
        unawaited(_initializeHost(lang));
      }
    }
  }

  @override
  void didUpdateWidget(AnyChartScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget._embedded) {
      _catalog = widget._embeddedCatalog;
      if (oldWidget._embeddedProfile != widget._embeddedProfile ||
          oldWidget._embeddedRevision != widget._embeddedRevision ||
          oldWidget.initialBlock != widget.initialBlock ||
          oldWidget.initialAnchorDate != widget.initialAnchorDate ||
          oldWidget.initialIsRolling != widget.initialIsRolling) {
        _activeBlock = widget.initialBlock;
        _anchorDate = widget.initialAnchorDate ?? DateTime.now();
        _isRolling =
            widget.initialIsRolling && _activeBlock != TimeframeBlock.maxBlock;
        final lang = _lastLanguageCode ?? 'en';
        unawaited(_loadComparisonOnly(lang));
      }
    }
  }

  Future<void> _initializeHost(String languageCode) async {
    final profileState = await _profileRepository.load();
    if (!mounted) return;
    setState(() => _profileState = profileState);

    unawaited(_refreshCatalog(languageCode));
    await _refreshEarliestAndLoad(languageCode);
  }

  Future<void> _refreshCatalog(String languageCode) async {
    try {
      final loaded = widget.catalogLoader != null
          ? await widget.catalogLoader!(languageCode)
          : await _dataRepository.catalog.loadAvailableCatalog(
              languageCode: languageCode,
            );
      if (!mounted) return;
      setState(() => _catalog = loaded);
    } catch (_) {}
  }

  Future<void> _refreshEarliestAndLoad(String languageCode) async {
    final profile = _activeProfile;
    final ids = [
      profile.primaryMetricId,
      if (profile.secondaryMetricId != null) profile.secondaryMetricId!,
    ];
    DateTime earliest = DateTime(2020);
    if (widget.comparisonLoader == null) {
      final detected = await _dataRepository.getEarliestDateForMetrics(ids);
      if (detected != null) earliest = detected;
    }
    if (!mounted) return;
    setState(() => _earliestAvailableDay = earliest);
    await _loadComparisonOnly(languageCode);
  }

  Future<void> _loadComparisonOnly(String languageCode) async {
    final epoch = ++_loadEpoch;
    setState(() => _isLoading = true);
    try {
      final profile = _activeProfile;
      final range = _resolveRange();
      final result = widget.comparisonLoader != null
          ? await widget.comparisonLoader!(
              profile: profile,
              range: range,
              languageCode: languageCode,
            )
          : await _dataRepository.loadComparison(
              profile: profile,
              range: range,
              languageCode: languageCode,
            );
      if (!mounted || epoch != _loadEpoch) return;
      setState(() {
        _comparison = result;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted || epoch != _loadEpoch) return;
      setState(() {
        _comparison = null;
        _isLoading = false;
      });
    }
  }

  DateTimeRange _resolveRange() {
    if (_activeBlock == TimeframeBlock.maxBlock) {
      final now = DateTime.now();
      return DateTimeRange(
        start: _earliestAvailableDay,
        end: DateTime(now.year, now.month, now.day, 23, 59, 59),
      );
    }
    if (_isRolling) {
      return _activeBlock.getRollingBounds();
    }
    return _activeBlock.getBounds(_anchorDate, _earliestAvailableDay);
  }

  AnyChartMetricDescriptor _descriptorForId(String id) {
    for (final m in _catalog) {
      if (m.id == id) return m;
    }
    return AnyChartMetricCatalog.builtInById(id) ??
        AnyChartMetricDescriptor.fallback(id);
  }

  Future<void> _saveActiveProfile(AnyChartProfile updated) async {
    final nextState = await _profileRepository.saveProfile(updated);
    if (!mounted) return;
    setState(() {
      _profileState = nextState;
      _pageRevision++;
    });
    final lang = _lastLanguageCode ?? 'en';
    await _refreshEarliestAndLoad(lang);
  }

  Future<void> _handlePickMetric({required bool isPrimary}) async {
    final profile = _activeProfile;
    final picked = await showAnyChartMetricPickerSheet(
      context: context,
      catalog: _catalog,
      selectedMetricId: isPrimary
          ? profile.primaryMetricId
          : profile.secondaryMetricId,
      otherSelectedMetricId: isPrimary
          ? profile.secondaryMetricId
          : profile.primaryMetricId,
      allowClear: !isPrimary,
    );
    if (!mounted || picked == null) return;

    if (!isPrimary && picked == anyChartClearSecondarySentinel) {
      await _saveActiveProfile(
        profile.copyWith(
          clearSecondaryMetric: true,
          secondaryLagDays: 0,
          viewMode: profile.viewMode == AnyChartViewMode.scatter
              ? AnyChartViewMode.auto
              : profile.viewMode,
        ),
      );
      return;
    }

    if (isPrimary) {
      if (picked == profile.secondaryMetricId) {
        // Picking the other slot's metric swaps them cleanly.
        await _saveActiveProfile(
          profile.copyWith(
            primaryMetricId: picked,
            secondaryMetricId: profile.primaryMetricId,
          ),
        );
      } else {
        await _saveActiveProfile(profile.copyWith(primaryMetricId: picked));
      }
    } else {
      if (picked == profile.primaryMetricId) {
        await _saveActiveProfile(
          profile.copyWith(
            primaryMetricId: profile.secondaryMetricId ?? picked,
            secondaryMetricId: profile.primaryMetricId,
          ),
        );
      } else {
        await _saveActiveProfile(profile.copyWith(secondaryMetricId: picked));
      }
    }
  }

  Future<void> _handleSwapMetrics() async {
    final profile = _activeProfile;
    if (profile.secondaryMetricId == null) return;
    HapticFeedbackService.instance.selectionFeedback();
    await _saveActiveProfile(
      profile.copyWith(
        primaryMetricId: profile.secondaryMetricId!,
        secondaryMetricId: profile.primaryMetricId,
        primaryStyle: profile.secondaryStyle,
        secondaryStyle: profile.primaryStyle,
      ),
    );
  }

  Future<void> _handleOpenOptions() async {
    final l10n = AppLocalizations.of(context)!;
    final profile = _activeProfile;
    final primaryLabel = AnyChartL10n.metricLabel(
      l10n,
      _descriptorForId(profile.primaryMetricId),
    );
    final secondaryLabel = profile.secondaryMetricId == null
        ? null
        : AnyChartL10n.metricLabel(
            l10n,
            _descriptorForId(profile.secondaryMetricId!),
          );

    await showAnyChartOptionsSheet(
      context: context,
      profile: profile,
      primaryLabel: primaryLabel,
      secondaryLabel: secondaryLabel,
      onChanged: (updated) {
        unawaited(_saveActiveProfile(updated));
      },
    );
  }

  Future<void> _handleOpenProfiles() async {
    final l10n = AppLocalizations.of(context)!;
    final currentState = _profileState ?? await _profileRepository.load();
    if (!mounted) return;

    final action = await showAnyChartProfileSheet(
      context: context,
      state: currentState,
      resolveMetricLabel: (id) =>
          AnyChartL10n.metricLabel(l10n, _descriptorForId(id)),
    );
    if (!mounted || action == null) return;

    AnyChartProfileState nextState;
    switch (action) {
      case AnyChartSelectProfileAction(:final profileId):
        nextState = await _profileRepository.setActiveProfile(profileId);
      case AnyChartCreateProfileAction(:final name):
        nextState = await _profileRepository.createProfile(
          name: name,
          primaryMetricId: currentState.activeProfile.primaryMetricId,
          secondaryMetricId: currentState.activeProfile.secondaryMetricId,
        );
      case AnyChartRenameProfileAction(:final profileId, :final newName):
        nextState = await _profileRepository.renameProfile(
          profileId: profileId,
          newName: newName,
        );
      case AnyChartDeleteProfileAction(:final profileId):
        nextState = await _profileRepository.deleteProfile(
          profileId,
          fallbackAutoName: l10n.anyChartProfileDefaultName(1),
        );
      case AnyChartResetProfilesAction():
        nextState = await _profileRepository.resetDefaults();
    }

    if (!mounted) return;
    setState(() {
      _profileState = nextState;
      _pageRevision++;
    });
    await _refreshEarliestAndLoad(_lastLanguageCode ?? 'en');
  }

  List<String> _ranges(AppLocalizations l10n) => [
    l10n.filter7DaysShort,
    l10n.filter1MonthShort,
    l10n.filter3MonthsShort,
    l10n.filter6MonthsShort,
    l10n.filter1YearShort,
    l10n.filterMax,
  ];

  bool _hasNonDefaultOptions(AnyChartProfile p) =>
      p.viewMode != AnyChartViewMode.auto ||
      p.primaryStyle != AnyChartSeriesStyle.auto ||
      p.secondaryStyle != AnyChartSeriesStyle.auto ||
      p.smoothingEnabled ||
      p.secondaryLagDays != 0 ||
      p.showDataPoints;

  @override
  Widget build(BuildContext context) {
    if (widget._embedded && !_isLoading) PeriodPageReady.report(context);
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final profile = _activeProfile;

    final topPadding = widget._embedded
        ? MediaQuery.paddingOf(context).top
        : MediaQuery.paddingOf(context).top + kToolbarHeight + 56;

    final primaryDesc = _descriptorForId(profile.primaryMetricId);
    final secondaryDesc = profile.secondaryMetricId == null
        ? null
        : _descriptorForId(profile.secondaryMetricId!);

    final isInitialLoading = _isLoading && _comparison == null;
    final hasNoData =
        !_isLoading && (_comparison == null || !_comparison!.hasAnyData);
    final useMockData =
        isInitialLoading || _comparison == null || !_comparison!.hasAnyData;

    final displayComparison = useMockData
        ? AnyChartComparisonResult.mockPreview(
            range: _resolveRange(),
            primaryDescriptor: primaryDesc,
            secondaryDescriptor: secondaryDesc,
            secondaryLagDays: profile.secondaryLagDays,
            smoothingEnabled: profile.smoothingEnabled,
          )
        : _comparison!;

    Widget analyticsBody = _buildAnalyticsBody(
      context: context,
      l10n: l10n,
      profile: profile,
      comparison: displayComparison,
      isPlaceholder: useMockData,
    );

    if (hasNoData) {
      analyticsBody = ActiveGapOverlay(
        message: l10n.anyChartEmptyStateHint,
        background: Skeletonizer(
          enabled: true,
          child: IgnorePointer(child: analyticsBody),
        ),
      );
    } else if (useMockData) {
      analyticsBody = Skeletonizer(
        enabled: true,
        child: IgnorePointer(child: analyticsBody),
      );
    }

    final pageBody = Stack(
      children: [
        SingleChildScrollView(
          controller: PeriodScrollController.maybeOf(context),
          padding: EdgeInsets.only(
            top: topPadding + DesignConstants.spacingS,
            bottom: DesignConstants.bottomContentSpacer,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: DesignConstants.screenPaddingHorizontal,
                ),
                child: _buildMetricSelectorBar(
                  context: context,
                  l10n: l10n,
                  profile: profile,
                  primaryDescriptor: primaryDesc,
                  secondaryDescriptor: secondaryDesc,
                ),
              ),
              if (_hasActiveModifierPills(profile)) ...[
                const SizedBox(height: DesignConstants.spacingS),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: DesignConstants.screenPaddingHorizontal,
                  ),
                  child: _buildActiveModifierPills(context, l10n, profile),
                ),
              ],
              const SizedBox(height: DesignConstants.spacingM),
              analyticsBody,
            ],
          ),
        ),
        if (_isLoading && _comparison != null)
          Positioned(
            top: topPadding + DesignConstants.spacingM,
            right: DesignConstants.spacingM,
            child: const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
      ],
    );

    if (widget._embedded) return pageBody;

    final timeframeFilter = TimeRangeFilter(
      ranges: _ranges(l10n),
      selectedIndex: _validBlocks.indexOf(_activeBlock),
      onSelected: (index) {
        setState(() {
          _activeBlock = _validBlocks[index];
          _isRolling = _activeBlock != TimeframeBlock.maxBlock;
          _anchorDate = DateTime.now();
        });
        unawaited(_loadComparisonOnly(_lastLanguageCode ?? 'en'));
      },
      onPrevious: _activeBlock == TimeframeBlock.maxBlock
          ? null
          : () => _shiftTimeframe(backwards: true),
      onNext: _activeBlock == TimeframeBlock.maxBlock
          ? null
          : () => _shiftTimeframe(backwards: false),
      displayDate: _isRolling
          ? TimeframeLabelFormatter.formatRolling(_activeBlock, l10n)
          : TimeframeLabelFormatter.format(_activeBlock, _anchorDate, l10n),
      onTapDateDisplay: () async {
        final selected = await adaptive_pickers.showAdaptiveTimeframePicker(
          context: context,
          activeBlock: _activeBlock,
          initialAnchor: _anchorDate,
          earliestAvailableDay: _earliestAvailableDay,
          initialIsRolling: _isRolling,
        );
        if (selected != null && mounted) {
          setState(() {
            _anchorDate = selected.anchorDate;
            _isRolling = selected.isRolling;
          });
          unawaited(_loadComparisonOnly(_lastLanguageCode ?? 'en'));
        }
      },
      nextEnabled: _activeBlock == TimeframeBlock.maxBlock
          ? false
          : (_isRolling
                ? true
                : !_activeBlock
                      .getBounds(_anchorDate, _earliestAvailableDay)
                      .start
                      .isAtSameMomentAs(
                        _activeBlock
                            .getBounds(DateTime.now(), _earliestAvailableDay)
                            .start,
                      )),
      showDateNavigation: _activeBlock != TimeframeBlock.maxBlock,
    );

    final optionsActive = _hasNonDefaultOptions(profile);

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlobalAppBar(
        titleWidget: GestureDetector(
          key: const Key('any_chart_profile_selector'),
          onTap: _handleOpenProfiles,
          behavior: HitTestBehavior.opaque,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  AnyChartL10n.profileName(l10n, profile),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                LucideIcons.chevron_down,
                size: 18,
                color: theme.colorScheme.onSurface.withValues(alpha: 0.65),
              ),
            ],
          ),
        ),
        actions: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              IconButton(
                key: const Key('any_chart_options_button'),
                tooltip: l10n.anyChartOptionsTitle,
                icon: const Icon(LucideIcons.sliders_horizontal, size: 20),
                onPressed: _handleOpenOptions,
              ),
              if (optionsActive)
                Positioned(
                  top: 10,
                  right: 10,
                  child: IgnorePointer(
                    child: Container(
                      width: 7,
                      height: 7,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
        bottom: timeframeFilter,
      ),
      body: CalendarPeriodPageView(
        waitForPageReady: true,
        block: _activeBlock,
        selection: CalendarPeriodSelection(
          anchor: _anchorDate,
          isRolling: _isRolling,
        ),
        onChanged: (selection) {
          setState(() {
            _anchorDate = selection.anchor;
            _isRolling = selection.isRolling;
          });
          unawaited(_loadComparisonOnly(_lastLanguageCode ?? 'en'));
        },
        builder: (context, selection) => AnyChartScreen._page(
          initialBlock: _activeBlock,
          initialAnchorDate: selection.anchor,
          initialIsRolling: selection.isRolling,
          dataRepository: widget.dataRepository,
          profileRepository: widget.profileRepository,
          comparisonLoader: widget.comparisonLoader,
          catalogLoader: widget.catalogLoader,
          embeddedProfile: profile,
          embeddedCatalog: _catalog,
          embeddedRevision: _pageRevision,
          onPickMetric: (isPrimary) => _handlePickMetric(isPrimary: isPrimary),
          onSwapMetrics: _handleSwapMetrics,
          onOpenOptions: _handleOpenOptions,
        ),
      ),
    );
  }

  void _shiftTimeframe({required bool backwards}) {
    setState(() {
      final now = DateTime.now();
      final currentBounds = _activeBlock.getBounds(now, _earliestAvailableDay);
      final myBounds = _activeBlock.getBounds(_anchorDate, _earliestAvailableDay);
      final isOngoing =
          !_isRolling && myBounds.start.isAtSameMomentAs(currentBounds.start);

      if (backwards) {
        if (isOngoing) {
          _isRolling = true;
        } else if (_isRolling) {
          _isRolling = false;
          _anchorDate = _activeBlock.shift(now, -1);
        } else {
          _anchorDate = _activeBlock.shift(_anchorDate, -1);
        }
      } else {
        if (_isRolling) {
          _isRolling = false;
          _anchorDate = now;
        } else {
          final previousAnchor = _activeBlock.shift(now, -1);
          final previousBounds = _activeBlock.getBounds(
            previousAnchor,
            _earliestAvailableDay,
          );
          final isPreviousToOngoing =
              !_isRolling &&
              myBounds.start.isAtSameMomentAs(previousBounds.start);
          if (isPreviousToOngoing) {
            _isRolling = true;
          } else {
            _anchorDate = _activeBlock.shift(_anchorDate, 1);
          }
        }
      }
    });
    unawaited(_loadComparisonOnly(_lastLanguageCode ?? 'en'));
  }

  Widget _buildMetricSelectorBar({
    required BuildContext context,
    required AppLocalizations l10n,
    required AnyChartProfile profile,
    required AnyChartMetricDescriptor primaryDescriptor,
    required AnyChartMetricDescriptor? secondaryDescriptor,
  }) {
    final theme = Theme.of(context);
    final colors = AnyChartL10n.resolveSeriesColors(
      context,
      primaryDescriptor,
      secondaryDescriptor,
    );
    final pickMetric =
        widget._onPickMetric ?? ((isPrimary) => _handlePickMetric(isPrimary: isPrimary));
    final swapMetrics = widget._onSwapMetrics ?? _handleSwapMetrics;

    return Row(
      children: [
        Expanded(
          child: _metricSelectorPill(
            key: const Key('any_chart_primary_metric_pill'),
            context: context,
            color: colors.primary,
            isCircle: true,
            label: AnyChartL10n.metricLabel(l10n, primaryDescriptor),
            onTap: () => pickMetric(true),
          ),
        ),
        if (secondaryDescriptor != null) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: InkWell(
              key: const Key('any_chart_swap_metrics_button'),
              borderRadius: BorderRadius.circular(999),
              onTap: swapMetrics,
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Icon(
                  LucideIcons.arrow_left_right,
                  size: 16,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
          ),
        ] else
          const SizedBox(width: DesignConstants.spacingS),
        Expanded(
          child: secondaryDescriptor == null
              ? _addSecondaryPill(
                  context: context,
                  l10n: l10n,
                  onTap: () => pickMetric(false),
                )
              : _metricSelectorPill(
                  key: const Key('any_chart_secondary_metric_pill'),
                  context: context,
                  color: colors.secondary,
                  isCircle: false,
                  label: AnyChartL10n.metricLabel(l10n, secondaryDescriptor),
                  onTap: () => pickMetric(false),
                ),
        ),
      ],
    );
  }

  Widget _metricSelectorPill({
    required Key key,
    required BuildContext context,
    required Color color,
    required bool isCircle,
    required String label,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    return SummaryCard(
      key: key,
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 9,
            height: 9,
            decoration: BoxDecoration(
              color: color,
              shape: isCircle ? BoxShape.circle : BoxShape.rectangle,
              borderRadius: isCircle ? null : BorderRadius.circular(2.5),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(width: 4),
          Icon(
            LucideIcons.chevron_down,
            size: 14,
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    );
  }

  Widget _addSecondaryPill({
    required BuildContext context,
    required AppLocalizations l10n,
    required VoidCallback onTap,
  }) {
    final theme = Theme.of(context);
    return SummaryCard(
      key: const Key('any_chart_add_secondary_pill'),
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      useSecondarySurface: true,
      onTap: onTap,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            LucideIcons.plus,
            size: 15,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              l10n.anyChartAddSecondMetric,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  bool _hasActiveModifierPills(AnyChartProfile p) =>
      p.viewMode != AnyChartViewMode.auto ||
      p.smoothingEnabled ||
      p.secondaryLagDays != 0;

  Widget _buildActiveModifierPills(
    BuildContext context,
    AppLocalizations l10n,
    AnyChartProfile profile,
  ) {
    final openOptions = widget._onOpenOptions ?? _handleOpenOptions;
    final theme = Theme.of(context);
    final chips = <String>[
      if (profile.viewMode != AnyChartViewMode.auto)
        AnyChartL10n.viewModeLabel(l10n, profile.viewMode),
      if (profile.smoothingEnabled) l10n.anyChartSmoothedChip,
      if (profile.secondaryLagDays != 0 && profile.secondaryMetricId != null)
        l10n.anyChartLagChip(
          AnyChartL10n.formatLagOffset(profile.secondaryLagDays),
        ),
    ];

    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final label in chips)
          GestureDetector(
            onTap: openOptions,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildAnalyticsBody({
    required BuildContext context,
    required AppLocalizations l10n,
    required AnyChartProfile profile,
    required AnyChartComparisonResult comparison,
    required bool isPlaceholder,
  }) {
    final units = Provider.of<UnitService>(context);
    final locale = Localizations.localeOf(context).toString();
    final theme = Theme.of(context);

    final excludedIncompleteCount = {
      ...comparison.primary.excludedIncompleteDays,
      if (comparison.secondary != null)
        ...comparison.secondary!.excludedIncompleteDays,
    }.length;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: DesignConstants.screenPaddingHorizontal,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RepaintBoundary(
            child: AnyChartCanvas(
              comparison: comparison,
              viewMode: profile.viewMode,
              primaryStyle: profile.primaryStyle,
              secondaryStyle: profile.secondaryStyle,
              showDataPoints: profile.showDataPoints,
              edgeToEdge: true,
              height: 256,
            ),
          ),
          if (!isPlaceholder && excludedIncompleteCount > 0) ...[
            const SizedBox(height: 6),
            Text(
              l10n.anyChartIncompleteDaysExcluded(excludedIncompleteCount),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          if (comparison.secondary != null &&
              comparison.correlation != null &&
              !isPlaceholder) ...[
            const SizedBox(height: DesignConstants.spacingL),
            AppSectionHeader(title: l10n.anyChartCorrelationSection),
            _buildCorrelationCard(
              context: context,
              l10n: l10n,
              units: units,
              locale: locale,
              comparison: comparison,
            ),
          ],
          const SizedBox(height: DesignConstants.spacingL),
          AppSectionHeader(title: l10n.anyChartSummarySection),
          _buildSummaryGrid(
            context: context,
            l10n: l10n,
            units: units,
            locale: locale,
            comparison: comparison,
          ),
        ],
      ),
    );
  }

  Widget _buildCorrelationCard({
    required BuildContext context,
    required AppLocalizations l10n,
    required UnitService units,
    required String locale,
    required AnyChartComparisonResult comparison,
  }) {
    final theme = Theme.of(context);
    final corr = comparison.correlation!;
    final r = corr.pearsonR;
    final rBadge = r == null
        ? null
        : 'r = ${r >= 0 ? '+' : ''}${r.toStringAsFixed(2)}';

    final primaryLabel = AnyChartL10n.metricLabel(
      l10n,
      comparison.primary.descriptor,
    );
    final secondaryDescriptor = comparison.secondary!.descriptor;

    return SummaryCard(
      margin: EdgeInsets.zero,
      padding: const EdgeInsets.all(DesignConstants.spacingM),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  AnyChartL10n.correlationStrengthLabel(l10n, corr.strength),
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (rBadge != null)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    rBadge,
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            l10n.anyChartOverlapDays(corr.overlapDays),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (corr.hasSplitInsight) ...[
            const SizedBox(height: 8),
            Text(
              l10n.anyChartSplitInsight(
                AnyChartL10n.formatValue(
                  corr.primaryMedianThreshold,
                  comparison.primary.descriptor,
                  units,
                  locale: locale,
                ),
                primaryLabel,
                AnyChartL10n.formatValue(
                  corr.secondaryAvgWhenPrimaryHigh,
                  secondaryDescriptor,
                  units,
                  locale: locale,
                ),
                AnyChartL10n.formatValue(
                  corr.secondaryAvgWhenPrimaryLow,
                  secondaryDescriptor,
                  units,
                  locale: locale,
                ),
              ),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.85),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSummaryGrid({
    required BuildContext context,
    required AppLocalizations l10n,
    required UnitService units,
    required String locale,
    required AnyChartComparisonResult comparison,
  }) {
    final primary = comparison.primary;
    final secondary = comparison.secondary;
    final colors = AnyChartL10n.resolveSeriesColors(
      context,
      primary.descriptor,
      secondary?.descriptor,
    );

    String avgSubtitle(AnyChartSeriesData series) {
      if (!series.hasData) return l10n.anyChartAvgLabel;
      final minStr = AnyChartL10n.formatValue(
        series.stats.min,
        series.descriptor,
        units,
        locale: locale,
        includeUnit: false,
      );
      final maxStr = AnyChartL10n.formatValue(
        series.stats.max,
        series.descriptor,
        units,
        locale: locale,
      );
      return '${l10n.anyChartAvgLabel} · $minStr–$maxStr (${series.stats.count})';
    }

    String latestSubtitle(AnyChartSeriesData series, String metricName) {
      final change = series.stats.change;
      if (change == null) return metricName;
      final delta = AnyChartL10n.formatValue(
        change,
        series.descriptor,
        units,
        locale: locale,
        showPlusSign: true,
      );
      return '$metricName · $delta';
    }

    final primaryName = AnyChartL10n.metricLabel(l10n, primary.descriptor);
    final secondaryName = secondary == null
        ? null
        : AnyChartL10n.metricLabel(l10n, secondary.descriptor);
    final List<Widget> cards;
    if (secondary != null && secondaryName != null) {
      cards = <Widget>[
        ValueSummaryCard(
          label: primaryName,
          value: AnyChartL10n.formatValue(
            primary.stats.average,
            primary.descriptor,
            units,
            locale: locale,
          ),
          valueColor: colors.primary,
          subtitle: avgSubtitle(primary),
        ),
        ValueSummaryCard(
          label: secondaryName,
          value: AnyChartL10n.formatValue(
            secondary.stats.average,
            secondary.descriptor,
            units,
            locale: locale,
          ),
          valueColor: colors.secondary,
          subtitle: avgSubtitle(secondary),
        ),
        ValueSummaryCard(
          label: l10n.anyChartLatestLabel,
          value: AnyChartL10n.formatValue(
            primary.stats.latest,
            primary.descriptor,
            units,
            locale: locale,
          ),
          subtitle: latestSubtitle(primary, primaryName),
        ),
        ValueSummaryCard(
          label: l10n.anyChartLatestLabel,
          value: AnyChartL10n.formatValue(
            secondary.stats.latest,
            secondary.descriptor,
            units,
            locale: locale,
          ),
          subtitle: latestSubtitle(secondary, secondaryName),
        ),
      ];
    } else {
      final minMaxValue = primary.hasData
          ? '${AnyChartL10n.formatValue(primary.stats.min, primary.descriptor, units, locale: locale, includeUnit: false)} – ${AnyChartL10n.formatValue(primary.stats.max, primary.descriptor, units, locale: locale)}'
          : '—';
      cards = <Widget>[
        ValueSummaryCard(
          label: l10n.anyChartAvgLabel,
          value: AnyChartL10n.formatValue(
            primary.stats.average,
            primary.descriptor,
            units,
            locale: locale,
          ),
          valueColor: colors.primary,
          subtitle: primaryName,
        ),
        ValueSummaryCard(
          label: l10n.anyChartLatestLabel,
          value: AnyChartL10n.formatValue(
            primary.stats.latest,
            primary.descriptor,
            units,
            locale: locale,
          ),
          subtitle: latestSubtitle(primary, primaryName),
        ),
        ValueSummaryCard(
          label: l10n.anyChartRangeLabel,
          value: minMaxValue,
        ),
        ValueSummaryCard(
          label: l10n.anyChartTrackedDaysLabel,
          value: '${primary.stats.count}',
        ),
      ];
    }

    return Column(
      children: [
        for (var i = 0; i < cards.length; i += 2) ...[
          if (i > 0) const SizedBox(height: DesignConstants.spacingS),
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: cards[i]),
                const SizedBox(width: DesignConstants.spacingS),
                Expanded(
                  child: i + 1 < cards.length ? cards[i + 1] : const SizedBox(),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
