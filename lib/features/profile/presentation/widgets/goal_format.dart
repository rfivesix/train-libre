import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../../generated/app_localizations.dart';
import '../../../../services/unit_service.dart';
import '../../domain/models/goal_progress.dart';

String goalWeight(BuildContext context, double kg, {bool compact = false}) {
  final units = context.read<UnitService>();
  final number = NumberFormat(
    compact ? '0.#' : '0.0',
    Localizations.localeOf(context).toString(),
  );
  return '${number.format(units.convertDisplayValue(kg, UnitDimension.weight))} ${units.unitString(UnitDimension.weight)}';
}

String goalStatusText(BuildContext context, GoalProgress? progress) {
  final strings = AppLocalizations.of(context)!;
  return switch (progress?.state) {
    GoalProgressState.targetMet => strings.goalJourneyTargetReached,
    GoalProgressState.maintenanceStable => strings.goalMaintenanceStable,
    GoalProgressState.maintenanceDrifting => strings.goalMaintenanceDrifting,
    GoalProgressState.waitingForBaseline =>
      strings.goalWaitingForBaselineCalloutTitle,
    _ =>
      progress?.remainingDistance != null && progress?.targetValue != null
          ? strings.goalDistanceToTarget(
              goalWeight(context, progress!.remainingDistance!),
              goalWeight(context, progress.targetValue!, compact: true),
            )
          : strings.goalJourneyInProgress,
  };
}
