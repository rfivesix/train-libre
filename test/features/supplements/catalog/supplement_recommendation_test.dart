import 'package:flutter_test/flutter_test.dart';
import 'package:train_libre/features/supplements/catalog/supplement_recommendation.dart';

void main() {
  test('reviewed templates remain disabled without verified applicability', () {
    final review = {
      'status': 'approved',
      'reviewer': 'Reviewer',
      'reviewed_at': '2026-01-01',
    };
    final substance = <String, dynamic>{
      'recommendations': [
        {
          'clinical_review': review,
          'legal_review': review,
          'jurisdictions': ['DE'],
          'amount': 0.1,
          'method': 'per_kg_body_weight',
          'unit': 'g',
        },
      ],
    };
    expect(
      SupplementRecommendation.resolve(
        substance: substance,
        jurisdiction: 'DE',
        weightKg: 80,
      ),
      isNull,
    );
  });
}
