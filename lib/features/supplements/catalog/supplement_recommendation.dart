/// Catalog recommendations remain disabled until a template's population,
/// clinical conditions and jurisdiction can be assessed for the user.
class SupplementRecommendation {
  const SupplementRecommendation({required this.amount, required this.unit});

  final double amount;
  final String unit;

  static SupplementRecommendation? resolve({
    required Map<String, dynamic> substance,
    required String? jurisdiction,
    double? weightKg,
  }) {
    // Review metadata and country alone cannot establish applicability. The
    // existing catalog expresses population and conditions as free text.
    return null;
  }
}
