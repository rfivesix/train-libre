import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:train_libre/features/diary/presentation/widgets/nutrition_metric_grid.dart';
import 'package:train_libre/widgets/common/value_summary_card.dart';

void main() {
  testWidgets('keeps two columns with an unpaired metric on the last row', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: NutritionMetricGrid(
            metrics: const [
              NutritionMetric('Protein', 1, null, 'g', Colors.blue),
              NutritionMetric('Fat', 2, null, 'g', Colors.red),
              NutritionMetric('Fiber', 3, null, 'g', Colors.green),
            ],
          ),
        ),
      ),
    );
    final cards = find.byType(ValueSummaryCard);
    expect(cards, findsNWidgets(3));
    expect(
      tester.getTopLeft(cards.at(0)).dy,
      tester.getTopLeft(cards.at(1)).dy,
    );
    expect(
      tester.getTopLeft(cards.at(2)).dy,
      greaterThan(tester.getTopLeft(cards.at(0)).dy),
    );
    expect(
      tester.getSize(cards.at(2)).width,
      tester.getSize(cards.at(0)).width,
    );
  });
}
