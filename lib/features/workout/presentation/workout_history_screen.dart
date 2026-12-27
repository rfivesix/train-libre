import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../services/unit_service.dart';
import '../data/sources/workout_local_data_source.dart';
import '../../../generated/app_localizations.dart';
import '../domain/models/workout_log.dart';
import '../domain/repositories/workout_repository.dart';
import 'workout_log_detail_screen.dart';
import '../../../util/design_constants.dart';
import '../../../util/time_util.dart';
import '../../app/presentation/widgets/glass_bottom_menu.dart';
import '../../../widgets/common/global_app_bar.dart';
import '../../../widgets/common/card_morph_route.dart';
import '../../../widgets/common/summary_card.dart';

import 'package:flutter_lucide/flutter_lucide.dart';

import '../../../widgets/common/common.dart';

import 'dart:async';

import '../../../services/telemetry/telemetry_service.dart';

/// A screen displaying a list of all previously completed workout sessions.
///
/// Allows users to view high-level summaries of past workouts, delete entries,
/// and navigate to detailed logs via [WorkoutLogDetailScreen].
class WorkoutHistoryScreen extends StatefulWidget {
  const WorkoutHistoryScreen({super.key, this.date});

  /// When supplied, shows only workouts started on this civil day.
  final DateTime? date;
  @override
  State<WorkoutHistoryScreen> createState() => _WorkoutHistoryScreenState();
}

class _WorkoutHistoryScreenState extends State<WorkoutHistoryScreen> {
  final ScrollController _scrollController = ScrollController();
  late final Stream<List<WorkoutLog>> _logsStream;

  @override
  void initState() {
    super.initState();
    unawaited(
      TelemetryService.instance.trackScreenView(
        screenName: ScreenName.workoutHistory,
      ),
    );
    _logsStream = Provider.of<IWorkoutRepository>(
      context,
      listen: false,
    ).watchFullWorkoutLogs();
  }

  Future<void> _deleteLog(int logId) async {
    await WorkoutLocalDataSource.instance.deleteWorkoutLog(logId);
    unawaited(
      TelemetryService.instance.trackWorkoutDeleted(
        source: 'history',
        wasCompleted: true,
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final locale = Localizations.localeOf(context).toString();
    final colorScheme = Theme.of(context).colorScheme;

    final double topPadding =
        MediaQuery.of(context).padding.top + kToolbarHeight;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: GlobalAppBar(title: l10n.workoutHistoryTitle),
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: StreamBuilder<List<WorkoutLog>>(
        stream: _logsStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Text(
                '${l10n.error}: ${snapshot.error}',
                style: const TextStyle(color: DesignConstants.brandRedColor),
              ),
            );
          }

          final logs = (snapshot.data ?? <WorkoutLog>[])
              .where(
                (log) =>
                    widget.date == null ||
                    DateUtils.isSameDay(log.startTime, widget.date),
              )
              .toList();
          if (logs.isEmpty) {
            return Center(
              child: Padding(
                padding: DesignConstants.cardPadding.copyWith(
                  top: DesignConstants.cardPadding.top + topPadding,
                ),
                child: ColdStartEmptyState(
                  icon: LucideIcons.rotate_ccw_clock,
                  title: l10n.workoutHistoryEmptyTitle,
                  subtitle: l10n.emptyHistory,
                  callToAction: null,
                  showArrow: false,
                ),
              ),
            );
          }

          return ScrollConfiguration(
            behavior: ScrollConfiguration.of(context)
                .copyWith(scrollbars: false),
            child: CupertinoScrollbar(
              controller: _scrollController,
              thumbVisibility: false,
              thickness: 4,
              thicknessWhileDragging: 8,
              mainAxisMargin: 0,
              child: ListView.builder(
                controller: _scrollController,
                scrollCacheExtent: const ScrollCacheExtent.pixels(1500.0),
                padding: DesignConstants.cardPadding.copyWith(
                  top: DesignConstants.cardPadding.top + topPadding,
                ),
                itemCount: logs.length,
                itemBuilder: (context, index) {
                  final log = logs[index];
                  final duration = log.endTime?.difference(log.startTime);

                  // New: calculate volume and sets for this log.
                  final totalSets = log.sets.length;
                  final totalVolume = log.sets.fold<double>(
                    0,
                    (sum, set) => sum + (set.weightKg ?? 0) * (set.reps ?? 0),
                  );

                  return MorphSourceScope(
                    builder: (context, setHidden) => Builder(
                      builder: (cardCtx) {
                        // The card the container grows out of has to be drawn
                        // inside it as well, or the detail screen is all there
                        // is to see from the first frame of the morph.
                        late final Widget card;
                        card = GlassActionableCard(
                          dismissibleKey: Key('log_${log.id}'),
                          confirmDelete: () async {
                            return await showDeleteConfirmation(
                              context,
                              content: l10n.deleteWorkoutConfirmContent,
                            );
                          },
                          onDelete: () => _deleteLog(log.id!),
                          onTap: () => Navigator.of(context).push(
                            CardMorphRoute(
                              sourceContext: cardCtx,
                              sourceBuilder: (_) => card,
                              onSourceVisibilityChanged: setHidden,
                              builder: (context) =>
                                  WorkoutLogDetailScreen(logId: log.id!),
                            ),
                          ),
                          child: SummaryCard(
                            child: ListTile(
                              title: Text(
                                log.routineName ?? l10n.freeWorkoutTitle,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              // FIX: Subtitle is now a Column with more information.
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(height: 4),
                                  Text(
                                    DateFormat.yMMMMd(locale)
                                        .add_Hm()
                                        .format(log.startTime),
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      Icon(
                                        LucideIcons.scale,
                                        size: 14,
                                        color: Colors.grey[600],
                                      ),
                                      const SizedBox(width: 4),
                                      Flexible(
                                        child: Text(
                                          '${context.read<UnitService>().convertDisplayValue(totalVolume, UnitDimension.weight).toStringAsFixed(0)} ${context.read<UnitService>().suffixFor(UnitDimension.weight)}',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: Colors.grey[600],
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(
                                        width: DesignConstants.spacingM,
                                      ),
                                      Icon(
                                        LucideIcons.rotate_ccw,
                                        size: 14,
                                        color: Colors.grey[600],
                                      ),
                                      const SizedBox(width: 4),
                                      Flexible(
                                        child: Text(
                                          l10n.setCount(
                                            totalSets,
                                          ), // Uses the plural function
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            color: Colors.grey[600],
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              trailing: duration != null
                                  ? Text(
                                      formatDuration(duration),
                                      style: TextStyle(
                                        color: colorScheme.primary,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    )
                                  : null,
                            ),
                          ),
                        );
                        return card;
                      },
                    ),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
