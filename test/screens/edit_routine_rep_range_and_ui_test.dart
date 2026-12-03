import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:train_libre/data/database_helper.dart';
import 'package:train_libre/data/drift_database.dart' as db;
import 'package:train_libre/features/workout/data/sources/workout_local_data_source.dart';
import 'package:train_libre/features/workout/domain/models/set_template.dart';
import 'package:train_libre/features/workout/presentation/edit_routine_screen.dart';
import 'package:train_libre/features/workout/presentation/widgets/add_set_button.dart';
import 'package:train_libre/features/workout/presentation/widgets/routine_set_row_widget.dart';
import 'package:train_libre/features/workout/presentation/widgets/set_row_style.dart';
import 'package:train_libre/generated/app_localizations.dart';
import 'package:train_libre/services/experience_level_service.dart';
import 'package:train_libre/services/theme_service.dart';
import 'package:train_libre/services/unit_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late db.AppDatabase database;
  late WorkoutLocalDataSource source;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    database = db.AppDatabase(NativeDatabase.memory());
    DatabaseHelper.setDriftDb(database);
    source = WorkoutLocalDataSource.forTesting(database);

    await database
        .into(database.exercises)
        .insert(
          db.ExercisesCompanion.insert(
            id: const Value('bench-uuid'),
            isCustom: const Value(true),
            source: const Value('user'),
            categoryName: const Value('Strength'),
            trackingType: const Value('weight_reps'),
          ),
        );
    await database
        .into(database.exerciseTranslations)
        .insert(
          db.ExerciseTranslationsCompanion.insert(
            exerciseId: 'bench-uuid',
            languageCode: 'en',
            name: 'Bench Press',
          ),
        );
  });

  tearDown(() async {
    await database.close();
  });

  Widget wrap(
    Widget child, {
    ExperienceLevelService? experienceLevelService,
  }) => MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => ThemeService()),
      ChangeNotifierProvider(create: (_) => UnitService()),
      ChangeNotifierProvider.value(
        value: experienceLevelService ?? ExperienceLevelService(),
      ),
    ],
    child: MaterialApp(
      locale: const Locale('en'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: child,
    ),
  );

  Future<int> createBenchRoutine({
    required List<SetTemplate> templates,
    String? notes,
    int? pauseSeconds,
  }) async {
    final routine = await source.createRoutine('Push');
    final re = await source.addExerciseToRoutine(
      routine.id!,
      1,
      initialSetCount: 0,
    );
    await source.replaceSetTemplatesForExercise(re!.id!, templates);
    if (notes != null) {
      await source.updateRoutineExerciseNotes(re.id!, notes);
    }
    if (pauseSeconds != null) {
      await source.updatePauseTime(re.id!, pauseSeconds);
    }
    return routine.id!;
  }

  testWidgets(
    'matches Live Workout details UI and preserves Rep Range across mode round-trips',
    (tester) async {
      final routineId = await createBenchRoutine(
        notes: 'Keep elbows tucked',
        pauseSeconds: 135,
        templates: [
          SetTemplate(
            setType: 'normal',
            targetWeight: 80,
            targetReps: '8-12',
            targetRepMin: 8,
            targetRepMax: 12,
            targetRpe: 8.5,
          ),
        ],
      );
      final loaded = await source.getRoutineById(routineId);

      await tester.binding.setSurfaceSize(const Size(375, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        wrap(
          Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                key: const Key('open_routine'),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => EditRoutineScreen(routine: loaded),
                  ),
                ),
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('open_routine')));
      await tester.pumpAndSettle();

      // View mode: pause SetRowTile, bold bookmark note, compact 8-12, no Add note button or trash icon.
      expect(find.byType(SetRowTile), findsAtLeastNWidgets(2));
      expect(find.byIcon(LucideIcons.timer), findsOneWidget);
      expect(find.text('02:15'), findsOneWidget);
      expect(find.byIcon(LucideIcons.bookmark), findsOneWidget);
      expect(find.text('Keep elbows tucked'), findsOneWidget);
      expect(find.byIcon(LucideIcons.sticky_note_plus), findsNothing);
      expect(find.byIcon(LucideIcons.trash), findsNothing);
      expect(find.text('8-12'), findsOneWidget);

      // Enter edit mode.
      await tester.tap(find.byIcon(LucideIcons.pencil));
      await tester.pumpAndSettle();

      expect(find.byIcon(LucideIcons.sticky_note_plus), findsOneWidget);
      expect(find.byIcon(LucideIcons.trash), findsOneWidget);
      final addSetButton = tester.widget<AddSetButton>(
        find.byType(AddSetButton),
      );
      expect(addSetButton.labelStyle, isNotNull);

      final rowBefore = tester.widget<RoutineSetRowWidget>(
        find.byType(RoutineSetRowWidget),
      );
      expect(rowBefore.repInputMode, RoutineRepInputMode.range);
      expect(rowBefore.repsController.text, '8');
      expect(rowBefore.repsMaxController?.text, '12');

      // Switch to single Reps via PlatformAdaptivePopupMenu.
      await tester.tap(find.byKey(const ValueKey('routine_rep_mode_menu_0')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reps').last);
      await tester.pumpAndSettle();

      final rowReps = tester.widget<RoutineSetRowWidget>(
        find.byType(RoutineSetRowWidget),
      );
      expect(rowReps.repInputMode, RoutineRepInputMode.reps);
      expect(rowReps.repsController.text, '8');
      expect(rowReps.repsMaxController?.text, '12');

      // Switch back to Rep range: old upper bound '12' is restored!
      await tester.tap(find.byKey(const ValueKey('routine_rep_mode_menu_0')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Rep range').last);
      await tester.pumpAndSettle();

      final rowRestored = tester.widget<RoutineSetRowWidget>(
        find.byType(RoutineSetRowWidget),
      );
      expect(rowRestored.repInputMode, RoutineRepInputMode.range);
      expect(rowRestored.repsController.text, '8');
      expect(rowRestored.repsMaxController?.text, '12');

      // Back button pops cleanly without false unsaved-changes prompt.
      await tester.tap(find.byIcon(LucideIcons.arrow_left));
      await tester.pumpAndSettle();
      expect(find.text('Unsaved Changes'), findsNothing);
      expect(find.byType(EditRoutineScreen), findsNothing);
    },
  );

  testWidgets(
    'validates min > max, saves rep ranges, keeps RPE in Pro mode at 375px, and supports note swipe-delete',
    (tester) async {
      final levelService = ExperienceLevelService();
      await levelService.setLevel(ExperienceLevel.pro);

      final routineId = await createBenchRoutine(
        notes: 'Paused reps',
        templates: [
          SetTemplate(
            setType: 'normal',
            targetWeight: 60,
            targetReps: '8-12',
            targetRepMin: 8,
            targetRepMax: 12,
            targetRpe: 8.0,
          ),
        ],
      );
      final loaded = await source.getRoutineById(routineId);

      await tester.binding.setSurfaceSize(const Size(375, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        wrap(
          EditRoutineScreen(routine: loaded),
          experienceLevelService: levelService,
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(LucideIcons.pencil));
      await tester.pumpAndSettle();

      // RPE header & value still present in Pro mode alongside Rep Range without overflow.
      expect(find.text('RPE'), findsOneWidget);
      expect(tester.takeException(), isNull);

      final row = tester.widget<RoutineSetRowWidget>(
        find.byType(RoutineSetRowWidget),
      );
      expect(row.rirController.text, '8');

      // Enter invalid range (12 to 8) -> blocked with error snackbar.
      await tester.enterText(
        find.byWidgetPredicate(
          (w) => w is TextFormField && w.controller == row.repsController,
        ),
        '12',
      );
      await tester.enterText(
        find.byWidgetPredicate(
          (w) => w is TextFormField && w.controller == row.repsMaxController,
        ),
        '8',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(
        find.text('Minimum reps cannot exceed maximum reps.'),
        findsOneWidget,
      );

      // Fix to valid range (6 to 10) and update RPE to 9 via the RPE picker sheet.
      await tester.enterText(
        find.byWidgetPredicate(
          (w) => w is TextFormField && w.controller == row.repsController,
        ),
        '6',
      );
      await tester.enterText(
        find.byWidgetPredicate(
          (w) => w is TextFormField && w.controller == row.repsMaxController,
        ),
        '10',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('8'));
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.add));
      await tester.pump();
      await tester.tap(find.byIcon(Icons.add));
      await tester.pump();
      await tester.tap(find.byIcon(Icons.check));
      await tester.pumpAndSettle();
      expect(row.rirController.text, '9');

      // Swipe-delete the routine note.
      await tester.drag(find.text('Paused reps'), const Offset(-300, 0));
      await tester.pumpAndSettle();
      expect(find.text('Paused reps'), findsNothing);

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      final persisted = await source.getRoutineById(routineId);
      final savedSet = persisted!.exercises.single.setTemplates.single;
      expect(savedSet.targetReps, '6-10');
      expect(savedSet.targetRepMin, 6);
      expect(savedSet.targetRepMax, 10);
      expect(savedSet.targetRpe, 9.0);
      expect(persisted.exercises.single.notes, isNull);
    },
  );

  testWidgets(
    'saves single-sided range as single target and clears weight/reps back to null',
    (tester) async {
      final routineId = await createBenchRoutine(
        templates: [
          SetTemplate(
            setType: 'normal',
            targetWeight: 50,
            targetReps: '8-12',
            targetRepMin: 8,
            targetRepMax: 12,
          ),
        ],
      );
      final loaded = await source.getRoutineById(routineId);

      await tester.pumpWidget(wrap(EditRoutineScreen(routine: loaded)));
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(LucideIcons.pencil));
      await tester.pumpAndSettle();

      var row = tester.widget<RoutineSetRowWidget>(
        find.byType(RoutineSetRowWidget),
      );
      await tester.enterText(
        find.byWidgetPredicate(
          (w) => w is TextFormField && w.controller == row.repsController,
        ),
        '20',
      );
      await tester.enterText(
        find.byWidgetPredicate(
          (w) => w is TextFormField && w.controller == row.repsMaxController,
        ),
        '',
      );
      await tester.enterText(
        find.byWidgetPredicate(
          (w) => w is TextFormField && w.controller == row.weightController,
        ),
        '',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      var persisted = await source.getRoutineById(routineId);
      var savedSet = persisted!.exercises.single.setTemplates.single;
      expect(savedSet.targetReps, '20');
      expect(savedSet.targetRepMin, 20);
      expect(savedSet.targetRepMax, 20);
      expect(savedSet.targetWeight, isNull);

      // Re-enter edit mode and clear reps completely -> persists null.
      await tester.tap(find.byIcon(LucideIcons.pencil));
      await tester.pumpAndSettle();
      row = tester.widget<RoutineSetRowWidget>(
        find.byType(RoutineSetRowWidget),
      );
      await tester.enterText(
        find.byWidgetPredicate(
          (w) => w is TextFormField && w.controller == row.repsController,
        ),
        '',
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      persisted = await source.getRoutineById(routineId);
      savedSet = persisted!.exercises.single.setTemplates.single;
      expect(savedSet.targetReps, isNull);
      expect(savedSet.targetRepMin, isNull);
      expect(savedSet.targetRepMax, isNull);
    },
  );
}
