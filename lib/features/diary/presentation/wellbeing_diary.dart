import 'dart:math' as math;

import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/drift_database.dart';
import '../../../generated/app_localizations.dart';
import '../../../util/design_constants.dart';
import '../../../util/timeframe_label_formatter.dart';
import '../../../widgets/common/app_button.dart';
import '../../../widgets/common/app_card_container.dart';
import '../../../widgets/common/app_section_header.dart';
import '../../../widgets/common/bottom_content_spacer.dart';
import '../../../widgets/common/global_app_bar.dart';
import '../../../widgets/common/card_morph_route.dart';
import '../../../widgets/common/morph_source.dart';
import '../../../widgets/common/period_page_view.dart';
import '../../statistics/domain/calendar_period_sequence.dart';
import '../../../widgets/common/glass_actionable_card.dart';
import '../../app/presentation/widgets/glass_bottom_menu.dart';
import '../../../widgets/common/platform_adaptive_pickers.dart'
    as adaptive_pickers;
import '../../../widgets/common/summary_card.dart';
import '../../../widgets/common/time_range_filter.dart';
import '../../statistics/domain/timeframe_block.dart';
import '../data/wellbeing_repository.dart';
import 'wellbeing_entry_sheet.dart';
import 'wellbeing_labels.dart';

String _description(BuildContext context, WellbeingEntry entry) {
  final l10n = AppLocalizations.of(context)!;
  var time = wellbeingTimeLabel(context, entry);
  final end = entry.endedAt?.toLocal();
  if (entry.status == 'ended' && end != null) {
    final locale = Localizations.localeOf(context).toString();
    final sameDay = DateUtils.isSameDay(entry.occurredAt.toLocal(), end);
    final endText = entry.endPrecision == 'part'
        ? '${sameDay ? '' : '${DateFormat.yMMMd(locale).format(end)} · '}${wellbeingPartLabel(l10n, wellbeingPartForTime(end))}'
        : entry.endPrecision == 'day'
        ? (sameDay ? l10n.wbWholeDay : DateFormat.yMMMd(locale).format(end))
        : sameDay
        ? DateFormat.Hm(locale).format(end)
        : DateFormat.yMMMd(locale).add_Hm().format(end);
    final approximate = entry.endPrecision == 'approx'
        ? '${l10n.wbApproximate} '
        : '';
    time = '$time – $approximate$endText';
  }
  final parts = <String>[time];
  if (entry.kind == 'complaint' && entry.severity != null) {
    parts.add(wellbeingSeverityLabel(l10n, entry.severity));
  } else if (entry.value != null) {
    parts.add(wellbeingValueLabel(l10n, entry.kind, entry.value));
  }
  if (entry.kind == 'bowel') {
    if (entry.urgency == true) parts.add(l10n.wbUrgent);
    if (entry.straining == true) parts.add(l10n.wbStraining);
  }
  if (entry.status == 'active') parts.add(l10n.wellbeingOngoing);
  if (entry.status == 'ended') parts.add(l10n.wellbeingEnded);
  if (entry.endedAt == null && entry.durationMinutes != null) {
    parts.add('${entry.durationMinutes} min');
  }
  return parts.join(' · ');
}

/// Distinguishes unavailable data from an empty list in the diary.
class WellbeingEntriesState extends StatelessWidget {
  const WellbeingEntriesState({
    super.key,
    required this.snapshot,
    required this.builder,
  });

  final AsyncSnapshot<List<WellbeingEntry>> snapshot;
  final Widget Function(List<WellbeingEntry>) builder;

  @override
  Widget build(BuildContext context) {
    if (snapshot.hasError) {
      return AppCardContainer(
        padding: const EdgeInsets.all(DesignConstants.spacingM),
        child: Text(AppLocalizations.of(context)!.wellbeingLoadError),
      );
    }
    if (!snapshot.hasData) {
      return const Padding(
        padding: EdgeInsets.all(DesignConstants.spacingM),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    return builder(snapshot.data!);
  }
}

class WellbeingActiveCard extends StatelessWidget {
  const WellbeingActiveCard({
    super.key,
    required this.entries,
    this.repository,
  });

  final List<WellbeingEntry> entries;
  final WellbeingRepository? repository;

  Future<void> _finish(BuildContext context, WellbeingEntry entry) async {
    final l10n = AppLocalizations.of(context)!;
    final repository = this.repository ?? WellbeingRepository();
    final endedAt = DateTime.now();
    try {
      final finished = await repository.finish(entry.id, endedAt);
      if (!context.mounted) return;
      if (finished == null) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.wellbeingSaveError)));
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          persist: false,
          content: Text(
            l10n.wellbeingFinishSuccess(wellbeingEntryLabel(l10n, entry)),
          ),
          action: SnackBarAction(
            label: l10n.wellbeingUndo,
            textColor: Theme.of(context).colorScheme.onPrimary,
            onPressed: () async {
              try {
                final restored = await repository.undoFinish(
                  entry.id,
                  endedAt,
                  finished,
                );
                if (!restored && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.wellbeingSaveError)),
                  );
                }
              } catch (_) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(l10n.wellbeingSaveError)),
                  );
                }
              }
            },
          ),
        ),
      );
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.wellbeingSaveError)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) return const SizedBox.shrink();
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).toString();
    return SummaryCard(
      padding: EdgeInsets.zero,
      margin: const EdgeInsets.only(bottom: DesignConstants.spacingS),
      child: Padding(
        padding: DesignConstants.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.wellbeingActiveTitle,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            for (var i = 0; i < entries.length; i++) ...[
              if (i > 0) ...[
                const SizedBox(height: DesignConstants.spacingM),
                const Divider(height: 1),
              ],
              const SizedBox(height: DesignConstants.spacingM),
              _buildActiveItem(context, l10n, theme, locale, entries[i]),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildActiveItem(
    BuildContext context,
    AppLocalizations l10n,
    ThemeData theme,
    String locale,
    WellbeingEntry entry,
  ) {
    final date = DateFormat.yMMMd(locale).format(entry.occurredAt.toLocal());
    final since = l10n.wellbeingSince(
      entry.timePrecision == 'day'
          ? date
          : '$date · ${wellbeingTimeLabel(context, entry)}',
    );
    final severityColor = wellbeingSeverityColor(entry.severity);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                wellbeingEntryLabel(l10n, entry),
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: DesignConstants.spacingS),
            Flexible(
              child: Align(
                alignment: Alignment.centerRight,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: DesignConstants.spacingS,
                    vertical: DesignConstants.spacingXS,
                  ),
                  decoration: BoxDecoration(
                    color: severityColor.withValues(alpha: .14),
                    borderRadius: BorderRadius.circular(
                      DesignConstants.borderRadiusS,
                    ),
                  ),
                  child: Text(
                    wellbeingSeverityLabel(l10n, entry.severity),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: severityColor,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: DesignConstants.spacingXS),
        Text(
          since,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: DesignConstants.spacingS),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: DesignConstants.spacingS,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            AppButton.primary(
              size: AppButtonSize.small,
              label: l10n.wellbeingEndNow,
              onPressed: () => _finish(context, entry),
            ),
            MorphSourceScope(
              builder: (context, setHidden) => Builder(
                builder: (sourceContext) {
                  Widget button(VoidCallback? onPressed) => TextButton(
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(0, 40),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    onPressed: onPressed,
                    child: Text(l10n.wellbeingEdit),
                  );
                  return button(
                    () => showWellbeingEntrySheet(
                      context,
                      selectedDate: entry.occurredAt.toLocal(),
                      entry: entry,
                      repository: repository,
                      sourceContext: sourceContext,
                      sourceBuilder: (_) => button(null),
                      onSourceVisibilityChanged: setHidden,
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class WellbeingDiaryCard extends StatefulWidget {
  const WellbeingDiaryCard({
    super.key,
    required this.date,
    required this.entries,
    this.repository,
    this.showSectionHeader = true,
  });
  final DateTime date;
  final List<WellbeingEntry> entries;
  final WellbeingRepository? repository;
  final bool showSectionHeader;

  @override
  State<WellbeingDiaryCard> createState() => _WellbeingDiaryCardState();
}

class _WellbeingDiaryCardState extends State<WellbeingDiaryCard> {
  bool _expanded = false;

  void _openHistory(
    BuildContext context,
    BuildContext sourceContext,
    WidgetBuilder sourceBuilder,
    void Function(bool) setHidden,
  ) {
    Navigator.of(context, rootNavigator: true).push(
      CardMorphRoute<void>(
        sourceContext: sourceContext,
        sourceBuilder: sourceBuilder,
        onSourceVisibilityChanged: setHidden,
        builder: (_) => WellbeingHistoryScreen(repository: widget.repository),
      ),
    );
  }

  void _openNewEntry(BuildContext context) {
    showWellbeingEntrySheet(
      context,
      selectedDate: widget.date,
      repository: widget.repository,
    );
  }

  Future<bool?> _confirmAndDelete(WellbeingEntry entry) async {
    final l10n = AppLocalizations.of(context)!;
    if (!await showDeleteConfirmation(context) || !mounted) return false;
    try {
      final deleted = await (widget.repository ?? WellbeingRepository())
          .deleteIfUnchanged(
            entry.id,
            entry.updatedAt,
            expectedStatus: entry.status,
          );
      if (!deleted && mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.wbEditConflict)));
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.wellbeingSaveError)));
      }
    }
    // The repository stream removes the card; keeping the Dismissible in place
    // also allows a failed or conflicting deletion to remain visible.
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final visible = (_expanded ? widget.entries : widget.entries.take(3))
        .toList();

    final card = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (widget.entries.isEmpty)
          AppCardContainer(
            margin: const EdgeInsets.symmetric(
              vertical: DesignConstants.spacingXS,
            ),
            padding: const EdgeInsets.all(DesignConstants.spacingM),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.wellbeingEmpty,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: DesignConstants.spacingM),
                FilledButton(
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 44),
                    padding: const EdgeInsets.symmetric(
                      horizontal: DesignConstants.spacingM,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(
                        DesignConstants.borderRadiusM,
                      ),
                    ),
                  ),
                  onPressed: () => _openNewEntry(context),
                  child: Text(l10n.wellbeingAdd),
                ),
              ],
            ),
          ),
        for (final entry in visible)
          GlassActionableCard(
            dismissibleKey: ValueKey('wellbeing_diary_${entry.id}'),
            margin: const EdgeInsets.symmetric(
              vertical: DesignConstants.spacingXS,
            ),
            confirmDelete: () => _confirmAndDelete(entry),
            onDelete: () {},
            child: SummaryCard(
              margin: const EdgeInsets.symmetric(
                vertical: DesignConstants.spacingXS,
              ),
              padding: EdgeInsets.zero,
              child: _WellbeingRow(
                entry: entry,
                repository: widget.repository,
                showIcon: false,
                showChevron: false,
              ),
            ),
          ),
        if (widget.entries.length > 3)
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: DesignConstants.spacingXS,
                ),
              ),
              onPressed: () => setState(() => _expanded = !_expanded),
              child: Text(_expanded ? l10n.showLess : l10n.showMoreDetails),
            ),
          ),
        if (widget.entries.isNotEmpty) ...[
          const SizedBox(height: DesignConstants.spacingS),
          AppButton.secondary(
            label: l10n.wellbeingAdd,
            icon: LucideIcons.plus,
            size: AppButtonSize.medium,
            onPressed: () => _openNewEntry(context),
          ),
        ],
      ],
    );

    if (!widget.showSectionHeader) return card;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(
          title: l10n.wellbeingTitle,
          action: MorphSourceScope(
            builder: (context, setHidden) => Builder(
              builder: (sourceContext) {
                Widget button(VoidCallback? onPressed) => TextButton(
                  style: TextButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    minimumSize: const Size(0, 32),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: onPressed,
                  child: Text(l10n.wellbeingHistory),
                );
                return button(
                  () => _openHistory(
                    context,
                    sourceContext,
                    (_) => button(null),
                    setHidden,
                  ),
                );
              },
            ),
          ),
        ),
        card,
      ],
    );
  }
}

class _WellbeingRow extends StatelessWidget {
  const _WellbeingRow({
    required this.entry,
    this.repository,
    this.showIcon = true,
    this.showChevron = true,
  });
  final WellbeingEntry entry;
  final WellbeingRepository? repository;
  final bool showIcon;
  final bool showChevron;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final note = entry.note?.trim();
    final title = Text(
      wellbeingEntryLabel(l10n, entry),
      style:
          (showIcon ? theme.textTheme.titleSmall : theme.textTheme.titleMedium)
              ?.copyWith(
                fontWeight: showIcon ? FontWeight.w600 : FontWeight.w700,
              ),
    );
    final details = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _description(context, entry),
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        if (note != null && note.isNotEmpty)
          Text(
            note,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
      ],
    );
    Widget row(VoidCallback? onTap) => ListTile(
      contentPadding: showIcon
          ? EdgeInsets.zero
          : const EdgeInsetsDirectional.only(
              start: DesignConstants.cardPaddingInternal,
              end: DesignConstants.spacingS,
            ),
      minTileHeight: showIcon ? null : 64,
      minVerticalPadding: showIcon ? null : DesignConstants.spacingS,
      leading: showIcon
          ? Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: wellbeingKindColor(
                  theme,
                  entry.kind,
                ).withValues(alpha: 0.12),
              ),
              child: Icon(
                wellbeingKindIcon(entry.kind),
                size: 18,
                color: wellbeingKindColor(theme, entry.kind),
              ),
            )
          : null,
      title: showIcon
          ? title
          : Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [title, details],
            ),
      subtitle: showIcon ? details : null,
      trailing: showChevron
          ? Icon(
              LucideIcons.chevron_right,
              size: 18,
              color: theme.colorScheme.onSurfaceVariant,
            )
          : null,
      onTap: onTap,
    );
    return MorphSourceScope(
      builder: (context, setHidden) => Builder(
        builder: (sourceContext) => row(
          () => showWellbeingEntrySheet(
            context,
            selectedDate: entry.occurredAt.toLocal(),
            entry: entry,
            repository: repository,
            sourceContext: sourceContext,
            sourceBuilder: (_) => row(null),
            onSourceVisibilityChanged: setHidden,
          ),
        ),
      ),
    );
  }
}

class WellbeingHistoryScreen extends StatefulWidget {
  const WellbeingHistoryScreen({super.key, this.repository});
  final WellbeingRepository? repository;

  @override
  State<WellbeingHistoryScreen> createState() => _WellbeingHistoryScreenState();
}

class _WellbeingHistoryScreenState extends State<WellbeingHistoryScreen> {
  late final _stream = (widget.repository ?? WellbeingRepository()).watchAll();
  String? _kind;
  String? _symptom;
  static const _blocks = [
    TimeframeBlock.week,
    TimeframeBlock.month,
    TimeframeBlock.threeMonths,
    TimeframeBlock.sixMonths,
    TimeframeBlock.year,
    TimeframeBlock.maxBlock,
  ];
  TimeframeBlock _activeBlock = TimeframeBlock.week;
  DateTime _anchorDate = DateTime.now();
  bool _isRolling = true;

  void _shiftPeriod(int direction) {
    if (_activeBlock == TimeframeBlock.maxBlock) return;
    final sequence = CalendarPeriodSequence(
      block: _activeBlock,
      now: DateTime.now(),
    );
    final current = sequence.indexOf(
      CalendarPeriodSelection(anchor: _anchorDate, isRolling: _isRolling),
    );
    final next = (current + direction).clamp(
      0,
      CalendarPeriodSequence.currentIndex,
    );
    final selection = sequence.at(next);
    setState(() {
      _anchorDate = selection.anchor;
      _isRolling = selection.isRolling;
    });
  }

  Future<void> _pickPeriod() async {
    final entries = await _stream.first;
    if (!mounted) return;
    final now = DateTime.now();
    var earliest = entries.isEmpty ? now : entries.last.occurredAt.toLocal();
    if (!_isRolling && _anchorDate.isBefore(earliest)) earliest = _anchorDate;
    final selected = await adaptive_pickers.showAdaptiveTimeframePicker(
      context: context,
      activeBlock: _activeBlock,
      initialAnchor: _anchorDate,
      earliestAvailableDay: earliest.isAfter(now) ? now : earliest,
      initialIsRolling: _isRolling,
    );
    if (selected != null && mounted) {
      setState(() {
        _anchorDate = selected.anchorDate;
        _isRolling = selected.isRolling;
      });
    }
  }

  Widget _filterStrip(List<Widget> children) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) const SizedBox(width: DesignConstants.spacingS),
            children[i],
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    const kinds = [
      'complaint',
      'bowel',
      'hunger',
      'satiety',
      'energy',
      'sleep',
    ];
    final filterRowHeight = math.max(
      48.0,
      MediaQuery.textScalerOf(context).scale(20) + 24,
    );
    final appBar = GlobalAppBar(
      title: l10n.wellbeingHistory,
      bottomHeight: filterRowHeight * 2 + 8,
      bottom: Column(
        children: [
          SizedBox(
            height: filterRowHeight,
            child: Center(
              child: Semantics(
                label: l10n.wellbeingPeriod,
                child: TimeRangeFilter(
                  key: const Key('wellbeing_history_period_filter'),
                  ranges: [
                    l10n.filter7DaysShort,
                    l10n.filter1MonthShort,
                    l10n.filter3MonthsShort,
                    l10n.filter6MonthsShort,
                    l10n.filter1YearShort,
                    l10n.filterMax,
                  ],
                  selectedIndex: _blocks.indexOf(_activeBlock),
                  onSelected: (index) => setState(() {
                    _activeBlock = _blocks[index];
                    _isRolling = _activeBlock != TimeframeBlock.maxBlock;
                    _anchorDate = DateTime.now();
                  }),
                  onPrevious: _activeBlock == TimeframeBlock.maxBlock
                      ? null
                      : () => _shiftPeriod(-1),
                  onNext: _activeBlock == TimeframeBlock.maxBlock
                      ? null
                      : () => _shiftPeriod(1),
                  displayDate: _isRolling
                      ? TimeframeLabelFormatter.formatRolling(
                          _activeBlock,
                          l10n,
                        )
                      : TimeframeLabelFormatter.format(
                          _activeBlock,
                          _anchorDate,
                          l10n,
                        ),
                  onTapDateDisplay: _pickPeriod,
                  nextEnabled:
                      _activeBlock != TimeframeBlock.maxBlock &&
                      (_isRolling ||
                          _activeBlock
                                  .getBounds(_anchorDate, DateTime(2020))
                                  .start !=
                              _activeBlock
                                  .getBounds(DateTime.now(), DateTime(2020))
                                  .start),
                  showDateNavigation: _activeBlock != TimeframeBlock.maxBlock,
                ),
              ),
            ),
          ),
          SizedBox(
            height: filterRowHeight,
            child: Center(
              child: Semantics(
                label: l10n.wellbeingType,
                child: TimeRangeFilter(
                  key: const Key('wellbeing_history_kind_filter'),
                  ranges: [
                    l10n.wellbeingAll,
                    for (final kind in kinds) wellbeingKindLabel(l10n, kind),
                  ],
                  selectedIndex: _kind == null ? 0 : kinds.indexOf(_kind!) + 1,
                  showDateNavigation: false,
                  onSelected: (index) => setState(() {
                    _kind = index == 0 ? null : kinds[index - 1];
                    _symptom = null;
                  }),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
    final topInset =
        MediaQuery.paddingOf(context).top +
        appBar.preferredSize.height +
        DesignConstants.spacingM;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: appBar,
      body: StreamBuilder<List<WellbeingEntry>>(
        stream: _stream,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text(l10n.wellbeingSaveError));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final entries = snapshot.data!;
          final symptoms =
              entries
                  .where((e) => e.kind == 'complaint' && e.symptom != null)
                  .map((e) => e.symptom!)
                  .toSet()
                  .toList()
                ..sort();
          final selectedSymptom = symptoms.contains(_symptom) ? _symptom : null;
          return CalendarPeriodPageView(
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
            builder: (context, selection) => Builder(
              builder: (context) {
                PeriodPageReady.report(context);
                final range = _activeBlock == TimeframeBlock.maxBlock
                    ? null
                    : selection.isRolling
                    ? _activeBlock.getRollingBounds()
                    : _activeBlock.getBounds(selection.anchor, DateTime(2020));
                final rangeEndExclusive = range == null
                    ? null
                    : DateTime(
                        range.end.year,
                        range.end.month,
                        range.end.day + 1,
                      );
                final visible = entries.where((entry) {
                  final time = entry.occurredAt.toLocal();
                  return (range == null ||
                          (!time.isBefore(range.start) &&
                              time.isBefore(rangeEndExclusive!))) &&
                      (_kind == null || entry.kind == _kind) &&
                      (selectedSymptom == null ||
                          entry.symptom == selectedSymptom);
                }).toList();
                final locale = Localizations.localeOf(context).toString();
                final groups = <List<WellbeingEntry>>[];
                for (final entry in visible) {
                  if (groups.isEmpty ||
                      !DateUtils.isSameDay(
                        groups.last.first.occurredAt.toLocal(),
                        entry.occurredAt.toLocal(),
                      )) {
                    groups.add([entry]);
                  } else {
                    groups.last.add(entry);
                  }
                }

                return ListView(
                  controller: PeriodScrollController.maybeOf(context),
                  padding: EdgeInsets.fromLTRB(
                    DesignConstants.spacingL,
                    topInset,
                    DesignConstants.spacingL,
                    DesignConstants.spacingL,
                  ),
                  children: [
                    if (_kind == 'complaint' && symptoms.isNotEmpty) ...[
                      const SizedBox(height: DesignConstants.spacingM),
                      AppSectionHeader(title: l10n.wbComplaint),
                      _filterStrip([
                        ChoiceChip(
                          label: Text(l10n.wellbeingAll),
                          selected: selectedSymptom == null,
                          selectedColor: theme.colorScheme.primary,
                          labelStyle: TextStyle(
                            color: selectedSymptom == null
                                ? theme.colorScheme.onPrimary
                                : theme.colorScheme.onSurface,
                          ),
                          onSelected: (_) => setState(() => _symptom = null),
                        ),
                        for (final symptom in symptoms)
                          ChoiceChip(
                            label: Text(wellbeingSymptomLabel(l10n, symptom)),
                            selected: selectedSymptom == symptom,
                            selectedColor: theme.colorScheme.primary,
                            labelStyle: TextStyle(
                              color: selectedSymptom == symptom
                                  ? theme.colorScheme.onPrimary
                                  : theme.colorScheme.onSurface,
                            ),
                            onSelected: (_) =>
                                setState(() => _symptom = symptom),
                          ),
                      ]),
                    ],
                    if (groups.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 24),
                        child: Text(
                          l10n.wellbeingNoResults,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    for (final group in groups) ...[
                      const SizedBox(height: DesignConstants.spacingM),
                      AppSectionHeader(
                        title: DateFormat.yMMMMEEEEd(locale)
                            .format(group.first.occurredAt.toLocal()),
                        autoUpperCase: false,
                      ),
                      for (final entry in group)
                        SummaryCard(
                          margin: const EdgeInsets.symmetric(
                            vertical: DesignConstants.spacingXS,
                          ),
                          padding: EdgeInsets.zero,
                          child: _WellbeingRow(
                            entry: entry,
                            repository: widget.repository,
                            showIcon: false,
                          ),
                        ),
                    ],
                    const BottomContentSpacer(),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }
}
