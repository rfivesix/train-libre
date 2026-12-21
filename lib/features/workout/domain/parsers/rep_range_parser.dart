/// Represents a parsed rep range with minimum and maximum repetitions.
typedef RepRange = ({int min, int max});

/// Parses a target reps string into a [RepRange].
///
/// Supported formats:
/// - Range with hyphen: "8-12" -> (min: 8, max: 12)
/// - Range with en-dash: "8–12" -> (min: 8, max: 12)
/// - Surrounding/inner whitespace: " 8 - 12 " or " 8 – 12 " -> (min: 8, max: 12)
/// - Single value: "8" -> (min: 8, max: 8)
///
/// Returns `null` on invalid or empty formats (e.g. "", "8-12-16", "8-", "-12", "abc", null).
RepRange? parseRepRange(String? input) {
  if (input == null) return null;
  final trimmed = input.trim();
  if (trimmed.isEmpty) return null;

  // Single integer check: e.g. "8"
  final singleInt = int.tryParse(trimmed);
  if (singleInt != null && singleInt > 0) {
    return (min: singleInt, max: singleInt);
  }

  // Check for hyphen or en-dash (\u2013)
  final parts = trimmed.split(RegExp(r'[-–]'));
  if (parts.length != 2) {
    return null;
  }

  final minStr = parts[0].trim();
  final maxStr = parts[1].trim();

  final minVal = int.tryParse(minStr);
  final maxVal = int.tryParse(maxStr);

  if (minVal == null || maxVal == null) {
    return null;
  }

  if (minVal <= 0 || maxVal <= 0 || minVal > maxVal) {
    return null;
  }

  return (min: minVal, max: maxVal);
}

/// Formats positive [min] and [max] repetition targets into canonical storage
/// text (`"8-12"` for a range, `"10"` for a single value, or `null` if empty).
String? formatRepTarget({int? min, int? max}) {
  final validMin = (min != null && min > 0) ? min : null;
  final validMax = (max != null && max > 0) ? max : null;
  if (validMin == null && validMax == null) return null;
  if (validMin != null && validMax != null) {
    if (validMin > validMax) return null;
    return validMin == validMax ? '$validMin' : '$validMin-$validMax';
  }
  return '${validMin ?? validMax}';
}

/// Resolves a [RepRange] from explicit bounds first, falling back to [targetReps].
RepRange? resolveRepRange({
  String? targetReps,
  int? targetRepMin,
  int? targetRepMax,
}) {
  if (targetRepMin != null &&
      targetRepMax != null &&
      targetRepMin > 0 &&
      targetRepMax >= targetRepMin) {
    return (min: targetRepMin, max: targetRepMax);
  }
  return parseRepRange(targetReps);
}
