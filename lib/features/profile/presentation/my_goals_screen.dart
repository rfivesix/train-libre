import 'dart:async';

import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../generated/app_localizations.dart';
import '../../../services/telemetry/telemetry_service.dart';
import '../../../services/unit_service.dart';
import '../../../util/design_constants.dart';
import '../../../widgets/common/app_button.dart';
import '../../../widgets/common/app_link_row.dart';
import '../../../widgets/common/app_section_header.dart';
import '../../../widgets/common/bottom_content_spacer.dart';
import '../../../widgets/common/glass_fab.dart';
import '../../../widgets/common/global_app_bar.dart';
import '../../../widgets/common/summary_card.dart';
import '../data/goal_repository_impl.dart';
import '../domain/models/goal_model.dart';
import '../domain/models/goal_progress.dart';
import '../domain/repositories/goal_repository.dart';
import 'create_goal_flow.dart';
import 'goal_detail_screen.dart';
import 'goals_screen.dart';
import 'widgets/goal_progress_hero_card.dart';
import 'widgets/goal_format.dart';

class MyGoalsScreen extends StatefulWidget {
  final IGoalRepository? repository;

  const MyGoalsScreen({super.key, this.repository});

  @override
  State<MyGoalsScreen> createState() => _MyGoalsScreenState();
}

class _MyGoalsScreenState extends State<MyGoalsScreen> {
  late final IGoalRepository _goalRepository;
  Future<Map<String, dynamic>>? _dataFuture;

  @override
  void initState() {
    super.initState();
    unawaited(
      TelemetryService.instance.trackScreenView(screenName: ScreenName.myGoals),
    );
    _goalRepository = widget.repository ?? GoalRepositoryImpl();
    _loadData();
  }

  void _loadData() {
    setState(() {
      _dataFuture = _fetchGoalsData();
    });
  }

  Future<Map<String, dynamic>> _fetchGoalsData() async {
    final activeGoal = await _goalRepository.getActiveNutritionGoal();
    GoalProgress? activeProgress;
    if (activeGoal != null) {
      activeProgress = await _goalRepository.getGoalProgress(activeGoal);
    }
    final retiredGoals = await _goalRepository.getRetiredGoals();

    final outcomes = <String, double>{};
    for (final goal in retiredGoals) {
      final value = (await _goalRepository.getGoalProgress(goal))?.currentValue;
      if (value != null) outcomes[goal.id] = value;
    }
    return {
      'outcomes': outcomes,
      'activeGoal': activeGoal,
      'activeProgress': activeProgress,
      'retiredGoals': retiredGoals,
    };
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    context.watch<UnitService>();

    final dateFormat = DateFormat.yMd(
      Localizations.localeOf(context).toString(),
    );

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlobalAppBar(title: l10n.my_goals),
      floatingActionButton: GlassFab(
        label: l10n.goalNewAction,
        onPressed: () async {
          final saved = await Navigator.of(context).push<bool>(
            MaterialPageRoute(
              builder: (_) => CreateGoalFlow(repository: _goalRepository),
            ),
          );
          if (mounted && saved == true) _loadData();
        },
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _dataFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(l10n.error),
                  const SizedBox(height: 12),
                  AppButton.secondary(label: l10n.retry, onPressed: _loadData),
                ],
              ),
            );
          }

          final data = snapshot.data!;
          final activeGoal = data['activeGoal'] as Goal?;
          final activeProgress = data['activeProgress'] as GoalProgress?;
          final outcomes = data['outcomes'] as Map<String, double>;
          final retiredGoals = data['retiredGoals'] as List<Goal>;

          return RefreshIndicator(
            onRefresh: () async => _loadData(),
            child: ListView(
              padding: DesignConstants.cardPadding.copyWith(
                top:
                    MediaQuery.paddingOf(context).top +
                    DesignConstants.spacingM,
                bottom: 96,
              ),
              children: [
                if (activeGoal != null) ...[
                  AppSectionHeader(
                    title: l10n.myGoalsActiveGoalSectionHeader,
                    padding: EdgeInsets.zero,
                  ),
                  const SizedBox(height: DesignConstants.spacingS),
                  GoalProgressHeroCard(
                    goal: activeGoal,
                    progress: activeProgress,
                    repository: _goalRepository,
                    onRefresh: _loadData,
                  ),
                ] else
                  SummaryCard(child: Text(l10n.noActiveGoalDescription)),
                const SizedBox(height: DesignConstants.spacingM),
                if (retiredGoals.isNotEmpty) ...[
                  ExpansionTile(
                    key: const PageStorageKey('my_goals_history_expansion'),
                    shape: const Border(),
                    collapsedShape: const Border(),
                    tilePadding: const EdgeInsets.symmetric(horizontal: 4),
                    leading: Icon(
                      LucideIcons.rotate_ccw,
                      color: theme.colorScheme.primary,
                    ),
                    title: Text(
                      '${l10n.goalPrevious} (${retiredGoals.length})',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    children: [
                      for (final item in retiredGoals)
                        AppLinkRow(
                          title: item.title,
                          subtitle: [
                            item.status == GoalStatus.superseded
                                ? l10n.goalStatusSuperseded
                                : l10n.goalStatusRetired,
                            '${dateFormat.format(item.startDate)}${item.retiredAt != null ? " – ${dateFormat.format(item.retiredAt!)}" : ""}',
                            if (item.baselineValueKg != null &&
                                outcomes[item.id] != null)
                              '${goalWeight(context, item.baselineValueKg!, compact: true)} → ${goalWeight(context, outcomes[item.id]!, compact: true)}',
                          ].join(' · '),
                          onTap: () async {
                            await Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => GoalDetailScreen(
                                  goalId: item.id,
                                  repository: _goalRepository,
                                ),
                              ),
                            );
                            if (mounted) _loadData();
                          },
                        ),
                    ],
                  ),
                ],
                AppLinkRow(
                  leading: Icon(
                    LucideIcons.sliders_horizontal,
                    size: 24,
                    color: theme.colorScheme.primary,
                  ),
                  title: l10n.dailyOperatingTargetsTitle,
                  subtitle: l10n.dailyOperatingTargetsSubtitle,
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const DailyTargetsScreen(),
                      ),
                    );
                  },
                ),
                const BottomContentSpacer(),
              ],
            ),
          );
        },
      ),
    );
  }
}
