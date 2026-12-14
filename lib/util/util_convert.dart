// lib/util/unit_convert.dart
/// Converts a [value] between different units like 'g' to 'mg' or 'ml' to 'l'.
double convert(double value, String from, String to) {
  if (from == to) return value;
  if (from == 'g' && to == 'mg') return value * 1000.0;
  if (from == 'mg' && to == 'g') return value / 1000.0;
  if (from == 'mg' && to == 'mcg') return value * 1000.0;
  if (from == 'mcg' && to == 'mg') return value / 1000.0;
  if (from == 'g' && to == 'mcg') return value * 1000000.0;
  if (from == 'mcg' && to == 'g') return value / 1000000.0;
  if (from == 'l' && to == 'ml') return value * 1000.0;
  if (from == 'ml' && to == 'l') return value / 1000.0;
  // no conversion otherwise
  return value;
}

// Recommended list of allowed units:
const allowedUnits = <String>['mg', 'g', 'mcg', 'IU', 'ml', 'l', 'unit'];

/// Maps catalog unit strings (e.g. lowercase 'iu') to Train Libre's allowed units.
String normalizeSupplementUnit(String? unit) {
  switch (unit?.trim().toLowerCase()) {
    case 'mg':
      return 'mg';
    case 'g':
      return 'g';
    case 'mcg':
    case 'µg':
    case 'μg':
    case 'ug':
      return 'mcg';
    case 'iu':
      return 'IU';
    case 'ml':
      return 'ml';
    case 'l':
      return 'l';
    case 'unit':
      return 'unit';
    default:
      return unit?.trim().isNotEmpty == true ? unit!.trim() : 'mg';
  }
}

/// Whether quantities can be added without changing their meaning.
bool compatibleSupplementUnits(String a, String b) {
  a = normalizeSupplementUnit(a);
  b = normalizeSupplementUnit(b);
  if (a == b) return true;
  return ({'g', 'mg', 'mcg'}.contains(a) && {'g', 'mg', 'mcg'}.contains(b)) ||
      ({'l', 'ml'}.contains(a) && {'l', 'ml'}.contains(b));
}

/// Keep small doses intact when reopening a log for editing.
String formatSupplementDose(double value) =>
    value.toString().replaceFirst(RegExp(r'\.0$'), '');
