import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:train_libre/features/workout/presentation/widgets/live_workout_exercise_details.dart';
import 'package:train_libre/features/workout/presentation/widgets/set_row_style.dart';
import 'package:train_libre/features/workout/presentation/widgets/set_type_chip.dart';
import 'package:train_libre/features/workout/presentation/widgets/add_set_button.dart';
import 'package:train_libre/generated/app_localizations.dart';
import 'package:train_libre/l10n/app_localization_delegates.dart';

void main() {
  testWidgets('additional weight toggle changes from plus to minus', (
    tester,
  ) async {
    var expanded = false;
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, update) => LiveWorkoutExerciseDetails(
              pauseSeconds: 30,
              notes: const [],
              onEditPause: () {},
              onAddNote: () {},
              onEditNote: (_) {},
              onDeleteNote: (_, _) async {},
              weightToggle: (
                expanded: expanded,
                unit: 'kg',
                toggle: () => update(() => expanded = !expanded),
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.byIcon(LucideIcons.plus), findsOneWidget);
    await tester.tap(find.text('kg'));
    await tester.pumpAndSettle();
    expect(find.byIcon(LucideIcons.minus), findsOneWidget);
    await tester.tap(find.text('kg'));
    await tester.pumpAndSettle();
    expect(expanded, isFalse);
  });

  for (final brightness in Brightness.values) {
    testWidgets('header buttons match set type tiles in $brightness mode', (
      tester,
    ) async {
      var pauseTapped = false;
      var addTapped = false;
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('de'),
          theme: ThemeData(brightness: brightness),
          localizationsDelegates: appLocalizationDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Column(
              children: [
                LiveWorkoutExerciseDetails(
                  pauseSeconds: 30,
                  notes: const ['Routinenotiz', 'Workoutnotiz'],
                  noteTypes: const ['routine', 'workout'],
                  onEditPause: () => pauseTapped = true,
                  onAddNote: () => addTapped = true,
                  onEditNote: (_) {},
                  onDeleteNote: (_, _) async {},
                ),
                const SetTypeChip(setType: 'normal', setIndex: 1),
                Builder(
                  builder: (context) => AddSetButton(
                    onPressed: () {},
                    labelStyle: workoutActionTextStyle(context),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
      final tiles = find.byType(SetRowTile);
      expect(tiles, findsNWidgets(3));
      final buttons = tester
          .widgetList<Container>(
            find.descendant(of: tiles, matching: find.byType(Container)),
          )
          .toList();
      expect(buttons, hasLength(3));
      final backgrounds = buttons
          .map((container) => (container.decoration! as BoxDecoration).color)
          .toSet();
      expect(backgrounds, hasLength(1));
      for (final tile in tiles.evaluate()) {
        expect(tester.getSize(find.byWidget(tile.widget)).height, 36);
      }
      final pauseTile = tiles.at(0);
      final noteTile = tiles.at(1);
      expect(tester.getTopLeft(pauseTile).dy, tester.getTopLeft(noteTile).dy);
      expect(
        tester.getTopLeft(noteTile).dx,
        greaterThan(tester.getTopLeft(pauseTile).dx),
      );
      expect(tester.getSize(pauseTile).width, lessThan(200));
      expect(tester.getSize(noteTile).width, lessThan(200));
      expect(find.textContaining('Pause:'), findsNothing);
      for (final label in ['00:30', 'Notiz']) {
        final style = tester.widget<Text>(find.text(label)).style!;
        expect(style.fontSize, 14);
        expect(style.fontWeight, FontWeight.w600);
        expect(
          style.color,
          brightness == Brightness.dark ? Colors.white : Colors.black,
        );
      }
      for (final note in ['Routinenotiz', 'Workoutnotiz']) {
        final style = tester.widget<Text>(find.text(note)).style;
        expect(
          style,
          tester
              .widget<Text>(find.text('Notiz'))
              .style
              ?.copyWith(color: Colors.grey.shade600),
        );
      }
      for (final icon in [LucideIcons.bookmark, LucideIcons.sticky_note]) {
        expect(
          tester.widget<Icon>(find.byIcon(icon)).color,
          Colors.grey.shade600,
        );
      }
      expect(
        tester.widget<Text>(find.text('Satz hinzufügen')).style,
        tester.widget<Text>(find.text('Notiz')).style,
      );
      expect(find.byIcon(LucideIcons.sticky_note_plus), findsOneWidget);
      await tester.tap(find.text('00:30'));
      await tester.tap(find.text('Notiz'));
      expect(pauseTapped, isTrue);
      expect(addTapped, isTrue);
    });
  }

  testWidgets('multiple notes can be edited and removed independently', (
    tester,
  ) async {
    int? edited;
    int? selectedType;
    int? deleted;
    final notes = ['First note', 'Second note'];
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => LiveWorkoutExerciseDetails(
              pauseSeconds: null,
              notes: List.of(notes),
              onEditPause: () {},
              onAddNote: () {},
              onEditNote: (index) => edited = index,
              onChangeNoteType: (index) => selectedType = index,
              onDeleteNote: (index, note) async {
                deleted = index;
                setState(() => notes.removeAt(index));
              },
            ),
          ),
        ),
      ),
    );
    expect(find.byIcon(LucideIcons.sticky_note), findsNWidgets(2));
    await tester.tap(find.byIcon(LucideIcons.sticky_note).first);
    expect(selectedType, 0);
    expect(edited, isNull);
    await tester.tap(find.text('First note'));
    expect(edited, 0);
    await tester.drag(find.text('Second note'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(deleted, 1);
    expect(find.text('Second note'), findsNothing);
    expect(find.text('First note'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('controls wrap without overflow at narrow widths', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(260, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: appLocalizationDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: LiveWorkoutExerciseDetails(
            pauseSeconds: null,
            notes: const [],
            onEditPause: () {},
            onAddNote: () {},
            onEditNote: (_) {},
            onDeleteNote: (_, _) async {},
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
  });
}
