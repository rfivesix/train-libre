import 'package:flutter_test/flutter_test.dart';
import 'package:train_libre/features/workout/domain/parsers/rep_range_parser.dart';

void main() {
  group('parseRepRange', () {
    test('parses hyphenated range "8-12"', () {
      final result = parseRepRange('8-12');
      expect(result, isNotNull);
      expect(result!.min, 8);
      expect(result.max, 12);
    });

    test('parses en-dash range "8–12"', () {
      final result = parseRepRange('8\u201312');
      expect(result, isNotNull);
      expect(result!.min, 8);
      expect(result.max, 12);
    });

    test('handles outer and inner whitespace', () {
      final result1 = parseRepRange('  8 - 12  ');
      expect(result1, isNotNull);
      expect(result1!.min, 8);
      expect(result1.max, 12);

      final result2 = parseRepRange(' 8 \u2013 12 ');
      expect(result2, isNotNull);
      expect(result2!.min, 8);
      expect(result2.max, 12);
    });

    test('parses single number "8" as (8, 8)', () {
      final result = parseRepRange('8');
      expect(result, isNotNull);
      expect(result!.min, 8);
      expect(result.max, 8);

      final resultSpaced = parseRepRange('  15  ');
      expect(resultSpaced, isNotNull);
      expect(resultSpaced!.min, 15);
      expect(resultSpaced.max, 15);
    });

    test('returns null for invalid or unparseable formats', () {
      expect(parseRepRange(null), isNull);
      expect(parseRepRange(''), isNull);
      expect(parseRepRange('   '), isNull);
      expect(parseRepRange('8-'), isNull);
      expect(parseRepRange('-12'), isNull);
      expect(parseRepRange('8-12-16'), isNull);
      expect(parseRepRange('abc'), isNull);
      expect(parseRepRange('8-abc'), isNull);
      expect(parseRepRange('abc-12'), isNull);
      expect(parseRepRange('0'), isNull);
      expect(parseRepRange('-5'), isNull);
      expect(parseRepRange('12-8'), isNull); // min > max
    });
  });

  group('formatRepTarget & resolveRepRange', () {
    test('formats ranges, single values, and empty bounds', () {
      expect(formatRepTarget(min: 8, max: 12), '8-12');
      expect(formatRepTarget(min: 10, max: 10), '10');
      expect(formatRepTarget(min: 20, max: null), '20');
      expect(formatRepTarget(min: null, max: 15), '15');
      expect(formatRepTarget(min: null, max: null), isNull);
      expect(formatRepTarget(min: 0, max: null), isNull);
      expect(formatRepTarget(min: 12, max: 8), isNull);
    });

    test('resolves explicit bounds before falling back to targetReps', () {
      expect(
        resolveRepRange(targetReps: '6-8', targetRepMin: 10, targetRepMax: 12),
        (min: 10, max: 12),
      );
      expect(resolveRepRange(targetReps: '8-12'), (min: 8, max: 12));
      expect(resolveRepRange(targetReps: '10'), (min: 10, max: 10));
      expect(resolveRepRange(targetReps: '02:00'), isNull);
    });
  });
}
