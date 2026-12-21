import 'dart:typed_data';

import 'package:flutter_body_highlighter/flutter_body_highlighter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:train_libre/features/home_widgets/application/workout_heatmap_publisher.dart';
import 'package:train_libre/features/home_widgets/data/home_widget_channel.dart';
import 'package:train_libre/features/home_widgets/domain/build_home_widget_snapshot.dart';
import 'package:train_libre/features/statistics/domain/recovery_load_engine.dart';
import 'package:train_libre/features/statistics/domain/recovery_payload_models.dart';
import 'package:train_libre/generated/app_localizations_en.dart';

class _Files extends HomeWidgetChannel {
  final files = <String, Uint8List>{};
  int writes = 0;

  @override
  Future<bool> sharedFileExists(String name) async => files.containsKey(name);

  @override
  Future<bool> writeSharedFile(String name, Uint8List? bytes) async {
    writes++;
    files[name] = bytes!;
    return true;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _Files files;
  late WorkoutHeatmapPublisher publisher;

  setUp(() {
    files = _Files();
    publisher = WorkoutHeatmapPublisher(channel: files);
  });

  RecoveryMusclePayload muscle(String group, String state) =>
      RecoveryMusclePayload.fromMap({'muscleGroup': group, 'state': state});

  test(
    'reuses the map only for the same muscles, states and body model',
    () async {
      final muscles = [
        for (final name in [
          'chest',
          'back',
          'shoulders',
          'biceps',
          'triceps',
          'quads',
          'hamstrings',
          'glutes',
          'lower back',
          'adductors',
          'forearms',
        ])
          muscle(name, 'recovering'),
        muscle('abs', 'ready'),
        muscle('calves', 'fresh'),
      ];
      Future<String?> publish(BodyGender gender) =>
          publisher.publishRecovery(muscles: muscles, gender: gender);

      final first = await publish(BodyGender.male);
      expect(first, startsWith('recovery_heatmap_'));
      expect(files.files[first]!.length, greaterThan(2000));
      expect(await publish(BodyGender.male), first);
      expect(files.writes, 1);
      expect(await publish(BodyGender.female), isNot(first));
      muscles[0] = muscle('chest', 'ready');
      muscles[11] = muscle('abs', 'recovering');
      final changed = await publish(BodyGender.male);
      expect(changed, isNot(first));
      expect(files.files[changed], isNot(equals(files.files[first])));
      expect(files.writes, 3);
    },
  );

  test(
    'empty training history publishes a fresh map and all 13 counts',
    () async {
      final analysis = const RecoveryLoadEngine().analyze(
        inputs: const [],
        now: DateTime.utc(2026),
      );
      final payload = RecoveryAnalyticsPayload.fromMap(analysis.toMap());
      final name = await publisher.publishRecovery(
        muscles: payload.muscles,
        gender: BodyGender.male,
      );
      final widget = buildHomeWidgetRecovery(
        payload: payload,
        l10n: AppLocalizationsEn(),
        heatmapImageName: name,
      );
      expect(widget.hasData, isTrue);
      expect(widget.states.map((s) => s.count), [0, 0, 13]);
      expect(files.files[widget.heatmapImageName], isNotEmpty);
    },
  );

  test('no visible muscles produces no image', () async {
    expect(
      await publisher.publishRecovery(
        muscles: [muscle('brachialis', 'ready')],
        gender: BodyGender.male,
      ),
      isNull,
    );
  });
}
