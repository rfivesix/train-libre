import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:train_libre/data/drift_database.dart';
import 'package:train_libre/features/workout/data/manual_training_plan_repository.dart';
import 'package:train_libre/features/workout/domain/models/manual_training_plan.dart';
import 'package:train_libre/services/telemetry/telemetry_service.dart';
import 'package:train_libre/services/telemetry/telemetry_service_noop.dart';

class _RecordingTelemetry extends NoOpTelemetryService {
  final deletedKinds = <String>[];

  @override
  Future<void> trackTrainingPlanDeleted({required String kind}) async {
    deletedKinds.add(kind);
  }
}

void main() {
  test('plan deletion is reported once after a successful deletion', () async {
    final database = AppDatabase(NativeDatabase.memory());
    final recorder = _RecordingTelemetry();
    TelemetryService.instance = recorder;
    addTearDown(() async {
      TelemetryService.instance = const NoOpTelemetryService();
      await database.close();
    });
    final repository = ManualTrainingPlanRepository(database: database);
    final id = await repository.createPlan(
      name: 'Private plan name',
      kind: TrainingPlanKind.sequence,
      days: [
        const TrainingPlanDay(
          routineSnapshot: {'id': 1, 'name': 'A', 'exercises': []},
        ),
        const TrainingPlanDay(),
      ],
      activate: false,
    );
    await repository.deletePlan(id);
    await repository.deletePlan(id);
    await repository.deletePlan('missing');
    expect(recorder.deletedKinds, ['sequence']);
  });
}
