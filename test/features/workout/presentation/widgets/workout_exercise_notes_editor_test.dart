import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:train_libre/features/workout/presentation/widgets/workout_exercise_notes_editor.dart';
import 'package:train_libre/generated/app_localizations.dart';
import 'package:train_libre/l10n/app_localization_delegates.dart';
import 'package:train_libre/widgets/common/app_button.dart';

void main() {
  testWidgets('selecting workout note opens editor and returns saved text', (
    tester,
  ) async {
    ({String scope, String note})? result;
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: appLocalizationDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await showWorkoutExerciseNotesEditor(
                  context,
                  canEditRoutineNote: true,
                  workoutNote: 'Previous note',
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
    await tester.tap(find.text('Workout Note'));
    await tester.pumpAndSettle();
    expect(find.text('Previous note'), findsOneWidget);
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
    expect(result, (scope: 'workout', note: 'Keep elbows tucked'));
    expect(find.text('Open'), findsOneWidget);
  });
}
