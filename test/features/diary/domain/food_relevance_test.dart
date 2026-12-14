import 'package:flutter_test/flutter_test.dart';
import 'package:train_libre/features/diary/domain/food_relevance.dart';

void main() {
  final target = DateTime(2026, 12, 14, 8);
  FoodUsage use(
    String barcode,
    int days, {
    int hour = 8,
    String meal = 'breakfast',
  }) =>
      (barcode: barcode, time: DateTime(2026, 12, 14 - days, hour), meal: meal);
  List<RankedFood> ranked(List<FoodUsage> entries, {String? pairedWith}) =>
      rankFoods(
        entries..sort((a, b) => b.time.compareTo(a.time)),
        target: target,
        meal: 'breakfast',
        pairedWith: pairedWith,
      );
  test('sparse history falls back to recency', () {
    expect(
      ranked([use('old', 2), use('new', 1, hour: 20)]).first.barcode,
      'new',
    );
    expect(ranked([]), isEmpty);
  });
  test('learns meal, weekday and time across distinct days', () {
    final entries = [
      for (final d in [7, 14, 21, 28]) ...[
        use('regular', d),
        use('other weekday', d - 1),
        use('evening', d, hour: 20),
        use('other meal', d, meal: 'lunch'),
      ],
    ];
    expect(ranked(entries).first.barcode, 'regular');
  });
  test('recurring products beat one-off recent foods', () {
    expect(
      ranked([use('recent', 1), for (int i = 2; i < 14; i++) use('regular', i)])
          .first
          .barcode,
      'regular',
    );
  });
  test('learns a common pairing without suggesting existing food', () {
    final history = [
      for (int d = 1; d <= 6; d++) ...[
        use('oats', d),
        if (d <= 3) use('milk', d),
        if (d <= 2) use('fruit', d),
        use('bread', d, meal: 'lunch'),
      ],
    ];
    final result = ranked([...history, use('oats', 0)]);
    expect(result.first.barcode, 'milk');
    expect(result.where((e) => e.companion).single.barcode, 'milk');
    expect(
      ranked([
        ...history,
        use('milk', 0),
      ], pairedWith: 'oats').where((e) => e.companion),
      isEmpty,
    );
    expect(
      ranked([
        ...history,
        use('oats', 7),
      ], pairedWith: 'oats').where((e) => e.companion),
      isEmpty,
    );
  });
  test('split portions do not count as separate pairings', () {
    expect(
      ranked([
        for (int i = 0; i < 5; i++) ...[use('a', 1), use('b', 1)],
      ], pairedWith: 'a').where((e) => e.companion),
      isEmpty,
    );
  });
}
