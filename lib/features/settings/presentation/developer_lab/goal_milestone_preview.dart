import 'package:material_ui/material_ui.dart';

import '../../../../generated/app_localizations.dart';
import '../../../../util/design_constants.dart';
import '../../../../widgets/common/app_button.dart';
import '../../../../widgets/common/app_section_header.dart';
import '../../../../widgets/common/app_segmented_control.dart';
import '../../../profile/domain/models/goal_milestone.dart';
import '../../../profile/domain/models/goal_model.dart';
import '../../../profile/domain/models/goal_progress.dart';
import '../../../profile/presentation/goal_result_screen.dart';
import '../../../profile/presentation/widgets/goal_format.dart';
import '../../../profile/presentation/goal_deadline_screen.dart';
import '../../../profile/presentation/widgets/goal_milestone_badge.dart';
import '../../../profile/presentation/widgets/goal_progress_hero_card.dart';
import 'nutrition_sandbox_state.dart';

class GoalMilestonePreview extends StatefulWidget {
  final NutritionSandboxState state;
  const GoalMilestonePreview({super.key, required this.state});

  @override
  State<GoalMilestonePreview> createState() => _GoalMilestonePreviewState();
}

class _GoalMilestonePreviewState extends State<GoalMilestonePreview> {
  final _deadlineSource = GlobalKey<GoalDeadlineSourceState>();
  final _card = GlobalKey();
  late GoalPreset _preset = widget.state.preset == GoalPreset.gainWeight
      ? GoalPreset.gainWeight
      : widget.state.preset == GoalPreset.loseWeight
      ? GoalPreset.loseWeight
      : GoalPreset.maintainWeight;
  int _percent = 50;
  int _play = 0;
  bool _pulse = false;
  bool _expired = false;

  Future<void> _playStage(Goal goal, int percent) async {
    final play = ++_play;
    setState(() {
      _expired = false;
      _percent = percent;
      _pulse = percent < 100;
    });
    if (_pulse) return;
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted || play != _play) return;
    final card = _card.currentContext;
    if (card == null || !card.mounted) return;
    await Scrollable.ensureVisible(
      card,
      alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtStart,
    );
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted ||
        play != _play ||
        !card.mounted ||
        ModalRoute.of(context)?.isCurrent != true) {
      return;
    }
    final box = card.findRenderObject() as RenderBox;
    await GoalResultScreen.show(
      context,
      goal: goal,
      repository: null,
      source: box.localToGlobal(Offset.zero) & box.size,
      result: GoalMilestone(
        id: 'lab',
        percent: 100,
        date: goal.targetDate!,
        start: goal.baselineValueKg!,
        weight: goal.targetValue!,
        target: goal.targetValue!,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context)!;
    final state = widget.state;
    final start = state.baselineWeightKg;
    final distance = (state.targetWeightKg - start).abs();
    final change = distance < .1 ? 4.0 : distance;
    final holding = _preset == GoalPreset.maintainWeight;
    final gaining = _preset == GoalPreset.gainWeight;
    final target = holding ? start : start + (gaining ? change : -change);
    final today = DateUtils.dateOnly(DateTime.now());
    final end = _expired
        ? DateTime(today.year, today.month, today.day - 1)
        : today;
    final goal = state.buildSyntheticGoal().copyWith(
      preset: _preset,
      title: holding
          ? strings.goalPresetMaintainWeight
          : gaining
          ? strings.goalPresetGainWeight
          : strings.goalPresetLoseWeight,
      baselineValueKg: start,
      targetValue: target,
      startDate: end.subtract(Duration(days: state.totalPlannedWeeks * 7)),
      targetDate: end,
    );
    final progress = GoalProgress.calculate(
      goal: goal,
      baselineValue: start,
      baselineDate: goal.startDate,
      currentDate: today,
      currentValue: holding && _expired
          ? start + 1.5
          : start + (target - start) * _percent / 100,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppSectionHeader(title: 'Zielabschluss'),
        AppSegmentedControl<GoalPreset>(
          children: const {
            GoalPreset.loseWeight: 'Abnehmen',
            GoalPreset.gainWeight: 'Aufbauen',
            GoalPreset.maintainWeight: 'Halten',
          },
          groupValue: _preset,
          onValueChanged: (value) => setState(() {
            _play++;
            _expired = false;
            _preset = value;
            _pulse = false;
            _percent = 50;
          }),
        ),
        const SizedBox(height: DesignConstants.spacingL),
        Stack(
          key: _card,
          children: [
            GoalDeadlineSource(
              key: _deadlineSource,
              progress: progress,
              child: GoalProgressHeroCard(
                goal: goal,
                progress: progress,
                repository: null,
                onRefresh: () {},
              ),
            ),
            if (_pulse)
              Positioned.fill(
                child: GoalMilestoneBadge(
                  key: ValueKey(_play),
                  percent: _percent,
                  onDismiss: () => setState(() => _pulse = false),
                ),
              ),
          ],
        ),
        const SizedBox(height: DesignConstants.spacingM),
        Text(
          '${goalWeight(context, start)} → ${goalWeight(context, target)} · ${state.totalPlannedWeeks} Wochen',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: DesignConstants.spacingL),
        if (!holding) ...[
          Row(
            children: [
              for (final percent in [25, 50, 75]) ...[
                if (percent > 25)
                  const SizedBox(width: DesignConstants.spacingS),
                Expanded(
                  child: AppButton.secondary(
                    label: '$percent %',
                    onPressed: () => _playStage(goal, percent),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: DesignConstants.spacingS),
        ],
        AppButton.primary(
          label: holding ? 'Zieldatum erreicht' : '100 % · Ziel erreicht',
          onPressed: () => _playStage(goal, 100),
        ),
        const SizedBox(height: DesignConstants.spacingS),
        AppButton.secondary(
          label: 'Zieldatum verpasst',
          onPressed: () async {
            setState(() {
              _play++;
              _expired = true;
              _pulse = false;
              _percent = 75;
            });
            await WidgetsBinding.instance.endOfFrame;
            if (!mounted || !_expired) return;
            final saved = await _deadlineSource.currentState?.open(
              repository: null,
              observedRate: holding ? null : state.recentRateKgPerWeek,
            );
            if (context.mounted && saved == true) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(strings.weeklyReviewPreviewNoChanges)),
              );
            }
          },
        ),
        const SizedBox(height: DesignConstants.spacingM),
        Text(
          'Vorschau mit Testdaten. Du kannst jede Animation wiederholen und das Beispielbild teilen. Deine Ziele bleiben unverändert.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
