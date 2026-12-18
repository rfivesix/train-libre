import 'package:drift/native.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:train_libre/data/drift_database.dart';
import 'package:train_libre/features/pulse/data/hrv_repository.dart';
import 'package:train_libre/features/onboarding/presentation/apple_health_onboarding.dart';
import 'package:train_libre/generated/app_localizations.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const channel = MethodChannel('trainlibre.health/export_apple_health');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final requests = <MethodCall>[];
  bool completed = true;
  setUp(() {
    requests.clear();
    completed = true;
    SharedPreferences.setMockInitialValues({});
    messenger.setMockMethodCallHandler(channel, (call) async {
      requests.add(call);
      return completed;
    });
  });
  tearDown(() => messenger.setMockMethodCallHandler(channel, null));

  test('sends selected types together and skips empty selections', () async {
    final session = AppleHealthOnboarding();
    addTearDown(session.dispose);
    final selected = {
      AppleHealthFeature.sleep,
      AppleHealthFeature.pulse,
      AppleHealthFeature.steps,
    };
    expect(await session.apply({}, selected), isTrue);
    expect(requests.single.method, 'requestOnboardingPermissions');
    expect(
      requests.single.arguments,
      unorderedEquals(['sleep', 'pulse', 'steps']),
    );
    expect(await session.load(), selected);
    expect(await session.apply(selected, {}), isTrue);
    expect(requests, hasLength(1));
    expect(await session.load(), isEmpty);
  });

  test(
    'first HRV read after pulse onboarding skips the legacy permission request',
    () async {
      const heart = MethodChannel('trainlibre.health/steps');
      final calls = <String>[];
      messenger.setMockMethodCallHandler(heart, (call) async {
        calls.add(call.method);
        return call.method == 'readHrvSamples' ? <dynamic>[] : true;
      });
      addTearDown(() => messenger.setMockMethodCallHandler(heart, null));
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final session = AppleHealthOnboarding();
      addTearDown(session.dispose);
      final selected = {AppleHealthFeature.pulse};
      expect(await session.apply({}, selected), isTrue);
      final repo = HealthHrvRepository(database: db, isIos: true);
      await repo.getSummary(
        fromUtc: DateTime.utc(2026, 6),
        toUtc: DateTime.utc(2026, 6, 2),
      );
      expect(requests.single.arguments, ['pulse']);
      expect(calls, ['readHrvSamples']);
    },
  );

  test('restore requests all active types once and leaves settings intact on failure', () async {
    SharedPreferences.setMockInitialValues({
      'steps_tracking_enabled': true,
      'apple_health_weight_import_enabled': true,
      'health_nutrition_import_enabled': true,
      'health_export_apple_enabled': true,
      'sleep_tracking_enabled': true,
      'pulse_tracking_enabled': true,
    });
    final session = AppleHealthOnboarding();
    addTearDown(session.dispose);
    final initial = await session.load();
    expect(initial, unorderedEquals(AppleHealthFeature.values));
    completed = false;
    expect(await session.apply(initial, initial), isFalse);
    expect(
      requests.single.arguments,
      unorderedEquals([
        'measurements',
        'nutrition',
        'steps',
        'sleep',
        'pulse',
        'export',
      ]),
    );
    expect(await session.load(), initial);
  });

  testWidgets(
    'toggles stay local until Continue and allow deselecting restored data',
    (tester) async {
      final applied = <Set<AppleHealthFeature>>[];
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: AppleHealthOnboardingScreen(
            initial: const {AppleHealthFeature.steps},
            onApply: (selection) async {
              applied.add(selection);
              return false;
            },
          ),
        ),
      );
      await tester.pumpAndSettle();
      for (final feature in [
        AppleHealthFeature.steps,
        AppleHealthFeature.sleep,
        AppleHealthFeature.pulse,
      ]) {
        final row = find.byKey(ValueKey(feature));
        await tester.ensureVisible(row);
        await tester.pumpAndSettle();
        await tester.tap(row);
        await tester.pumpAndSettle();
      }
      expect(applied, isEmpty);
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();
      expect(applied.single, {
        AppleHealthFeature.sleep,
        AppleHealthFeature.pulse,
      });
    },
  );
}
