import 'dart:convert';

typedef WorkoutExerciseNote = ({String text, String type});

abstract final class WorkoutExerciseNotes {
  static const _prefix = 'train-libre-workout-notes-v1:';

  static List<WorkoutExerciseNote> decodeItems(String? stored) {
    if (stored == null || stored.trim().isEmpty) return [];
    if (stored.startsWith(_prefix)) {
      try {
        final value = jsonDecode(stored.substring(_prefix.length));
        if (value is List &&
            value.every(
              (item) =>
                  item is String ||
                  (item is Map &&
                      item['text'] is String &&
                      const [
                        'workout',
                        'exercise',
                        'routine',
                      ].contains(item['type'])),
            )) {
          return value
              .map<WorkoutExerciseNote>(
                (item) => item is String
                    ? (text: item, type: 'workout')
                    : (
                        text: item['text'] as String,
                        type: item['type'] as String,
                      ),
              )
              .toList();
        }
      } on FormatException {
        // Invalid encoded data is a legacy plain-text note.
      }
    }
    return [(text: stored, type: 'workout')];
  }

  static List<String> decode(String? stored) =>
      decodeItems(stored).map((item) => item.text).toList();

  static String? encodeItems(List<WorkoutExerciseNote> items) {
    if (items.isEmpty) return null;
    if (items.every((item) => item.type == 'workout')) {
      return encode(items.map((item) => item.text).toList());
    }
    return '$_prefix${jsonEncode(items.map((item) => {'text': item.text, 'type': item.type}).toList())}';
  }

  static String? encode(List<String> notes) {
    if (notes.isEmpty) return null;
    if (notes.length == 1 && !notes.single.startsWith(_prefix)) {
      return notes.single;
    }
    return '$_prefix${jsonEncode(notes)}';
  }

  static String display(String stored) => decode(stored).join('\n\n');
}
