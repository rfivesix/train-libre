import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../../generated/app_localizations.dart';
import '../../../services/unit_service.dart';
import '../../app/presentation/widgets/glass_bottom_menu.dart';
import '../domain/repositories/profile_repository.dart';

const _recentWeightWindow = Duration(days: 30);

/// Compare manual entries with a recent reading only. A long gap may reflect
/// a real change, and a backdated entry must never use a future reading.
bool needsWeightConfirmation({
  required DateTime date,
  required double weightKg,
  required DateTime previousDate,
  required double previousKg,
}) {
  final age = date.difference(previousDate);
  return !age.isNegative &&
      age <= _recentWeightWindow &&
      previousKg > 0 &&
      (weightKg - previousKg).abs() > previousKg * 0.15;
}

Future<bool> confirmWeightChange(
  BuildContext context, {
  required UnitService units,
  required double weightKg,
  required double previousKg,
}) {
  final l10n = AppLocalizations.of(context)!;
  final number = NumberFormat(
    '0.#',
    Localizations.localeOf(context).toString(),
  );
  String label(double kg) =>
      '${number.format(units.convertDisplayValue(kg, UnitDimension.weight))} ${units.suffixFor(UnitDimension.weight)}';
  return showGlassConfirmation(
    context: context,
    title: l10n.checkWeightTitle,
    content: l10n.checkWeightMessage(label(previousKg), label(weightKg)),
    confirmLabel: l10n.save,
  );
}

Future<bool> confirmNewMeasurementWeight(
  BuildContext context, {
  required UnitService units,
  required IProfileRepository repository,
  required double weightKg,
  required DateTime date,
}) async {
  final history = await repository.getChartDataForTypeAndRange(
    'weight',
    DateTimeRange(start: date.subtract(_recentWeightWindow), end: date),
  );
  if (!context.mounted) return false;
  final previous = history.lastOrNull;
  if (previous == null ||
      !needsWeightConfirmation(
        date: date,
        weightKg: weightKg,
        previousDate: previous.date,
        previousKg: previous.value,
      )) {
    return true;
  }
  return confirmWeightChange(
    context,
    units: units,
    weightKg: weightKg,
    previousKg: previous.value,
  );
}
