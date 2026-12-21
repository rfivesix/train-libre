import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:train_libre/features/supplements/catalog/supplement_recommendation.dart';

void main() {
  final approved = {
    'status': 'approved',
    'reviewer': 'Reviewer',
    'reviewed_at': '2026-01-01',
  };
  final unreviewed = {
    'status': 'unreviewed',
    'reviewer': null,
    'reviewed_at': null,
  };

  Map<String, dynamic> validSubstance({
    List<String> types = const ['dietary_supplement'],
    List<String> tags = const [],
    String status = 'published',
    String method = 'per_kg_body_weight',
    double amount = 0.1,
    String unit = 'g',
    String? basis = 'substance',
    Map<String, dynamic>? applicability,
    Map<String, dynamic>? clinicalReview,
    Map<String, dynamic>? legalReview,
    List<String> jurisdictions = const ['DE'],
    List<String> sourceIds = const ['src-1'],
    Map<String, dynamic>? schedule,
  }) => {
    'id': 'example',
    'status': status,
    'types': types,
    'classification_tags': tags,
    'recommendations': [
      {
        'id': 'tpl-1',
        'version': 1,
        'method': method,
        'amount': amount,
        'unit': unit,
        'frequency': 'daily',
        'basis': ?basis,
        'schedule': ?schedule,
        'applicability':
            applicability ??
            {
              'adult_only': true,
              'requires_body_weight': method == 'per_kg_body_weight',
              'min_weight_kg': 30,
              'max_weight_kg': 250,
              'requires_individual_assessment': false,
            },
        'clinical_review': clinicalReview ?? approved,
        'legal_review': legalReview ?? approved,
        'jurisdictions': jurisdictions,
        'conditions': 'Approved test template.',
        'source_ids': sourceIds,
      },
    ],
  };

  test('fails closed unless all clinical, legal, jurisdiction, and applicability gates pass', () {
    // Missing structured applicability fails closed.
    expect(
      SupplementRecommendation.resolve(
        substance: {
          'status': 'published',
          'types': ['dietary_supplement'],
          'classification_tags': <String>[],
          'recommendations': [
            {
              'clinical_review': approved,
              'legal_review': approved,
              'jurisdictions': ['DE'],
              'amount': 0.1,
              'method': 'per_kg_body_weight',
              'unit': 'g',
              'source_ids': ['src-1'],
            },
          ],
        },
        jurisdiction: 'DE',
        weightKg: 80,
        confirmedAdult: true,
      ),
      isNull,
    );

    // Unreviewed clinical or legal review fails closed.
    expect(
      SupplementRecommendation.resolve(
        substance: validSubstance(clinicalReview: unreviewed),
        jurisdiction: 'DE',
        weightKg: 80,
        confirmedAdult: true,
      ),
      isNull,
    );

    // Medical / PED advice classification blocks automatic suggestions even if approved.
    expect(
      SupplementRecommendation.resolve(
        substance: validSubstance(
          types: ['hormone', 'drug'],
          tags: ['performance_enhancing_drug'],
        ),
        jurisdiction: 'DE',
        weightKg: 80,
        confirmedAdult: true,
      ),
      isNull,
    );

    // Unknown or mismatched jurisdiction fails closed.
    expect(
      SupplementRecommendation.resolve(
        substance: validSubstance(jurisdictions: ['DE']),
        jurisdiction: null,
        weightKg: 80,
        confirmedAdult: true,
      ),
      isNull,
    );
    expect(
      SupplementRecommendation.resolve(
        substance: validSubstance(jurisdictions: ['DE']),
        jurisdiction: 'US',
        weightKg: 80,
        confirmedAdult: true,
      ),
      isNull,
    );

    // Requires individual assessment or unconfirmed adult fails closed.
    expect(
      SupplementRecommendation.resolve(
        substance: validSubstance(
          applicability: {
            'adult_only': true,
            'requires_individual_assessment': true,
          },
        ),
        jurisdiction: 'DE',
        weightKg: 80,
        confirmedAdult: true,
      ),
      isNull,
    );
    expect(
      SupplementRecommendation.resolve(
        substance: validSubstance(),
        jurisdiction: 'DE',
        weightKg: 80,
        confirmedAdult: false,
      ),
      isNull,
    );

    // Non-substance basis (elemental / active_ingredient) fails closed.
    expect(
      SupplementRecommendation.resolve(
        substance: validSubstance(basis: 'elemental'),
        jurisdiction: 'DE',
        weightKg: 80,
        confirmedAdult: true,
      ),
      isNull,
    );

    // Missing or out-of-range weight fails closed.
    expect(
      SupplementRecommendation.resolve(
        substance: validSubstance(),
        jurisdiction: 'DE',
        weightKg: 25,
        confirmedAdult: true,
      ),
      isNull,
    );
  });

  test(
    'resolves verified approved templates with normalized units and schedule',
    () {
      final perKg = SupplementRecommendation.resolve(
        substance: validSubstance(
          method: 'per_kg_body_weight',
          amount: 0.1,
          unit: 'g',
        ),
        jurisdiction: 'de',
        weightKg: 75.5,
        confirmedAdult: true,
      );
      expect(perKg, isNotNull);
      expect(perKg!.amount, 7.55);
      expect(perKg.unit, 'g');
      expect(perKg.schedule.kind, 'daily');
      expect(perKg.templateId, 'tpl-1');

      final fixedInterval = SupplementRecommendation.resolve(
        substance: validSubstance(
          method: 'fixed',
          amount: 400,
          unit: 'iu',
          schedule: {'kind': 'interval', 'interval_days': 2},
        ),
        jurisdiction: 'DE',
        confirmedAdult: true,
      );
      expect(fixedInterval, isNotNull);
      expect(fixedInterval!.amount, 400.0);
      expect(fixedInterval.unit, 'IU');
      expect(fixedInterval.schedule.kind, 'interval');
      expect(fixedInterval.schedule.intervalDays, 2);
      expect(fixedInterval.schedule.startDate, isNotNull);
      expect(fixedInterval.schedule.isDue(DateTime.now()), isTrue);

      final weekdays = SupplementRecommendation.resolve(
        substance: validSubstance(
          method: 'fixed',
          schedule: {
            'kind': 'weekdays',
            'weekdays': [1, 3],
          },
        ),
        jurisdiction: 'DE',
        confirmedAdult: true,
      );
      expect(weekdays!.schedule.isDue(DateTime(2026, 12, 14)), isTrue);
      expect(weekdays.schedule.isDue(DateTime(2026, 12, 15)), isFalse);
      expect(
        SupplementRecommendation.resolve(
          substance: validSubstance(
            method: 'fixed',
            schedule: {'kind': 'weekdays'},
          ),
          jurisdiction: 'DE',
          confirmedAdult: true,
        ),
        isNull,
      );
    },
  );

  test(
    'all 40 bundled catalog entries currently fail closed without human review',
    () {
      final db = sqlite3.open(
        'assets/db/opensupplementdb.sqlite',
        mode: OpenMode.readOnly,
      );
      addTearDown(db.close);
      final rows = db.select('SELECT id, record_json FROM substances');
      expect(rows.length, 40);
      for (final row in rows) {
        final substance =
            jsonDecode(row['record_json'] as String) as Map<String, dynamic>;
        expect(
          SupplementRecommendation.resolve(
            substance: substance,
            jurisdiction: 'DE',
            weightKg: 80,
            confirmedAdult: true,
          ),
          isNull,
          reason: '${row['id']} must fail closed until reviewed',
        );
      }
    },
  );
}
