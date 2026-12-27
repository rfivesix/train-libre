import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../services/telemetry/posthog_feedback_transport.dart';
import '../../whats_new/domain/whats_new_release.dart';
import '../domain/survey_response.dart';

class CommunitySurvey {
  static const supported =
      !kIsWeb && !bool.fromEnvironment('DISABLE_TELEMETRY');
  static const _prefix = 'community_survey_181_';
  static const _days = '${_prefix}days';
  static const _state = '${_prefix}state';
  static const _later = '${_prefix}later';
  static const _last = '${_prefix}last';

  final SharedPreferences prefs;
  CommunitySurvey(this.prefs);

  bool get sent => prefs.getString(_state) == 'sent';

  // Existing installs have no day counter. Count local dates only for people
  // who start onboarding with this version, including foreground resumes.
  Future<void> recordDay(DateTime now, {bool fresh = false}) async {
    if (!supported || (!fresh && !prefs.containsKey(_days))) return;
    final days = prefs.getInt(_days) ?? 0;
    final date = now.year * 10000 + now.month * 100 + now.day;
    if (days >= 7 || prefs.getInt(_last) == date) return;
    await prefs.setInt(_last, date);
    await prefs.setInt(_days, days + 1);
  }

  bool due(DateTime now, String version) {
    final v = AppVersion.parse(version);
    if (!supported ||
        v.major != 1 ||
        v.minor != 8 ||
        v.patch != 1 ||
        prefs.containsKey(_state)) {
      return false;
    }
    if ((prefs.getInt(_days) ?? 7) < 7) return false;
    return now.millisecondsSinceEpoch >= (prefs.getInt(_later) ?? 0);
  }

  Future<void> postpone() async {
    if (prefs.containsKey(_later)) {
      await dismiss();
    } else {
      await prefs.setInt(
        _later,
        DateTime.now().add(const Duration(days: 7)).millisecondsSinceEpoch,
      );
    }
  }

  Future<void> dismiss() async {
    if (!sent) await prefs.setString(_state, 'dismissed');
  }

  static Future<CommunitySurvey> load() async =>
      CommunitySurvey(await SharedPreferences.getInstance());
  static Future<void> activeDay({bool fresh = false}) async {
    try {
      await (await load()).recordDay(DateTime.now(), fresh: fresh);
    } catch (_) {
      /* Optional prompts must never delay onboarding. */
    }
  }

  static Future<bool> shouldInvite() async {
    if (!supported) return false;
    try {
      final campaign = await load();
      return campaign.due(
        DateTime.now(),
        (await PackageInfo.fromPlatform()).version,
      );
    } catch (_) {
      return false;
    }
  }

  /// Send only on the explicit final action. Never read or change telemetry
  /// preferences here. The random response ID is stable across manual retries.
  Future<bool> submit(
    SurveyResponse response, {
    bool developer = false,
    @visibleForTesting http.Client? client,
  }) async {
    final answers = response.properties;
    if (!supported ||
        answers.isEmpty ||
        (!developer && sent) ||
        (kDebugMode &&
            !developer &&
            client == null &&
            !const bool.fromEnvironment("ENABLE_DEBUG_TELEMETRY"))) {
      return false;
    }
    final now = DateTime.now().toUtc().toIso8601String();
    final body = jsonEncode({
      'created_at': now,
      'batch': [
        {
          'event': 'community_survey_181_submitted',
          'uuid': response.id,
          'distinct_id': response.id,
          'timestamp': now,
          'options': {'process_person_profile': false},
          'properties': {
            ...answers,
            if (developer || (kDebugMode && client == null)) ...{
              'build_mode': 'debug',
              'is_internal_user': true,
            },
            r'$process_person_profile': false,
            r'$geoip_disable': true,
            r'$ip': '0.0.0.0',
          },
        },
      ],
    });
    final accepted = await postFeedbackEvent(
      body: body,
      eventId: response.id,
      now: now,
      feedbackClient: client,
    );
    if (accepted && !developer) {
      // A local write failure must not prompt another upload after an ACK.
      try {
        await prefs.setString(_state, 'sent');
      } catch (_) {}
    }
    return accepted;
  }
}
