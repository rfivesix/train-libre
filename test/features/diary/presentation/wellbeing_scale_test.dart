import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:train_libre/data/drift_database.dart';
import 'package:train_libre/features/diary/data/wellbeing_repository.dart';
import 'package:train_libre/features/diary/presentation/wellbeing_entry_sheet.dart';
import 'package:train_libre/generated/app_localizations.dart';
import 'package:train_libre/widgets/common/app_button.dart';
import 'package:train_libre/widgets/common/app_card_container.dart';
import 'package:train_libre/widgets/common/global_app_bar.dart';

void main() {
  testWidgets('five-point rating announces its selection with large text', (
    tester,
  ) async {
    final database = AppDatabase(NativeDatabase.memory());
    final repository = WellbeingRepository(database);
    await database.customSelect('SELECT * FROM wellbeing_entries').get();
    addTearDown(database.close);
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final semantics = tester.ensureSemantics();

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData.dark(),
        locale: const Locale('en'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(1.5),
            disableAnimations: true,
          ),
          child: child!,
        ),
        home: WellbeingEntryScreen(
          selectedDate: DateTime(2025, 3, 12),
          repository: repository,
          kind: 'energy',
        ),
      ),
    );
    await tester.pumpAndSettle();
    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.extendBodyBehindAppBar, isTrue);
    expect(find.byType(GlobalAppBar), findsOneWidget);
    final slider = find.byKey(const Key('wellbeing_dot_slider'));
    expect(slider, findsOneWidget);
    expect(
      find.ancestor(of: slider, matching: find.byType(AppCardContainer)),
      findsNothing,
    );
    final timeRow = find.byKey(const Key('wellbeing_start_time_value'));
    await tester.ensureVisible(timeRow);
    await tester.pumpAndSettle();
    expect(
      find.ancestor(of: timeRow, matching: find.byType(AppCardContainer)),
      findsNothing,
    );
    expect(
      tester.getTopLeft(find.text('Time')).dx,
      tester.getTopLeft(find.text('TIME')).dx,
    );
    await tester.ensureVisible(slider);
    await tester.pumpAndSettle();
    expect(tester.getSemantics(slider).value, 'Choose a level');
    expect(
      tester
          .widget<AppButton>(find.widgetWithText(AppButton, 'Save'))
          .onPressed,
      isNull,
    );

    await tester.tapAt(
      Offset(
        tester.getTopRight(slider).dx - 12,
        tester.getTopLeft(slider).dy + 28,
      ),
    );
    await tester.pumpAndSettle();
    expect(tester.getSemantics(slider).value, 'Very high, 5 / 5');
    await tester.dragFrom(
      Offset(
        tester.getTopRight(slider).dx - 12,
        tester.getTopLeft(slider).dy + 28,
      ),
      Offset(-tester.getSize(slider).width + 24, 0),
    );
    await tester.pumpAndSettle();
    expect(tester.getSemantics(slider).value, 'Very low, 1 / 5');
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 1));
    semantics.dispose();
  });
}
