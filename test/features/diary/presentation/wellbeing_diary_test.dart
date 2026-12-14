import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:train_libre/widgets/common/morph_source.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:train_libre/data/drift_database.dart';
import 'package:train_libre/features/diary/data/wellbeing_repository.dart';
import 'package:train_libre/features/app/presentation/widgets/glass_bottom_menu.dart';
import 'package:train_libre/features/diary/presentation/wellbeing_diary.dart';
import 'package:train_libre/generated/app_localizations.dart';
import 'package:train_libre/widgets/common/app_card_container.dart';
import 'package:train_libre/widgets/common/global_app_bar.dart';
import 'package:train_libre/widgets/common/card_morph_route.dart';
import 'package:train_libre/widgets/common/time_range_filter.dart';
import 'package:train_libre/widgets/common/app_button.dart';
import 'package:train_libre/widgets/common/summary_card.dart';
import 'package:train_libre/features/statistics/domain/timeframe_block.dart';

class _RouteObserver extends NavigatorObserver {
  Route<dynamic>? latest;
  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    latest = route;
  }
}

void main() {
  late AppDatabase database;
  late WellbeingRepository repository;

  setUp(() async {
    database = AppDatabase(NativeDatabase.memory());
    repository = WellbeingRepository(database);
    await database.customSelect('SELECT * FROM wellbeing_entries').get();
  });
  tearDown(() => database.close());

  Future<void> seed(
    WidgetTester tester, {
    required String symptom,
    required DateTime time,
    String? status,
    int? severity,
  }) async {
    await tester.runAsync(
      () => repository.save(
        WellbeingEntriesCompanion.insert(
          kind: 'complaint',
          symptom: Value(symptom),
          occurredAt: time,
          timePrecision: 'exact',
          status: Value(status),
          severity: Value(severity),
        ),
      ),
    );
  }

  Future<void> pumpApp(WidgetTester tester, Widget child) async {
    tester.view.physicalSize = const Size(1000, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: SingleChildScrollView(child: child)),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> disposeApp(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1));
  }

  testWidgets('wellbeing entry opens and returns with a morph route', (
    tester,
  ) async {
    final now = DateTime.now();
    await seed(tester, symptom: 'nausea', time: now);
    final entries = (await tester.runAsync(() => repository.watchAll().first))!;
    final observer = _RouteObserver();
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        navigatorObservers: [observer],
        home: Scaffold(
          body: WellbeingDiaryCard(
            date: now,
            entries: entries,
            repository: repository,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    final source = find.ancestor(
      of: find.byType(SummaryCard),
      matching: find.byType(MorphSource),
    );
    expect(tester.widget<MorphSource>(source).hidden, isFalse);
    await tester.tap(find.text('Nausea'));
    await tester.pump();
    expect(observer.latest, isA<CardMorphRoute<bool>>());
    await tester.pump(const Duration(milliseconds: 80));
    expect(tester.widget<MorphSource>(source).hidden, isTrue);
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Nausea'), findsOneWidget);
    expect(tester.widget<MorphSource>(source).hidden, isFalse);
    expect(tester.takeException(), isNull);
    await disposeApp(tester);
  });

  testWidgets('wellbeing loading and errors are distinct from an empty list', (
    tester,
  ) async {
    Widget state(AsyncSnapshot<List<WellbeingEntry>> snapshot) =>
        WellbeingEntriesState(
          snapshot: snapshot,
          builder: (entries) => Text(entries.isEmpty ? 'empty' : 'data'),
        );
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: Scaffold(body: state(const AsyncSnapshot.waiting())),
      ),
    );
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text('empty'), findsNothing);
    await pumpApp(
      tester,
      state(AsyncSnapshot.withError(ConnectionState.active, Exception())),
    );
    expect(find.text('Could not load wellbeing entries.'), findsOneWidget);
    expect(find.text('empty'), findsNothing);
    await pumpApp(
      tester,
      state(const AsyncSnapshot.withData(ConnectionState.active, [])),
    );
    expect(find.text('empty'), findsOneWidget);
    await disposeApp(tester);
  });

  testWidgets('ongoing entry can be edited, ended and restored', (
    tester,
  ) async {
    await seed(
      tester,
      symptom: 'nausea',
      time: DateTime.now().subtract(const Duration(hours: 1)),
      status: 'active',
    );
    final stream = repository.watchActive();
    await pumpApp(
      tester,
      StreamBuilder<List<WellbeingEntry>>(
        stream: stream,
        builder: (_, snapshot) => WellbeingActiveCard(
          entries: snapshot.data ?? [],
          repository: repository,
        ),
      ),
    );
    expect(find.text('Ongoing symptoms'), findsOneWidget);
    expect(find.text('Nausea'), findsOneWidget);
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    expect(find.text('Edit entry'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.text('End now'));
    await tester.pumpAndSettle();
    final finished = (await tester.runAsync(() => repository.watchAll().first))!
        .single;
    expect(finished.status, 'ended');
    expect(find.text('Undo'), findsOneWidget);
    await tester.tap(find.text('Undo'));
    await tester.pumpAndSettle();
    final restored = (await tester.runAsync(() => repository.watchAll().first))!
        .single;
    expect(restored.status, 'active');
    expect(restored.endedAt, isNull);
    await disposeApp(tester);
  });

  testWidgets('completion message disappears after its duration', (
    tester,
  ) async {
    await seed(
      tester,
      symptom: 'nausea',
      time: DateTime.now(),
      status: 'active',
    );
    final entries = (await tester.runAsync(
      () => repository.watchActive().first,
    ))!;
    await pumpApp(
      tester,
      WellbeingActiveCard(entries: entries, repository: repository),
    );
    await tester.tap(find.text('End now'));
    await tester.pumpAndSettle();
    expect(find.text('Nausea ended'), findsOneWidget);
    expect(find.text('Undo'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text('Nausea ended'), findsNothing);
    expect(find.text('Undo'), findsNothing);
    await disposeApp(tester);
  });

  testWidgets('day card opens the entry and history filters by period', (
    tester,
  ) async {
    final now = DateTime.now();
    await seed(
      tester,
      symptom: 'nausea',
      time: now.subtract(const Duration(days: 2)),
    );
    await seed(
      tester,
      symptom: 'headache',
      time: now.subtract(const Duration(days: 10)),
    );
    await seed(
      tester,
      symptom: 'bloating',
      time: now.subtract(const Duration(days: 50)),
    );
    final entries = (await tester.runAsync(() => repository.watchAll().first))!;
    await pumpApp(
      tester,
      WellbeingDiaryCard(
        date: entries.first.occurredAt,
        entries: [entries.first],
        repository: repository,
      ),
    );
    expect(find.text('WELLBEING'), findsOneWidget);
    await tester.tap(find.text('Nausea'));
    await tester.pumpAndSettle();
    expect(find.text('Edit entry'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.text('View history'));
    await tester.pumpAndSettle();
    expect(find.text('Nausea'), findsOneWidget);
    expect(find.text('Headache'), findsNothing);
    await tester.tap(find.text('1M'));
    await tester.pumpAndSettle();
    expect(find.text('Nausea'), findsOneWidget);
    expect(find.text('Headache'), findsOneWidget);
    expect(find.text('Bloating'), findsNothing);
    await tester.tap(find.text('7D'));
    await tester.pumpAndSettle();
    expect(find.text('Nausea'), findsOneWidget);
    expect(find.text('Headache'), findsNothing);
    await tester.ensureVisible(find.text('MAX'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('MAX'));
    await tester.pumpAndSettle();
    expect(find.text('Bloating'), findsOneWidget);
    await tester.tap(find.text('Symptom'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Headache').first);
    await tester.pumpAndSettle();
    expect(find.text('Headache'), findsAtLeastNWidgets(1));
    expect(find.text('Nausea'), findsOneWidget); // chip only
    expect(find.text('Bloating'), findsOneWidget); // chip only
    await disposeApp(tester);
  });

  testWidgets(
    'day card expands beyond three entries and filters custom symptoms',
    (tester) async {
      final today = DateTime.now();
      final now = DateTime(today.year, today.month, today.day, 12);
      await seed(
        tester,
        symptom: 'nausea',
        time: now.subtract(const Duration(minutes: 40)),
      );
      await seed(
        tester,
        symptom: 'headache',
        time: now.subtract(const Duration(minutes: 30)),
      );
      await seed(
        tester,
        symptom: 'bloating',
        time: now.subtract(const Duration(minutes: 20)),
      );
      await seed(
        tester,
        symptom: 'Dizziness',
        time: now.subtract(const Duration(minutes: 10)),
      );
      final entries = (await tester.runAsync(
        () => repository.watchDay(now).first,
      ))!;
      await pumpApp(
        tester,
        WellbeingDiaryCard(date: now, entries: entries, repository: repository),
      );
      expect(find.text('Nausea'), findsNothing);
      expect(find.text('Dizziness'), findsOneWidget);
      expect(find.byType(SummaryCard), findsNWidgets(3));
      expect(find.byIcon(LucideIcons.chevron_right), findsNWidgets(3));
      await tester.tap(find.text('Show more details'));
      await tester.pumpAndSettle();
      expect(find.text('Nausea'), findsOneWidget);
      expect(find.byType(SummaryCard), findsNWidgets(4));
      await tester.tap(find.text('Show less'));
      await tester.pumpAndSettle();
      expect(find.text('Nausea'), findsNothing);
      await disposeApp(tester);
    },
  );
  testWidgets('same-day end is shown as a time range and note is truncated', (
    tester,
  ) async {
    final date = DateTime(2025, 3, 12, 10, 5);
    await tester.runAsync(
      () => repository.save(
        WellbeingEntriesCompanion.insert(
          kind: 'complaint',
          symptom: const Value('nausea'),
          occurredAt: date,
          timePrecision: 'exact',
          status: const Value('ended'),
          severity: const Value(2),
          endedAt: Value(DateTime(2025, 3, 12, 10, 45)),
          endPrecision: const Value('exact'),
          note: const Value('A long note about the symptom'),
        ),
      ),
    );
    final all = (await tester.runAsync(() => repository.watchAll().first))!;
    await pumpApp(
      tester,
      WellbeingDiaryCard(date: date, entries: all, repository: repository),
    );
    expect(find.text('10:05 – 10:45 · Moderate · Ended'), findsOneWidget);
    final note = tester.widget<Text>(
      find.text('A long note about the symptom'),
    );
    expect(note.maxLines, 1);
    expect(note.overflow, TextOverflow.ellipsis);
    await disposeApp(tester);
  });
  testWidgets(
    'history keeps filters pinned and uses separate icon-free cards',
    (tester) async {
      tester.view.physicalSize = const Size(390, 760);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final now = DateTime.now();
      for (var i = 0; i < 18; i++) {
        await seed(
          tester,
          symptom: 'Symptom $i',
          time: now.subtract(Duration(hours: i)),
        );
      }
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: WellbeingHistoryScreen(repository: repository),
        ),
      );
      await tester.pumpAndSettle();
      final period = find.byKey(const Key('wellbeing_history_period_filter'));
      final kind = find.byKey(const Key('wellbeing_history_kind_filter'));
      expect(
        find.ancestor(of: period, matching: find.byType(GlobalAppBar)),
        findsOneWidget,
      );
      expect(
        find.ancestor(of: kind, matching: find.byType(GlobalAppBar)),
        findsOneWidget,
      );
      expect(tester.widget<TimeRangeFilter>(period).showDateNavigation, isTrue);
      expect(tester.widget<TimeRangeFilter>(kind).showDateNavigation, isFalse);
      expect(find.byType(AppCardContainer), findsNothing);
      final cards = tester.widgetList<SummaryCard>(find.byType(SummaryCard));
      expect(cards, isNotEmpty);
      expect(
        cards.every(
          (card) => card.margin == const EdgeInsets.symmetric(vertical: 4),
        ),
        isTrue,
      );
      expect(
        tester
            .widgetList<ListTile>(find.byType(ListTile))
            .every((tile) => tile.leading == null),
        isTrue,
      );
      final periodY = tester.getTopLeft(period).dy;
      final kindY = tester.getTopLeft(kind).dy;
      await tester.drag(find.byType(ListView).last, const Offset(0, -550));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(period).dy, periodY);
      expect(tester.getTopLeft(kind).dy, kindY);
      expect(find.text('Symptom 0'), findsNothing);
      await disposeApp(tester);
    },
  );

  testWidgets(
    'pinned entry-type filter switches between symptoms and bowel entries',
    (tester) async {
      final now = DateTime.now();
      await seed(tester, symptom: 'nausea', time: now);
      await tester.runAsync(
        () => repository.save(
          WellbeingEntriesCompanion.insert(
            kind: 'bowel',
            occurredAt: now.subtract(const Duration(minutes: 1)),
            timePrecision: 'exact',
          ),
        ),
      );
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: WellbeingHistoryScreen(repository: repository),
        ),
      );
      await tester.pumpAndSettle();
      final kindFilter = find.byKey(const Key('wellbeing_history_kind_filter'));
      final bowelChip = find.descendant(
        of: kindFilter,
        matching: find.text('Bowel movement'),
      );
      await tester.ensureVisible(bowelChip);
      await tester.pumpAndSettle();
      await tester.tap(bowelChip);
      await tester.pumpAndSettle();
      expect(find.text('Nausea'), findsNothing);
      expect(find.text('Bowel movement'), findsNWidgets(2));
      await disposeApp(tester);
    },
  );
  testWidgets(
    'statistics timeframe controls navigate between rolling and previous weeks',
    (tester) async {
      final now = DateTime.now();
      final previousWeek = TimeframeBlock.week.getBounds(
        TimeframeBlock.week.shift(now, -1),
        DateTime(2020),
      );
      final older = previousWeek.start.add(const Duration(hours: 12));
      await seed(tester, symptom: 'nausea', time: now);
      await seed(tester, symptom: 'headache', time: older);
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: WellbeingHistoryScreen(repository: repository),
        ),
      );
      await tester.pumpAndSettle();
      final period = find.byKey(const Key('wellbeing_history_period_filter'));
      final filter = tester.widget<TimeRangeFilter>(period);
      expect(filter.ranges, ['7D', '1M', '3M', '6M', '1Y', 'MAX']);
      expect(filter.displayDate, isNotEmpty);
      expect(find.byKey(const Key('time-range-prev')), findsOneWidget);
      expect(find.byKey(const Key('time-range-next')), findsOneWidget);
      expect(find.text('Nausea'), findsOneWidget);
      expect(find.text('Headache'), findsNothing);
      await tester.tap(find.byKey(const Key('time-range-prev')));
      await tester.pumpAndSettle();
      expect(find.text('Nausea'), findsNothing);
      expect(find.text('Headache'), findsOneWidget);
      await tester.tap(find.byKey(const Key('time-range-next')));
      await tester.pumpAndSettle();
      expect(find.text('Nausea'), findsOneWidget);
      expect(find.text('Headache'), findsNothing);
      await disposeApp(tester);
    },
  );
  testWidgets('month history swipes across periods while filters stay fixed', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 760);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await seed(tester, symptom: 'nausea', time: DateTime.now());
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: WellbeingHistoryScreen(repository: repository),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('1M'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('1M'));
    await tester.pumpAndSettle();
    final period = find.byKey(const Key('wellbeing_history_period_filter'));
    final initial = tester.widget<TimeRangeFilter>(period).displayDate;
    final y = tester.getTopLeft(period).dy;
    final page = find.byType(PageView);
    final initialIndex = tester.widget<PageView>(page).controller!.page!;
    await tester.dragFrom(
      tester.getBottomLeft(page) + const Offset(100, -100),
      const Offset(300, 0),
    );
    await tester.pumpAndSettle();
    expect(tester.widget<PageView>(page).controller!.page, initialIndex - 1);
    expect(tester.widget<TimeRangeFilter>(period).displayDate, isNot(initial));
    expect(tester.getTopLeft(period).dy, y);
    final previous = tester.widget<TimeRangeFilter>(period).displayDate;
    await tester.ensureVisible(find.byKey(const Key('time-range-next')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('time-range-next')));
    await tester.pumpAndSettle();
    expect(tester.widget<TimeRangeFilter>(period).displayDate, initial);
    expect(tester.widget<TimeRangeFilter>(period).displayDate, isNot(previous));
    await disposeApp(tester);
  });

  testWidgets('MAX includes older entries and hides period arrows', (
    tester,
  ) async {
    await seed(tester, symptom: 'headache', time: DateTime(2018, 6, 1));
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: WellbeingHistoryScreen(repository: repository),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Headache'), findsNothing);
    await tester.ensureVisible(find.text('MAX'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('MAX'));
    await tester.pumpAndSettle();
    expect(find.text('Headache'), findsOneWidget);
    expect(find.byKey(const Key('time-range-prev')), findsNothing);
    expect(find.byKey(const Key('time-range-next')), findsNothing);
    await disposeApp(tester);
  });

  testWidgets(
    'tapping the displayed period opens the shared timeframe picker',
    (tester) async {
      await seed(tester, symptom: 'nausea', time: DateTime.now());
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: WellbeingHistoryScreen(repository: repository),
        ),
      );
      await tester.pumpAndSettle();
      final filter = tester.widget<TimeRangeFilter>(
        find.byKey(const Key('wellbeing_history_period_filter')),
      );
      await tester.tap(find.text(filter.displayDate!));
      await tester.runAsync(() => repository.watchAll().first);
      await tester.pumpAndSettle();
      expect(find.text('Select Date'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await disposeApp(tester);
    },
  );
  testWidgets('history centers compact details with or without a note', (
    tester,
  ) async {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, now.day);
    await tester.runAsync(() async {
      await repository.save(
        WellbeingEntriesCompanion.insert(
          kind: 'complaint',
          symptom: const Value('nausea'),
          occurredAt: start.add(const Duration(minutes: 1)),
          timePrecision: 'exact',
        ),
      );
      await repository.save(
        WellbeingEntriesCompanion.insert(
          kind: 'complaint',
          symptom: const Value('heartburn'),
          occurredAt: start.add(const Duration(minutes: 2)),
          timePrecision: 'exact',
          note: const Value('After dinner'),
        ),
      );
    });
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: WellbeingHistoryScreen(repository: repository),
      ),
    );
    await tester.pumpAndSettle();
    for (final item in [
      (title: 'Nausea', lastLine: '00:01'),
      (title: 'Heartburn', lastLine: 'After dinner'),
    ]) {
      final title = find.text(item.title);
      final lastLine = find.text(item.lastLine);
      final tile = find.ancestor(of: title, matching: find.byType(ListTile));
      expect(tester.widget<ListTile>(tile).subtitle, isNull);
      expect(tester.getSize(tile).height, greaterThanOrEqualTo(64));
      final contentCenter =
          (tester.getTopLeft(title).dy + tester.getBottomLeft(lastLine).dy) / 2;
      expect((contentCenter - tester.getCenter(tile).dy).abs(), lessThan(1));
    }
    expect(
      tester.getTopLeft(find.text('00:01')).dy -
          tester.getBottomLeft(find.text('Nausea')).dy,
      lessThanOrEqualTo(2),
    );
    await disposeApp(tester);
  });
  testWidgets(
    'diary swipe uses glass confirmation and deletes only after approval',
    (tester) async {
      final now = DateTime.now();
      await seed(tester, symptom: 'nausea', time: now);
      final stream = repository.watchDay(now);
      await pumpApp(
        tester,
        StreamBuilder<List<WellbeingEntry>>(
          stream: stream,
          builder: (context, snapshot) => WellbeingDiaryCard(
            date: now,
            entries: snapshot.data ?? [],
            repository: repository,
          ),
        ),
      );
      expect(find.byIcon(LucideIcons.chevron_right), findsOneWidget);
      await tester.drag(find.byType(Dismissible), const Offset(-700, 0));
      await tester.pumpAndSettle();
      expect(find.byType(GlassBottomMenuSheet), findsOneWidget);
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(
        (await tester.runAsync(() => repository.watchAll().first))!,
        hasLength(1),
      );
      await tester.drag(find.byType(Dismissible), const Offset(-700, 0));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Delete').last);
      await tester.pumpAndSettle();
      await tester.runAsync(() => repository.watchAll().first);
      await tester.pumpAndSettle();
      expect(await tester.runAsync(() => repository.watchAll().first), isEmpty);
      await disposeApp(tester);
    },
  );
  testWidgets(
    'ongoing symptoms use severity colors and compact individual actions',
    (tester) async {
      final now = DateTime.now();
      await seed(
        tester,
        symptom: 'nausea',
        time: now.subtract(const Duration(hours: 1)),
        status: 'active',
        severity: 2,
      );
      await seed(
        tester,
        symptom: 'headache',
        time: now.subtract(const Duration(hours: 2)),
        status: 'active',
        severity: 3,
      );
      final entries = (await tester.runAsync(
        () => repository.watchActive().first,
      ))!;
      tester.view.physicalSize = const Size(360, 1000);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: SingleChildScrollView(
              child: WellbeingActiveCard(
                entries: entries,
                repository: repository,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(find.text('Moderate')).style?.color,
        const Color(0xffff9100),
      );
      expect(
        tester.widget<Text>(find.text('Severe')).style?.color,
        const Color(0xffed2323),
      );
      final buttons = tester.widgetList<AppButton>(find.byType(AppButton));
      expect(
        buttons.every((button) => button.size == AppButtonSize.small),
        isTrue,
      );
      expect(find.text('End now'), findsNWidgets(2));
      expect(find.text('Edit'), findsNWidgets(2));
      final rightEdge =
          tester.getTopRight(find.byType(SummaryCard).first).dx - 16;
      final badge = find
          .ancestor(of: find.text('Moderate'), matching: find.byType(Container))
          .first;
      expect(tester.getTopRight(badge).dx, closeTo(rightEdge, 1));
      expect(
        tester.getTopRight(find.text('Edit').first).dx,
        closeTo(rightEdge, 1),
      );
      expect(tester.takeException(), isNull);
      await disposeApp(tester);
    },
  );
}
