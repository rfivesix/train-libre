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
  test('sparse history at similar times falls back to recency', () {
    expect(ranked([use('old', 2), use('new', 1)]).first.barcode, 'new');
    expect(ranked([]), isEmpty);
  });
  test(
    'morning habits and pairings stay out of evening and night suggestions',
    () {
      final history = [
        for (var d = 1; d <= 21; d++) ...[
          use('coffee', d),
          use('energy', d, hour: 10),
          use('toast', d),
        ],
      ];
      for (final hour in [20, 1]) {
        final result = rankFoods(
          history,
          target: DateTime(2026, 12, 14, hour),
          meal: 'breakfast',
          pairedWith: 'toast',
        );
        expect(result, isEmpty);
      }
      expect(
        ranked(
          history,
          pairedWith: 'toast',
        ).where((e) => e.companion).map((e) => e.barcode),
        contains('coffee'),
      );
    },
  );
  test(
    'late habits cross midnight and can include coffee for night workers',
    () {
      final result = rankFoods(
        [
          use('coffee', 1, hour: 23),
          use('coffee', 2, hour: 23),
          for (var d = 3; d < 30; d++) use('earlier', d, hour: 22),
        ],
        target: DateTime(2026, 12, 14, 1),
        meal: 'snack',
      );
      expect(result.first.barcode, 'coffee');
    },
  );
  test('a rare outlier does not make a breakfast staple a dinner favorite', () {
    final result = ranked([
      use('outlier', 1),
      use('regular', 2),
      for (int d = 3; d < 25; d++) use('outlier', d, hour: 20),
    ]);
    expect(result.first.barcode, 'regular');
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
