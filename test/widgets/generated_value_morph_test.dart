import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:train_libre/features/diary/presentation/widgets/ai_neural_cloud_orb_widget.dart';
import 'package:train_libre/features/workout/presentation/widgets/generated_value_morph.dart';

class _MorphState {
  final String value;
  final String? suggestionKey;

  const _MorphState(this.value, this.suggestionKey);
}

void main() {
  testWidgets(
    'first suggestion has no blank phase and leaves the input built once',
    (tester) async {
      var builds = 0;
      await tester.pumpWidget(
        MaterialApp(
          home: Center(
            child: GeneratedValueMorph(
              suggestionKey: 'first',
              value: '10',
              accentColor: Colors.black,
              restingColor: Colors.grey,
              morphTextStyle: const TextStyle(fontSize: 18),
              childBuilder: (color) {
                builds++;
                return Text('10', style: TextStyle(color: color));
              },
            ),
          ),
        ),
      );
      expect(find.byType(AiNeuralCloudOrbWidget), findsOneWidget);
      for (var i = 0; i < 40; i++) {
        await tester.pump(const Duration(milliseconds: 16));
      }
      expect(builds, 1);
      expect(find.byType(AiNeuralCloudOrbWidget), findsNothing);
      expect(find.text('10'), findsOneWidget);
      expect(tester.binding.transientCallbackCount, 0);
    },
  );

  testWidgets(
    'reduced motion settles a replacement immediately and skips subsequent morphs',
    (tester) async {
      Widget host(String value, bool reduced) => MaterialApp(
        home: MediaQuery(
          data: MediaQueryData(disableAnimations: reduced),
          child: Center(
            child: GeneratedValueMorph(
              suggestionKey: value,
              value: value,
              accentColor: Colors.black,
              restingColor: Colors.grey,
              morphTextStyle: const TextStyle(fontSize: 18),
              childBuilder: (color) =>
                  Text(value, style: TextStyle(color: color)),
            ),
          ),
        ),
      );
      await tester.pumpWidget(host('10', false));
      await tester.pumpWidget(host('11', false));
      await tester.pump(const Duration(milliseconds: 80));
      expect(
        find.byKey(const ValueKey('generated-value-morph-outgoing')),
        findsOneWidget,
      );
      await tester.pumpWidget(host('11', true));
      await tester.pumpWidget(host('12', true));
      await tester.pump();
      expect(
        find.byKey(const ValueKey('generated-value-morph-outgoing')),
        findsNothing,
      );
      expect(find.byType(AiNeuralCloudOrbWidget), findsNothing);
      expect(
        tester
            .widget<Opacity>(
              find
                  .ancestor(of: find.text('12'), matching: find.byType(Opacity))
                  .first,
            )
            .opacity,
        1,
      );
      expect(tester.binding.transientCallbackCount, 0);
    },
  );

  testWidgets('editing a generated value retains input focus', (tester) async {
    final state = ValueNotifier(const _MorphState('11', 'suggestion'));
    final focusNode = FocusNode();
    addTearDown(() {
      state.dispose();
      focusNode.dispose();
    });

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ValueListenableBuilder<_MorphState>(
            valueListenable: state,
            builder: (context, current, _) => GeneratedValueMorph(
              suggestionKey: current.suggestionKey,
              value: current.value,
              accentColor: Colors.white,
              restingColor: Colors.white,
              morphTextStyle: const TextStyle(fontSize: 18),
              childBuilder: (color) => TextFormField(
                focusNode: focusNode,
                initialValue: current.value,
                style: TextStyle(color: color),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 800));

    await tester.tap(find.byType(TextFormField));
    expect(focusNode.hasFocus, isTrue);

    // This reproduces removing the first digit: the live row clears its
    // suggestion key as soon as an edit begins.
    state.value = const _MorphState('1', null);
    await tester.pump();

    expect(focusNode.hasFocus, isTrue);
  });

  testWidgets('pixel morph survives a generated-value replacement', (
    tester,
  ) async {
    final state = ValueNotifier(const _MorphState('10', null));
    addTearDown(state.dispose);

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        home: Scaffold(
          // A live workout puts its rows in a sliver and only constrains their
          // height through the input itself. This catches accidental expanding
          // Stack/CustomPaint layouts that a fixed test box would hide.
          body: ListView(
            children: [
              Row(
                children: [
                  Expanded(
                    child: ValueListenableBuilder<_MorphState>(
                      valueListenable: state,
                      builder: (context, current, _) => GeneratedValueMorph(
                        suggestionKey: current.suggestionKey,
                        value: current.value,
                        accentColor: Colors.white,
                        restingColor: Colors.white,
                        morphTextStyle: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        childBuilder: (color) => TextFormField(
                          initialValue: current.value,
                          style: TextStyle(color: color),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    await tester.pump();

    state.value = const _MorphState('11', 'first-suggestion');
    await tester.pump();
    // The first phase proves that the old glyph's pixels are actually visible
    // while travelling into the shared circle.
    await tester.pump(const Duration(milliseconds: 100));
    await expectLater(
      find.byType(Scaffold),
      matchesGoldenFile('goldens/generated_value_morph_pixels.png'),
    );
    // At 400 ms the cloud is in its fully formed, flowing middle state rather
    // than either circle edge.
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
    await expectLater(
      find.byType(Scaffold),
      matchesGoldenFile('goldens/generated_value_morph_midpoint.png'),
    );

    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
    // At rest only the real TextFormField remains. A retained pixel painter
    // would render a second, vertically offset copy of the number.
    expect(
      find.byKey(const ValueKey('generated-value-morph-outgoing')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('generated-value-morph-incoming')),
      findsNothing,
    );
  });
}
