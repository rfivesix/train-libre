import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../generated/app_localizations.dart';
import '../../../../services/unit_service.dart';
import '../../../../util/design_constants.dart';
import '../../../../widgets/common/summary_card.dart';
import '../../../analytics/domain/models/chart_data_point.dart';
import '../../domain/models/goal_model.dart';
import '../../domain/models/goal_milestone.dart';
import 'goal_format.dart';
import 'measurement_chart_widget.dart';

class GoalResultCard extends StatefulWidget {
  final Goal goal;
  final GoalMilestone result;
  final List<ChartDataPoint> points;
  final bool export;
  const GoalResultCard({
    super.key,
    required this.goal,
    required this.result,
    required this.points,
    this.export = false,
  });

  @override
  State<GoalResultCard> createState() => _GoalResultCardState();
}

class _GoalResultCardState extends State<GoalResultCard> {
  ChartDataPoint? _selected;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final units = context.watch<UnitService>();
    final theme = Theme.of(context);
    final export = widget.export;
    final colors = theme.colorScheme;
    final accent = export ? DesignConstants.brandAccentColor : colors.primary;
    final ink = export ? Colors.white : colors.onSurface;
    final muted = ink.withValues(alpha: .68);
    final result = widget.result;
    final locale = Localizations.localeOf(context).toString();
    final dates = DateFormat.yMMMd(locale);
    final selected = _selected;
    final weight = selected?.value ?? result.weight;
    final delta = weight - result.start;
    final maintain = widget.goal.isMaintenanceOrRecomp;
    final label = maintain
        ? strings.diaryWeightLabel
        : strings.metricsWeightChange;
    final value = maintain
        ? goalWeight(context, weight)
        : '${delta > 0 ? "+" : ""}${goalWeight(context, delta)}';
    final start = widget.goal.startDate;
    DateTime day(DateTime date) =>
        DateTime.utc(date.year, date.month, date.day);
    final weeks = day(result.date).difference(day(start)).inDays / 7;
    const inset = 20.0;
    Widget stat(String title, String number) => Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.bodySmall?.copyWith(color: muted)),
          const SizedBox(height: 4),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              number,
              style: theme.textTheme.titleMedium?.copyWith(
                color: ink,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
    final chart = MeasurementChartWidget.fromData(
      dataPoints: widget.points,
      unit: units.unitString(UnitDimension.weight),
      valueDimension: UnitDimension.weight,
      trendOnly: true,
      showAxes: !export,
      smoothWeightTrend: true,
      height: export ? 152 : 180,
      axisLabelBuilder: (date, _) => DateFormat.Md(locale).format(date),
      onSelection: export ? null : (point) => setState(() => _selected = point),
    );
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (export)
          Padding(
            padding: const EdgeInsets.fromLTRB(inset, 20, inset, 0),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: Colors.black,
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(color: Colors.white12),
                  ),
                  child: SvgPicture.asset(
                    'assets/icon/train-libre_icon_dark_green_no_bg.svg',
                    colorFilter: ColorFilter.mode(accent, BlendMode.srcIn),
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  strings.appTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: ink,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 24),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: inset),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!export || maintain) ...[
                Text(
                  selected == null
                      ? label
                      : '${dates.format(selected.date)} · ${goalWeight(context, weight)}',
                  style: theme.textTheme.bodyMedium?.copyWith(color: muted),
                ),
                const SizedBox(height: 4),
              ],
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  style: theme.textTheme.displayMedium?.copyWith(
                    color: accent,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1.6,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        if (export) Expanded(child: chart) else chart,
        Padding(
          padding: const EdgeInsets.fromLTRB(inset, 14, inset, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  stat(
                    strings.goalStartLabel,
                    goalWeight(context, result.start),
                  ),
                  stat(
                    strings.goalTargetHeader,
                    goalWeight(context, result.target),
                  ),
                  stat(
                    strings.weeksLabel,
                    NumberFormat('0.#', locale).format(weeks),
                  ),
                ],
              ),
              Divider(height: 30, color: ink.withValues(alpha: .13)),
              Text(
                '${dates.format(start)} – ${dates.format(result.date)}',
                style: theme.textTheme.bodySmall?.copyWith(color: muted),
              ),
            ],
          ),
        ),
      ],
    );
    if (export) {
      return ColoredBox(color: const Color(0xff141416), child: content);
    }
    return SummaryCard(
      margin: EdgeInsets.zero,
      padding: EdgeInsets.zero,
      borderColor: theme.brightness == Brightness.dark ? Colors.white12 : null,
      child: content,
    );
  }
}
