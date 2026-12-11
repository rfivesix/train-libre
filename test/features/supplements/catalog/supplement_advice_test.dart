import 'package:flutter_test/flutter_test.dart';
import 'package:train_libre/features/supplements/catalog/supplement_advice.dart';

void main() {
  test('medical classifications override supplement classifications', () {
    expect(
      supplementAdvice({
        'types': ['dietary_supplement'],
        'classification_tags': ['prescription_drug'],
      }),
      SupplementAdvice.medical,
    );
    expect(
      supplementAdvice({
        'types': ['hormone', 'drug'],
        'classification_tags': ['performance_enhancing_drug'],
      }),
      SupplementAdvice.medical,
    );
    expect(
      supplementAdvice({
        'types': ['dietary_supplement', 'drug'],
      }),
      SupplementAdvice.none,
    );
    expect(
      supplementAdvice({
        'types': ['dietary_supplement'],
      }),
      SupplementAdvice.none,
    );
    expect(supplementAdvice({}), SupplementAdvice.unknown);
  });
}
