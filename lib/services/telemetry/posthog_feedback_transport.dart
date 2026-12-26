import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:uuid/uuid.dart';

const String postHogProjectKey = String.fromEnvironment(
  'POSTHOG_API_KEY',
  defaultValue: 'phc_vmLGxjjWfVB58y7smThJX9mQte9Y97Kff62EmLDtNWTB',
);
const String postHogEuHost = 'https://eu.i.posthog.com';

/// One explicit submission. No SDK setup, session enrichment, queue or retry.
Future<bool> postFeedbackEvent({
  required String body,
  required String eventId,
  required String now,
  http.Client? feedbackClient,
}) async {
  final client = feedbackClient ?? http.Client();
  try {
    final response = await client
        .post(
          Uri.parse('$postHogEuHost/i/v1/analytics/events'),
          headers: {
            'Authorization': 'Bearer $postHogProjectKey',
            'Content-Type': 'application/json',
            'User-Agent': 'train-libre-feedback/1.0',
            'PostHog-Sdk-Info': 'train-libre-feedback/1.0',
            'PostHog-Request-Id': const Uuid().v4(),
            'PostHog-Attempt': '1',
            'PostHog-Request-Timestamp': now,
          },
          body: body,
        )
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) return false;
    final decoded = jsonDecode(response.body);
    final result = decoded is Map ? decoded['results'] : null;
    final event = result is Map ? result[eventId] : null;
    return event is Map &&
        (event['result'] == 'ok' ||
            (event['result'] == 'warning' &&
                event['details'] == 'person_processing_disabled'));
  } catch (_) {
    return false;
  } finally {
    if (feedbackClient == null) client.close();
  }
}
