import 'dart:async';
import 'dart:io'
    if (dart.library.js_interop) 'package:train_libre/demo/web_io.dart';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'telemetry/telemetry_service.dart';

/// Only completed, locally saved activities arm a future opening. StoreKit
/// owns display and submission. A successful call is not a review.
class AppReviewService {
  AppReviewService._();
  static final instance = AppReviewService._();
  static const _channel = MethodChannel('trainlibre.app/review');
  static const _last = 'store_review_last_request_ms';
  static const _pending = 'store_review_pending_activity';
  static const cooldown = Duration(days: 30);
  bool _busy = false;

  static bool get supported => !kIsWeb && Platform.isIOS;

  Future<void> record(ReviewTrigger trigger) async {
    if (!supported) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      await arm(prefs, trigger, DateTime.now());
    } catch (e) {
      debugPrint('Could not schedule review: $e');
    }
  }

  @visibleForTesting
  Future<void> arm(
    SharedPreferences prefs,
    ReviewTrigger trigger,
    DateTime now,
  ) async {
    if (prefs.containsKey(_pending)) return;
    await prefs.setStringList(_pending, [
      trigger.name,
      now.millisecondsSinceEpoch.toString(),
    ]);
  }

  Future<void> onOpen({
    required DateTime openedAt,
    required ReviewOpening opening,
    required String screen,
    required bool Function() canPresent,
  }) async {
    if (!supported) return;
    try {
      await requestIfDue(
        await SharedPreferences.getInstance(),
        openedAt: openedAt,
        canPresent: canPresent,
        request: () async =>
            await _channel.invokeMethod<bool>('requestReview') == true,
        report: (trigger, repeat, result) =>
            TelemetryService.instance.trackAppReviewRequest(
              trigger: trigger,
              opening: opening,
              screen: screen,
              repeat: repeat,
              result: result,
            ),
      );
    } catch (e) {
      debugPrint('Could not request review: $e');
    }
  }

  @visibleForTesting
  Future<void> requestIfDue(
    SharedPreferences prefs, {
    required DateTime openedAt,
    required bool Function() canPresent,
    required Future<bool> Function() request,
    required Future<void> Function(ReviewTrigger, bool, ReviewRequestResult)
    report,
  }) async {
    if (_busy) return;
    final pending = prefs.getStringList(_pending);
    if (pending == null || pending.length != 2) return;
    final activity = int.tryParse(pending.last);
    final now = openedAt.millisecondsSinceEpoch;
    if (activity == null || activity >= now) return;
    final last = prefs.getInt(_last);
    if (last != null &&
        (activity <= last || now - last < cooldown.inMilliseconds)) {
      return;
    }
    final trigger = ReviewTrigger.values.byName(pending.first);
    if (!canPresent()) return;
    _busy = true;
    try {
      ReviewRequestResult result;
      try {
        result = await request()
            ? ReviewRequestResult.requested
            : ReviewRequestResult.unavailable;
      } catch (_) {
        result = ReviewRequestResult.error;
      }
      if (result == ReviewRequestResult.requested) {
        await prefs.setInt(_last, now);
        await prefs.remove(_pending);
      }
      await report(trigger, last != null, result);
    } finally {
      _busy = false;
    }
  }
}
