import 'dart:math' as math;

import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import 'package:provider/provider.dart';

import '../../../services/unit_service.dart';
import '../../../widgets/common/card_morph_route.dart';
import '../../../widgets/common/morph_source.dart';
import '../../../generated/app_localizations.dart';
import '../../../util/design_constants.dart';
import '../../../widgets/common/app_button.dart';
import '../../../widgets/common/app_section_header.dart';
import '../../../widgets/common/global_app_bar.dart';
import '../../../widgets/common/platform_adaptive_pickers.dart';
import '../../../widgets/common/summary_card.dart';
import '../domain/models/goal_model.dart';
import '../domain/models/goal_progress.dart';
import '../domain/repositories/goal_repository.dart';
import '../domain/services/goal_trajectory_calculator.dart';
import 'widgets/goal_format.dart';
import 'widgets/goal_pixel_wave.dart';
import 'widgets/goal_progress_hero_card.dart';

class GoalDeadlineSource extends StatefulWidget {
  final Widget child;
  final GoalProgress? progress;
  const GoalDeadlineSource({
    super.key,
    required this.progress,
    required this.child,
  });
  @override
  GoalDeadlineSourceState createState() => GoalDeadlineSourceState();
}

class GoalDeadlineSourceState extends State<GoalDeadlineSource>
    with SingleTickerProviderStateMixin {
  late final _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1450),
  );
  bool _busy = false;
  bool _hidden = false;
  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  Future<bool?> open({
    required IGoalRepository? repository,
    double? observedRate,
    VoidCallback? onOpened,
  }) async {
    final progress = widget.progress;
    if (_busy || progress == null) return null;
    final reduce = MediaQuery.disableAnimationsOf(context);
    setState(() => _busy = true);
    try {
      await Scrollable.ensureVisible(
        context,
        alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart,
      );
      if (!mounted) return null;
      if (!reduce) await _pulse.forward(from: 0).orCancel;
      if (!mounted ||
          widget.progress?.goal.id != progress.goal.id ||
          widget.progress?.goal.targetDate != progress.goal.targetDate ||
          !TickerMode.valuesOf(context).enabled ||
          ModalRoute.of(context)?.isCurrent != true) {
        return null;
      }
      final card = widget.child;
      Widget page(BuildContext _) => GoalDeadlineScreen(
        progress: progress,
        repository: repository,
        observedRate: observedRate,
      );
      final result = Navigator.of(context).push<bool>(
        reduce
            ? MaterialPageRoute<bool>(builder: page)
            : CardMorphRoute<bool>(
                sourceContext: context,
                sourceBuilder: (_) => card,
                onSourceVisibilityChanged: (hidden) {
                  if (mounted) setState(() => _hidden = hidden);
                },
                builder: page,
              ),
      );
      onOpened?.call();
      return await result;
    } on TickerCanceled {
      return null;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => MorphSource(
    hidden: _hidden,
    child: IgnorePointer(
      ignoring: _busy,
      child: Stack(
        children: [
          widget.child,
          if (_busy && !MediaQuery.disableAnimationsOf(context))
            Positioned.fill(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(
                  DesignConstants.borderRadiusL,
                ),
                child: AnimatedBuilder(
                  animation: _pulse,
                  builder: (_, _) => Opacity(
                    opacity: .42 * (1 - Curves.easeIn.transform(_pulse.value)),
                    child: CustomPaint(
                      painter: GoalPixelWave(
                        _pulse,
                        Colors.white,
                        fraction: widget.progress?.progressPercentage ?? 1,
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
}

class GoalDeadlineScreen extends StatefulWidget {
  final GoalProgress progress;
  final double? observedRate;
  final IGoalRepository? repository;
  const GoalDeadlineScreen({
    super.key,
    required this.progress,
    required this.repository,
    this.observedRate,
  });

  @override
  State<GoalDeadlineScreen> createState() => _GoalDeadlineScreenState();
}

class _GoalDeadlineScreenState extends State<GoalDeadlineScreen> {
  Goal get goal => widget.progress.goal;
  double get weight => widget.progress.currentValue!;
  final _today = DateUtils.dateOnly(DateTime.now());
  bool _saving = false;
  late final DateTime _first;
  late final DateTime _suggested;
  late DateTime _date;

  DateTime _after(int weeks) => DateUtils.addDaysToDate(_today, 7 * weeks);
  DateTime _utc(DateTime d) => DateTime.utc(d.year, d.month, d.day);
  double? _rate(DateTime date) =>
      goal.isMaintenanceOrRecomp || goal.targetValue == null
      ? goal.desiredWeeklyRateKg
      : GoalTrajectoryCalculator.calculateWeeklyRate(
          startWeight: weight,
          targetWeight: goal.targetValue!,
          startDate: _utc(_today),
          targetDate: _utc(date),
        );

  @override
  void initState() {
    super.initState();
    final delta = (goal.targetValue ?? weight) - weight;
    if (goal.isMaintenanceOrRecomp || delta == 0) {
      _first = _after(1);
      _suggested = _after(4);
    } else {
      final limit = delta < 0
          ? -GoalTrajectoryCalculator.maxSafeLossRateKgPerWeek
          : GoalTrajectoryCalculator.maxSafeGainRateKgPerWeek;
      _first = DateUtils.addDaysToDate(
        _today,
        math.max(
          GoalTrajectoryCalculator.minGoalDurationDays,
          (7 * delta.abs() / limit).ceil(),
        ),
      );
      final planned =
          goal.desiredWeeklyRateKg ??
          GoalTrajectoryCalculator.calculateWeeklyRate(
            startWeight: widget.progress.baselineValue ?? weight,
            targetWeight: goal.targetValue!,
            startDate: _utc(goal.startDate),
            targetDate: _utc(goal.targetDate!),
          );
      // Ignore a near-flat trend if it would exceed the planner's five-year horizon.
      final rate = [widget.observedRate, planned]
          .whereType<double>()
          .firstWhere(
            (r) =>
                r.isFinite &&
                r * delta > 0 &&
                r.abs() >= .01 &&
                7 * delta.abs() / r.abs() <= 365 * 5,
            orElse: () => delta < 0 ? -.5 : .25,
          )
          .clamp(
            GoalTrajectoryCalculator.recommendedMaxLossRateKgPerWeek,
            GoalTrajectoryCalculator.recommendedMaxGainRateKgPerWeek,
          )
          .toDouble();
      // Round up to a calendar day so the suggested pace never exceeds the limit.
      _suggested = DateUtils.addDaysToDate(
        _today,
        math.max(
          GoalTrajectoryCalculator.minGoalDurationDays,
          (7 * delta.abs() / rate.abs()).ceil(),
        ),
      );
    }
    _date = _suggested;
  }

  String _formatRate(double rate) {
    final units = context.read<UnitService>();
    final number = NumberFormat(
      '+0.00;-0.00',
      Localizations.localeOf(context).toString(),
    );
    return AppLocalizations.of(context)!.adaptiveRatePerWeek(
      number.format(units.convertDisplayValue(rate, UnitDimension.weight)),
      units.unitString(UnitDimension.weight),
    );
  }

  Future<void> _pick() async {
    final first = _first;
    final picked = await showAdaptiveDatePicker(
      context: context,
      initialDate: _date,
      firstDate: first,
      lastDate: DateTime(
        math.max(first.year + 5, _suggested.year + 1),
        first.month,
        first.day,
      ),
    );
    if (picked != null && mounted) {
      setState(() => _date = DateUtils.dateOnly(picked));
    }
  }

  Future<void> _save() async {
    if (_saving) return;
    final repo = widget.repository;
    final strings = AppLocalizations.of(context)!;
    if (repo == null) {
      Navigator.pop(context, true);
      return;
    }
    setState(() => _saving = true);
    try {
      final active = await repo.getActiveGoal();
      if (active?.id != goal.id ||
          active?.updatedAt != goal.updatedAt ||
          !_date.isAfter(DateUtils.dateOnly(DateTime.now()))) {
        if (mounted) Navigator.pop(context, false);
        return;
      }
      final target = goal.targetValue;
      final rate = _rate(_date);
      await repo.reviseGoal(
        currentGoal: active!,
        targetValue: target,
        targetDate: _date,
        desiredWeeklyRateKg: rate,
        anchorValue: weight,
        reason: 'deadline_extended',
      );
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(strings.goalAdjustError(error.toString()))),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final format = DateFormat.yMMMd(Localizations.localeOf(context).toString());
    final progress = widget.progress;
    final choices = [2, 4, 8].where((w) => !_after(w).isBefore(_first));
    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlobalAppBar(title: strings.goalTargetDateReminderTitle),
      body: SafeArea(
        child: ListView(
          padding: DesignConstants.cardPadding,
          children: [
            AppSectionHeader(title: format.format(goal.targetDate!)),
            GoalProgressHeroCard(
              goal: goal,
              progress: progress,
              repository: null,
              onRefresh: () {},
            ),
            if (goal.isMaintenanceOrRecomp) ...[
              const SizedBox(height: 12),
              Text(
                '${strings.goalTargetHeader} · ${goalWeight(context, goal.targetValue ?? progress.baselineValue ?? weight)} ± ${goalWeight(context, 1)}',
              ),
            ],
            const SizedBox(height: 28),
            if (!goal.isMaintenanceOrRecomp && goal.targetValue != null) ...[
              AppSectionHeader(title: strings.adjustGoalRecommendedTitle),
              if (widget.observedRate case final trend?)
                Text(
                  '${strings.reviewObservedRateLabel} · ${_formatRate(trend)}',
                ),
              Text(
                strings.adjustGoalRecommendedPlan(
                  format.format(_suggested),
                  _formatRate(_rate(_suggested)!),
                ),
              ),
              if (!DateUtils.isSameDay(_date, _suggested))
                TextButton(
                  onPressed: _saving
                      ? null
                      : () => setState(() => _date = _suggested),
                  child: Text(strings.adjustGoalSelectRecommendedPlan),
                ),
              const SizedBox(height: 20),
            ],
            AppSectionHeader(title: strings.weeklyReviewAdjustDate),
            SummaryCard(
              padding: EdgeInsets.zero,
              margin: EdgeInsets.zero,
              child: ListTile(
                leading: const Icon(LucideIcons.calendar_days),
                title: Text(format.format(_date)),
                subtitle: goal.isMaintenanceOrRecomp || goal.targetValue == null
                    ? null
                    : Text(_formatRate(_rate(_date)!)),
                trailing: const Icon(LucideIcons.chevron_right),
                onTap: _saving ? null : _pick,
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final weeks in choices)
                  ChoiceChip(
                    label: Text('+$weeks ${strings.weeksLabel}'),
                    selected: DateUtils.isSameDay(_date, _after(weeks)),
                    onSelected: _saving
                        ? null
                        : (_) => setState(() => _date = _after(weeks)),
                  ),
              ],
            ),
            const SizedBox(height: 28),
            AppButton.primary(
              label: strings.goalExtendAction,
              onPressed: _saving ? null : _save,
              isLoading: _saving,
            ),
            const SizedBox(height: 10),
            AppButton.secondary(
              label: strings.curatedNotNow,
              onPressed: _saving ? null : () => Navigator.pop(context, false),
            ),
          ],
        ),
      ),
    );
  }
}
