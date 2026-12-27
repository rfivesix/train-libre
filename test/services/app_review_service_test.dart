import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:train_libre/services/app_review_service.dart';
import 'package:train_libre/services/telemetry/telemetry_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final service = AppReviewService.instance;
  final start = DateTime.utc(2026, 12, 26);
  late SharedPreferences prefs;
  late List<(ReviewTrigger, bool, ReviewRequestResult)> reports;
  late int calls;
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    reports = [];
    calls = 0;
  });

  Future<void> open(
    DateTime when, {
    bool ready = true,
    Future<bool> Function()? native,
  }) => service.requestIfDue(
    prefs,
    openedAt: when,
    canPresent: () => ready,
    request: () async {
      calls++;
      return native == null ? true : await native();
    },
    report: (trigger, repeat, result) async {
      reports.add((trigger, repeat, result));
    },
  );

  for (final trigger in ReviewTrigger.values) {
    test('$trigger needs a later opening and a free main screen', () async {
      await open(start);
      await service.arm(prefs, trigger, start);
      await open(start);
      final next = start.add(const Duration(minutes: 1));
      await open(next, ready: false);
      expect(calls, 0);
      await open(next);
      await open(next.add(const Duration(days: 60)));
      expect(calls, 1);
      expect(reports.single, (trigger, false, ReviewRequestResult.requested));
    });
  }

  test(
    'new activity can arm a repeat but cannot bypass the 30 day wait',
    () async {
      await service.arm(
        prefs,
        ReviewTrigger.workout,
        start.subtract(const Duration(hours: 1)),
      );
      await open(start);
      await service.arm(
        prefs,
        ReviewTrigger.nutrition,
        start.add(const Duration(days: 1)),
      );
      await service.arm(
        prefs,
        ReviewTrigger.workout,
        start.add(const Duration(days: 2)),
      );
      final due = start.add(const Duration(days: 30));
      await open(due.subtract(const Duration(milliseconds: 1)));
      expect(calls, 1);
      await open(due);
      expect(calls, 2);
      expect(reports.last, (
        ReviewTrigger.nutrition,
        true,
        ReviewRequestResult.requested,
      ));
    },
  );

  test(
    'failed platform calls preserve eligibility and never report success',
    () async {
      await service.arm(prefs, ReviewTrigger.workout, start);
      await open(
        start.add(const Duration(minutes: 1)),
        native: () async => false,
      );
      await open(
        start.add(const Duration(minutes: 2)),
        native: () async => throw Exception(),
      );
      await open(start.add(const Duration(minutes: 3)));
      expect(reports.map((r) => r.$3), [
        ReviewRequestResult.unavailable,
        ReviewRequestResult.error,
        ReviewRequestResult.requested,
      ]);
      expect(reports.every((r) => !r.$2), isTrue);
    },
  );

  test('overlapping callbacks issue only one request', () async {
    await service.arm(prefs, ReviewTrigger.nutrition, start);
    final next = start.add(const Duration(days: 1));
    final gate = Completer<bool>();
    final first = open(next, native: () => gate.future);
    await open(next);
    gate.complete(true);
    await first;
    expect(calls, 1);
    expect(reports, hasLength(1));
  });
}
