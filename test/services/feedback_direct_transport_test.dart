import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:train_libre/services/telemetry/telemetry_service_posthog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test(
    'sends exact UTF-8 preview only with opt-in and accepts per-event success',
    () async {
      var requests = 0;
      final report =
          '${List.filled(500, 'Notiz 🏋️').join(' ')}\nweight_kg: 73.2';
      final client = MockClient((request) async {
        requests++;
        expect(request.url.host, 'eu.i.posthog.com');
        expect(request.url.path, '/i/v1/analytics/events');
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(DateTime.tryParse(body['created_at'] as String), isNotNull);
        final event = (body['batch'] as List).single as Map<String, dynamic>;
        expect(body['created_at'], event['timestamp']);
        final properties = event['properties'] as Map<String, dynamic>;
        expect(properties, isNot(contains('report_text')));
        expect(properties['user_note_length'], 12);
        expect(properties['user_note'], 'private note');
        expect(properties['diag_weight_kg'], 73.2);
        expect(properties['perf_frames'], 500);
        expect(properties[r'$geoip_disable'], true);
        expect(properties[r'$ip'], '0.0.0.0');
        expect(event['options'], {'process_person_profile': false});
        return http.Response(
          jsonEncode({
            'results': {
              event['uuid']: {'result': 'ok'},
            },
          }),
          200,
        );
      });
      SharedPreferences.setMockInitialValues({});
      final service = PostHogTelemetryService(
        feedbackClient: client,
        feedbackDistinctId: () async => 'test-session-id',
      );
      await service.isOptedIn();
      expect(
        await service.sendFeedbackReport(
          reportText: report,
          includedSections: ['user_note'],
          userNoteLength: 12,
          reportProperties: {
            'user_note': 'private note',
            'diag_weight_kg': 73.2,
            'perf_frames': 500,
            r'$ip': 'bad',
          },
        ),
        isFalse,
      );
      expect(requests, 0);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('telemetry_opt_in', true);
      await service.isOptedIn();
      expect(
        await service.sendFeedbackReport(
          reportText: report,
          includedSections: ['user_note'],
          userNoteLength: 12,
          reportProperties: {
            'user_note': 'private note',
            'diag_weight_kg': 73.2,
            'perf_frames': 500,
            r'$ip': 'bad',
          },
        ),
        isTrue,
      );
      expect(requests, 1);
    },
  );

  test('rejects oversized reports and unconfirmed server results without truncation', () async {
    SharedPreferences.setMockInitialValues({'telemetry_opt_in': true});
    var calls = 0;
    final client = MockClient((request) async {
      calls++;
      return http.Response('{"results":{}}', 200);
    });
    final service = PostHogTelemetryService(
      feedbackClient: client,
      feedbackDistinctId: () async => 'test-session-id',
    );
    await service.isOptedIn();
    expect(
      await service.sendFeedbackReport(
        reportText: List.filled(860000, 'x').join(),
        includedSections: [],
        userNoteLength: 0,
        reportProperties: {'user_note': List.filled(860000, 'x').join()},
      ),
      isFalse,
    );
    expect(calls, 0);
    expect(
      await service.sendFeedbackReport(
        reportText: 'report',
        includedSections: [],
        userNoteLength: 0,
        reportProperties: {},
      ),
      isFalse,
    );
    expect(calls, 1);
  });
}
