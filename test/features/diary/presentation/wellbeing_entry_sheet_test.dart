import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:material_ui/material_ui.dart';
import 'package:train_libre/data/drift_database.dart';
import 'package:train_libre/features/app/presentation/widgets/glass_bottom_menu.dart';
import 'package:train_libre/features/diary/data/wellbeing_repository.dart';
import 'package:train_libre/features/diary/presentation/wellbeing_entry_sheet.dart';
import 'package:train_libre/features/diary/presentation/wellbeing_labels.dart';
import 'package:train_libre/generated/app_localizations.dart';
import 'package:train_libre/l10n/app_localization_delegates.dart';
import 'package:train_libre/widgets/common/app_button.dart';
import 'package:train_libre/util/design_constants.dart';
import 'package:train_libre/widgets/common/app_card_container.dart';
import 'package:train_libre/widgets/common/app_card_grid.dart';
import 'package:train_libre/widgets/common/app_section_header.dart';
import 'package:train_libre/widgets/common/global_app_bar.dart';

void main() {
  late AppDatabase database;
  late WellbeingRepository repository;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    repository = WellbeingRepository(database);
    await database.customSelect('SELECT * FROM wellbeing_entries').get();
  });
  tearDown(() => database.close());

  Future<void> open(
    WidgetTester tester, {
    WellbeingEntry? entry,
    DateTime? date,
    ThemeData? theme,
    Locale locale = const Locale('en'),
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        theme: theme,
        locale: locale,
        localizationsDelegates: appLocalizationDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showWellbeingEntrySheet(
                context,
                selectedDate: date ?? DateTime.now(),
                entry: entry,
                repository: repository,
              ),
              child: const Text('Open editor'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Open editor'));
    await tester.pumpAndSettle();
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder.first);
    await tester.pumpAndSettle();
    await tester.tap(finder.first);
    await tester.pumpAndSettle();
    await tester.pump(const Duration(milliseconds: 1));
  }

  Future<List<WellbeingEntry>> entries(WidgetTester tester) async =>
      (await tester.runAsync(() => repository.watchAll().first))!;

  testWidgets(
    'quick symptom log defaults to ongoing and resolves now on save',
    (tester) async {
      await open(tester);
      expect(find.text('Log wellbeing'), findsOneWidget);
      expect(find.byType(GlassBottomMenuSheet), findsOneWidget);
      expect(find.byType(AppCardGrid), findsOneWidget);
      expect(find.byType(AppCardContainer), findsNWidgets(6));
      await tap(tester, find.text('Symptom'));
      expect(find.byType(GlobalAppBar), findsOneWidget);
      expect(find.byType(AppSectionHeader), findsAtLeastNWidgets(2));
      expect(find.byKey(const Key('wellbeing_start_time_modes')), findsNothing);
      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('Custom symptom'), findsOneWidget);
      final symptomTop = tester.getTopLeft(find.text('WHICH SYMPTOM?')).dy;
      await tester.ensureVisible(
        find.byKey(const Key('wellbeing_start_time_value')),
      );
      await tester.pumpAndSettle();
      expect(
        symptomTop,
        lessThan(
          tester
              .getTopLeft(find.byKey(const Key('wellbeing_start_time_value')))
              .dy,
        ),
      );
      final save = find.widgetWithText(AppButton, 'Save');
      expect(tester.widget<AppButton>(save).onPressed, isNull);
      await tap(tester, find.text('Heartburn'));
      expect(tester.widget<AppButton>(save).onPressed, isNotNull);
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(seconds: 2)),
      );
      final beforeSave = DateTime.now().subtract(const Duration(seconds: 1));
      await tap(tester, save);
      final entry = (await entries(tester)).single;
      expect(entry.symptom, 'heartburn');
      expect(entry.status, 'active');
      expect(entry.severity, isNull);
      expect(entry.timePrecision, 'exact');
      expect(entry.occurredAt.isAfter(beforeSave), isTrue);
    },
  );

  testWidgets(
    'creates a custom symptom inline and saves its note and severity',
    (tester) async {
      await open(tester);
      await tap(tester, find.text('Symptom'));
      await tap(tester, find.text('Custom symptom'));
      await tester.enterText(find.byType(TextField).first, 'Dizziness');
      await tester.pumpAndSettle();
      await tap(tester, find.text('Done'));
      expect(find.text('Dizziness'), findsOneWidget);
      await tap(tester, find.text('Moderate'));
      await tester.enterText(find.byType(TextField).last, 'After standing');
      await tap(tester, find.text('Save'));
      final entry = (await entries(tester)).single;
      expect(entry.symptom, 'Dizziness');
      expect(entry.severity, 2);
      expect(entry.note, 'After standing');
    },
  );

  testWidgets('recent symptom opens a preselected editor', (tester) async {
    await tester.runAsync(
      () => repository.save(
        WellbeingEntriesCompanion.insert(
          kind: 'complaint',
          symptom: const Value('nausea'),
          occurredAt: DateTime.now(),
          timePrecision: 'exact',
        ),
      ),
    );
    await open(tester);
    await tap(tester, find.text('Nausea'));
    expect(find.text('WHICH SYMPTOM?'), findsOneWidget);
    expect(
      tester
          .widget<AppButton>(find.widgetWithText(AppButton, 'Save'))
          .onPressed,
      isNotNull,
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets(
    'edit preserves approximate time and unknown status, then deletes',
    (tester) async {
      final date = DateTime(2025, 3, 12, 13, 42);
      await tester.runAsync(
        () => repository.save(
          WellbeingEntriesCompanion.insert(
            kind: 'complaint',
            symptom: const Value('nausea'),
            occurredAt: date,
            timePrecision: 'approx',
          ),
        ),
      );
      final original = (await entries(tester)).single;
      await open(tester, entry: original);
      expect(find.text('Edit entry'), findsOneWidget);
      await tester.ensureVisible(
        find.byKey(const Key('wellbeing_start_time_value')),
      );
      await tester.pumpAndSettle();
      expect(find.textContaining('about'), findsOneWidget);
      await tap(tester, find.text('Save'));
      final edited = (await entries(tester)).single;
      expect(edited.id, original.id);
      expect(edited.status, isNull);
      expect(edited.timePrecision, 'approx');
      expect(edited.occurredAt, date);
      await tester.pumpWidget(const SizedBox.shrink());
      await open(tester, entry: edited);
      final deleteIcon = tester.widget<Icon>(
        find.descendant(
          of: find.byTooltip('Delete'),
          matching: find.byIcon(LucideIcons.trash),
        ),
      );
      expect(deleteIcon.color, DesignConstants.brandRedColor);
      await tap(tester, find.byTooltip('Delete'));
      expect(find.byType(GlassBottomMenuSheet), findsOneWidget);
      await tap(tester, find.text('Delete').last);
      expect(await entries(tester), isEmpty);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 1));
    },
  );

  testWidgets('conflicting edits do not overwrite an ended symptom', (
    tester,
  ) async {
    await tester.runAsync(
      () => repository.save(
        WellbeingEntriesCompanion.insert(
          kind: 'complaint',
          symptom: const Value('nausea'),
          occurredAt: DateTime.now().subtract(const Duration(hours: 1)),
          timePrecision: 'exact',
          status: const Value('active'),
        ),
      ),
    );
    final original = (await entries(tester)).single;
    await open(tester, entry: original);
    await tester.runAsync(() => repository.finish(original.id, DateTime.now()));
    await tap(tester, find.text('Save'));
    expect((await entries(tester)).single.status, 'ended');
    expect(find.textContaining('changed'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('rating requires selection and supports approximate time', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, find.text('Energy'));
    expect(
      tester
          .widget<AppButton>(find.widgetWithText(AppButton, 'Save'))
          .onPressed,
      isNull,
    );
    await tester.tapAt(
      tester.getCenter(find.byKey(const Key('wellbeing_dot_slider'))),
    );
    await tester.pumpAndSettle();
    await tap(tester, find.byKey(const Key('wellbeing_start_time_value')));
    await tap(
      tester,
      find.descendant(
        of: find.byKey(const Key('wellbeing_time_picker_modes')),
        matching: find.text('Time'),
      ),
    );
    await tap(tester, find.text('Approximate'));
    await tap(tester, find.text('Done'));
    await tap(tester, find.text('Save'));
    final entry = (await entries(tester)).single;
    expect(entry.value, 3);
    expect(entry.timePrecision, 'approx');
  });

  testWidgets('bowel details are optional and can be toggled', (tester) async {
    await open(tester);
    await tap(tester, find.text('Bowel movement'));
    expect(find.byType(AppCardContainer), findsNothing);
    await tap(tester, find.text('Soft'));
    await tap(tester, find.text('Soft'));
    await tap(tester, find.text('Urgent'));
    await tap(tester, find.text('Straining'));
    await tap(tester, find.text('Save'));
    final entry = (await entries(tester)).single;
    expect(entry.value, isNull);
    expect(entry.urgency, isTrue);
    expect(entry.straining, isTrue);
  });

  testWidgets('past diary day is the default for new symptoms', (tester) async {
    final date = DateTime(2025, 3, 12);
    await open(tester, date: date);
    await tap(tester, find.text('Symptom'));
    await tap(tester, find.text('Nausea'));
    await tap(tester, find.text('Save'));
    final entry = (await entries(tester)).single;
    expect(entry.occurredAt, date);
    expect(entry.timePrecision, 'day');
  });

  test('time ranges reject only definitely reversed entries', () {
    final day = DateTime(2025, 3, 12);
    bool invalid(
      DateTime start,
      String startPrecision,
      String? part,
      DateTime end,
      String endPrecision,
    ) => wellbeingEndDefinitelyBeforeStart(
      start: start,
      startPrecision: startPrecision,
      startPart: part,
      end: end,
      endPrecision: endPrecision,
    );
    expect(
      invalid(day, 'part', 'evening', DateTime(2025, 3, 12, 12), 'exact'),
      isTrue,
    );
    expect(
      invalid(day, 'part', 'morning', DateTime(2025, 3, 12, 12), 'exact'),
      isFalse,
    );
    expect(
      invalid(
        DateTime(2025, 3, 12, 19),
        'exact',
        null,
        DateTime(2025, 3, 12, 8),
        'part',
      ),
      isTrue,
    );
    expect(
      invalid(DateTime(2025, 3, 12, 19), 'exact', null, day, 'day'),
      isFalse,
    );
    expect(
      invalid(day, 'part', 'night', DateTime(2025, 3, 12, 12), 'exact'),
      isFalse,
    );
    expect(
      invalid(day, 'day', null, DateTime(2025, 3, 11, 23), 'exact'),
      isTrue,
    );
    expect(invalid(day, 'day', null, DateTime(2025, 3, 11), 'day'), isTrue);
    expect(invalid(day, 'exact', null, day, 'exact'), isFalse);
  });

  testWidgets('editor rejects an end before the selected day part', (
    tester,
  ) async {
    await tester.runAsync(
      () => repository.save(
        WellbeingEntriesCompanion.insert(
          kind: 'complaint',
          symptom: const Value('nausea'),
          occurredAt: DateTime(2025, 3, 12),
          timePrecision: 'part',
          dayPart: const Value('evening'),
          status: const Value('ended'),
          endedAt: Value(DateTime(2025, 3, 12, 12)),
          endPrecision: const Value('exact'),
        ),
      ),
    );
    final original = (await entries(tester)).single;
    await open(tester, entry: original);
    await tap(tester, find.text('Save'));
    expect(find.text('End must be after start'), findsOneWidget);
    expect((await entries(tester)).single.updatedAt, original.updatedAt);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets('sleep defaults to selected wake day', (tester) async {
    final date = DateTime(2025, 3, 12);
    await open(tester, date: date);
    await tap(tester, find.text('Sleep quality'));
    await tester.tapAt(
      tester.getCenter(find.byKey(const Key('wellbeing_dot_slider'))),
    );
    await tester.pumpAndSettle();
    await tap(tester, find.text('Save'));
    final entry = (await entries(tester)).single;
    expect(entry.occurredAt, date);
    expect(entry.timePrecision, 'day');
  });
  testWidgets('ended symptom supports an end duration', (tester) async {
    await open(tester);
    await tap(tester, find.text('Symptom'));
    await tap(tester, find.text('Nausea'));
    await tap(tester, find.text('Ended'));
    await tap(tester, find.byKey(const Key('wellbeing_end_time_value')));
    await tester.enterText(
      find.widgetWithText(TextField, 'Duration in minutes'),
      '35',
    );
    await tap(tester, find.text('Done'));
    await tap(tester, find.text('Save'));
    final entry = (await entries(tester)).single;
    expect(entry.status, 'ended');
    expect(entry.endedAt, isNull);
    expect(entry.durationMinutes, 35);
  });

  testWidgets('day part and date are retained through edit', (tester) async {
    final date = DateTime(2025, 3, 12);
    await tester.runAsync(
      () => repository.save(
        WellbeingEntriesCompanion.insert(
          kind: 'complaint',
          symptom: const Value('nausea'),
          occurredAt: date,
          timePrecision: 'part',
          dayPart: const Value('evening'),
          status: const Value('ended'),
          endedAt: Value(DateTime(2025, 3, 12, 23)),
          endPrecision: const Value('part'),
        ),
      ),
    );
    final original = (await entries(tester)).single;
    await open(tester, entry: original);
    await tester.ensureVisible(
      find.byKey(const Key('wellbeing_start_time_value')),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Evening'), findsOneWidget);
    await tester.ensureVisible(
      find.byKey(const Key('wellbeing_end_time_value')),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('Night'), findsOneWidget);
    await tap(tester, find.text('Save'));
    final edited = (await entries(tester)).single;
    expect(edited.dayPart, 'evening');
    expect(edited.endPrecision, 'part');
    expect(edited.endedAt, DateTime(2025, 3, 12, 23));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });
  testWidgets('category cards use a contrasting surface only in dark mode', (
    tester,
  ) async {
    await open(tester, theme: ThemeData.dark());
    final cards = tester.widgetList<AppCardContainer>(
      find.byType(AppCardContainer),
    );
    expect(cards, hasLength(6));
    expect(
      cards.every((card) => card.backgroundColor == const Color(0xff2c2c2e)),
      isTrue,
    );
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));

    await open(tester, theme: ThemeData.light());
    final lightCards = tester.widgetList<AppCardContainer>(
      find.byType(AppCardContainer),
    );
    expect(lightCards, hasLength(6));
    expect(lightCards.every((card) => card.backgroundColor == null), isTrue);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });
  testWidgets('time modes open in the sheet and now saves the current time', (
    tester,
  ) async {
    await open(tester);
    await tap(tester, find.text('Symptom'));
    await tap(tester, find.text('Nausea'));
    final row = find.byKey(const Key('wellbeing_start_time_value'));
    await tap(tester, row);
    final modes = find.byKey(const Key('wellbeing_time_picker_modes'));
    await tap(
      tester,
      find.descendant(of: modes, matching: find.text('Whole day')),
    );
    await tap(tester, find.text('Done'));
    await tap(tester, row);
    await tap(tester, find.descendant(of: modes, matching: find.text('Now')));
    await tap(tester, find.text('Done'));
    final beforeSave = DateTime.now().subtract(const Duration(seconds: 1));
    await tap(tester, find.text('Save'));
    final entry = (await entries(tester)).single;
    expect(entry.timePrecision, 'exact');
    expect(entry.occurredAt.isAfter(beforeSave), isTrue);
  });

  testWidgets(
    'more and less reveal the remaining symptoms without a search field',
    (tester) async {
      await open(tester);
      await tap(tester, find.text('Symptom'));
      expect(find.text('Headache'), findsNothing);
      expect(find.byType(TextField), findsOneWidget); // Note only.
      await tap(tester, find.text('More symptoms'));
      expect(find.text('Headache'), findsOneWidget);
      await tap(tester, find.text('Show less'));
      expect(find.text('Headache'), findsNothing);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 1));
    },
  );
  testWidgets(
    'day-part mode preserves now when dismissed and saves the chosen part',
    (tester) async {
      await open(tester);
      await tap(tester, find.text('Symptom'));
      await tap(tester, find.text('Nausea'));
      final row = find.byKey(const Key('wellbeing_start_time_value'));
      final modes = find.byKey(const Key('wellbeing_time_picker_modes'));
      await tap(tester, row);
      await tap(
        tester,
        find.descendant(of: modes, matching: find.text('Day part')),
      );
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: row, matching: find.text('Now')),
        findsOneWidget,
      );
      await tap(tester, row);
      await tap(
        tester,
        find.descendant(of: modes, matching: find.text('Day part')),
      );
      await tap(tester, find.text('Evening'));
      await tap(tester, find.text('Done'));
      await tap(tester, find.text('Save'));
      final entry = (await entries(tester)).single;
      expect(entry.timePrecision, 'part');
      expect(entry.dayPart, 'evening');
    },
  );

  testWidgets('status, start and end are grouped with compact rows', (
    tester,
  ) async {
    await open(tester, theme: ThemeData.dark());
    await tap(tester, find.text('Symptom'));
    await tap(tester, find.text('Nausea'));
    await tap(tester, find.text('Ended'));
    final start = find.byKey(const Key('wellbeing_start_time_value'));
    final end = find.byKey(const Key('wellbeing_end_time_value'));
    await tester.ensureVisible(end);
    await tester.pumpAndSettle();
    expect(
      tester.getTopLeft(find.text('Ended')).dy,
      lessThan(tester.getTopLeft(start).dy),
    );
    expect(tester.getTopLeft(start).dy, lessThan(tester.getTopLeft(end).dy));
    expect(
      tester.getTopLeft(find.text('Start')).dx,
      tester.getTopLeft(find.text('STATUS')).dx,
    );
    expect(
      tester.getTopLeft(find.text('End')).dx,
      tester.getTopLeft(find.text('STATUS')).dx,
    );
    expect(
      find.ancestor(of: start, matching: find.byType(AppCardContainer)),
      findsNothing,
    );
    expect(
      find.ancestor(of: end, matching: find.byType(AppCardContainer)),
      findsNothing,
    );
    expect(find.byKey(const Key('wellbeing_start_time_modes')), findsNothing);
    expect(find.byKey(const Key('wellbeing_end_time_modes')), findsNothing);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });

  testWidgets(
    'end time mode switches clear an existing duration only on confirmation',
    (tester) async {
      final date = DateTime(2025, 3, 12);
      await tester.runAsync(
        () => repository.save(
          WellbeingEntriesCompanion.insert(
            kind: 'complaint',
            symptom: const Value('nausea'),
            occurredAt: date,
            timePrecision: 'day',
            status: const Value('ended'),
            durationMinutes: const Value(35),
          ),
        ),
      );
      final original = (await entries(tester)).single;
      await open(tester, entry: original);
      final row = find.byKey(const Key('wellbeing_end_time_value'));
      final modes = find.byKey(const Key('wellbeing_time_picker_modes'));
      await tap(tester, row);
      await tap(
        tester,
        find.descendant(of: modes, matching: find.text('Whole day')),
      );
      expect(
        tester
            .widget<TextField>(
              find.widgetWithText(TextField, 'Duration in minutes'),
            )
            .controller!
            .text,
        isEmpty,
      );
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('35 min'), findsOneWidget);
      await tap(tester, row);
      await tap(tester, find.descendant(of: modes, matching: find.text('Now')));
      await tap(tester, find.text('Done'));
      await tap(tester, find.text('Save'));
      final edited = (await entries(tester)).single;
      expect(edited.durationMinutes, isNull);
      expect(edited.endPrecision, 'exact');
      expect(edited.endedAt, isNotNull);
    },
  );
  testWidgets('today is abbreviated and both start and end include the time', (
    tester,
  ) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    await tester.runAsync(
      () => repository.save(
        WellbeingEntriesCompanion.insert(
          kind: 'complaint',
          symptom: const Value('nausea'),
          occurredAt: today,
          timePrecision: 'approx',
          status: const Value('ended'),
          endedAt: Value(today),
          endPrecision: const Value('exact'),
        ),
      ),
    );
    final original = (await entries(tester)).single;
    await open(tester, entry: original);
    await tester.ensureVisible(
      find.byKey(const Key('wellbeing_end_time_value')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Today · about 00:00'), findsOneWidget);
    expect(find.text('Today · 00:00'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });
  testWidgets('German time rows show Heute and ca. for start and end', (
    tester,
  ) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    await tester.runAsync(
      () => repository.save(
        WellbeingEntriesCompanion.insert(
          kind: 'complaint',
          symptom: const Value('nausea'),
          occurredAt: today,
          timePrecision: 'approx',
          status: const Value('ended'),
          endedAt: Value(today),
          endPrecision: const Value('exact'),
        ),
      ),
    );
    final original = (await entries(tester)).single;
    await open(tester, entry: original, locale: const Locale('de'));
    await tester.ensureVisible(
      find.byKey(const Key('wellbeing_end_time_value')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Heute · ca. 00:00'), findsOneWidget);
    expect(find.text('Heute · 00:00'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(milliseconds: 1));
  });
}
