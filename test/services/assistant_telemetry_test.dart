import 'package:flutter_test/flutter_test.dart';
import 'package:train_libre/services/telemetry/assistant_telemetry.dart';

void main() {
  test('draft telemetry only permits fixed content and operation values', () {
    expect(
      AssistantTelemetry.draftProperties(
        contentType: 'plan',
        operation: 'update',
      ),
      {'content_type': 'plan', 'operation': 'update'},
    );
    expect(
      AssistantTelemetry.draftProperties(
        contentType: 'private training plan',
        operation: 'private notes',
      ),
      {'content_type': 'unknown', 'operation': 'unknown'},
    );
  });
}
