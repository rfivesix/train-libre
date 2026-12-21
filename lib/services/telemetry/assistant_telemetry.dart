/// Only fixed categories may leave the device; proposal content stays local.
abstract final class AssistantTelemetry {
  static Map<String, String> draftProperties({
    required String? contentType,
    required String? operation,
  }) => {
    'content_type':
        const {'routine', 'plan', 'recipe', 'meal_entry'}.contains(contentType)
        ? contentType!
        : 'unknown',
    'operation': const {'create', 'update'}.contains(operation)
        ? operation!
        : 'unknown',
  };
}
