/// Classifies catalog guidance without making jurisdiction-specific legal claims.
enum SupplementAdvice { medical, none, unknown }

SupplementAdvice supplementAdvice(Map<String, dynamic> substance) {
  final types = (substance['types'] as List? ?? []).whereType<String>().toSet();
  final tags = (substance['classification_tags'] as List? ?? [])
      .whereType<String>()
      .toSet();
  if (tags.intersection({
        'prescription_drug',
        'performance_enhancing_drug',
        'anabolic_agent',
      }).isNotEmpty ||
      (types.contains('drug') && !types.contains('dietary_supplement'))) {
    return SupplementAdvice.medical;
  }
  if (types.contains('dietary_supplement')) return SupplementAdvice.none;
  return SupplementAdvice.unknown;
}
