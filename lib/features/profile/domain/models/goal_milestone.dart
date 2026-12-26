import 'dart:convert';

import 'goal_model.dart';
import 'goal_progress.dart';

/// Snapshot of a crossed threshold. Later weigh-ins must not rewrite a result.
class GoalMilestone {
  static const pending = 'goal_milestone_pending';
  static const shown = 'goal_milestone';
  final String id;
  final int percent;
  final DateTime date;
  final double start;
  final double weight;
  final double target;
  bool get complete => percent == 100;

  const GoalMilestone({
    required this.id,
    required this.percent,
    required this.date,
    required this.start,
    required this.weight,
    required this.target,
  });

  String encode() => jsonEncode({
    'percent': percent,
    'start': start,
    'weight': weight,
    'target': target,
  });

  static GoalMilestone? decode(GoalEvent event) {
    if (event.eventType != pending && event.eventType != shown) return null;
    try {
      final data = jsonDecode(event.reason ?? '');
      if (data is! Map ||
          data['percent'] is! int ||
          data['start'] is! num ||
          data['weight'] is! num ||
          data['target'] is! num) {
        return null;
      }
      return GoalMilestone(
        id: event.id,
        percent: data['percent'],
        date: event.occurredAt ?? event.createdAt,
        start: data['start'].toDouble(),
        weight: data['weight'].toDouble(),
        target: data['target'].toDouble(),
      );
    } on FormatException {
      return null;
    }
  }

  static int threshold(GoalProgress progress) {
    final goal = progress.goal;
    final date = progress.currentDate;
    if (goal.status != GoalStatus.active ||
        date == null ||
        progress.isWaitingForBaseline ||
        (goal.targetMetric ?? 'weight') != 'weight' ||
        date.isBefore(
          DateTime(
            goal.startDate.year,
            goal.startDate.month,
            goal.startDate.day,
          ),
        )) {
      return 0;
    }
    if (goal.isMaintenanceOrRecomp) {
      final end = goal.targetDate;
      return end != null &&
              !date.isBefore(DateTime(end.year, end.month, end.day)) &&
              progress.isInToleranceBand
          ? 100
          : 0;
    }
    if (progress.isTargetMet) return 100;
    final fraction = progress.progressPercentage ?? 0;
    for (final step in [75, 50, 25]) {
      if (fraction + 1e-9 >= step / 100) return step;
    }
    return 0;
  }
}
