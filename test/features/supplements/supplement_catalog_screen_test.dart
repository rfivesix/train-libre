import 'dart:io';

import 'package:train_libre/features/supplements/domain/models/supplement_schedule.dart';
import 'package:train_libre/features/supplements/presentation/dialogs/log_supplement_dialog_content.dart';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:train_libre/features/supplements/catalog/supplement_catalog.dart';
import 'package:train_libre/features/supplements/catalog/supplement_catalog_screen.dart';
import 'package:train_libre/features/supplements/domain/models/supplement.dart';
import 'package:train_libre/features/supplements/domain/repositories/supplement_repository.dart';
import 'package:train_libre/generated/app_localizations.dart';
import 'package:train_libre/l10n/app_localization_delegates.dart';
import 'package:train_libre/widgets/common/summary_card.dart';
import 'package:train_libre/widgets/common/morph_source.dart';
import 'package:train_libre/widgets/common/app_scrollbar.dart';
import 'package:train_libre/widgets/common/platform_adaptive_dropdown.dart';
import 'package:train_libre/features/supplements/presentation/create_supplement_screen.dart';
import 'package:train_libre/features/supplements/presentation/supplement_hub_screen.dart';

class FakeRepository implements SupplementRepository {
  final supplements = <Supplement>[];
  @override
  Future<List<Supplement>> getAllSupplements() async => supplements;
  @override
  Future<int> insertSupplement(Supplement value) async {
    supplements.add(value);
    return 1;
  }

  @override
  Future<void> updateSupplement(Supplement value) async {
    supplements[supplements.indexWhere((item) => item.id == value.id)] = value;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> showAllCategories(WidgetTester tester) async {
  await tester.tap(find.byTooltip('Filters'));
  await tester.pumpAndSettle();
  await tester.tap(find.byType(PlatformAdaptiveMultiSelectField<String>).first);
  await tester.pumpAndSettle();
  await tester.tap(find.text('All').hitTestable().last);
  await tester.pumpAndSettle();
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('editing a fractional dose retains its precision', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: Scaffold(
          body: LogSupplementDialogContent(
            supplement: Supplement(name: 'Sample', defaultDose: 1, unit: 'g'),
            initialDose: 0.0125,
          ),
        ),
      ),
    );
    expect(
      tester.widget<TextFormField>(find.byType(TextFormField)).controller!.text,
      '0.0125',
    );
  });

  testWidgets('saving an interval template retains its start and cadence', (
    tester,
  ) async {
    final repository = FakeRepository();
    final plan = SupplementSchedule(
      kind: 'interval',
      intervalDays: 3,
      startDate: DateTime(2026, 1, 1),
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: CreateSupplementScreen(
          repository: repository,
          initialSupplement: Supplement(
            name: 'Sample',
            defaultDose: 1,
            unit: 'g',
            schedule: plan,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(
      repository.supplements.single.schedule.toJsonString(),
      plan.toJsonString(),
    );
    expect(repository.supplements.single.isTracked, isTrue);
  });

  testWidgets('empty sections are hidden and no results are centered', (
    tester,
  ) async {
    final catalog = SupplementCatalog(
      fileProvider: () async => File('assets/db/opensupplementdb.sqlite'),
      get: (_) async => http.Response('', 503),
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SupplementHubScreen(
          repository: FakeRepository(),
          catalog: catalog,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'ashwagandha');
    await tester.pumpAndSettle();
    expect(find.text('MY STACK'), findsNothing);
    expect(find.text('ALL SUPPLEMENTS'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'no-such-supplement-xyz');
    await tester.pumpAndSettle();
    expect(find.text('MY STACK'), findsNothing);
    expect(find.text('ALL SUPPLEMENTS'), findsNothing);
    expect(
      find.ancestor(of: find.text('No results'), matching: find.byType(Center)),
      findsWidgets,
    );
    await tester.tap(find.byTooltip('Clear search'));
    await tester.pumpAndSettle();
    final search = tester.widget<TextField>(find.byType(TextField));
    expect(search.controller!.text, isEmpty);
    expect(search.focusNode!.hasFocus, isFalse);
  });
  testWidgets(
    'stack and catalog cards use the same compact spacing and scrollbar',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1200, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final repository = FakeRepository();
      repository.supplements.add(
        Supplement(id: 19, name: 'Caffeine custom', defaultDose: 1, unit: 'mg'),
      );
      final catalog = SupplementCatalog(
        fileProvider: () async => File('assets/db/opensupplementdb.sqlite'),
        get: (_) async => http.Response('', 503),
      );
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: SupplementHubScreen(repository: repository, catalog: catalog),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'caffeine');
      await tester.pumpAndSettle();
      final stackTile = find
          .ancestor(
            of: find.text('Caffeine custom'),
            matching: find.byType(ListTile),
          )
          .first;
      final catalogTile = find
          .ancestor(of: find.text('Caffeine'), matching: find.byType(ListTile))
          .first;
      final stack = tester.widget<ListTile>(stackTile);
      final catalogEntry = tester.widget<ListTile>(catalogTile);
      expect(stack.contentPadding, catalogEntry.contentPadding);
      expect(stack.minTileHeight, catalogEntry.minTileHeight);
      expect(stack.minVerticalPadding, catalogEntry.minVerticalPadding);
      expect(stack.visualDensity, catalogEntry.visualDensity);
      expect(
        tester.getSize(stackTile).height,
        lessThanOrEqualTo(tester.getSize(catalogTile).height),
      );
      expect(find.byType(AppScrollbar), findsOneWidget);
    },
  );
  testWidgets('catalog plus opens stack editor with weekday selection', (
    tester,
  ) async {
    final repository = FakeRepository();
    final catalog = SupplementCatalog(
      fileProvider: () async => File('assets/db/opensupplementdb.sqlite'),
      get: (_) async => http.Response('', 503),
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SupplementHubScreen(repository: repository, catalog: catalog),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'bcaa');
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.ancestor(
          of: find.text('BCAA (Branched-Chain Amino Acids)'),
          matching: find.byType(ListTile),
        ),
        matching: find.byTooltip('Add to stack'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(CreateSupplementScreen), findsOneWidget);
    expect(find.text('Create Supplement'), findsNothing);
    expect(
      tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Every day'))
          .selected,
      isTrue,
    );
    final dailyChip = tester.widget<ChoiceChip>(
      find.widgetWithText(ChoiceChip, 'Every day'),
    );
    expect(dailyChip.showCheckmark, isFalse);
    expect(
      dailyChip.selectedColor,
      Theme.of(tester.element(find.byType(CreateSupplementScreen)))
          .colorScheme
          .primary,
    );
    await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'Mon'));
    final widthBefore = tester
        .getSize(find.widgetWithText(ChoiceChip, 'Mon'))
        .width;
    await tester.tap(find.widgetWithText(ChoiceChip, 'Mon'));
    await tester.pumpAndSettle();
    expect(
      tester.getSize(find.widgetWithText(ChoiceChip, 'Mon')).width,
      widthBefore,
    );
    expect(
      tester
          .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Every day'))
          .selected,
      isFalse,
    );
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(repository.supplements.single.schedule.kind, 'weekdays');
    expect(repository.supplements.single.schedule.weekdays, 1);
    expect(repository.supplements.single.isTracked, isTrue);
    expect(find.text('BCAA (Branched-Chain Amino Acids)'), findsOneWidget);
  });
  testWidgets('clearing every day makes the supplement available on demand', (
    tester,
  ) async {
    final repository = FakeRepository();
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: CreateSupplementScreen(
          initialSupplement: Supplement(
            name: 'Test',
            defaultDose: 1,
            unit: 'g',
          ),
          repository: repository,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'Every day'));
    await tester.tap(find.widgetWithText(ChoiceChip, 'Every day'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(repository.supplements.single.isTracked, isFalse);
    expect(repository.supplements.single.schedule.kind, 'as_needed');
  });
  testWidgets(
    'default filter hides medical items until all is selected and reset restores it',
    (tester) async {
      final catalog = SupplementCatalog(
        fileProvider: () async => File('assets/db/opensupplementdb.sqlite'),
        get: (_) async => http.Response('', 503),
      );
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: SupplementCatalogScreen(
            repository: FakeRepository(),
            catalog: catalog,
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byTooltip('Filters'),
          matching: find.text('1'),
        ),
        findsNothing,
      );
      await tester.enterText(find.byType(TextField), 'testosterone');
      await tester.pumpAndSettle();
      expect(find.text('Testosterone'), findsNothing);
      await showAllCategories(tester);
      expect(
        find.descendant(
          of: find.byTooltip('Filters'),
          matching: find.text('1'),
        ),
        findsOneWidget,
      );
      expect(find.text('Testosterone'), findsOneWidget);
      await tester.tap(find.byTooltip('Filters'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Reset'));
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Testosterone'), findsNothing);
      expect(
        find.descendant(
          of: find.byTooltip('Filters'),
          matching: find.text('1'),
        ),
        findsNothing,
      );
    },
  );
  for (final inStack in [false, true]) {
    testWidgets(
      'supplement details morph from the ${inStack ? "stack" : "catalog"} card and back',
      (tester) async {
        final repository = FakeRepository();
        if (inStack) {
          repository.supplements.add(
            Supplement(id: 19, name: 'Caffeine', defaultDose: 1, unit: 'mg'),
          );
        }
        final catalog = SupplementCatalog(
          fileProvider: () async => File('assets/db/opensupplementdb.sqlite'),
          get: (_) async => http.Response('', 503),
        );
        await tester.pumpWidget(
          MaterialApp(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: SupplementHubScreen(repository: repository, catalog: catalog),
          ),
        );
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextField), 'caffeine');
        await tester.pumpAndSettle();
        final source = find.ancestor(
          of: find.text('Caffeine'),
          matching: find.byType(MorphSource),
        );
        expect(tester.widget<MorphSource>(source).hidden, isFalse);
        await tester.tap(find.text('Caffeine'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 80));
        expect(tester.widget<MorphSource>(source).hidden, isTrue);
        await tester.pumpAndSettle();
        expect(find.byType(SupplementCatalogDetailScreen), findsOneWidget);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
        expect(tester.widget<MorphSource>(source).hidden, isFalse);
      },
    );
  }
  testWidgets('probiotics preserves serving units when added', (tester) async {
    final repository = FakeRepository();
    final catalog = SupplementCatalog(
      fileProvider: () async => File('assets/db/opensupplementdb.sqlite'),
      get: (_) async => http.Response('', 503),
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SupplementCatalogScreen(repository: repository, catalog: catalog),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'probiotics');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Probiotics'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(repository.supplements.single.unit, 'unit');
  });
  testWidgets('editing preserves an unfamiliar existing unit', (tester) async {
    final repository = FakeRepository();
    final supplement = Supplement(
      id: 3,
      name: 'Existing',
      defaultDose: 2,
      unit: 'capsule',
    );
    repository.supplements.add(supplement);
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: CreateSupplementScreen(
          supplementToEdit: supplement,
          repository: repository,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(repository.supplements.single.unit, 'capsule');
    expect(repository.supplements.single.defaultDose, 2);
  });
  testWidgets('removes a custom supplement with swipe without deleting it', (
    tester,
  ) async {
    final repository = FakeRepository();
    repository.supplements.add(
      Supplement(id: 13, name: 'Custom item', defaultDose: 3, unit: 'g'),
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SupplementHubScreen(
          repository: repository,
          catalog: SupplementCatalog(
            fileProvider: () async => File('assets/db/opensupplementdb.sqlite'),
            get: (_) async => http.Response('', 503),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.drag(find.text('Custom item'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    expect(
      find.text(
        'Remove this supplement from your stack? Your previous entries will be kept.',
      ),
      findsOneWidget,
    );
    expect(repository.supplements.single.isInOverview, isTrue);
    await tester.tap(find.text('Cancel').last);
    await tester.pumpAndSettle();
    expect(repository.supplements.single.isInOverview, isTrue);
    await tester.drag(find.text('Custom item'), const Offset(-600, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Remove from My Supplements').last);
    await tester.pumpAndSettle();
    expect(repository.supplements.single.isInOverview, isFalse);
    expect(repository.supplements.single.id, 13);
    expect(find.text('MY STACK'), findsNothing);
  });

  testWidgets('restores a removed custom supplement from the overview', (
    tester,
  ) async {
    final repository = FakeRepository();
    repository.supplements.add(
      Supplement(
        id: 12,
        name: 'Custom item',
        defaultDose: 3,
        unit: 'g',
        isInOverview: false,
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SupplementHubScreen(
          repository: repository,
          catalog: SupplementCatalog(
            fileProvider: () async => File('assets/db/opensupplementdb.sqlite'),
            get: (_) async => http.Response('', 503),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Custom item');
    await tester.pumpAndSettle();
    expect(find.text('Custom item'), findsWidgets);
    await tester.tap(find.byTooltip('Add to stack'));
    await tester.pumpAndSettle();
    expect(repository.supplements.single.isInOverview, isTrue);
    expect(repository.supplements.single.id, 12);
    expect(find.text('MY STACK'), findsOneWidget);
  });

  testWidgets('removes and restores the same catalog supplement', (
    tester,
  ) async {
    final repository = FakeRepository();
    repository.supplements.add(
      Supplement(
        id: 7,
        code: 'caffeine',
        name: 'Caffeine',
        defaultDose: 80,
        unit: 'mg',
      ),
    );
    final catalog = SupplementCatalog(
      fileProvider: () async => File('assets/db/opensupplementdb.sqlite'),
      get: (_) async => http.Response('', 503),
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SupplementHubScreen(repository: repository, catalog: catalog),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Caffeine'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Remove from My Supplements'));
    await tester.pumpAndSettle();
    expect(repository.supplements.single.isInOverview, isFalse);
    expect(repository.supplements.single.id, 7);
    expect(find.text('Add back'), findsOneWidget);
    await tester.tap(find.text('Add back'));
    await tester.pumpAndSettle();
    expect(repository.supplements.single.isInOverview, isTrue);
    expect(repository.supplements.single.id, 7);
    expect(repository.supplements.single.defaultDose, 80);
  });

  testWidgets('short add action fits a narrow German screen', (tester) async {
    await tester.binding.setSurfaceSize(const Size(320, 640));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final catalog = SupplementCatalog(
      fileProvider: () async => File('assets/db/opensupplementdb.sqlite'),
      get: (_) async => http.Response('', 503),
    );
    final entry = (await tester.runAsync(() => catalog.entries()))!
        .firstWhere((e) => e.id == 'testosterone');
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('de'),
        localizationsDelegates: appLocalizationDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SupplementCatalogDetailScreen(
          item: entry,
          catalog: catalog,
          repository: FakeRepository(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Hinzufügen'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('overview opens a unified detail and plus opens the explorer', (
    tester,
  ) async {
    final repository = FakeRepository();
    repository.supplements.add(
      Supplement(
        id: 1,
        code: 'caffeine',
        name: 'Caffeine',
        defaultDose: 100,
        unit: 'mg',
      ),
    );
    final catalog = SupplementCatalog(
      fileProvider: () async => File('assets/db/opensupplementdb.sqlite'),
      get: (_) async => http.Response('', 503),
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SupplementHubScreen(repository: repository, catalog: catalog),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Discover supplements'), findsNothing);
    await tester.tap(find.text('Caffeine'));
    await tester.pumpAndSettle();
    expect(find.text('MY SUPPLEMENT'), findsOneWidget);
    final neutralTheme = tester.widget<ExpansionTileTheme>(
      find.byType(ExpansionTileTheme).last,
    );
    final colorScheme = Theme.of(
      tester.element(find.byType(ExpansionTileTheme).last),
    ).colorScheme;
    expect(neutralTheme.data.textColor, colorScheme.onSurface);
    expect(neutralTheme.data.iconColor, colorScheme.onSurfaceVariant);
    expect(find.text('Caffeine'), findsOneWidget);
    expect(find.text('Dietary Supplement'), findsOneWidget);
    expect(find.text('100.0 mg'), findsOneWidget);
    expect(
      find.ancestor(
        of: find.text('MY SUPPLEMENT'),
        matching: find.byType(SummaryCard),
      ),
      findsNothing,
    );
    await tester.tap(find.text('MY SUPPLEMENT'));
    await tester.pumpAndSettle();
    expect(find.byType(CreateSupplementScreen), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Create Custom Supplement'), findsOneWidget);
    expect(find.text('MY STACK'), findsOneWidget);
    expect(find.text('ALL SUPPLEMENTS'), findsOneWidget);
    expect(find.byType(TextField), findsOneWidget);
  });

  testWidgets('filters catalog categories and opens a referenced source', (
    tester,
  ) async {
    final catalog = SupplementCatalog(
      fileProvider: () async => File('assets/db/opensupplementdb.sqlite'),
      get: (_) async => http.Response('', 503),
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SupplementCatalogScreen(
          repository: FakeRepository(),
          catalog: catalog,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Testosterone'), findsNothing);
    expect(find.text('Caffeine'), findsOneWidget);
    await showAllCategories(tester);
    await tester.enterText(find.byType(TextField), 'testosterone');
    await tester.pumpAndSettle();
    expect(find.text('Testosterone'), findsOneWidget);
    await tester.tap(find.text('Testosterone'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('[1]').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('PubChem').first, findsOneWidget);
    expect(find.text('Open source'), findsOneWidget);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    final currentStatus = find.byKey(
      const ValueKey('regulatory_status_wada-2026'),
    );
    await tester.scrollUntilVisible(
      currentStatus,
      500,
      scrollable: find.byType(Scrollable).last,
    );
    final prohibited = find.descendant(
      of: currentStatus,
      matching: find.text('Prohibited'),
    );
    expect(prohibited, findsOneWidget);
    final label = tester.widget<Text>(prohibited);
    final scheme = Theme.of(tester.element(prohibited)).colorScheme;
    if (DateTime.now().year == 2026) expect(label.style?.color, scheme.error);
    await tester.tap(currentStatus);
    await tester.pumpAndSettle();
    final tile = find
        .ancestor(of: currentStatus, matching: find.byType(ExpansionTile))
        .first;
    final references = find.descendant(
      of: tile,
      matching: find.byWidgetPredicate(
        (w) => w is Text && RegExp(r'^\[\d+\]$').hasMatch(w.data ?? ''),
      ),
    );
    expect(references, findsWidgets);
    expect(
      find.descendant(
        of: tile,
        matching: find.textContaining('The 2026 Prohibited List'),
      ),
      findsNothing,
    );
    await tester.ensureVisible(references.first);
    await tester.tap(references.first);
    await tester.pumpAndSettle();
    expect(find.text('Open source'), findsOneWidget);
  });

  testWidgets('links an existing supplement without replacing its values', (
    tester,
  ) async {
    final repository = FakeRepository();
    repository.supplements.add(
      Supplement(
        id: 7,
        name: 'Morning dose',
        defaultDose: 80,
        unit: 'mg',
        dailyLimit: 200,
        notes: 'Existing note',
      ),
    );
    final file = File('assets/db/opensupplementdb.sqlite');
    final catalog = SupplementCatalog(
      fileProvider: () async => file,
      get: (_) async => http.Response('', 503),
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SupplementCatalogScreen(repository: repository, catalog: catalog),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'caffeine');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Caffeine'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Link an existing supplement'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Morning dose'));
    await tester.pumpAndSettle();
    final saved = repository.supplements.single;
    expect(saved.code, 'caffeine');
    expect(saved.id, 7);
    expect(saved.defaultDose, 80);
    expect(saved.dailyLimit, 200);
    expect(saved.notes, 'Existing note');
  });

  testWidgets('searches and opens a catalog item and its add form', (
    tester,
  ) async {
    final file = File('assets/db/opensupplementdb.sqlite');
    final repository = FakeRepository();
    final catalog = SupplementCatalog(
      fileProvider: () async => file,
      get: (_) async => http.Response('', 503),
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SupplementCatalogScreen(repository: repository, catalog: catalog),
      ),
    );
    await tester.pumpAndSettle();
    await showAllCategories(tester);
    await tester.enterText(find.byType(TextField), 'testosterone');
    await tester.pumpAndSettle();
    expect(find.text('Caffeine'), findsNothing);
    expect(find.text('Testosterone'), findsOneWidget);
    await tester.tap(find.text('Testosterone'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.textContaining('Not human-reviewed'),
      500,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.textContaining('Not human-reviewed'), findsOneWidget);
    expect(
      find.ancestor(
        of: find.textContaining('Not human-reviewed'),
        matching: find.byType(SummaryCard),
      ),
      findsNothing,
    );
    expect(find.text('INFORMATION'), findsOneWidget);
    await tester.tap(find.text('Add'));
    await tester.pumpAndSettle();
    expect(find.text('Testosterone'), findsWidgets);
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(repository.supplements.single.code, 'opensupplementdb:testosterone');
    await tester.drag(find.byType(ListView).last, const Offset(0, 3000));
    await tester.pumpAndSettle();
    expect(find.text('MY SUPPLEMENT'), findsOneWidget);
    expect(find.text('Add'), findsNothing);
  });

  testWidgets('fish oil displays product-vs-active guidance and parent link', (
    tester,
  ) async {
    final catalog = SupplementCatalog(
      fileProvider: () async => File('assets/db/opensupplementdb.sqlite'),
      get: (_) async => http.Response('', 503),
    );
    await tester.pumpWidget(
      MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: SupplementCatalogScreen(
          repository: FakeRepository(),
          catalog: catalog,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'fish oil');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Fish Oil'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('1,000 mg of fish oil is not 1,000 mg of EPA + DHA'),
      findsOneWidget,
    );
    await tester.scrollUntilVisible(
      find.text('Omega-3 Fatty Acids (EPA & DHA)'),
      500,
      scrollable: find.byType(Scrollable).last,
    );
    expect(find.text('Omega-3 Fatty Acids (EPA & DHA)'), findsOneWidget);
  });

  testWidgets(
    'vitamin D3 opens add form with mcg unit and zero unreviewed default',
    (tester) async {
      final repository = FakeRepository();
      final catalog = SupplementCatalog(
        fileProvider: () async => File('assets/db/opensupplementdb.sqlite'),
        get: (_) async => http.Response('', 503),
      );
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: SupplementCatalogScreen(
            repository: repository,
            catalog: catalog,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'cholecalciferol');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Vitamin D3 (Cholecalciferol)'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text('mcg'), findsOneWidget);
      expect(
        find.textContaining('1 mcg cholecalciferol equals 40 IU'),
        findsWidgets,
      );
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(repository.supplements.single.code, 'opensupplementdb:vitamin-d3');
      expect(repository.supplements.single.unit, 'mcg');
      expect(repository.supplements.single.defaultDose, 0.0);
    },
  );

  testWidgets(
    'linking zinc surfaces confirmed quantity basis and preserves saved values',
    (tester) async {
      final repository = FakeRepository();
      repository.supplements.add(
        Supplement(
          id: 11,
          name: 'My Zinc Bisglycinate',
          defaultDose: 15,
          unit: 'mg',
          dailyGoal: 15,
          dailyLimit: 25,
          notes: 'With dinner',
        ),
      );
      final catalog = SupplementCatalog(
        fileProvider: () async => File('assets/db/opensupplementdb.sqlite'),
        get: (_) async => http.Response('', 503),
      );
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: SupplementCatalogScreen(
            repository: repository,
            catalog: catalog,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'zinc');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Zinc'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('Always log elemental zinc (mg)'),
        findsOneWidget,
      );
      await tester.tap(find.text('Link an existing supplement'));
      await tester.pumpAndSettle();
      expect(find.text('15 mg • Elemental zinc'), findsOneWidget);
      await tester.tap(find.text('My Zinc Bisglycinate'));
      await tester.pumpAndSettle();
      expect(find.text('Confirm quantity basis'), findsOneWidget);
      await tester.tap(find.text('Confirm'));
      await tester.pumpAndSettle();
      final saved = repository.supplements.single;
      expect(saved.code, 'opensupplementdb:zinc');
      expect(saved.defaultDose, 15);
      expect(saved.dailyGoal, 15);
      expect(saved.dailyLimit, 25);
      expect(saved.notes, 'With dinner');
      // Editing a linked supplement also passes trackingBasisNote.
      await tester.tap(find.text('MY SUPPLEMENT'));
      await tester.pumpAndSettle();
      expect(find.byType(CreateSupplementScreen), findsOneWidget);
      expect(find.textContaining('Elemental zinc:'), findsWidgets);
    },
  );

  testWidgets(
    'batch 2 entries ashwagandha and bcaa render basis and regulatory context',
    (tester) async {
      final catalog = SupplementCatalog(
        fileProvider: () async => File('assets/db/opensupplementdb.sqlite'),
        get: (_) async => http.Response('', 503),
      );
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: SupplementCatalogScreen(
            repository: FakeRepository(),
            catalog: catalog,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'ashwagandha');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Ashwagandha'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('law_prohibition_notice')),
        findsOneWidget,
      );
      expect(find.textContaining('Denmark: Prohibited'), findsOneWidget);
      expect(
        find.textContaining('raw root powder mass is NOT equivalent'),
        findsOneWidget,
      );
      await tester.scrollUntilVisible(
        find.textContaining('2–12 weeks after starting use'),
        400,
        scrollable: find.byType(Scrollable).last,
      );
      expect(
        find.text(
          'Idiosyncratic liver injury (DILI/HILI), thyrotoxicosis, and contraindicated groups',
        ),
        findsOneWidget,
      );
      expect(
        find.textContaining('2–12 weeks after starting use'),
        findsOneWidget,
      );
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'bcaa');
      await tester.pumpAndSettle();
      await tester.tap(find.text('BCAA (Branched-Chain Amino Acids)'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Log active BCAA weight'), findsOneWidget);
    },
  );

  testWidgets(
    'batch 3 entries melatonin, iron, and probiotics preserve safety boundaries and tracking basis',
    (tester) async {
      final repository = FakeRepository();
      final catalog = SupplementCatalog(
        fileProvider: () async => File('assets/db/opensupplementdb.sqlite'),
        get: (_) async => http.Response('', 503),
      );
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: SupplementCatalogScreen(
            repository: repository,
            catalog: catalog,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await showAllCategories(tester);
      await tester.enterText(find.byType(TextField), 'melatonin');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Melatonin'));
      await tester.pumpAndSettle();
      expect(
        find.byKey(const ValueKey('law_prohibition_notice')),
        findsNothing,
      );
      await tester.scrollUntilVisible(
        find.textContaining('+530% from 2012–2021'),
        400,
        scrollable: find.byType(Scrollable).last,
      );
      expect(
        find.text(
          'Next-day impairment, pediatric poisonings, hypothermia, and glycemic impairment',
        ),
        findsOneWidget,
      );
      expect(find.textContaining('+530% from 2012–2021'), findsOneWidget);

      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'probiotics');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Probiotics'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('NOT one interchangeable substance'),
        findsOneWidget,
      );

      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextField), 'iron');
      await tester.pumpAndSettle();
      await tester.tap(find.text('Iron'));
      await tester.pumpAndSettle();
      expect(
        find.textContaining('ALWAYS log elemental iron (mg Fe)'),
        findsOneWidget,
      );
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
      expect(find.byType(CreateSupplementScreen), findsOneWidget);
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();
      expect(repository.supplements.single.code, 'opensupplementdb:iron');
      expect(repository.supplements.single.unit, 'mg');
      expect(repository.supplements.single.defaultDose, 0.0);
    },
  );
}
