import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:train_libre/features/workout/domain/models/routine_folder.dart';
import 'package:train_libre/features/workout/presentation/widgets/routine_folder_sheet.dart';
import 'package:train_libre/features/workout/presentation/widgets/routine_folder_widgets.dart';
import 'package:train_libre/generated/app_localizations.dart';
import 'package:train_libre/l10n/app_localization_delegates.dart';
import 'package:train_libre/widgets/common/app_button.dart';
import 'package:train_libre/widgets/common/platform_adaptive_dropdown.dart';

Widget _wrapWithL10n(Widget child, {Locale locale = const Locale('de')}) {
  return MaterialApp(
    locale: locale,
    localizationsDelegates: appLocalizationDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: child),
  );
}

void main() {
  testWidgets(
    'showRoutineFolderEditorSheet disables Save for empty or duplicate folder names and returns trimmed unique name',
    (tester) async {
      String? result;
      await tester.pumpWidget(
        _wrapWithL10n(
          Builder(
            builder: (context) => TextButton(
              onPressed: () async {
                result = await showRoutineFolderEditorSheet(
                  context: context,
                  existingFolderNames: const ['Push Pull', 'Upper Lower'],
                );
              },
              child: const Text('Open'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      AppButton saveButton() => tester.widget<AppButton>(
        find.widgetWithText(AppButton, 'Speichern'),
      );

      // Initially empty -> disabled.
      expect(saveButton().onPressed, isNull);

      // Duplicate (case-insensitive with surrounding whitespace) -> disabled + error text.
      await tester.enterText(find.byType(TextField), '  push pull  ');
      await tester.pumpAndSettle();
      expect(saveButton().onPressed, isNull);
      expect(
        find.text('Ein Ordner mit diesem Namen existiert bereits.'),
        findsOneWidget,
      );

      // Unique valid name -> enabled and submits trimmed value.
      await tester.enterText(find.byType(TextField), '  Hypertrophie  ');
      await tester.pumpAndSettle();
      expect(saveButton().onPressed, isNotNull);

      await tester.tap(find.widgetWithText(AppButton, 'Speichern'));
      await tester.pumpAndSettle();
      expect(result, 'Hypertrophie');
    },
  );

  testWidgets(
    'RoutineFolderHeader hides (0), shows (>0), toggles collapse, and renders menu only for custom folders',
    (tester) async {
      var toggled = false;
      const folder = RoutineFolder(id: 1, uuid: 'u1', name: 'zaza');

      await tester.pumpWidget(
        _wrapWithL10n(
          Column(
            children: [
              RoutineFolderHeader(
                title: 'zaza',
                routineCount: 0,
                isCollapsed: false,
                isFirst: true,
                folder: folder,
                onToggleCollapse: () => toggled = true,
              ),
              RoutineFolderHeader(
                title: 'Meine Routinen',
                routineCount: 9,
                isCollapsed: false,
                isFirst: false,
                folder: null,
                onToggleCollapse: () {},
              ),
            ],
          ),
        ),
      );

      expect(find.text('zaza'), findsOneWidget);
      expect(find.text('zaza (0)'), findsNothing);
      expect(find.text('Meine Routinen (9)'), findsOneWidget);
      expect(find.byType(PlatformAdaptivePopupMenu<String>), findsOneWidget);
      expect(find.byIcon(LucideIcons.ellipsis_vertical), findsOneWidget);

      await tester.tap(find.text('zaza'));
      await tester.pumpAndSettle();
      expect(toggled, isTrue);
    },
  );

  testWidgets('AnimatedCollapsibleHubItem animates height smoothly on collapse and expand', (tester) async {
    var expanded = true;
    late StateSetter setLocalState;

    await tester.pumpWidget(
      _wrapWithL10n(
        StatefulBuilder(
          builder: (context, setState) {
            setLocalState = setState;
            return Align(
              alignment: Alignment.topCenter,
              child: AnimatedCollapsibleHubItem(
                isExpanded: expanded,
                child: const SizedBox(height: 100, width: 200),
              ),
            );
          },
        ),
      ),
    );

    expect(
      tester.getSize(find.byType(AnimatedCollapsibleHubItem)).height,
      100.0,
    );

    setLocalState(() => expanded = false);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 130));
    final midCollapseHeight = tester
        .getSize(find.byType(AnimatedCollapsibleHubItem))
        .height;
    expect(midCollapseHeight, greaterThan(0.0));
    expect(midCollapseHeight, lessThan(100.0));

    await tester.pumpAndSettle();
    expect(
      tester.getSize(find.byType(AnimatedCollapsibleHubItem)).height,
      0.0,
    );

    setLocalState(() => expanded = true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 130));
    final midExpandHeight = tester
        .getSize(find.byType(AnimatedCollapsibleHubItem))
        .height;
    expect(midExpandHeight, greaterThan(0.0));
    expect(midExpandHeight, lessThan(100.0));

    await tester.pumpAndSettle();
    expect(
      tester.getSize(find.byType(AnimatedCollapsibleHubItem)).height,
      100.0,
    );
  });

  testWidgets('EmptyFolderRoutineSlot triggers onTap', (tester) async {
    var tapped = false;
    await tester.pumpWidget(
      _wrapWithL10n(
        EmptyFolderRoutineSlot(onTap: () => tapped = true),
      ),
    );

    expect(find.text('Routine hinzufügen'), findsOneWidget);
    await tester.tap(find.text('Routine hinzufügen'));
    await tester.pumpAndSettle();
    expect(tapped, isTrue);
  });

  testWidgets('showDeleteRoutineFolderConfirmation shows move-to-My-Routines message and returns confirmation', (tester) async {
    bool? confirmed;
    await tester.pumpWidget(
      _wrapWithL10n(
        Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              confirmed = await showDeleteRoutineFolderConfirmation(context);
            },
            child: const Text('DeleteFolder'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('DeleteFolder'));
    await tester.pumpAndSettle();

    expect(
      find.text(
        'Durch das Löschen dieses Ordners werden alle Routinen in den Ordner „Meine Routinen“ verschoben.',
      ),
      findsOneWidget,
    );
    await tester.tap(find.widgetWithText(AppButton, 'Löschen'));
    await tester.pumpAndSettle();
    expect(confirmed, isTrue);
  });
}
