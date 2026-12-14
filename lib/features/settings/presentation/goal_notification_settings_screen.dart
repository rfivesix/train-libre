// lib/features/settings/presentation/goal_notification_settings_screen.dart

import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:permission_handler/permission_handler.dart'
    show openAppSettings;
import 'package:provider/provider.dart';

import '../../../services/diary_reminder_plan.dart';
import '../../../services/diary_reminder_service.dart';

import '../../../generated/app_localizations.dart';
import '../../../util/design_constants.dart';
import '../../../widgets/common/common.dart';
import '../../../widgets/common/global_app_bar.dart';
import '../../../services/local_notification_service.dart';
import '../../../services/sound_service.dart';
import '../../profile/data/goal_repository_impl.dart';
import '../../profile/domain/services/goal_notification_orchestrator.dart';
import '../../workout/data/manual_training_plan_repository.dart';
import '../../workout/domain/services/workout_plan_notification_orchestrator.dart';
import '../../workout/domain/live_workout_notification_preferences.dart';
import '../../workout/data/live_activity/workout_live_activity_service.dart';

class GoalNotificationSettingsScreen extends StatefulWidget {
  const GoalNotificationSettingsScreen({super.key});

  @override
  State<GoalNotificationSettingsScreen> createState() =>
      _GoalNotificationSettingsScreenState();
}

class _GoalNotificationSettingsScreenState
    extends State<GoalNotificationSettingsScreen>
    with WidgetsBindingObserver {
  bool _restNotificationsEnabled = true;
  bool _ignoreSilentMode = true;
  bool _weeklyReviewEnabled = true;
  bool _recommendationDueEnabled = true;
  bool _targetDateReminderEnabled = false;
  bool _workoutPlanReminderEnabled = false;
  int _workoutPlanReminderHour =
      WorkoutPlanNotificationOrchestrator.defaultHour;
  int _workoutPlanReminderMinute =
      WorkoutPlanNotificationOrchestrator.defaultMinute;
  bool _hasActiveWorkoutPlan = false;
  bool? _systemNotificationsEnabled;
  bool? _exactAlarmsAllowed;
  bool _isLoading = true;
  late SharedPreferences _prefs;
  late DiaryReminderPlan _plan;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadSettings();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refreshExactAlarmAccess();
  }

  Future<void> _refreshExactAlarmAccess() async {
    final allowed = await LocalNotificationService.instance
        .canScheduleExactRestAlarms();
    final enabled = await LocalNotificationService.instance
        .areNotificationsEnabled();
    if (mounted) {
      setState(() {
        _exactAlarmsAllowed = allowed;
        _systemNotificationsEnabled = enabled;
      });
    }
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final activePlan = await ManualTrainingPlanRepository().activePlan();
    final notificationsEnabled = await LocalNotificationService.instance
        .areNotificationsEnabled();
    final exactAlarmsAllowed = await LocalNotificationService.instance
        .canScheduleExactRestAlarms();
    if (!mounted) return;
    setState(() {
      _prefs = prefs;
      _plan = DiaryReminderPlan.read(prefs);
      _restNotificationsEnabled =
          prefs.getBool(
            LiveWorkoutNotificationPreferences.restNotificationsKey,
          ) ??
          true;
      _ignoreSilentMode =
          prefs.getBool(
            LiveWorkoutNotificationPreferences.ignoreSilentModeKey,
          ) ??
          true;
      _weeklyReviewEnabled = prefs.getBool('notify_weekly_goal_review') ?? true;
      _recommendationDueEnabled =
          prefs.getBool('notify_adaptive_recommendation') ?? true;
      _targetDateReminderEnabled =
          prefs.getBool('notify_goal_target_date') ?? false;
      _workoutPlanReminderEnabled =
          prefs.getBool(
            WorkoutPlanNotificationOrchestrator.enabledPreference,
          ) ??
          false;
      _workoutPlanReminderHour =
          prefs.getInt(WorkoutPlanNotificationOrchestrator.hourPreference) ??
          WorkoutPlanNotificationOrchestrator.defaultHour;
      _workoutPlanReminderMinute =
          prefs.getInt(WorkoutPlanNotificationOrchestrator.minutePreference) ??
          WorkoutPlanNotificationOrchestrator.defaultMinute;
      _hasActiveWorkoutPlan = activePlan != null;
      _systemNotificationsEnabled = notificationsEnabled;
      _exactAlarmsAllowed = exactAlarmsAllowed;
      _isLoading = false;
    });
  }

  Future<void> _setRestNotifications(bool value) async {
    var enabled = value;
    if (enabled) {
      enabled = await _askPermission();
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(
      LiveWorkoutNotificationPreferences.restNotificationsKey,
      enabled,
    );
    await WorkoutLiveActivityService.instance.setRestNotificationsEnabled(
      enabled,
    );
    if (!enabled) {
      await LocalNotificationService.instance.cancelRestTimerNotification();
    }
    if (!mounted) return;
    setState(() => _restNotificationsEnabled = enabled);
    if (value && !enabled) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.notificationPermissionDenied,
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _setIgnoreSilentMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(
      LiveWorkoutNotificationPreferences.ignoreSilentModeKey,
      value,
    );
    await WorkoutLiveActivityService.instance.setRestIgnoreSilentMode(value);
    await SoundService.instance.refreshAudioContext();
    if (mounted) setState(() => _ignoreSilentMode = value);
  }

  Future<void> _setWorkoutPlanReminder(bool value) async {
    var enabled = value;
    if (enabled) {
      enabled = await _askPermission();
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(
      WorkoutPlanNotificationOrchestrator.enabledPreference,
      enabled,
    );
    if (!mounted) return;
    setState(() {
      _workoutPlanReminderEnabled = enabled;
      if (!enabled && value) _systemNotificationsEnabled = false;
    });
    await WorkoutPlanNotificationOrchestrator().synchronize();
    if (!enabled && value && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context)!.notificationPermissionDenied,
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _chooseWorkoutReminderTime() async {
    final picked = await showAdaptiveTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: _workoutPlanReminderHour,
        minute: _workoutPlanReminderMinute,
      ),
    );
    if (picked == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(
      WorkoutPlanNotificationOrchestrator.hourPreference,
      picked.hour,
    );
    await prefs.setInt(
      WorkoutPlanNotificationOrchestrator.minutePreference,
      picked.minute,
    );
    if (!mounted) return;
    setState(() {
      _workoutPlanReminderHour = picked.hour;
      _workoutPlanReminderMinute = picked.minute;
    });
    await WorkoutPlanNotificationOrchestrator().synchronize();
  }

  Future<void> _saveSetting(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);
    final repository = GoalRepositoryImpl();
    final activeGoal = await repository.getActiveGoal();
    if (key == 'notify_adaptive_recommendation' && !value) {
      await LocalNotificationService.instance
          .cancelAdaptiveRecommendationNotifications();
      return;
    }
    if (key == 'notify_weekly_goal_review' && !value && activeGoal != null) {
      await LocalNotificationService.instance.cancelWeeklyReviewNotifications(
        goalId: activeGoal.id,
      );
      return;
    }
    if (activeGoal != null) {
      await GoalNotificationOrchestrator(goalRepository: repository)
          .synchronize();
    }
  }

  Future<bool> _askPermission() async {
    final granted = await LocalNotificationService.instance
        .requestNotificationPermissions();
    if (mounted) setState(() => _systemNotificationsEnabled = granted);
    return granted;
  }

  Future<void> _testReminder() async {
    final l10n = AppLocalizations.of(context)!;
    try {
      if (!await _askPermission()) return;
      await LocalNotificationService.instance.testDiaryReminder(l10n);
    } catch (_) {
      if (mounted) _message(l10n.error);
    }
  }

  void _message(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _saveDiaryPreference(
    String key,
    Object value, {
    bool quiet = false,
  }) async {
    final service = context.read<DiaryReminderService?>();
    if (value is bool) {
      if (!quiet && value && !await _askPermission()) {
        if (mounted) {
          _message(AppLocalizations.of(context)!.notificationPermissionDenied);
        }
        return;
      }
      await _prefs.setBool(key, value);
    } else {
      await _prefs.setInt(key, value as int);
    }
    if (mounted) setState(() => _plan = DiaryReminderPlan.read(_prefs));
    await service?.synchronize();
    if (quiet) {
      await WorkoutPlanNotificationOrchestrator().synchronize();
      await GoalNotificationOrchestrator(goalRepository: GoalRepositoryImpl())
          .synchronize();
    }
  }

  Future<void> _chooseMinute(
    String key,
    int minute, {
    bool quiet = false,
  }) async {
    final picked = await showAdaptiveTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minute ~/ 60, minute: minute % 60),
    );
    if (picked == null || !mounted) return;
    final value = picked.hour * 60 + picked.minute;
    final invalid = switch (key) {
      QuietHours.startKey => value == _plan.quiet.end,
      QuietHours.endKey => value == _plan.quiet.start,
      DiaryReminderPlan.waterEndKey =>
        value <= _plan.times[DiaryReminder.water]!,
      _ => key == DiaryReminder.water.timeKey && value >= _plan.waterEnd,
    };
    if (invalid) {
      _message(AppLocalizations.of(context)!.reminderWindowError);
      return;
    }
    await _saveDiaryPreference(key, value, quiet: quiet);
  }

  String _formattedTime(int minute, {bool checkQuiet = true}) {
    final time = TimeOfDay(
      hour: minute ~/ 60,
      minute: minute % 60,
    ).format(context);
    return checkQuiet && _plan.quiet.includes(minute)
        ? '$time · ${AppLocalizations.of(context)!.reminderQuietConflict}'
        : time;
  }

  Widget _timeRow(
    String label,
    String key,
    int minute, {
    bool quiet = false,
    bool checkQuiet = true,
  }) => AppLinkRow(
    title: label,
    subtitle: _formattedTime(minute, checkQuiet: checkQuiet && !quiet),
    leading: Icon(
      LucideIcons.clock_3,
      color: Theme.of(context).colorScheme.primary,
    ),
    onTap: () => _chooseMinute(key, minute, quiet: quiet),
  );

  Widget _diaryRow(DiaryReminder rule, AppLocalizations l10n) {
    final (label, hint, icon) = switch (rule) {
      DiaryReminder.water => (
        l10n.reminderWater,
        l10n.reminderWaterHint,
        LucideIcons.glass_water,
      ),
      DiaryReminder.food => (
        l10n.reminderFood,
        l10n.reminderFoodHint,
        LucideIcons.utensils,
      ),
      DiaryReminder.protein => (
        l10n.reminderProtein,
        l10n.reminderProteinHint,
        LucideIcons.chart_pie,
      ),
      DiaryReminder.weight => (
        l10n.reminderWeight,
        l10n.reminderWeightHint,
        LucideIcons.scale,
      ),
    };
    final minute = _plan.times[rule];
    return Column(
      children: [
        AppSettingsRow.switchTile(
          title: label,
          subtitle: hint,
          leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
          value: minute != null,
          onChanged: (v) => _saveDiaryPreference(rule.enabledKey, v),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          child: minute == null
              ? const SizedBox.shrink()
              : Column(
                  children: [
                    if (rule == DiaryReminder.water) ...[
                      _timeRow(
                        l10n.reminderFrom,
                        rule.timeKey,
                        minute,
                        checkQuiet: false,
                      ),
                      _timeRow(
                        l10n.reminderUntil,
                        DiaryReminderPlan.waterEndKey,
                        _plan.waterEnd,
                        checkQuiet: false,
                      ),
                      AppSettingsRow(
                        title: l10n.reminderSpacing,
                        leading: Icon(
                          LucideIcons.timer,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        trailing: PlatformAdaptivePopupMenu<int>(
                          selectedValue: _plan.interval,
                          icon: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(l10n.reminderMinutes(_plan.interval)),
                                const Icon(
                                  LucideIcons.chevrons_up_down,
                                  size: 16,
                                ),
                              ],
                            ),
                          ),
                          items: [
                            for (final n in DiaryReminderPlan.intervals)
                              PlatformAdaptivePopupMenuItem(
                                value: n,
                                label: l10n.reminderMinutes(n),
                              ),
                          ],
                          onSelected: (n) => _saveDiaryPreference(
                            DiaryReminderPlan.intervalKey,
                            n,
                          ),
                        ),
                      ),
                    ] else
                      _timeRow(
                        l10n.workoutPlanNotifyTimeTitle,
                        rule.timeKey,
                        minute,
                      ),
                  ],
                ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: GlobalAppBar(title: l10n.notificationSettingsTitle),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: DesignConstants.screenPadding,
              children: [
                if (_systemNotificationsEnabled == false)
                  AppLinkRow(
                    title: l10n.settingsTitle,
                    subtitle: l10n.notificationPermissionDenied,
                    leading: Icon(
                      LucideIcons.settings,
                      color: theme.colorScheme.error,
                    ),
                    onTap: openAppSettings,
                  )
                else
                  AppLinkRow(
                    title: l10n.reminderTest,
                    subtitle: _systemNotificationsEnabled == true
                        ? l10n.reminderTestBody
                        : null,
                    leading: Icon(
                      LucideIcons.bell_ring,
                      color: theme.colorScheme.primary,
                    ),
                    onTap: _testReminder,
                  ),
                AppSettingsRow.switchTile(
                  title: l10n.reminderQuiet,
                  subtitle: l10n.reminderQuietHint,
                  leading: Icon(
                    LucideIcons.moon,
                    color: theme.colorScheme.primary,
                  ),
                  value: _plan.quiet.enabled,
                  onChanged: (v) => _saveDiaryPreference(
                    QuietHours.enabledKey,
                    v,
                    quiet: true,
                  ),
                ),
                if (_plan.quiet.enabled) ...[
                  _timeRow(
                    l10n.reminderFrom,
                    QuietHours.startKey,
                    _plan.quiet.start,
                    quiet: true,
                  ),
                  _timeRow(
                    l10n.reminderUntil,
                    QuietHours.endKey,
                    _plan.quiet.end,
                    quiet: true,
                  ),
                ],
                const SizedBox(height: DesignConstants.spacingL),
                AppSectionHeader(title: l10n.diary),
                for (final rule in DiaryReminder.values) _diaryRow(rule, l10n),
                const SizedBox(height: DesignConstants.spacingL),
                AppSectionHeader(
                  title: l10n.notificationLiveWorkoutSectionTitle,
                ),
                AppSettingsRow.switchTile(
                  title: l10n.notificationRestTimerTitle,
                  subtitle: l10n.notificationRestTimerSubtitle,
                  leading: Icon(
                    LucideIcons.bell,
                    size: 24,
                    color: theme.colorScheme.primary,
                  ),
                  value: _restNotificationsEnabled,
                  onChanged: _setRestNotifications,
                ),
                AppSettingsRow.switchTile(
                  title: l10n.notificationIgnoreSilentTitle,
                  subtitle: l10n.notificationIgnoreSilentSubtitle,
                  leading: Icon(
                    LucideIcons.volume_2,
                    size: 24,
                    color: theme.colorScheme.primary,
                  ),
                  value: _ignoreSilentMode,
                  onChanged: _setIgnoreSilentMode,
                ),
                if (_exactAlarmsAllowed == false)
                  AppLinkRow(
                    title: l10n.notificationExactAlarmTitle,
                    subtitle: l10n.notificationExactAlarmSubtitle,
                    leading: Icon(
                      LucideIcons.clock_3,
                      size: 24,
                      color: theme.colorScheme.primary,
                    ),
                    trailingIcon: LucideIcons.chevron_right,
                    onTap: () async {
                      await LocalNotificationService.instance
                          .requestExactRestAlarmsPermission();
                      await _refreshExactAlarmAccess();
                    },
                  ),
                const SizedBox(height: DesignConstants.spacingL),
                AppSectionHeader(title: l10n.notificationWorkoutSectionTitle),
                Column(
                  children: [
                    AppSettingsRow.switchTile(
                      title: l10n.workoutPlanNotifyTitle,
                      subtitle: _hasActiveWorkoutPlan
                          ? l10n.workoutPlanNotifySubtitle
                          : l10n.workoutPlanNotifyNoActivePlan,
                      leading: Icon(
                        LucideIcons.dumbbell,
                        size: 24,
                        color: theme.colorScheme.primary,
                      ),
                      value: _workoutPlanReminderEnabled,
                      onChanged: _setWorkoutPlanReminder,
                    ),
                    AnimatedSize(
                      duration: const Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                      child: _workoutPlanReminderEnabled
                          ? Column(
                              children: [
                                AppLinkRow(
                                  title: l10n.workoutPlanNotifyTimeTitle,
                                  subtitle: _formattedTime(
                                    _workoutPlanReminderHour * 60 +
                                        _workoutPlanReminderMinute,
                                  ),
                                  leading: Icon(
                                    LucideIcons.clock_3,
                                    size: 24,
                                    color: theme.colorScheme.primary,
                                  ),
                                  trailingIcon: LucideIcons.chevron_right,
                                  onTap: _chooseWorkoutReminderTime,
                                ),
                              ],
                            )
                          : const SizedBox.shrink(),
                    ),
                  ],
                ),
                const SizedBox(height: DesignConstants.spacingL),
                AppSectionHeader(title: l10n.notificationGoalsSectionTitle),
                Column(
                  children: [
                    AppSettingsRow.switchTile(
                      title: l10n.goalNotifyWeeklyReviewTitle,
                      subtitle: l10n.goalNotifyWeeklyReviewSubtitle,
                      leading: Icon(
                        LucideIcons.calendar_check_2,
                        size: 24,
                        color: theme.colorScheme.primary,
                      ),
                      value: _weeklyReviewEnabled,
                      onChanged: (val) {
                        setState(() => _weeklyReviewEnabled = val);
                        _saveSetting('notify_weekly_goal_review', val);
                      },
                    ),
                    AppSettingsRow.switchTile(
                      title: l10n.goalNotifyRecommendationDueTitle,
                      subtitle: l10n.goalNotifyRecommendationDueSubtitle,
                      leading: Icon(
                        LucideIcons.sparkles,
                        size: 24,
                        color: theme.colorScheme.primary,
                      ),
                      value: _recommendationDueEnabled,
                      onChanged: (val) {
                        setState(() => _recommendationDueEnabled = val);
                        _saveSetting('notify_adaptive_recommendation', val);
                      },
                    ),
                    AppSettingsRow.switchTile(
                      title: l10n.goalNotifyTargetDateTitle,
                      subtitle: l10n.goalNotifyTargetDateSubtitle,
                      leading: Icon(
                        LucideIcons.flag,
                        size: 24,
                        color: theme.colorScheme.primary,
                      ),
                      value: _targetDateReminderEnabled,
                      onChanged: (val) {
                        setState(() => _targetDateReminderEnabled = val);
                        _saveSetting('notify_goal_target_date', val);
                      },
                    ),
                  ],
                ),
                const SizedBox(height: DesignConstants.spacingL),
                AppInfoRow(
                  title: l10n.notificationPrivacyTitle,
                  subtitle: l10n.notificationPrivacyBody,
                  leading: Icon(
                    LucideIcons.shield_check,
                    size: 24,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
    );
  }
}
