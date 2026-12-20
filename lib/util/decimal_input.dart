/// Decimal input from local keyboards. Separators are never grouping marks.
double? parseDecimalInput(String text) {
  final value = double.tryParse(text.trim().replaceAll(',', '.'));
  return value != null && value.isFinite ? value : null;
}
