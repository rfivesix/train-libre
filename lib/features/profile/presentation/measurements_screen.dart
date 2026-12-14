import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:skeletonizer/skeletonizer.dart';

import '../../analytics/domain/models/chart_data_point.dart';

import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../domain/repositories/profile_repository.dart';
import 'weight_confirmation.dart';
import '../../../generated/app_localizations.dart';
import '../domain/models/measurement.dart';
import '../domain/models/measurement_session.dart';
import '../../../util/design_constants.dart';
import '../../../widgets/common/bottom_content_spacer.dart';
import '../../../widgets/common/common.dart';
import '../../app/presentation/widgets/glass_bottom_menu.dart';
import '../../../widgets/common/glass_fab.dart';
import '../../../widgets/common/global_app_bar.dart';
import '../../../widgets/common/period_page_view.dart';
import '../../statistics/domain/calendar_period_sequence.dart';
import '../../../widgets/common/seamless_loading_overlay.dart';
import 'widgets/measurement_chart_widget.dart';
import '../../../util/l10n_ext.dart';
import '../../../services/unit_service.dart';

import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../widgets/common/platform_adaptive_pickers.dart'
    as adaptive_pickers;
import '../../../util/date_util.dart';
import '../../../features/statistics/domain/timeframe_block.dart';
import '../../../util/timeframe_label_formatter.dart';
import '../../../widgets/common/app_button.dart';

import 'dart:async';
import 'dart:math' as math;

import '../../../services/telemetry/telemetry_service.dart';
import 'measurement_import_settings_screen.dart';

/// Maps a Measurements-widget period key onto the timeframe the screen offers.
///
/// The keys come from `HomeWidgetMeasurementPeriod` / `MeasurementPeriod` on
/// the Swift side; an unknown or absent key leaves the screen on its default.
TimeframeBlock? measurementTimeframeBlockForWidgetPeriod(String? periodKey) {
  return switch (periodKey) {
    '7d' => TimeframeBlock.week,
    '1m' => TimeframeBlock.month,
    '3m' => TimeframeBlock.threeMonths,
    '6m' => TimeframeBlock.sixMonths,
    'max' => TimeframeBlock.maxBlock,
    _ => null,
  };
}

/// A screen for viewing and analyzing body measurement history.
class MeasurementsScreen extends StatefulWidget {
  final IProfileRepository? repository;

  /// Preselects a metric — the `Measurement.type` key the Home Screen widget
  /// was configured with. Ignored if the user has never recorded it.
  final String? initialMeasurementType;

  /// Preselects a timeframe, likewise from the widget's configuration.
  final TimeframeBlock? initialBlock;

  const MeasurementsScreen({
    super.key,
    this.repository,
    this.initialMeasurementType,
    this.initialBlock,
  }) : _embedded = false,
       _initialAnchor = null,
       _initialRolling = true,
       _revision = 0,
       _onMetricChanged = null,
       _onDataChanged = null;

  const MeasurementsScreen._page({
    required this.repository,
    required this.initialMeasurementType,
    required this.initialBlock,
    required DateTime anchor,
    required bool rolling,
    required this._revision,
    required this._onMetricChanged,
    required this._onDataChanged,
  }) : _embedded = true,
       _initialAnchor = anchor,
       _initialRolling = rolling;
  final bool _embedded;
  final DateTime? _initialAnchor;
  final bool _initialRolling;
  final int _revision;
  final ValueChanged<String>? _onMetricChanged;
  final VoidCallback? _onDataChanged;

  @override
  State<MeasurementsScreen> createState() => _MeasurementsScreenState();
}

class _MeasurementsScreenState extends State<MeasurementsScreen> {
  final ScrollController _scrollController = ScrollController();
  late final IProfileRepository _repository =
      widget.repository ?? context.read<IProfileRepository>();

  int _revision = 0;
  bool _isLoading = true;
  List<MeasurementSession> _sessions = [];
  String? _selectedChartType;
  List<String> _availableMeasurementTypes = [];

  // --- Unified TimeframeBlock state (same logic as Statistics Hub) ---
  static const _blocks = [
    TimeframeBlock.week,
    TimeframeBlock.month,
    TimeframeBlock.threeMonths,
    TimeframeBlock.sixMonths,
    TimeframeBlock.maxBlock,
  ];
  TimeframeBlock _activeBlock = TimeframeBlock.month;
  DateTime _anchorDate = DateTime.now();
  bool _isRolling = true;

  List<String> _timeRangeLabels(AppLocalizations l10n) => [
    l10n.filter7DaysShort,
    l10n.filter1MonthShort,
    l10n.filter3MonthsShort,
    l10n.filter6MonthsShort,
    l10n.filterMax,
  ];

  DateTimeRange get _activeDateRange {
    if (_isRolling) return _activeBlock.getRollingBounds();
    return _activeBlock.getBounds(_anchorDate, DateTime(2020));
  }

  String? _rangeDisplayLabel(AppLocalizations l10n) {
    if (_activeBlock == TimeframeBlock.maxBlock) return l10n.filterMax;
    if (_isRolling) {
      return TimeframeLabelFormatter.formatRolling(_activeBlock, l10n);
    }
    return TimeframeLabelFormatter.format(_activeBlock, _anchorDate, l10n);
  }

  void _shiftTimeframe(bool backwards) {
    setState(() {
      if (_activeBlock == TimeframeBlock.maxBlock) return;

      final now = DateTime.now();
      final currentBounds = _activeBlock.getBounds(now, DateTime(2020));
      final myBounds = _activeBlock.getBounds(_anchorDate, DateTime(2020));
      final isOngoing =
          !_isRolling && myBounds.start.isAtSameMomentAs(currentBounds.start);

      if (backwards) {
        if (isOngoing && _activeBlock != TimeframeBlock.day) {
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
            DateTime(2020),
          );
          final isPreviousToOngoing =
              !_isRolling &&
              myBounds.start.isAtSameMomentAs(previousBounds.start);

          if (isPreviousToOngoing && _activeBlock != TimeframeBlock.day) {
            _isRolling = true;
          } else {
            _anchorDate = _activeBlock.shift(_anchorDate, 1);
          }
        }
      }
    });
  }

  bool get _nextEnabled {
    if (_activeBlock == TimeframeBlock.maxBlock) return false;
    if (_isRolling) return true;
    final now = DateTime.now();
    final currentBounds = _activeBlock.getBounds(now, DateTime(2020));
    final myBounds = _activeBlock.getBounds(_anchorDate, DateTime(2020));
    return !myBounds.start.isAtSameMomentAs(currentBounds.start);
  }

  List<MeasurementSession> get _filteredSessions {
    final range = _activeDateRange;
    return _sessions
        .where(
          (s) =>
              s.timestamp.isAfter(range.start) &&
              s.timestamp.isBefore(range.end.add(const Duration(seconds: 1))) &&
              s.measurements.any(
                (measurement) => measurement.type == _displayChartType,
              ),
        )
        .toList();
  }

  @override
  void initState() {
    super.initState();
    _selectedChartType = widget.initialMeasurementType;
    _anchorDate = widget._initialAnchor ?? _anchorDate;
    _isRolling = widget._initialRolling;
    final initialBlock = widget.initialBlock;
    if (initialBlock != null && _blocks.contains(initialBlock)) {
      _activeBlock = initialBlock;
    }
    if (_activeBlock == TimeframeBlock.maxBlock) _isRolling = false;
    if (!widget._embedded) {
      unawaited(
        TelemetryService.instance.trackScreenView(
          screenName: ScreenName.bodyMeasurements,
        ),
      );
    }
    // Loads as soon as the first frame is out, so the push transition still
    // animates against the skeleton instead of waiting out a fixed delay.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _loadMeasurements();
      }
    });
  }

  @override
  void didUpdateWidget(MeasurementsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget._embedded &&
        widget.initialMeasurementType != oldWidget.initialMeasurementType) {
      _selectedChartType = widget.initialMeasurementType;
    }
    if (widget._embedded && widget._revision != oldWidget._revision) {
      _loadMeasurements();
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadMeasurements() async {
    setState(() => _isLoading = true);
    try {
      final sessions = await _repository.getMeasurementSessions();
      final Set<String> types = {};
      for (final session in sessions) {
        for (final measurement in session.measurements) {
          types.add(measurement.type);
        }
      }
      if (mounted) {
        setState(() {
          _sessions = sessions;
          _availableMeasurementTypes = types.toList()..sort();
          // Also covers a preselection from a Home Screen widget that names a
          // metric the user has since stopped recording: the dropdown would
          // otherwise hold a value that is not among its items.
          final selected = _selectedChartType;
          if ((selected == null ||
                  !_availableMeasurementTypes.contains(selected)) &&
              _availableMeasurementTypes.isNotEmpty) {
            _selectedChartType = _availableMeasurementTypes.contains('weight')
                ? 'weight'
                : _availableMeasurementTypes.first;
          }
        });
      }
    } catch (e) {
      debugPrint('Error loading measurements: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
          if (!widget._embedded) _revision++;
        });
      }
    }
  }

  Future<void> _deleteMeasurementSession(MeasurementSession session) async {
    final sessionId = session.id;
    if (sessionId == null) {
      await _loadMeasurements();
      return;
    }
    try {
      await _repository.deleteMeasurementSession(sessionId);
    } finally {
      if (mounted) {
        await _loadMeasurements();
        widget._onDataChanged?.call();
      }
    }
  }

  void _showMeasurementBottomMenu({MeasurementSession? existingSession}) {
    final l10n = AppLocalizations.of(context)!;
    showGlassBottomMenu<bool?>(
      context: context,
      expandToFullHeight: true,
      title: existingSession != null
          ? l10n.addMeasurementDialogTitle
          : l10n.addMeasurement,
      contentBuilder: (ctx, close) {
        return MeasurementFormSheet(
          repository: _repository,
          existingSession: existingSession,
          onSaved: () {
            close();
            _loadMeasurements();
            widget._onDataChanged?.call();
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget._embedded && !_isLoading) PeriodPageReady.report(context);
    final l10n = AppLocalizations.of(context)!;
    final unitService = context.watch<UnitService>();
    final locale = Localizations.localeOf(context).toString();
    final dateFormat = DateFormat.yMMMMEEEEd(locale).add_Hm();
    final double topPadding = widget._embedded
        ? MediaQuery.paddingOf(context).top
        : MediaQuery.paddingOf(context).top + kToolbarHeight + 56;
    final scrollController =
        PeriodScrollController.maybeOf(context) ?? _scrollController;

    final chartType = _displayChartType;
    final hasNoData = !_isLoading && _filteredSessions.isEmpty;
    final isInitialLoading = _isLoading && _filteredSessions.isEmpty;
    final useMockData = hasNoData || isInitialLoading;
    final mockRange = _activeBlock == TimeframeBlock.maxBlock
        ? TimeframeBlock.month.getRollingBounds()
        : _activeDateRange;
    final displaySessions = useMockData
        ? getMockSessions(mockRange, chartType)
        : _filteredSessions;

    final timeframeFilter = TimeRangeFilter(
      ranges: _timeRangeLabels(l10n),
      selectedIndex: _blocks.indexOf(_activeBlock),
      onSelected: (index) {
        setState(() {
          _activeBlock = _blocks[index];
          _isRolling = _activeBlock != TimeframeBlock.maxBlock;
          _anchorDate = DateTime.now();
        });
      },
      onPrevious: _activeBlock == TimeframeBlock.maxBlock
          ? null
          : () => _shiftTimeframe(true),
      onNext: _nextEnabled ? () => _shiftTimeframe(false) : null,
      displayDate: _rangeDisplayLabel(l10n),
      onTapDateDisplay: _activeBlock == TimeframeBlock.maxBlock
          ? null
          : () async {
              final selected = await adaptive_pickers
                  .showAdaptiveTimeframePicker(
                    context: context,
                    activeBlock: _activeBlock,
                    initialAnchor: _anchorDate,
                    initialIsRolling: _isRolling,
                    earliestAvailableDay: DateTime(2020),
                  );
              if (selected != null) {
                setState(() {
                  _anchorDate = selected.anchorDate;
                  _isRolling = selected.isRolling;
                });
              }
            },
      nextEnabled: _nextEnabled,
      showDateNavigation: _activeBlock != TimeframeBlock.maxBlock,
    );

    final scaffold = Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlobalAppBar(
        title: l10n.measurementsScreenTitle,
        actions: [
          IconButton(
            icon: const Icon(LucideIcons.download),
            tooltip: l10n.healthConnectWeightImportNow,
            onPressed: () async {
              final changed = await Navigator.of(context).push<bool>(
                MaterialPageRoute(
                  builder: (context) => const MeasurementImportSettingsScreen(),
                ),
              );
              if (changed == true) _loadMeasurements();
            },
          ),
        ],
        bottom: timeframeFilter,
      ),
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SeamlessLoadingOverlay(
        isLoading: _isLoading,
        isEmpty: false, // Handle empty state at timeframe/content level
        extendBodyBehindAppBar: true,
        child: ScrollConfiguration(
          behavior: ScrollConfiguration.of(context).copyWith(scrollbars: false),
          child: CupertinoScrollbar(
            controller: scrollController,
            thumbVisibility: false,
            thickness: 4,
            thicknessWhileDragging: 8,
            mainAxisMargin: 0,
            child: CustomScrollView(
              controller: scrollController,
              slivers: [
                SliverPadding(
                  padding: EdgeInsets.only(
                    top: topPadding + DesignConstants.spacingS,
                    left: 0,
                    right: 0,
                    bottom: DesignConstants.spacingS,
                  ),
                  sliver: SliverToBoxAdapter(
                    child: _buildChartTypeSelector(l10n),
                  ),
                ),
                if (useMockData)
                  SliverToBoxAdapter(
                    child: Builder(
                      builder: (context) {
                        final mockContent = Skeletonizer(
                          enabled: true,
                          child: IgnorePointer(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildChartWidget(
                                  unitService,
                                  chartType,
                                  useMockData: true,
                                  mockRange: mockRange,
                                ),
                                const SizedBox(
                                  height: DesignConstants.spacingXL,
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal:
                                        DesignConstants.screenPaddingHorizontal,
                                  ),
                                  child: AppSectionHeader(
                                    title: l10n.all_measurements,
                                  ),
                                ),
                                const SizedBox(
                                  height: DesignConstants.spacingS,
                                ),
                                ...displaySessions.map(
                                  (session) => _buildSessionCard(
                                    unitService,
                                    dateFormat,
                                    session,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                        if (hasNoData) {
                          return ActiveGapOverlay(
                            message: l10n.emptyStateActiveGapOverlay,
                            background: mockContent,
                          );
                        }
                        return mockContent;
                      },
                    ),
                  )
                else ...[
                  SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildChartWidget(
                          unitService,
                          chartType,
                          useMockData: false,
                          mockRange: mockRange,
                        ),
                        const SizedBox(height: DesignConstants.spacingXL),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: DesignConstants.screenPaddingHorizontal,
                          ),
                          child: AppSectionHeader(title: l10n.all_measurements),
                        ),
                        const SizedBox(height: DesignConstants.spacingS),
                      ],
                    ),
                  ),
                  SliverList.builder(
                    itemCount: displaySessions.length,
                    itemBuilder: (context, index) {
                      return _buildSessionCard(
                        unitService,
                        dateFormat,
                        displaySessions[index],
                      );
                    },
                  ),
                ],
                const SliverToBoxAdapter(child: BottomContentSpacer()),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: GlassFab(
        label: l10n.addMeasurement,
        onPressed: () => _showMeasurementBottomMenu(),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
    if (widget._embedded) return scaffold.body!;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: scaffold.appBar,
      backgroundColor: scaffold.backgroundColor,
      floatingActionButton: scaffold.floatingActionButton,
      floatingActionButtonLocation: scaffold.floatingActionButtonLocation,
      body: CalendarPeriodPageView(
        waitForPageReady: true,
        block: _activeBlock,
        selection: CalendarPeriodSelection(
          anchor: _anchorDate,
          isRolling: _isRolling,
        ),
        onChanged: (selection) => setState(() {
          _anchorDate = selection.anchor;
          _isRolling = selection.isRolling;
        }),
        builder: (context, selection) => MeasurementsScreen._page(
          repository: _repository,
          initialMeasurementType: _selectedChartType,
          initialBlock: _activeBlock,
          anchor: selection.anchor,
          rolling: selection.isRolling,
          revision: _revision,
          onMetricChanged: (value) =>
              setState(() => _selectedChartType = value),
          onDataChanged: () => _loadMeasurements(),
        ),
      ),
    );
  }

  Widget _buildChartTypeSelector(AppLocalizations l10n) {
    final chartType = _displayChartType;
    final types = _displayMeasurementTypes;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: DesignConstants.screenPaddingHorizontal,
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: PlatformAdaptiveChipDropdown<String>(
          selectedValue: chartType,
          onSelected: (String newValue) {
            setState(() => _selectedChartType = newValue);
            widget._onMetricChanged?.call(newValue);
          },
          items: types
              .map(
                (String value) => PlatformAdaptivePopupMenuItem<String>(
                  value: value,
                  label: l10n.getLocalizedMeasurementName(value),
                ),
              )
              .toList(),
        ),
      ),
    );
  }

  Widget _buildChartWidget(
    UnitService unitService,
    String chartType, {
    required bool useMockData,
    required DateTimeRange mockRange,
  }) {
    if (useMockData) {
      return MeasurementChartWidget.fromData(
        dataPoints: _getMockChartDataPoints(chartType, mockRange),
        // Same axis as the real chart below: the mock points span days, and
        // the `time` default would both label them as clock times and blow
        // the axis up to one step per minute.
        axisMode: MeasurementChartAxisMode.day,
        unit: _getMeasurementUnit(chartType, unitService),
        edgeToEdge: true,
        smoothWeightTrend: chartType == 'weight',
      );
    }
    return MeasurementChartWidget(
      chartType: chartType,
      dateRange: _activeDateRange,
      unit: _getMeasurementUnit(chartType, unitService),
      repository: _repository,
      edgeToEdge: true,
    );
  }

  Widget _buildSessionCard(
    UnitService unitService,
    DateFormat dateFormat,
    MeasurementSession session,
  ) {
    final measurement = session.measurements.firstWhere(
      (item) => item.type == _displayChartType,
    );
    final value = _displayMeasurementValue(
      measurement.type,
      measurement.value,
      unitService,
    ).toStringAsFixed(1);
    final unit = _getMeasurementUnit(measurement.type, unitService);

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: DesignConstants.screenPaddingHorizontal,
        vertical: DesignConstants.spacingS,
      ),
      child: GlassActionableCard(
        margin: EdgeInsets.zero,
        dismissibleKey: Key(
          'session_${session.id}_${session.timestamp.millisecondsSinceEpoch}',
        ),
        onEdit: () => _showMeasurementBottomMenu(existingSession: session),
        onDelete: () {
          setState(() {
            _sessions.removeWhere(
              (s) =>
                  (s.id != null && s.id == session.id) ||
                  (s.id == null && s.timestamp == session.timestamp),
            );
          });
          _deleteMeasurementSession(session);
        },
        onTap: () => _showMeasurementBottomMenu(existingSession: session),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                dateFormat.format(session.timestamp),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
            const SizedBox(width: DesignConstants.spacingM),
            Text(
              '$value $unit'.trim(),
              style: Theme.of(context).textTheme.bodyMedium
                  ?.copyWith(fontWeight: FontWeight.w600),
              textAlign: TextAlign.end,
            ),
          ],
        ),
      ),
    );
  }

  double _displayMeasurementValue(
    String type,
    double value,
    UnitService unitService,
  ) {
    switch (type) {
      case 'weight':
        return unitService.convertDisplayValue(value, UnitDimension.weight);
      case 'neck':
      case 'shoulder':
      case 'chest':
      case 'left_bicep':
      case 'right_bicep':
      case 'left_forearm':
      case 'right_forearm':
      case 'abdomen':
      case 'waist':
      case 'hips':
      case 'left_thigh':
      case 'right_thigh':
      case 'left_calf':
      case 'right_calf':
        return unitService.convertDisplayValue(value, UnitDimension.height);
      default:
        return value;
    }
  }

  String _getMeasurementUnit(String type, UnitService unitService) {
    switch (type) {
      case 'weight':
        return unitService.suffixFor(UnitDimension.weight);
      case 'fat_percent':
        return '%';
      case 'neck':
      case 'shoulder':
      case 'chest':
      case 'left_bicep':
      case 'right_bicep':
      case 'left_forearm':
      case 'right_forearm':
      case 'abdomen':
      case 'waist':
      case 'hips':
      case 'left_thigh':
      case 'right_thigh':
      case 'left_calf':
      case 'right_calf':
        return unitService.suffixFor(UnitDimension.height);
      default:
        return '';
    }
  }

  String? _mockSessionsKey;
  List<MeasurementSession>? _mockSessions;
  String? _mockChartKey;
  List<ChartDataPoint>? _mockChartPoints;

  double _mockBaseValueForType(String chartType) {
    return switch (chartType) {
      'fat_percent' => 15.0,
      'waist' => 85.0,
      'neck' => 38.0,
      'chest' => 100.0,
      'shoulder' => 118.0,
      'abdomen' => 88.0,
      'hips' => 98.0,
      'left_bicep' || 'right_bicep' => 36.0,
      'left_forearm' || 'right_forearm' => 29.0,
      'left_thigh' || 'right_thigh' => 58.0,
      'left_calf' || 'right_calf' => 38.0,
      _ => 78.0,
    };
  }

  String _mockUnitForType(String chartType) {
    return switch (chartType) {
      'weight' => 'kg',
      'fat_percent' => '%',
      _ => 'cm',
    };
  }

  List<MeasurementSession> getMockSessions(
    DateTimeRange range,
    String chartType,
  ) {
    final key =
        '$chartType|${range.start.millisecondsSinceEpoch}|${range.end.millisecondsSinceEpoch}';
    final cached = _mockSessions;
    if (cached != null && _mockSessionsKey == key) {
      return cached;
    }
    final built = _buildMockSessions(range, chartType);
    _mockSessionsKey = key;
    _mockSessions = built;
    return built;
  }

  List<MeasurementSession> _buildMockSessions(
    DateTimeRange range,
    String chartType,
  ) {
    final start = DateTime(
      range.start.year,
      range.start.month,
      range.start.day,
    );
    final end = DateTime(range.end.year, range.end.month, range.end.day);
    final totalDays = math.max(6, end.difference(start).inDays);
    final step = math.max(1, totalDays ~/ 4);
    final baseValue = _mockBaseValueForType(chartType);
    final unit = _mockUnitForType(chartType);

    return List.generate(3, (i) {
      final date = start.add(Duration(days: (i + 1) * step));
      return MeasurementSession(
        id: i,
        timestamp: date,
        measurements: [
          Measurement(
            sessionId: i,
            type: chartType,
            value: baseValue - i * 0.4,
            unit: unit,
          ),
        ],
      );
    }, growable: false);
  }

  /// Cached by type and range: a fresh list on every build would make
  /// [MeasurementChartWidget] re-sort and rebuild itself after each parent
  /// build, because it compares the list by identity.
  List<ChartDataPoint> _getMockChartDataPoints(
    String chartType,
    DateTimeRange range,
  ) {
    final key =
        '$chartType|${range.start.millisecondsSinceEpoch}'
        '|${range.end.millisecondsSinceEpoch}';
    final cached = _mockChartPoints;
    if (cached != null && _mockChartKey == key) return cached;
    final built = _buildMockChartDataPoints(chartType, range);
    _mockChartKey = key;
    _mockChartPoints = built;
    return built;
  }

  List<ChartDataPoint> _buildMockChartDataPoints(
    String chartType,
    DateTimeRange range,
  ) {
    final start = DateTime(
      range.start.year,
      range.start.month,
      range.start.day,
    );
    final end = DateTime(range.end.year, range.end.month, range.end.day);
    final totalDays = math.max(6, end.difference(start).inDays);
    const sampleCount = 7;
    final stepDays = totalDays / (sampleCount - 1);
    final baseValue = _mockBaseValueForType(chartType);
    const offsets = <double>[1.2, 0.7, 0.9, 0.2, -0.3, -0.6, -1.1];

    return List.generate(sampleCount, (i) {
      final date = start.add(Duration(days: (i * stepDays).round()));
      return ChartDataPoint(date: date, value: baseValue + offsets[i]);
    }, growable: false);
  }

  List<String> get _displayMeasurementTypes {
    if (_availableMeasurementTypes.isNotEmpty) {
      return _availableMeasurementTypes;
    }
    return ['weight', 'fat_percent', 'waist'];
  }

  String get _displayChartType {
    return _selectedChartType ?? 'weight';
  }
}

/// Public measurement form sheet — used inside the bottom menu (add + edit)
/// Also used from main_screen.dart for the global add action.
class MeasurementFormSheet extends StatefulWidget {
  final IProfileRepository? repository;
  final MeasurementSession? existingSession;
  final DateTime? initialDate;
  final VoidCallback onSaved;

  const MeasurementFormSheet({
    super.key,
    this.repository,
    this.existingSession,
    this.initialDate,
    required this.onSaved,
  });

  @override
  State<MeasurementFormSheet> createState() => _MeasurementFormSheetState();
}

class _MeasurementFormSheetState extends State<MeasurementFormSheet> {
  late final IProfileRepository _repository;
  final _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _controllers = {};
  late DateTime _selectedDateTime;

  final Map<String, String> _measurementTypes = {
    'weight': 'kg',
    'fat_percent': '%',
    'waist': 'cm',
    'abdomen': 'cm',
    'hips': 'cm',
    'neck': 'cm',
    'shoulder': 'cm',
    'chest': 'cm',
    'left_bicep': 'cm',
    'right_bicep': 'cm',
    'left_forearm': 'cm',
    'right_forearm': 'cm',
    'left_thigh': 'cm',
    'right_thigh': 'cm',
    'left_calf': 'cm',
    'right_calf': 'cm',
  };

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? context.read<IProfileRepository>();
    _selectedDateTime =
        (widget.existingSession?.timestamp ??
                widget.initialDate ??
                DateTime.now())
            .withCurrentTime;
    for (var key in _measurementTypes.keys) {
      _controllers[key] = TextEditingController();
    }
    if (widget.existingSession != null) {
      _selectedDateTime = widget.existingSession!.timestamp;
      final unitService = context.read<UnitService>();
      for (final m in widget.existingSession!.measurements) {
        final dimension = _measurementDimension(m.type);
        final displayValue = dimension == null
            ? m.value
            : unitService.convertDisplayValue(m.value, dimension);
        final text = displayValue % 1 == 0
            ? displayValue.toInt().toString()
            : displayValue.toStringAsFixed(1);
        _controllers[m.type]?.text = text;
      }
    }
  }

  @override
  void dispose() {
    _controllers.forEach((_, c) => c.dispose());
    super.dispose();
  }

  UnitDimension? _measurementDimension(String key) {
    switch (key) {
      case 'weight':
        return UnitDimension.weight;
      case 'waist':
      case 'abdomen':
      case 'hips':
      case 'neck':
      case 'shoulder':
      case 'chest':
      case 'left_bicep':
      case 'right_bicep':
      case 'left_forearm':
      case 'right_forearm':
      case 'left_thigh':
      case 'right_thigh':
      case 'left_calf':
      case 'right_calf':
        return UnitDimension.height;
      default:
        return null;
    }
  }

  String _displayUnit(String key, UnitService unitService) {
    final dimension = _measurementDimension(key);
    if (dimension == null) return _measurementTypes[key] ?? '';
    return unitService.suffixFor(dimension);
  }

  Future<void> _selectDate() async {
    final DateTime? picked = await adaptive_pickers.showAdaptiveDatePicker(
      context: context,
      initialDate: _selectedDateTime,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() {
        _selectedDateTime = DateTime(
          picked.year,
          picked.month,
          picked.day,
          _selectedDateTime.hour,
          _selectedDateTime.minute,
        );
      });
    }
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await adaptive_pickers.showAdaptiveTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDateTime),
    );
    if (picked != null) {
      setState(() {
        _selectedDateTime = DateTime(
          _selectedDateTime.year,
          _selectedDateTime.month,
          _selectedDateTime.day,
          picked.hour,
          picked.minute,
        );
      });
    }
  }

  bool _savingSession = false;

  Future<void> _saveSession() async {
    if (_savingSession) return;
    _savingSession = true;
    try {
      await _persistSession();
    } finally {
      _savingSession = false;
    }
  }

  Future<void> _persistSession() async {
    final date = _selectedDateTime;
    final unitService = context.read<UnitService>();
    final List<Measurement> measurements = [];
    _controllers.forEach((key, controller) {
      if (controller.text.isNotEmpty) {
        final value = double.tryParse(controller.text.replaceAll(',', '.'));
        if (value != null) {
          final dimension = _measurementDimension(key);
          final metricValue = dimension == null
              ? value
              : unitService.convertToMetric(value, dimension);
          measurements.add(
            Measurement(
              sessionId: widget.existingSession?.id ?? 0,
              type: key,
              value: metricValue,
              unit: _measurementTypes[key]!,
            ),
          );
        }
      }
    });

    final weight = measurements.where((m) => m.type == 'weight').firstOrNull;
    if (widget.existingSession == null && weight != null) {
      final confirmed = await confirmNewMeasurementWeight(
        context,
        units: unitService,
        repository: _repository,
        weightKg: weight.value,
        date: date,
      );
      if (!mounted || !confirmed || date != _selectedDateTime) return;
    }

    if (widget.existingSession?.id != null) {
      await _repository.deleteMeasurementSession(widget.existingSession!.id!);
    }
    if (measurements.isNotEmpty) {
      await _repository.insertMeasurementSession(
        MeasurementSession(timestamp: date, measurements: measurements),
      );
    }
    if (mounted) widget.onSaved();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final unitService = context.watch<UnitService>();

    final formattedDate = DateFormat('dd.MM.yyyy').format(_selectedDateTime);
    final formattedTime = DateFormat.Hm().format(_selectedDateTime);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextButton.icon(
              icon: const Icon(LucideIcons.calendar, size: 20),
              label: Text(formattedDate, style: const TextStyle(fontSize: 16)),
              onPressed: _selectDate,
            ),
            TextButton.icon(
              icon: const Icon(LucideIcons.clock, size: 20),
              label: Text(formattedTime, style: const TextStyle(fontSize: 16)),
              onPressed: _selectTime,
            ),
          ],
        ),
        const SizedBox(height: DesignConstants.spacingS),
        Expanded(
          child: SingleChildScrollView(
            clipBehavior: Clip.hardEdge,
            padding: const EdgeInsets.only(
              top: DesignConstants.spacingS,
              bottom: DesignConstants.spacingL,
            ),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  ..._measurementTypes.keys.map(
                    (key) => Padding(
                      padding: const EdgeInsets.only(
                        bottom: DesignConstants.spacingM,
                      ),
                      child: TextFormField(
                        controller: _controllers[key],
                        decoration: InputDecoration(
                          labelText: l10n.getLocalizedMeasurementName(key),
                          suffixText: _displayUnit(key, unitService),
                        ),
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        textInputAction: TextInputAction.next,
                        validator: (value) {
                          if (value != null &&
                              value.isNotEmpty &&
                              double.tryParse(value.replaceAll(',', '.')) ==
                                  null) {
                            return l10n.validatorPleaseEnterNumber;
                          }
                          return null;
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: DesignConstants.spacingL),
        AppButton.primary(
          onPressed: _saveSession,
          label: l10n.save,
          tooltip: l10n.save,
        ),
      ],
    );
  }
}
