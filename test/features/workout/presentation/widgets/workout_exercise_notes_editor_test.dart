import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:train_libre/features/workout/presentation/widgets/workout_exercise_notes_editor.dart';
import 'package:train_libre/generated/app_localizations.dart';
import 'package:train_libre/l10n/app_localization_delegates.dart';
import 'package:train_libre/widgets/common/app_button.dart';

void main() {
  testWidgets('add opens workout note editor directly and returns text', (
    tester,
  ) async {
    String? result;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: appLocalizationDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await showWorkoutExerciseNoteEditor(context);
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.byType(TextField), findsOneWidget);
    expect(find.text('Workout Note'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Keep elbows tucked');
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.tap(
      find.byWidgetPredicate(
        (widget) =>
            widget is AppButton && widget.variant == AppButtonVariant.primary,
      ),
    );
    await tester.pumpAndSettle();
    expect(result, 'Keep elbows tucked');
    expect(find.text('Open'), findsOneWidget);
  });
  testWidgets('a note that exceeds the limit stays in the editor', (
    tester,
  ) async {
    String? result;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: appLocalizationDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await showWorkoutExerciseNoteEditor(
                  context,
                  validate: (note) => note.length > 3 ? 'Too long' : null,
                );
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'long');
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    final save = find.byWidgetPredicate(
      (widget) =>
          widget is AppButton && widget.variant == AppButtonVariant.primary,
    );
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.text('Too long'), findsOneWidget);
    expect(result, isNull);
    await tester.enterText(find.byType(TextField), 'ok');
    tester.testTextInput.hide();
    await tester.pumpAndSettle();
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(result, 'ok');
  });
  testWidgets('note type menu returns the selected type', (tester) async {
    String? selected;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: appLocalizationDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                selected = await showWorkoutExerciseNoteTypeMenu(
                  context,
                  currentType: 'workout',
                  canPinExercise: true,
                  canPinRoutine: true,
                  exerciseAvailable: true,
                  routineAvailable: true,
                );
              },
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    expect(find.text('Note type'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    await tester.tap(find.text('Pinned Exercise Note'));
    await tester.pumpAndSettle();
    expect(selected, 'exercise');
  });
}
