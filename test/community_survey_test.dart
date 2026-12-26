import 'dart:convert';

import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:train_libre/features/community_survey/domain/survey_response.dart';
import 'package:train_libre/features/community_survey/data/community_survey.dart';
import 'package:train_libre/features/community_survey/presentation/community_survey_screen.dart';
import 'package:train_libre/generated/app_localizations.dart';
import 'package:train_libre/l10n/app_localization_delegates.dart';
import 'package:train_libre/theme/app_glass_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));
  testWidgets(
    'invitation opens the survey with analytics disabled and decline sends nothing',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('de'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: appLocalizationDelegates,
          builder: (_, child) => AppGlassTheme(child: child!),
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => showSurveyInvitation(context),
                child: const Text('offer'),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('offer'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Feedback geben'));
      await tester.pumpAndSettle();
      expect(find.text('1 / 8'), findsOneWidget);
      final survey = await CommunitySurvey.load();
      expect(survey.due(DateTime.now(), '1.8.1'), isFalse);
      expect(survey.prefs.getBool('telemetry_opt_in'), isNull);
      expect(survey.sent, isFalse);
    },
  );
  test('translated option sets match the stable response keys', () async {
    for (final locale in AppLocalizations.supportedLocales) {
      final l = await AppLocalizations.delegate.load(locale);
      for (final entry in {
        l.surveyUseOptions: 13,
        l.surveyLayoutOptions: 4,
        l.surveyLayoutDetail: 4,
        l.surveyFeatures: 14,
        l.surveyWatchOptions: 6,
        l.surveyWatchTasks: 6,
        l.surveySocialItems: 4,
        l.surveyImportance: 4,
        l.surveyPublishing: 5,
        l.surveyAiOptions: 6,
        l.surveyPrices: 4,
        l.surveyStatsOptions: 3,
        l.surveyDesignOptions: 4,
        l.surveyRewards: 6,
      }.entries) {
        expect(
          entry.key.split(' · '),
          hasLength(entry.value),
          reason: locale.toString(),
        );
      }
    }
  });
  test('updates, seven different active days, postponement and permanent dismissal', () async {
    final survey = await CommunitySurvey.load();
    final now = DateTime.now();
    expect(survey.due(now, '1.8.1-beta.1'), isTrue);
    expect(survey.due(now, '1.8.0'), isFalse);
    expect(survey.due(now, '1.8.2'), isFalse);
    for (int i = 6; i >= 0; i--) {
      final date = DateTime(now.year, now.month, now.day - i);
      await survey.recordDay(date, fresh: i == 6);
      await survey.recordDay(date);
      expect(survey.due(now, '1.8.1'), i == 0);
    }
    await survey.postpone();
    expect(survey.due(now, '1.8.1'), isFalse);
    expect(survey.due(now.add(const Duration(days: 8)), '1.8.1'), isTrue);
    await survey.postpone();
    expect(survey.due(now.add(const Duration(days: 30)), '1.8.1'), isFalse);
  });
  test('unlimited priorities reorder and conditional answers are removed after changes', () {
    final a = SurveyResponse();
    for (final option in ['watch', 'sync', 'plans', 'ai']) {
      a.toggle(SurveyField.priorities, option);
    }
    a.moveUp(1);
    a.toggle(SurveyField.watch, 'apple');
    a.toggle(SurveyField.watchActions, 'sets');
    a.toggle(SurveyField.watch, 'never');
    a.toggle(SurveyField.ai, 'paid');
    a.toggle(SurveyField.price, '3_5');
    a.toggle(SurveyField.ai, 'own');
    a.toggle(SurveyField.uses, 'other');
    a.other = 'discard';
    a.toggle(SurveyField.primary, 'other');
    a.toggle(SurveyField.uses, 'other');
    expect(a.properties, {
      'priority_1': 'sync',
      'priority_2': 'watch',
      'priority_3': 'plans',
      'priority_4': 'ai',
      'watch': 'never',
      'ai': 'own',
    });
  });
  test('developer sample is marked as debug and does not change ordinary participation', () async {
    final campaign = await CommunitySurvey.load();
    final response = SurveyResponse();
    for (var i = 1; i <= 14; i++) {
      response.toggle(SurveyField.priorities, 'f$i');
    }
    response.toggle(SurveyField.people, 'very');
    response.toggle(SurveyField.motivation, 'badges');
    response.toggle(SurveyField.motivation, 'weekly');
    final mock = MockClient((request) async {
      final event = jsonDecode(request.body)['batch'].single;
      final props = event['properties'];
      expect(props['build_mode'], 'debug');
      expect(props['is_internal_user'], true);
      expect(props['priority_14'], 'f14');
      expect(props['people'], 'very');
      expect(props['motivation'], ['badges', 'weekly']);
      return http.Response(
        jsonEncode({
          'results': {
            response.id: {'result': 'ok'},
          },
        }),
        200,
      );
    });
    expect(
      await campaign.submit(response, developer: true, client: mock),
      isTrue,
    );
    expect(campaign.sent, isFalse);
    expect(campaign.due(DateTime.now(), '1.8.1'), isTrue);
    await campaign.prefs.setString('community_survey_181_state', 'sent');
    expect(
      await campaign.submit(response, developer: true, client: mock),
      isTrue,
    );
    expect(campaign.sent, isTrue);
  });
  for (final enabled in [false, true]) {
    test(
      'explicit submission without a session, opt-in unchanged ($enabled)',
      () async {
        SharedPreferences.setMockInitialValues({
          'telemetry_opt_in': enabled,
          'telemetry_persistent_device_id': 'never-send',
        });
        final campaign = await CommunitySurvey.load();
        final a = SurveyResponse();
        int requests = 0;
        final client = MockClient((request) async {
          requests++;
          expect(request.url.host, 'eu.i.posthog.com');
          final event = jsonDecode(
            utf8.decode(request.bodyBytes),
          )['batch'].single;
          expect(event['distinct_id'], a.id);
          expect(event['uuid'], a.id);
          expect(event['properties'], {
            'rating': 8,
            'comment': 'Grüße',
            r'$ip': '0.0.0.0',
            r'$process_person_profile': false,
            r'$geoip_disable': true,
          });
          expect(request.body, isNot(contains('never-send')));
          return http.Response(
            requests == 1
                ? '{}'
                : jsonEncode({
                    'results': {
                      a.id: {'result': 'ok'},
                    },
                  }),
            200,
          );
        });
        expect(await campaign.submit(a, client: client), isFalse);
        expect(requests, 0);
        a.toggle(SurveyField.rating, '8');
        a.note = ' Grüße ';
        expect(await campaign.submit(a, client: client), isFalse);
        expect(campaign.sent, isFalse);
        expect(await campaign.submit(a, client: client), isTrue);
        expect(campaign.sent, isTrue);
        expect(await campaign.submit(a, client: client), isFalse);
        expect(requests, 2);
        expect(campaign.prefs.getBool('telemetry_opt_in'), enabled);
        expect(
          campaign.prefs.getKeys().any((k) => campaign.prefs.get(k) == 'Grüße'),
          isFalse,
        );
      },
    );
    testWidgets('eight pages, consent and discard decision ($enabled)', (
      tester,
    ) async {
      tester.view.physicalSize = enabled
          ? const Size(375, 750)
          : const Size(320, 568);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      int sends = 0;
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('de'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: appLocalizationDelegates,
          builder: (_, child) => AppGlassTheme(child: child!),
          home: Builder(
            builder: (context) => Scaffold(
              body: TextButton(
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => CommunitySurveyScreen(
                      optedIn: enabled,
                      submit: (a) async {
                        expect(a.has(SurveyField.friends, 'important'), isTrue);
                        sends++;
                        return sends > 1;
                      },
                    ),
                  ),
                ),
                child: const Text('start'),
              ),
            ),
          ),
        ),
      );
      Future<void> tap(Finder f) async {
        await tester.tap(f);
        await tester.pumpAndSettle();
      }

      await tester.pumpAndSettle();
      await tap(find.text('start'));
      await tap(find.byKey(const ValueKey('uses-workouts')));
      for (int i = 0; i < 7; i++) {
        expect(find.text('${i + 1} / 8'), findsOneWidget);
        if (i == 2) expect(find.textContaining(' / 14'), findsNothing);
        if (i == 4) {
          expect(find.text('Wichtig'), findsOneWidget);
          final friends = find.byKey(const ValueKey('friends-important'));
          await Scrollable.ensureVisible(
            tester.element(friends),
            alignment: 0.5,
          );
          await tester.pumpAndSettle();
          await tap(friends);
          expect(find.text('Weiter'), findsOneWidget);
          await tap(friends);
          expect(find.text('Überspringen'), findsOneWidget);
          final low = find.byKey(const ValueKey('friends-low'));
          await tester.drag(low, const Offset(140, 0));
          await tester.pumpAndSettle();
          expect(find.text('Überspringen'), findsOneWidget);
          await tap(low);
          await tap(friends);
          expect(
            find.descendant(of: low, matching: find.byIcon(LucideIcons.circle)),
            findsOneWidget,
          );
          expect(
            find.descendant(
              of: friends,
              matching: find.byIcon(LucideIcons.circle_dot),
            ),
            findsOneWidget,
          );
          expect(find.text('Weiter'), findsOneWidget);
        }
        await tap(find.byKey(const ValueKey('survey-next')));
      }
      expect(
        find.textContaining('PostHog EU'),
        enabled ? findsNothing : findsOneWidget,
      );
      expect(
        find.text(enabled ? 'Feedback senden' : 'Einmalig Feedback senden'),
        findsOneWidget,
      );
      await tap(find.text('Feedback nicht senden'));
      expect(sends, 0);
      expect(find.text('Bist du dir sicher?'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(sends, 0);
      if (enabled) {
        await tap(find.text('Feedback nicht senden'));
        await tap(find.text('Ja, verwerfen'));
        expect(sends, 0);
        expect(find.text('start'), findsOneWidget);
      } else {
        await tap(find.text('Feedback nicht senden'));
        await tap(find.text('Nein, Feedback senden'));
        expect(sends, 1);
        expect(find.textContaining('Versand konnte'), findsOneWidget);
        await tap(find.byKey(const ValueKey('survey-send')));
        expect(sends, 2);
        expect(find.text('Danke für deine Hilfe!'), findsOneWidget);
      }
    });
  }
}
