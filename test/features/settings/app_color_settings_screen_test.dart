import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:train_libre/features/settings/presentation/app_color_settings_screen.dart';
import 'package:train_libre/generated/app_localizations.dart';
import 'package:train_libre/l10n/app_localization_delegates.dart';
import 'package:train_libre/services/app_icon_service.dart';
import 'package:train_libre/services/theme_service.dart';
import 'package:train_libre/theme/app_color_choice.dart';
import 'package:train_libre/theme/app_icon_choice.dart';

class _FakeAppIconBridge implements AppIconPlatformBridge {
  final List<String?> appliedIcons = <String?>[];
  bool nextResult = true;

  @override
  Future<String?> getCurrentIcon() async =>
      appliedIcons.isEmpty ? null : appliedIcons.last;

  @override
  Future<bool> isSupported() async => true;

  @override
  Future<bool> setIcon(String? iconName) async {
    appliedIcons.add(iconName);
    return nextResult;
  }
}

Future<ThemeService> _pumpColorSettings(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  bool showSystemColors = false,
  _FakeAppIconBridge? iconBridge,
}) async {
  SharedPreferences.setMockInitialValues(<String, Object>{});
  final service = ThemeService(
    appIconService: AppIconService(bridge: iconBridge ?? _FakeAppIconBridge()),
  );
  await tester.pumpWidget(
    ChangeNotifierProvider<ThemeService>.value(
      value: service,
      child: MaterialApp(
        locale: locale,
        localizationsDelegates: appLocalizationDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        theme: ThemeData.light(),
        darkTheme: ThemeData.dark(),
        home: AppColorSettingsScreen(showSystemColors: showSystemColors),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 400));
  return service;
}

Future<void> _scrollTo(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    250,
    scrollable: find.byType(Scrollable).first,
  );
  await Scrollable.ensureVisible(tester.element(finder), alignment: 0.5);
  await tester.pumpAndSettle();
}

Future<void> _tapChoice(WidgetTester tester, String label) async {
  final choice = find.text(label);
  await tester.scrollUntilVisible(
    choice,
    -250,
    scrollable: find.byType(Scrollable).first,
  );
  await Scrollable.ensureVisible(tester.element(choice), alignment: 0.5);
  await tester.pump();
  await tester.tap(choice);
  await tester.pump(const Duration(milliseconds: 250));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('shows presets and omits system colors outside Android', (
    tester,
  ) async {
    await _pumpColorSettings(tester);

    expect(find.text('Train Libre'), findsOneWidget);
    expect(find.text('Black & white'), findsOneWidget);
    expect(find.text('Blue'), findsOneWidget);
    expect(find.text('Teal'), findsOneWidget);
    expect(find.text('Purple'), findsOneWidget);
    expect(find.text('Orange'), findsOneWidget);
    expect(find.text('Rose'), findsOneWidget);
    expect(find.text('Custom'), findsOneWidget);
    expect(find.text('System colors'), findsNothing);
  });

  testWidgets('selects Android system colors as an exclusive mode', (
    tester,
  ) async {
    final service = await _pumpColorSettings(tester, showSystemColors: true);

    expect(find.text('System colors'), findsOneWidget);
    await _tapChoice(tester, 'System colors');

    expect(service.appColorChoice, AppColorChoice.system);
  });

  testWidgets('saves a custom hex color from the picker', (tester) async {
    final service = await _pumpColorSettings(tester);

    await _tapChoice(tester, 'Custom');
    await tester.pumpAndSettle();
    expect(find.text('Choose a color'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '#7952B3');
    await tester.pump();
    await tester.ensureVisible(find.text('Apply'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();

    expect(service.appColorChoice, AppColorChoice.custom);
    expect(service.customAppColor, const Color(0xFF7952B3));
  });

  testWidgets('shows localized labels in German', (tester) async {
    await _pumpColorSettings(tester, locale: const Locale('de'));

    expect(find.text('App-Farbe'), findsOneWidget);
    expect(find.text('Schwarz-Weiß'), findsOneWidget);
    expect(find.text('Eigene Farbe'), findsOneWidget);
    await _scrollTo(tester, find.text('Mit App-Farbe synchronisieren'));
    expect(find.text('Mit App-Farbe synchronisieren'), findsOneWidget);
    await _scrollTo(tester, find.text('App-Symbol auswählen'));
    expect(find.text('App-Symbol auswählen'), findsOneWidget);
  });

  testWidgets('lets user pick manual icon in GlassBottomMenu when sync is off and hides picker when sync is on', (
    tester,
  ) async {
    final bridge = _FakeAppIconBridge();
    final service = await _pumpColorSettings(tester, iconBridge: bridge);

    expect(find.byKey(const Key('app_icon_platform_limitation')), findsNothing);

    final chooseRow = find.byKey(const Key('app_icon_choose_row'));
    await _scrollTo(tester, chooseRow);
    expect(chooseRow, findsOneWidget);

    await tester.tap(chooseRow);
    await tester.pumpAndSettle();

    for (final variant in AppIconVariant.values) {
      expect(
        find.byKey(Key('app_icon_option_${variant.name}')),
        findsOneWidget,
      );
    }

    final redOption = find.byKey(const Key('app_icon_option_red'));
    await Scrollable.ensureVisible(tester.element(redOption), alignment: 0.5);
    await tester.pump();
    await tester.tap(redOption);
    await tester.pumpAndSettle();

    expect(service.manualAppIcon, AppIconVariant.red);
    expect(bridge.appliedIcons.last, 'trainlibre_red');

    final syncSwitch = find.byKey(const Key('app_icon_sync_switch'));
    await _scrollTo(tester, syncSwitch);
    await tester.tap(syncSwitch);
    await tester.pumpAndSettle();

    expect(service.syncAppIconWithColor, isTrue);
    expect(find.byKey(const Key('app_icon_choose_row')), findsNothing);
    expect(find.byKey(const Key('app_icon_platform_limitation')), findsNothing);

    await _tapChoice(tester, 'Blue');
    expect(bridge.appliedIcons.last, 'trainlibre_blue');

    await _scrollTo(tester, syncSwitch);
    await tester.tap(syncSwitch);
    await tester.pumpAndSettle();

    expect(service.syncAppIconWithColor, isFalse);
    expect(find.byKey(const Key('app_icon_choose_row')), findsOneWidget);
    expect(bridge.appliedIcons.last, 'trainlibre_red');
  });

  testWidgets('syncs closest bundled icon for custom color on iOS without limitation box', (
    tester,
  ) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
    addTearDown(() => debugDefaultTargetPlatformOverride = null);

    final bridge = _FakeAppIconBridge();
    final service = await _pumpColorSettings(tester, iconBridge: bridge);

    final syncSwitch = find.byKey(const Key('app_icon_sync_switch'));
    await _scrollTo(tester, syncSwitch);
    await tester.tap(syncSwitch);
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('app_icon_platform_limitation')), findsNothing);

    await _tapChoice(tester, 'Custom');
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), '#CC2222');
    await tester.pump();
    await tester.ensureVisible(find.text('Apply'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();

    expect(service.resolvedAppIcon, AppIconVariant.red);
    expect(bridge.appliedIcons.last, 'trainlibre_red');
  });

  testWidgets('shows snackbar when native icon update fails', (tester) async {
    final bridge = _FakeAppIconBridge()..nextResult = false;
    await _pumpColorSettings(tester, iconBridge: bridge);

    final syncSwitch = find.byKey(const Key('app_icon_sync_switch'));
    await _scrollTo(tester, syncSwitch);
    await tester.tap(syncSwitch);
    await tester.pumpAndSettle();

    expect(
      find.text('Could not update the app icon. Please try again.'),
      findsOneWidget,
    );
  });
}
