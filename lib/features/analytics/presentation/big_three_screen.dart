import 'dart:math' as math;

import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../core/infrastructure/share_service.dart';
import '../../../generated/app_localizations.dart';
import '../../../services/unit_service.dart';
import '../../../widgets/common/card_morph_route.dart';
import '../../../util/design_constants.dart';
import '../../../util/timeframe_label_formatter.dart';
import '../../../widgets/common/common.dart';
import '../../../widgets/common/algorithm_info_sheet.dart';
import '../../../widgets/common/app_card_grid.dart';
import '../../../widgets/common/period_page_view.dart';
import '../../statistics/domain/calendar_period_sequence.dart';
import '../../statistics/domain/timeframe_block.dart';
import '../../profile/presentation/widgets/measurement_chart_widget.dart';
import '../../exercise_catalog/presentation/exercise_detail_screen.dart';
import '../domain/models/chart_data_point.dart';
import '../../../widgets/common/global_app_bar.dart';
import '../../../widgets/common/summary_card.dart';
import '../../exercise_catalog/domain/models/exercise.dart';
import '../../exercise_catalog/presentation/exercise_catalog_screen.dart';
import '../../profile/presentation/measurements_screen.dart';
import '../../statistics/data/big_three_repository.dart';
import '../../statistics/domain/big_three.dart';
import 'widgets/analytics_card_base.dart';

part 'widgets/big_three_share.dart';

extension _Presentation on BigThreeData {
  String name(BuildContext context, int index) {
    final l = AppLocalizations.of(context)!;
    final text = exercises[index]?.getLocalizedName(context);
    if (text != null && text.isNotEmpty) return text;
    return ids[index] == bigThreeIds[index]
        ? [l.bigThreeSquat, l.bigThreeBench, l.bigThreeDeadlift][index]
        : '—';
  }

  String weight(BuildContext context, double? kg) {
    if (kg == null) return '—';
    final units = context.read<UnitService>();
    final number = NumberFormat(
      '0.#',
      Localizations.localeOf(context).toString(),
    );
    return '${number.format(units.convertDisplayValue(kg, UnitDimension.weight))} ${units.suffixFor(UnitDimension.weight)}';
  }
}

String _score(BuildContext context, double? score) => score == null
    ? '—'
    : NumberFormat(
        '0.0',
        Localizations.localeOf(context).toString(),
      ).format(score);
String _date(BuildContext context, DateTime date) =>
    MaterialLocalizations.of(context).formatCompactDate(date);

class BigThreeCard extends StatefulWidget {
  final int refreshToken;
  const BigThreeCard({super.key, required this.refreshToken});
  @override
  State<BigThreeCard> createState() => _BigThreeCardState();
}

class _BigThreeCardState extends State<BigThreeCard> {
  final repository = BigThreeRepository();
  late Future<BigThreeData> future = repository.load();
  void reload() {
    setState(() {
      future = repository.load();
    });
  }

  @override
  void didUpdateWidget(BigThreeCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.refreshToken != widget.refreshToken) {
      future = repository.load();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return FutureBuilder<BigThreeData>(
      future: future,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return SummaryCard(
            child: TextButton(
              onPressed: reload,
              child: Text('${l.statisticsStrengthTitle} · ${l.retry}'),
            ),
          );
        }
        final data = snapshot.data;
        if (data == null) {
          return const SummaryCard(child: LinearProgressIndicator());
        }
        return MorphSourceScope(
          builder: (context, hide) => Builder(
            builder: (source) => _Preview(
              data,
              onTap: () async {
                await Navigator.of(context).push(
                  CardMorphRoute(
                    sourceContext: source,
                    sourceBuilder: (_) => _Preview(data),
                    onSourceVisibilityChanged: hide,
                    builder: (_) =>
                        BigThreeScreen(initial: data, repository: repository),
                  ),
                );
                if (mounted) reload();
              },
            ),
          ),
        );
      },
    );
  }
}

enum _Action { edit, reset }

List<ChartDataPoint> _points(BigThreeData data, int series) {
  final result = <ChartDataPoint>[];
  for (final p in data.history) {
    final value = switch (series) {
      -1 => p.score,
      -2 => p.total,
      _ => p.dailyKg[series],
    };
    if (value != null) result.add(ChartDataPoint(date: p.date, value: value));
  }
  return result;
}

class _Preview extends StatelessWidget {
  const _Preview(this.data, {this.onTap});
  final BigThreeData data;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    context.watch<UnitService>();
    final l = AppLocalizations.of(context)!;
    final range = TimeframeBlock.threeMonths.getRollingBounds();
    final period = data.period(range.start, range.end);
    final points = _points(period, -1);
    return SummaryCard(
      margin: EdgeInsets.zero,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnalyticsCardBase.buildHeaderWithChevron(
            context,
            label: l.statisticsStrengthTitle,
            chipText: l.filter90DaysShort,
          ),
          const SizedBox(height: 12),
          AppCardGrid(
            children: [
              ValueSummaryCard(
                label: data.label,
                value: _score(context, period.latest.score),
                useSecondarySurface: true,
              ),
              ValueSummaryCard(
                label: l.shareTotal,
                value: data.weight(context, period.latest.total),
                useSecondarySurface: true,
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (points.isEmpty)
            Text(
              l.bigThreeMissing,
              style: Theme.of(context).textTheme.bodySmall,
            )
          else
            MeasurementChartWidget.fromData(
              dataPoints: points,
              unit: 'DOTS',
              axisMode: MeasurementChartAxisMode.day,
              domainDateRange: range,
              trendOnly: true,
              showAxes: false,
              height: 52,
              smoothWeightTrend: false,
            ),
        ],
      ),
    );
  }
}

class BigThreeScreen extends StatefulWidget {
  const BigThreeScreen({
    super.key,
    required this.initial,
    required this.repository,
  });
  final BigThreeData initial;
  final BigThreeRepository repository;
  @override
  State<BigThreeScreen> createState() => _BigThreeScreenState();
}

class _BigThreeScreenState extends State<BigThreeScreen> {
  late BigThreeData data = widget.initial;
  BigThreeRepository get repo => widget.repository;
  bool editing = false;
  static const blocks = [
    TimeframeBlock.week,
    TimeframeBlock.month,
    TimeframeBlock.threeMonths,
    TimeframeBlock.year,
    TimeframeBlock.maxBlock,
  ];
  TimeframeBlock block = TimeframeBlock.threeMonths;
  CalendarPeriodSelection selection = CalendarPeriodSelection(
    anchor: DateTime.now(),
    isRolling: true,
  );
  int series = -1;
  int revision = 0;

  Future<void> refresh([Future<void>? change]) async {
    final token = ++revision;
    try {
      await change;
      final next = await repo.load();
      if (mounted && token == revision) setState(() => data = next);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.error)),
        );
      }
    }
  }

  Future<void> choose(int i) async {
    final l = AppLocalizations.of(context)!;
    final e = await Navigator.of(context).push<Exercise>(
      MaterialPageRoute(
        builder: (_) => const ExerciseCatalogScreen(isSelectionMode: true),
      ),
    );
    if (!mounted || e == null) return;
    final id = e.replacesExerciseId ?? e.uuid;
    if (id == null ||
        !BigThreeRepository.supported(e) ||
        data.ids.indexed.any((entry) => entry.$1 != i && entry.$2 == id)) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l.bigThreeInvalid)));
      return;
    }
    await refresh(repo.saveIds([...data.ids]..[i] = id));
  }

  DateTime get earliest => data.history.firstOrNull?.date ?? DateTime.now();
  DateTimeRange bounds(CalendarPeriodSelection s) => s.isRolling
      ? block.getRollingBounds()
      : block.getBounds(s.anchor, earliest);
  String periodLabel(CalendarPeriodSelection s, AppLocalizations l) =>
      s.isRolling
      ? TimeframeLabelFormatter.formatRolling(block, l)
      : TimeframeLabelFormatter.format(block, s.anchor, l);
  void select(CalendarPeriodSelection s) => setState(() => selection = s);
  Future<void> pick() async {
    final choice = await showAdaptiveTimeframePicker(
      context: context,
      activeBlock: block,
      initialAnchor: selection.anchor,
      earliestAvailableDay: earliest,
      initialIsRolling: selection.isRolling,
    );
    if (mounted && choice != null) {
      select(
        CalendarPeriodSelection(
          anchor: choice.anchorDate,
          isRolling: choice.isRolling,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    context.watch<UnitService>();
    final l = AppLocalizations.of(context)!;
    final sequence = CalendarPeriodSequence(block: block, now: DateTime.now());
    final index = sequence.indexOf(selection);
    final range = bounds(selection);
    final current = data.period(range.start, range.end);
    final info = AlgorithmInfoButton(
      title: '${l.statisticsStrengthTitle} · DOTS',
      explanation: l.bigThreeInfo,
      keyPoints: [l.bigThreeMissing, l.bigThreeCustom],
      technicalTitle: 'DOTS · Brzycki',
      technicalExplanation:
          'e1RM = kg × 36 / (37 − reps)\n\nDOTS = 500 × ${l.shareTotal} / P(x)\nx = ${l.measurementWeight} (kg)\n\n'
          '${l.genderMale} · 40–210 kg\nP(x) = −307.75076 + 24.0900756x − 0.1918759221x² + 0.0007391293x³ − 0.000001093x⁴\n\n'
          '${l.genderFemale} · 40–150 kg\nP(x) = −57.96288 + 13.6175032x − 0.1126655495x² + 0.0005158568x³ − 0.0000010706x⁴',
      citationUrl: 'https://www.usapowerlifting.com/pro',
    );
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlobalAppBar(
        title: l.statisticsStrengthTitle,
        actions: [
          info,
          IconButton(
            tooltip: l.share,
            icon: const Icon(LucideIcons.share),
            onPressed: current.latest.score == null
                ? null
                : () => showModalBottomSheet<void>(
                    context: context,
                    isScrollControlled: true,
                    useSafeArea: true,
                    showDragHandle: true,
                    builder: (_) => _SharePreview(current),
                  ),
          ),
        ],
        bottom: TimeRangeFilter(
          ranges: [
            l.filter7DaysShort,
            l.filter1MonthShort,
            l.filter3MonthsShort,
            l.filter1YearShort,
            l.filterMax,
          ],
          selectedIndex: blocks.indexOf(block),
          onSelected: (i) {
            setState(() {
              block = blocks[i];
              selection = CalendarPeriodSelection(
                anchor: DateTime.now(),
                isRolling: block != TimeframeBlock.maxBlock,
              );
            });
          },
          onPrevious: () => select(sequence.at(index - 1)),
          onNext: () => select(sequence.at(index + 1)),
          nextEnabled: index < CalendarPeriodSequence.currentIndex,
          showDateNavigation: block != TimeframeBlock.maxBlock,
          displayDate: periodLabel(selection, l),
          onTapDateDisplay: pick,
        ),
      ),
      body: CalendarPeriodPageView(
        block: block,
        selection: selection,
        onChanged: select,
        builder: (context, s) {
          final window = bounds(s);
          return page(s, window, data.period(window.start, window.end), info);
        },
      ),
    );
  }

  static const inset = EdgeInsets.symmetric(
    horizontal: DesignConstants.screenPaddingHorizontal,
  );

  Widget page(
    CalendarPeriodSelection s,
    DateTimeRange range,
    BigThreeData period,
    AlgorithmInfoButton info,
  ) {
    final l = AppLocalizations.of(context)!;
    final units = context.read<UnitService>();
    final point = period.latest;
    final scores = period.scored;
    final best = scores.isEmpty
        ? null
        : scores.reduce((a, b) => a.score! >= b.score! ? a : b);
    final firstTotal = period.history.where((p) => p.total != null).firstOrNull;
    final totalChange = firstTotal == null
        ? null
        : point.total! - firstTotal.total!;
    final pct = scores.length < 2
        ? null
        : 100 * (point.score! / scores.first.score! - 1);
    final points = _points(period, series);
    final diff = points.length < 2
        ? null
        : points.last.value - points.first.value;
    final dots = series == -1;
    String signed(double n, String value) => n > 0 ? '+$value' : value;
    final change = diff == null
        ? null
        : signed(
            diff,
            dots ? _score(context, diff) : data.weight(context, diff),
          );
    final names = {
      -1: 'DOTS',
      -2: l.shareTotal,
      for (int i = 0; i < 3; i++) i: data.name(context, i),
    };
    return ListView(
      padding: EdgeInsets.only(
        top:
            MediaQuery.paddingOf(context).top +
            kToolbarHeight +
            56 +
            DesignConstants.spacingS,
        bottom: 64,
      ),
      children: [
        Padding(
          padding: inset,
          child: Wrap(
            spacing: 8,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              PlatformAdaptiveChipDropdown<int>(
                selectedValue: series,
                menuWidth: 280,
                onSelected: (v) => setState(() => series = v),
                items: [
                  for (final e in names.entries)
                    PlatformAdaptivePopupMenuItem(value: e.key, label: e.value),
                ],
              ),
              PlatformAdaptiveChipDropdown<bool>(
                selectedValue: data.estimated,
                selectedLabel: data.estimated
                    ? l.pulseEstimateLabel
                    : l.bigThreeActual,
                items: [
                  PlatformAdaptivePopupMenuItem(
                    value: false,
                    label: l.bigThreeActual,
                  ),
                  PlatformAdaptivePopupMenuItem(
                    value: true,
                    label: '${l.pulseEstimateLabel} · e1RM',
                  ),
                ],
                onSelected: (value) => refresh(repo.saveMode(value)),
              ),
              if (data.custom)
                TextButton.icon(
                  icon: const Icon(LucideIcons.info, size: 15),
                  label: Text(l.bigThreeSelection),
                  onPressed: () => showAlgorithmInfoBottomSheet(
                    context,
                    title: info.title,
                    explanation: info.explanation,
                    keyPoints: info.keyPoints,
                    technicalTitle: info.technicalTitle,
                    technicalExplanation: info.technicalExplanation,
                    citationUrl: info.citationUrl,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (points.isEmpty)
          Padding(
            padding: const EdgeInsets.all(24),
            child: Text(
              dots ? l.bigThreeMissing : l.chart_no_data_for_period,
              textAlign: TextAlign.center,
            ),
          )
        else
          MeasurementChartWidget.fromData(
            dataPoints: points,
            unit: dots ? 'DOTS' : units.suffixFor(UnitDimension.weight),
            valueDimension: dots ? null : UnitDimension.weight,
            axisMode: MeasurementChartAxisMode.day,
            edgeToEdge: true,
            height: 250,
            domainDateRange: range,
            smoothWeightTrend: false,
            stepLine: series == -2,
            idleDateLabel: change,
            valueLabelBuilder: (v, u) => dots
                ? _score(context, v)
                : '${NumberFormat("0.#", l.localeName).format(v)} $u',
          ),
        Padding(
          padding: inset,
          child: AppSectionHeader(title: l.statisticsOverviewTitle),
        ),
        Padding(
          padding: inset,
          child: AppCardGrid(
            children: [
              ValueSummaryCard(
                label: l.shareTotal,
                value: data.weight(context, point.total),
                subtitle: totalChange == null
                    ? null
                    : signed(totalChange, data.weight(context, totalChange)),
                onTap: () => setState(() => series = -2),
              ),
              ValueSummaryCard(
                label: '${l.bigThreeBest} · DOTS',
                value: _score(context, best?.score),
                subtitle: best == null ? null : _date(context, best.date),
                onTap: () => setState(() => series = -1),
              ),
              ValueSummaryCard(
                label: l.measurementWeight,
                value: data.weight(context, point.weight?.kg),
                subtitle: point.weight == null
                    ? null
                    : _date(context, point.weight!.date),
                onTap: () async {
                  await Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const MeasurementsScreen(
                        initialMeasurementType: 'weight',
                      ),
                    ),
                  );
                  if (mounted) await refresh();
                },
              ),
              ValueSummaryCard(
                label: 'DOTS · ${l.goalProgressSectionTitle}',
                value: pct == null
                    ? '—'
                    : signed(pct, '${_score(context, pct)} %'),
                subtitle: periodLabel(s, l),
              ),
            ],
          ),
        ),
        Padding(
          padding: inset,
          child: AppSectionHeader(
            title: l.shareImageExercises,
            action: editing
                ? TextButton(
                    onPressed: () => setState(() => editing = false),
                    child: Text(l.doneButtonLabel),
                  )
                : PlatformAdaptivePopupMenu<_Action>(
                    icon: const SizedBox.square(
                      dimension: 44,
                      child: Icon(LucideIcons.ellipsis),
                    ),
                    items: [
                      PlatformAdaptivePopupMenuItem(
                        value: _Action.edit,
                        label: l.edit,
                        icon: LucideIcons.pencil,
                      ),
                      if (data.custom)
                        PlatformAdaptivePopupMenuItem(
                          showDividerAbove: true,
                          value: _Action.reset,
                          label: l.catalogFilterReset,
                          icon: LucideIcons.rotate_ccw,
                        ),
                    ],
                    onSelected: (a) {
                      if (a == _Action.edit) {
                        setState(() => editing = true);
                      } else {
                        refresh(repo.saveIds(bigThreeIds));
                      }
                    },
                  ),
          ),
        ),
        for (int i = 0; i < 3; i++) ...[
          if (i > 0) const SizedBox(height: DesignConstants.spacingS),
          Padding(padding: inset, child: lift(i, point.lifts[i])),
        ],
      ],
    );
  }

  Widget lift(int i, LiftBest? best) {
    final e = data.exercises[i];
    final t = Theme.of(context);
    final set = best?.set;
    final pair = data.perHand.contains(i);
    Widget row() => Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data.name(context, i),
                  style: t.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (set != null)
                  Text(
                    '${_date(context, set.date)} · ${pair ? "2 × " : ""}${data.weight(context, set.kg)} × ${set.reps}',
                    style: t.textTheme.bodySmall?.copyWith(
                      color: t.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            data.weight(context, best?.kg),
            style: t.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 8),
          Icon(
            editing ? LucideIcons.arrow_left_right : LucideIcons.chevron_right,
            size: 18,
            color: t.colorScheme.onSurfaceVariant,
          ),
        ],
      ),
    );
    Widget card({VoidCallback? onTap}) => SummaryCard(
      margin: EdgeInsets.zero,
      padding: inset,
      onTap: onTap,
      child: Column(
        children: [
          row(),
          if (editing &&
              !bigThreeIds.contains(data.ids[i]) &&
              (pair ||
                  e?.primaryEquipment == 'dumbbell' &&
                      e?.laterality == 'bilateral'))
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                children: [
                  Expanded(
                    child: Text(AppLocalizations.of(context)!.bigThreePair),
                  ),
                  PlatformAdaptiveSwitch(
                    value: pair,
                    onChanged: (v) => refresh(repo.savePair(data.ids[i], v)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
    return MorphSourceScope(
      builder: (context, hide) => Builder(
        builder: (source) => card(
          onTap: () async {
            if (editing || e == null) {
              await choose(i);
              return;
            }
            await Navigator.of(context).push(
              CardMorphRoute(
                sourceContext: source,
                sourceBuilder: (_) => card(),
                onSourceVisibilityChanged: hide,
                builder: (_) => ExerciseDetailScreen(exercise: e),
              ),
            );
            if (mounted) await refresh();
          },
        ),
      ),
    );
  }
}
