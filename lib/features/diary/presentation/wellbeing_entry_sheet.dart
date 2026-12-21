import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../data/drift_database.dart';
import '../../../generated/app_localizations.dart';
import '../../../services/haptic_feedback_service.dart';
import '../../../util/design_constants.dart';
import '../../../widgets/common/app_button.dart';
import '../../../widgets/common/app_card_container.dart';
import '../../../widgets/common/app_card_grid.dart';
import '../../../widgets/common/app_section_header.dart';
import '../../../widgets/common/app_segmented_control.dart';
import '../../../widgets/common/app_settings_row.dart';
import '../../../widgets/common/global_app_bar.dart';
import '../../../widgets/common/card_morph_route.dart';
import '../../app/presentation/widgets/glass_bottom_menu.dart';
import '../data/wellbeing_repository.dart';
import 'wellbeing_labels.dart';

const _kinds = ['complaint', 'bowel', 'hunger', 'satiety', 'energy', 'sleep'];
const _symptoms = [
  'bloating',
  'abdominalPain',
  'discomfort',
  'nausea',
  'heartburn',
  'diarrhea',
  'constipation',
  'headache',
];

/// Opens the category picker for a new entry or the populated editor for an existing one.
Future<bool?> showWellbeingEntrySheet(
  BuildContext context, {
  required DateTime selectedDate,
  WellbeingEntry? entry,
  WellbeingRepository? repository,
  BuildContext? sourceContext,
  WidgetBuilder? sourceBuilder,
  void Function(bool)? onSourceVisibilityChanged,
}) async {
  final repo = repository ?? WellbeingRepository();
  _CategoryChoice? choice;
  if (entry == null) {
    choice = await showGlassBottomMenu<_CategoryChoice>(
      context: context,
      title: AppLocalizations.of(context)!.wbLogTitle,
      headerTrailing: IconButton(
        tooltip: AppLocalizations.of(context)!.cancel,
        onPressed: () => Navigator.of(context, rootNavigator: true).pop(),
        icon: const Icon(LucideIcons.x),
      ),
      contentBuilder: (sheetContext, close) =>
          _CategoryPicker(repository: repo),
    );
    if (choice == null || !context.mounted) return null;
  }
  Widget buildEditor(BuildContext context) => WellbeingEntryScreen(
    selectedDate: selectedDate,
    entry: entry,
    repository: repo,
    kind: entry?.kind ?? choice!.kind,
    initialSymptom: choice?.symptom,
  );
  final route = entry != null && sourceContext != null && sourceContext.mounted
      ? CardMorphRoute<bool>(
          sourceContext: sourceContext,
          sourceBuilder: sourceBuilder,
          onSourceVisibilityChanged: onSourceVisibilityChanged,
          builder: buildEditor,
        )
      : MaterialPageRoute<bool>(builder: buildEditor, fullscreenDialog: true);
  return Navigator.of(context, rootNavigator: true).push<bool>(route);
}

class _CategoryChoice {
  const _CategoryChoice(this.kind, [this.symptom]);
  final String kind;
  final String? symptom;
}

class _CategoryPicker extends StatelessWidget {
  const _CategoryPicker({required this.repository});
  final WellbeingRepository repository;
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    String subtitle(String kind) => switch (kind) {
      'complaint' => '${l.wbAbdominalPain} · ${l.wbNausea}',
      'bowel' => '${l.wbHard} · ${l.wbLiquid}',
      'hunger' => '${l.wbNoHunger} · ${l.wbHigh}',
      'satiety' || 'energy' => '${l.wbVeryLow} · ${l.wbVeryHigh}',
      _ => '${l.wbNotRested} · ${l.wbWellRested}',
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StreamBuilder<List<WellbeingEntry>>(
          stream: repository.watchAll(),
          builder: (context, snapshot) {
            final recent = <_CategoryChoice>[];
            final seen = <String>{};
            final history = [...?snapshot.data]
              ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
            for (final e in history) {
              final key = e.kind == 'complaint'
                  ? '${e.kind}:${e.symptom}'
                  : e.kind;
              if (e.kind == 'complaint' && e.symptom == null) continue;
              if (_kinds.contains(e.kind) && seen.add(key)) {
                recent.add(_CategoryChoice(e.kind, e.symptom));
              }
              if (recent.length == 3) break;
            }
            if (recent.isEmpty) return const SizedBox.shrink();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AppSectionHeader(title: l.wbRecent, isFirst: true),
                SizedBox(
                  height: 48,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      for (final item in recent)
                        Padding(
                          padding: const EdgeInsets.only(
                            right: DesignConstants.spacingS,
                          ),
                          child: ActionChip(
                            label: Text(
                              item.symptom == null
                                  ? wellbeingKindLabel(l, item.kind)
                                  : wellbeingSymptomLabel(l, item.symptom!),
                            ),
                            onPressed: () {
                              HapticFeedbackService.instance
                                  .selectionFeedback();
                              Navigator.pop(context, item);
                            },
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
        AppCardGrid(
          children: [
            for (final kind in _kinds)
              AppCardContainer(
                margin: EdgeInsets.zero,
                backgroundColor: theme.brightness == Brightness.dark
                    ? DesignConstants.summaryCardSecondaryDarkMode
                    : null,
                padding: const EdgeInsets.all(DesignConstants.spacingM),
                onTap: () {
                  HapticFeedbackService.instance.selectionFeedback();
                  Navigator.pop(context, _CategoryChoice(kind));
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      wellbeingKindIcon(kind),
                      size: 20,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(height: DesignConstants.spacingXS),
                    Text(
                      wellbeingKindLabel(l, kind),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      subtitle(kind),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SizedBox(height: DesignConstants.spacingM),
      ],
    );
  }
}

class WellbeingEntryScreen extends StatefulWidget {
  const WellbeingEntryScreen({
    super.key,
    required this.selectedDate,
    this.entry,
    this.repository,
    this.kind,
    this.initialSymptom,
  });
  final DateTime selectedDate;
  final WellbeingEntry? entry;
  final WellbeingRepository? repository;
  final String? kind;
  final String? initialSymptom;
  @override
  State<WellbeingEntryScreen> createState() => _WellbeingEntryScreenState();
}

enum _TimeMode { now, time, part, day }

class _WellbeingEntryScreenState extends State<WellbeingEntryScreen> {
  late final WellbeingRepository _repository;
  late final Stream<List<WellbeingEntry>> _entries;
  final _custom = TextEditingController();
  final _note = TextEditingController();
  final _duration = TextEditingController();
  late String _kind;
  String? _symptom;
  int? _severity, _value;
  String? _status, _dayPart, _endPrecision;
  late DateTime _occurredAt;
  DateTime? _endedAt;
  late String _precision;
  bool _now = false,
      _endNow = false,
      _urgency = false,
      _straining = false,
      _more = false,
      _addingCustom = false,
      _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _repository = widget.repository ?? WellbeingRepository();
    _entries = _repository.watchAll();
    final e = widget.entry;
    _kind = e?.kind ?? widget.kind ?? 'complaint';
    _symptom = e?.symptom ?? widget.initialSymptom;
    final isToday = DateUtils.isSameDay(widget.selectedDate, DateTime.now());
    _now = e == null && _kind != 'sleep' && isToday;
    _occurredAt =
        e?.occurredAt.toLocal() ??
        (_now ? DateTime.now() : widget.selectedDate);
    _precision = e?.timePrecision ?? (_now ? 'exact' : 'day');
    _dayPart = e?.dayPart;
    _severity = e?.severity;
    _value = e?.value;
    _status = e == null && _kind == 'complaint' ? 'active' : e?.status;
    _endedAt = e?.endedAt?.toLocal();
    _endPrecision = e?.endPrecision;
    _duration.text = e?.durationMinutes?.toString() ?? '';
    _urgency = e?.urgency ?? false;
    _straining = e?.straining ?? false;
    _note.text = e?.note ?? '';
    _custom.addListener(_customChanged);
  }

  void _customChanged() => setState(() {});
  @override
  void dispose() {
    _custom.removeListener(_customChanged);
    _custom.dispose();
    _note.dispose();
    _duration.dispose();
    super.dispose();
  }

  bool get _valid => _kind == 'complaint'
      ? _symptom != null && _symptom!.isNotEmpty
      : _kind == 'bowel' || _value != null;
  void _choose(VoidCallback action) {
    HapticFeedbackService.instance.selectionFeedback();
    setState(() {
      action();
      _error = null;
    });
  }

  Future<void> _delete() async {
    final l = AppLocalizations.of(context)!;
    final confirmed = await showDeleteConfirmation(context);
    if (confirmed != true || !mounted) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final e = widget.entry!;
      final ok = await _repository.deleteIfUnchanged(
        e.id,
        e.updatedAt,
        expectedStatus: e.status,
      );
      if (!mounted) return;
      if (ok) {
        Navigator.pop(context, true);
      } else {
        setState(() {
          _saving = false;
          _error = l.wbEditConflict;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = l.wbError;
        });
      }
    }
  }

  Future<void> _save() async {
    if (!_valid || _saving) return;
    final l = AppLocalizations.of(context)!;
    final now = DateTime.now();
    final effective = _now ? now : _occurredAt;
    final precision = _kind == 'sleep' ? 'day' : _precision;
    final start = precision == 'day' || precision == 'part'
        ? DateTime(effective.year, effective.month, effective.day)
        : effective;
    final end = _endNow ? now : _endedAt;
    final duration = int.tryParse(_duration.text);
    if (start.isAfter(now) || (end != null && end.isAfter(now))) {
      setState(() => _error = l.wbFutureDate);
      return;
    }
    if (_kind == 'complaint' &&
        _status == 'ended' &&
        end != null &&
        wellbeingEndDefinitelyBeforeStart(
          start: start,
          startPrecision: precision,
          startPart: _dayPart,
          end: end,
          endPrecision: _endNow ? 'exact' : _endPrecision,
        )) {
      setState(() => _error = l.wbInvalidEnd);
      return;
    }
    if (precision == 'part' && _dayPart == null ||
        (_duration.text.isNotEmpty && (duration == null || duration <= 0))) {
      setState(() => _error = l.wbRequired);
      return;
    }
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final data = WellbeingEntriesCompanion(
        id: widget.entry == null
            ? const Value.absent()
            : Value(widget.entry!.id),
        kind: Value(_kind),
        symptom: Value(_kind == 'complaint' ? _symptom : null),
        occurredAt: Value(start),
        timePrecision: Value(precision),
        dayPart: Value(precision == 'part' ? _dayPart : null),
        severity: Value(_kind == 'complaint' ? _severity : null),
        value: Value(_kind == 'complaint' ? null : _value),
        status: Value(_kind == 'complaint' ? _status : null),
        endedAt: Value(_kind == 'complaint' && _status == 'ended' ? end : null),
        endPrecision: Value(
          _kind == 'complaint' && _status == 'ended' && end != null
              ? (_endNow ? 'exact' : _endPrecision)
              : null,
        ),
        durationMinutes: Value(
          _kind == 'complaint' && _status != 'active' && end == null
              ? duration
              : null,
        ),
        note: Value(_note.text.trim().isEmpty ? null : _note.text.trim()),
        urgency: Value(_kind == 'bowel' && _urgency ? true : null),
        straining: Value(_kind == 'bowel' && _straining ? true : null),
      );
      final ok = widget.entry == null
          ? await _repository.save(data)
          : await _repository.updateIfUnchanged(
              data,
              widget.entry!.updatedAt,
              expectedStatus: widget.entry!.status,
            );
      if (!ok) {
        final entries = _kind == 'sleep'
            ? await _repository.watchDay(start).first
            : <WellbeingEntry>[];
        final duplicate = entries.any(
          (e) => e.kind == 'sleep' && e.id != widget.entry?.id,
        );
        if (mounted) {
          setState(() {
            _saving = false;
            _error = duplicate ? l.wbSleepAlreadyExists : l.wbEditConflict;
          });
        }
        return;
      }
      HapticFeedbackService.instance.confirmationFeedback();
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _error = l.wbError;
        });
      }
    }
  }

  String _timeLabel(AppLocalizations l, {bool end = false}) {
    if (end ? _endNow : _now) return l.wbNow;
    final time = end ? _endedAt : _occurredAt;
    if (time == null) {
      return _duration.text.isEmpty ? l.wbUnknown : '${_duration.text} min';
    }
    final precision = end ? _endPrecision : _precision;
    final locale = Localizations.localeOf(context).toString();
    final now = DateTime.now();
    final yesterday = DateTime(now.year, now.month, now.day - 1);
    final date = DateUtils.isSameDay(time, now)
        ? l.today
        : DateUtils.isSameDay(time, yesterday)
        ? l.yesterday
        : time.year == now.year
        ? DateFormat.MMMd(locale).format(time)
        : DateFormat.yMMMd(locale).format(time);
    if (precision == 'day' || _kind == 'sleep') return date;
    if (precision == 'part') {
      return '$date · ${wellbeingPartLabel(l, end ? wellbeingPartForTime(time) : (_dayPart ?? ''))}';
    }
    return '$date · ${precision == 'approx' ? '${l.wbApproximateShort} ' : ''}${DateFormat.Hm(locale).format(time)}';
  }

  Future<void> _pickTime({bool end = false}) async {
    final l = AppLocalizations.of(context)!;
    final result = await showGlassBottomMenu<_TimeSelection>(
      context: context,
      title: end ? l.wbEnd : l.wbTime,
      contentBuilder: (sheetContext, close) => _TimePicker(
        initial: end
            ? (_endedAt ?? DateTime.now())
            : (_now ? DateTime.now() : _occurredAt),
        precision: end ? (_endPrecision ?? 'exact') : _precision,
        now: end ? _endNow : _now,
        dayPart: end && _endedAt != null
            ? wellbeingPartForTime(_endedAt!)
            : _dayPart,
        dateOnly: _kind == 'sleep',
        end: end,
        duration: end ? _duration.text : '',
      ),
    );
    if (result == null || !mounted) return;
    _choose(() {
      if (end) {
        _endedAt = result.duration.isNotEmpty ? null : result.date;
        _endNow = result.now && result.duration.isEmpty;
        _endPrecision = result.precision;
        _duration.text = result.duration;
      } else {
        _occurredAt = result.date;
        _now = result.now;
        _precision = result.precision;
        _dayPart = result.dayPart;
      }
    });
  }

  Widget _section(String title, Widget child) => Padding(
    padding: const EdgeInsets.only(bottom: DesignConstants.spacingXL),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(
          title: title,
          padding: const EdgeInsets.only(left: 4, bottom: 8),
        ),
        child,
      ],
    ),
  );

  Widget _chip(String label, bool selected, VoidCallback onTap) {
    final theme = Theme.of(context);
    final accent = theme.colorScheme.primary;
    return ChoiceChip(
      label: Text(label),
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      visualDensity: VisualDensity.compact,
      selected: selected,
      showCheckmark: false,
      backgroundColor: theme.brightness == Brightness.dark
          ? DesignConstants.summaryCardDarkMode
          : Colors.white,
      selectedColor: accent.withValues(alpha: .16),
      side: selected ? BorderSide(color: accent) : BorderSide.none,
      onSelected: (_) => _choose(onTap),
    );
  }

  Widget _segments(
    List<String> labels,
    int selected,
    ValueChanged<int> onSelect, {
    List<Color>? colors,
  }) => AppSegmentedControl<int>(
    height: 44,
    children: {for (var i = 0; i < labels.length; i++) i: labels[i]},
    groupValue: selected,
    selectedColor: colors != null && selected > 0 ? colors[selected] : null,
    onValueChanged: (value) => setState(() {
      onSelect(value);
      _error = null;
    }),
  );

  Widget _symptomSection(AppLocalizations l) => _section(
    l.wbSymptom,
    StreamBuilder<List<WellbeingEntry>>(
      stream: _entries,
      builder: (context, snapshot) {
        final recent = <String>[];
        final history = [...?snapshot.data]
          ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
        for (final e in history) {
          if (e.kind == 'complaint' &&
              e.symptom != null &&
              !recent.contains(e.symptom)) {
            recent.add(e.symptom!);
          }
          if (recent.length == 3) break;
        }
        final all = <String>{...recent, ..._symptoms, ?_symptom}.toList();
        final visible = _more ? all : all.take(6).toList();
        if (!_more && _symptom != null && !visible.contains(_symptom)) {
          if (visible.length == 6) visible.removeLast();
          visible.add(_symptom!);
        }

        void createSymptom() {
          final value = _custom.text.trim();
          if (value.isEmpty) return;
          final existing = all.where(
            (s) =>
                wellbeingSymptomLabel(l, s).toLowerCase() ==
                value.toLowerCase(),
          );
          _choose(() {
            _symptom = existing.isEmpty ? value : existing.first;
            _addingCustom = false;
            _custom.clear();
          });
          FocusScope.of(context).unfocus();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final s in visible)
                  _chip(
                    wellbeingSymptomLabel(l, s),
                    _symptom == s,
                    () => _symptom = s,
                  ),
                ActionChip(
                  avatar: Icon(
                    LucideIcons.plus,
                    size: 16,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  label: Text(l.wbCustom),
                  backgroundColor: Colors.transparent,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  visualDensity: VisualDensity.compact,
                  side: BorderSide(
                    color: Theme.of(context).colorScheme.onSurfaceVariant
                        .withValues(alpha: .45),
                  ),
                  onPressed: () =>
                      _choose(() => _addingCustom = !_addingCustom),
                ),
              ],
            ),
            if (_addingCustom) ...[
              const SizedBox(height: DesignConstants.spacingS),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _custom,
                      autofocus: true,
                      textCapitalization: TextCapitalization.sentences,
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => createSymptom(),
                      decoration: InputDecoration(
                        hintText: l.wbCustom,
                        filled: true,
                        isDense: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: DesignConstants.spacingS),
                  TextButton(
                    onPressed: _custom.text.trim().isEmpty
                        ? null
                        : createSymptom,
                    child: Text(l.wbApply),
                  ),
                ],
              ),
            ],
            if (all.length > 6)
              TextButton.icon(
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 40),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  foregroundColor: Theme.of(context)
                      .colorScheme
                      .onSurfaceVariant,
                ),
                onPressed: () => setState(() => _more = !_more),
                label: Text(_more ? l.showLess : l.wbMore),
                icon: Icon(
                  _more ? LucideIcons.chevron_up : LucideIcons.chevron_down,
                  size: 16,
                ),
                iconAlignment: IconAlignment.end,
              ),
          ],
        );
      },
    ),
  );

  Widget _timeRow(AppLocalizations l, {bool end = false}) => Padding(
    padding: const EdgeInsets.only(left: 4),
    child: AppSettingsRow(
      key: Key(end ? 'wellbeing_end_time_value' : 'wellbeing_start_time_value'),
      title: end
          ? l.wbEnd
          : _kind == 'complaint'
          ? l.wbStart
          : _kind == 'sleep'
          ? l.wbWhenSleep
          : l.wbTime,
      padding: const EdgeInsets.symmetric(vertical: 10),
      onTap: () => _pickTime(end: end),
      trailing: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * .53,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Flexible(
              child: Text(
                _timeLabel(l, end: end),
                maxLines: 2,
                textAlign: TextAlign.end,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: Theme.of(context).colorScheme.onSurface),
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              LucideIcons.chevron_right,
              size: 18,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ],
        ),
      ),
    ),
  );

  Widget _timeBlock(AppLocalizations l) {
    final content = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_kind == 'complaint') ...[
          _segments(
            [l.wbOngoing, l.wbEnded],
            _status == 'active'
                ? 0
                : _status == 'ended'
                ? 1
                : -1,
            (i) {
              _status = i == 0 ? 'active' : 'ended';
              if (i == 1 && _endedAt == null && _duration.text.isEmpty) {
                _endNow = true;
                _endPrecision = 'exact';
              }
            },
          ),
          const SizedBox(height: 8),
        ],
        _timeRow(l),
        AnimatedSize(
          duration: MediaQuery.disableAnimationsOf(context)
              ? Duration.zero
              : const Duration(milliseconds: 180),
          child: _kind == 'complaint' && _status == 'ended'
              ? Column(
                  children: [
                    Divider(
                      height: 1,
                      color: Theme.of(context).colorScheme.onSurface
                          .withValues(alpha: .08),
                    ),
                    _timeRow(l, end: true),
                  ],
                )
              : const SizedBox.shrink(),
        ),
      ],
    );
    return _section(_kind == 'complaint' ? l.wbStatus : l.wbTime, content);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final labels = [
      for (var i = 1; i <= 5; i++) wellbeingValueLabel(l, _kind, i),
    ];
    final topInset = MediaQuery.paddingOf(context).top + kToolbarHeight;
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlobalAppBar(
        leading: IconButton(
          tooltip: l.cancel,
          icon: const Icon(LucideIcons.x),
          onPressed: () => Navigator.pop(context),
        ),
        title: widget.entry == null ? wellbeingKindLabel(l, _kind) : l.wbEdit,
        actions: [
          if (widget.entry != null)
            IconButton(
              tooltip: l.delete,
              onPressed: _saving ? null : _delete,
              icon: const Icon(
                LucideIcons.trash,
                color: DesignConstants.brandRedColor,
              ),
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: EdgeInsets.fromLTRB(16, topInset + 12, 16, 12),
                children: [
                  if (_kind == 'complaint') ...[
                    _symptomSection(l),
                    _section(
                      l.wbStrength,
                      _segments(
                        [l.wbNone, l.wbMild, l.wbModerate, l.wbSevere],
                        _severity ?? 0,
                        (i) => _severity = i == 0 ? null : i,
                        colors: [
                          for (var i = 0; i <= 3; i++)
                            wellbeingSeverityColor(i),
                        ],
                      ),
                    ),
                  ] else if (_kind == 'bowel') ...[
                    _section(
                      l.wbConsistency,
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          for (var i = 1; i <= 4; i++)
                            _chip(
                              wellbeingValueLabel(l, 'bowel', i),
                              _value == i,
                              () => _value = _value == i ? null : i,
                            ),
                        ],
                      ),
                    ),
                    _section(
                      l.wbAssociatedFeatures,
                      Wrap(
                        spacing: 8,
                        children: [
                          _chip(
                            l.wbUrgent,
                            _urgency,
                            () => _urgency = !_urgency,
                          ),
                          _chip(
                            l.wbStraining,
                            _straining,
                            () => _straining = !_straining,
                          ),
                        ],
                      ),
                    ),
                  ] else ...[
                    _section(
                      l.wbRating,
                      Column(
                        children: [
                          Text(
                            _value == null
                                ? l.wbSelectRating
                                : labels[_value! - 1],
                            style: theme.textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          _InteractiveCircleScale(
                            key: const Key('wellbeing_dot_slider'),
                            value: _value,
                            labels: labels,
                            activeColor: wellbeingKindColor(theme, _kind),
                            unspecifiedLabel: l.wbSelectRating,
                            semanticLabel: wellbeingKindLabel(l, _kind),
                            onChanged: (v) => setState(() => _value = v),
                          ),
                        ],
                      ),
                    ),
                  ],
                  _timeBlock(l),
                  _section(
                    l.wbNote,
                    TextField(
                      controller: _note,
                      minLines: 1,
                      maxLines: 5,
                      textCapitalization: TextCapitalization.sentences,
                      decoration: InputDecoration(
                        hintText: l.wbAddNote,
                        filled: true,
                        isDense: true,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              decoration: BoxDecoration(
                color: theme.scaffoldBackgroundColor,
                border: Border(
                  top: BorderSide(
                    color: theme.colorScheme.onSurface.withValues(alpha: .08),
                  ),
                ),
              ),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(
                        _error!,
                        style: TextStyle(color: theme.colorScheme.error),
                      ),
                    ),
                  SizedBox(
                    height: 50,
                    child: AppButton.primary(
                      onPressed: _valid && !_saving ? _save : null,
                      label: l.wbSave,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TimeSelection {
  const _TimeSelection(
    this.date,
    this.precision,
    this.now,
    this.dayPart,
    this.duration,
  );
  final DateTime date;
  final String precision;
  final bool now;
  final String? dayPart;
  final String duration;
}

class _TimePicker extends StatefulWidget {
  const _TimePicker({
    required this.initial,
    required this.precision,
    required this.now,
    required this.dayPart,
    required this.dateOnly,
    required this.end,
    required this.duration,
  });
  final DateTime initial;
  final String precision;
  final bool now, dateOnly, end;
  final String? dayPart;
  final String duration;
  @override
  State<_TimePicker> createState() => _TimePickerState();
}

class _TimePickerState extends State<_TimePicker> {
  late DateTime date;
  late _TimeMode mode;
  late bool approximate;
  late String part;
  late TextEditingController duration;
  @override
  void initState() {
    super.initState();
    date = widget.initial.isAfter(DateTime.now())
        ? DateTime.now()
        : widget.initial;
    mode = widget.dateOnly
        ? _TimeMode.day
        : widget.now
        ? _TimeMode.now
        : widget.precision == 'day'
        ? _TimeMode.day
        : widget.precision == 'part'
        ? _TimeMode.part
        : _TimeMode.time;
    approximate = widget.precision == 'approx';
    part = widget.dayPart ?? 'morning';
    duration = TextEditingController(text: widget.duration);
  }

  @override
  void dispose() {
    duration.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: DesignConstants.spacingM),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (!widget.dateOnly)
            AppSegmentedControl<_TimeMode>(
              key: const Key('wellbeing_time_picker_modes'),
              height: 44,
              children: {
                _TimeMode.now: l.wbNow,
                _TimeMode.time: l.wbTime,
                _TimeMode.part: l.wbPartShort,
                _TimeMode.day: l.wbWholeDay,
              },
              groupValue: mode,
              onValueChanged: (value) => setState(() {
                mode = value;
                duration.clear();
              }),
            ),
          if (mode == _TimeMode.time ||
              mode == _TimeMode.day ||
              mode == _TimeMode.part) ...[
            const SizedBox(height: 8),
            SizedBox(
              height: 180,
              child: CupertinoTheme(
                data: CupertinoThemeData(brightness: theme.brightness),
                child: CupertinoDatePicker(
                  key: ValueKey(mode == _TimeMode.time),
                  initialDateTime: date,
                  maximumDate: DateTime.now(),
                  mode: mode == _TimeMode.time
                      ? CupertinoDatePickerMode.dateAndTime
                      : CupertinoDatePickerMode.date,
                  use24hFormat:
                      MediaQuery.alwaysUse24HourFormatOf(context) ||
                      [
                        'de',
                        'es',
                        'nl',
                        'sv',
                      ].contains(Localizations.localeOf(context).languageCode),
                  onDateTimeChanged: (v) => date = v,
                ),
              ),
            ),
          ],
          if (mode == _TimeMode.time)
            AppSettingsRow.switchTile(
              padding: EdgeInsets.zero,
              title: l.wbApproximate,
              value: approximate,
              onChanged: (v) {
                HapticFeedbackService.instance.selectionFeedback();
                setState(() => approximate = v);
              },
            ),
          if (mode == _TimeMode.part)
            Wrap(
              spacing: 8,
              children: [
                for (final p in [
                  'morning',
                  'noon',
                  'afternoon',
                  'evening',
                  'night',
                ])
                  ChoiceChip(
                    label: Text(wellbeingPartLabel(l, p)),
                    selected: part == p,
                    onSelected: (_) {
                      HapticFeedbackService.instance.selectionFeedback();
                      setState(() => part = p);
                    },
                  ),
              ],
            ),
          if (widget.end)
            TextField(
              controller: duration,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: l.wbDuration),
              onChanged: (_) => setState(() {}),
            ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: AppButton.primary(
              label: l.wbApply,
              onPressed: () {
                final precision = switch (mode) {
                  _TimeMode.now => 'exact',
                  _TimeMode.time => approximate ? 'approx' : 'exact',
                  _TimeMode.part => 'part',
                  _TimeMode.day => 'day',
                };
                final selectedDate = widget.end && mode == _TimeMode.part
                    ? DateTime(
                        date.year,
                        date.month,
                        date.day,
                        wellbeingPartHour(part),
                      )
                    : date;
                Navigator.pop(
                  context,
                  _TimeSelection(
                    selectedDate,
                    precision,
                    mode == _TimeMode.now,
                    mode == _TimeMode.part ? part : null,
                    duration.text.trim(),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// A five-point rating that supports direct selection and dragging.
class _InteractiveCircleScale extends StatelessWidget {
  const _InteractiveCircleScale({
    super.key,
    required this.value,
    required this.labels,
    required this.activeColor,
    required this.unspecifiedLabel,
    required this.semanticLabel,
    required this.onChanged,
  });

  final int? value;
  final List<String> labels;
  final Color activeColor;
  final String unspecifiedLabel;
  final String semanticLabel;
  final ValueChanged<int> onChanged;

  void _handleHorizontalPosition(double dx, double width) {
    if (width <= 0) return;
    final count = labels.length;
    final slotWidth = width / count;
    final next = ((dx / slotWidth).floor() + 1).clamp(1, count);
    if (next != value) {
      HapticFeedbackService.instance.selectionFeedback();
      onChanged(next);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final animDuration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 180);
    final count = labels.length;
    final nextValue = value == null ? 1 : math.min(count, value! + 1);
    final previousValue = value == null ? count : math.max(1, value! - 1);
    final selectedText = value == null
        ? unspecifiedLabel
        : '${labels[value! - 1]}, $value / $count';

    return Semantics(
      slider: true,
      label: semanticLabel,
      value: selectedText,
      increasedValue: labels[nextValue - 1],
      decreasedValue: labels[previousValue - 1],
      onIncrease: value == null || value! < count
          ? () {
              HapticFeedbackService.instance.selectionFeedback();
              onChanged(nextValue);
            }
          : null,
      onDecrease: value == null || value! > 1
          ? () {
              HapticFeedbackService.instance.selectionFeedback();
              onChanged(previousValue);
            }
          : null,
      child: ExcludeSemantics(
        child: Column(
          children: [
            Builder(
              builder: (gestureContext) {
                void handleDx(double dx) {
                  final box = gestureContext.findRenderObject() as RenderBox?;
                  if (box != null && box.hasSize) {
                    _handleHorizontalPosition(dx, box.size.width);
                  }
                }

                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTapDown: (d) => handleDx(d.localPosition.dx),
                  onHorizontalDragStart: (d) => handleDx(d.localPosition.dx),
                  onHorizontalDragUpdate: (d) => handleDx(d.localPosition.dx),
                  child: SizedBox(
                    height: 64,
                    width: double.infinity,
                    child: Row(
                      children: [
                        for (var i = 1; i <= count; i++)
                          Expanded(
                            child: Center(
                              child: AnimatedContainer(
                                duration: animDuration,
                                curve: Curves.easeOutCubic,
                                width: i == value ? 46 : 36,
                                height: i == value ? 46 : 36,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: i == value
                                      ? activeColor
                                      : activeColor.withValues(alpha: 0.08),
                                  border: Border.all(
                                    color: i == value
                                        ? activeColor
                                        : activeColor.withValues(alpha: 0.48),
                                    width: i == value ? 2 : 1.2,
                                  ),
                                  boxShadow: i == value
                                      ? [
                                          BoxShadow(
                                            blurRadius: 14,
                                            color: activeColor.withValues(
                                              alpha: 0.22,
                                            ),
                                          ),
                                        ]
                                      : null,
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(7),
                                  child: FittedBox(
                                    fit: BoxFit.scaleDown,
                                    child: Text(
                                      '$i',
                                      style: theme.textTheme.labelMedium?.copyWith(
                                        fontWeight: FontWeight.w700,
                                        color: i == value
                                            ? (ThemeData.estimateBrightnessForColor(
                                                        activeColor,
                                                      ) ==
                                                      Brightness.dark
                                                  ? Colors.white
                                                  : Colors.black)
                                            : cs.onSurface,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: DesignConstants.spacingS),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    labels.first,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: value == 1 ? cs.onSurface : cs.onSurfaceVariant,
                      fontWeight: value == 1
                          ? FontWeight.w700
                          : FontWeight.normal,
                    ),
                  ),
                ),
                const SizedBox(width: DesignConstants.spacingM),
                Flexible(
                  child: Text(
                    labels.last,
                    textAlign: TextAlign.end,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: value == count
                          ? cs.onSurface
                          : cs.onSurfaceVariant,
                      fontWeight: value == count
                          ? FontWeight.w700
                          : FontWeight.normal,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
