import '../../../util/util_convert.dart';
import '../domain/models/supplement_schedule.dart';
import 'supplement_advice.dart';

/// Resolves data-driven catalog recommendations strictly fail-closed: a
/// template activates only when advice classification, publication status,
/// clinical and legal reviews, explicit jurisdiction, tracking basis, and
/// applicability criteria are all satisfied.
class SupplementRecommendation {
  const SupplementRecommendation({
    required this.amount,
    required this.unit,
    this.schedule = const SupplementSchedule(),
    this.templateId,
    this.templateVersion,
    this.conditions,
    this.basis,
    this.sourceIds = const [],
  });

  final double amount;
  final String unit;
  final SupplementSchedule schedule;
  final String? templateId;
  final int? templateVersion;
  final String? conditions;
  final String? basis;
  final List<String> sourceIds;

  static final RegExp _countryCode = RegExp(r'^[A-Z]{2}$');

  static bool _isApprovedReview(Object? raw) {
    if (raw is! Map<String, dynamic>) return false;
    if (raw['status'] != 'approved') return false;
    final reviewer = raw['reviewer'];
    final reviewedAt = raw['reviewed_at'];
    if (reviewer is! String || reviewer.trim().isEmpty) return false;
    if (reviewedAt is! String || DateTime.tryParse(reviewedAt) == null) {
      return false;
    }
    return true;
  }

  static SupplementSchedule? _parseSchedule(Map<String, dynamic> template) {
    final raw = template['schedule'];
    if (raw is Map<String, dynamic>) {
      final kind = raw['kind'];
      switch (kind) {
        case 'daily':
          return const SupplementSchedule(kind: 'daily');
        case 'weekdays':
          final days = raw['weekdays'];
          if (days is! List ||
              days.isEmpty ||
              days.any((d) => d is! int || d < 1 || d > 7)) {
            return null;
          }
          var mask = 0;
          for (final day in days) {
            mask |= 1 << ((day as int) - 1);
          }
          return SupplementSchedule(kind: 'weekdays', weekdays: mask);
        case 'as_needed':
          return const SupplementSchedule(kind: 'as_needed');
        case 'interval':
          final days = raw['interval_days'];
          if (days is! int || days < 2) return null;
          final now = DateTime.now();
          return SupplementSchedule(
            kind: 'interval',
            intervalDays: days,
            startDate: DateTime(now.year, now.month, now.day),
          );
        default:
          return null;
      }
    }
    if (template['frequency'] == 'daily') {
      return const SupplementSchedule(kind: 'daily');
    }
    return null;
  }

  /// Jurisdictions with complete reviews, presented only as user choices.
  static List<String> availableJurisdictions(Map<String, dynamic> substance) {
    if (supplementAdvice(substance) != SupplementAdvice.none ||
        substance['status'] != 'published') {
      return const [];
    }
    final result = <String>{};
    for (final t
        in (substance['recommendations'] as List? ?? [])
            .whereType<Map<String, dynamic>>()) {
      if (!_isApprovedReview(t['clinical_review']) ||
          !_isApprovedReview(t['legal_review'])) {
        continue;
      }
      if (t['applicability'] is! Map ||
          t['applicability']['requires_individual_assessment'] != false) {
        continue;
      }
      result.addAll(
        (t['jurisdictions'] as List? ?? []).whereType<String>().where(
          (s) => _countryCode.hasMatch(s),
        ),
      );
    }
    return result.toList()..sort();
  }

  static SupplementRecommendation? resolve({
    required Map<String, dynamic> substance,
    required String? jurisdiction,
    double? weightKg,
    bool confirmedAdult = false,
  }) {
    final status = substance['status'];
    if (status != 'published') return null;
    if (supplementAdvice(substance) != SupplementAdvice.none) return null;

    final normalizedJurisdiction = jurisdiction?.trim().toUpperCase();
    if (normalizedJurisdiction == null ||
        !_countryCode.hasMatch(normalizedJurisdiction)) {
      return null;
    }

    final templates = (substance['recommendations'] as List? ?? [])
        .whereType<Map<String, dynamic>>();
    for (final template in templates) {
      if (!_isApprovedReview(template['clinical_review']) ||
          !_isApprovedReview(template['legal_review'])) {
        continue;
      }

      final jurisdictions = (template['jurisdictions'] as List? ?? [])
          .whereType<String>();
      if (!jurisdictions.contains(normalizedJurisdiction)) continue;

      final sourceIds = (template['source_ids'] as List? ?? [])
          .whereType<String>()
          .where((id) => id.trim().isNotEmpty)
          .toList();
      if (sourceIds.isEmpty) continue;

      final basis = template['basis'] as String?;
      if (basis != null && basis != 'substance') continue;

      final applicability = template['applicability'];
      if (applicability is! Map<String, dynamic>) continue;
      if (applicability['requires_individual_assessment'] != false) continue;
      if (applicability['adult_only'] == true && !confirmedAdult) continue;
      if (applicability['requires_body_weight'] == true &&
          (weightKg == null || !weightKg.isFinite || weightKg <= 0)) {
        continue;
      }

      final rawAmount = template['amount'];
      if (rawAmount is! num || !rawAmount.isFinite || rawAmount <= 0) continue;

      final double resolvedAmount;
      switch (template['method']) {
        case 'fixed':
          resolvedAmount = double.parse(rawAmount.toStringAsFixed(2));
          break;
        case 'per_kg_body_weight':
          if (weightKg == null || !weightKg.isFinite || weightKg <= 0) continue;
          final minWeight = applicability['min_weight_kg'];
          final maxWeight = applicability['max_weight_kg'];
          if (minWeight is num && weightKg < minWeight.toDouble()) continue;
          if (maxWeight is num && weightKg > maxWeight.toDouble()) continue;
          resolvedAmount = double.parse(
            (weightKg * rawAmount.toDouble()).toStringAsFixed(2),
          );
          break;
        default:
          continue;
      }

      final rawUnit = (template['unit'] as String?)?.toLowerCase();
      if (rawUnit == null ||
          !const {'mg', 'g', 'mcg', 'iu'}.contains(rawUnit)) {
        continue;
      }
      final resolvedUnit = normalizeSupplementUnit(rawUnit);

      final schedule = _parseSchedule(template);
      if (schedule == null) continue;

      return SupplementRecommendation(
        amount: resolvedAmount,
        unit: resolvedUnit,
        schedule: schedule,
        templateId: template['id'] as String?,
        templateVersion: template['version'] as int?,
        conditions: template['conditions'] as String?,
        basis: basis ?? 'substance',
        sourceIds: sourceIds,
      );
    }

    return null;
  }
}
