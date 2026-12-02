import 'package:flutter_test/flutter_test.dart';
import 'package:train_libre/features/workout/domain/models/workout_exercise_notes.dart';

void main() {
  test('preserves independent multiline, duplicate and unicode notes', () {
    final notes = ['A\n\nB', '🥇', '🥇'];
    final saved = WorkoutExerciseNotes.encode(notes);
    expect(WorkoutExerciseNotes.decode(saved), notes);
    expect(WorkoutExerciseNotes.display(saved!), 'A\n\nB\n\n🥇\n\n🥇');
  });

  test(
    'keeps old plain notes and escapes a note beginning with the marker',
    () {
      const legacy = 'An older\n\nnote';
      expect(WorkoutExerciseNotes.decode(legacy), [legacy]);
      const markerText = 'train-libre-workout-notes-v1:["ordinary user text"]';
      expect(
        WorkoutExerciseNotes.decode(WorkoutExerciseNotes.encode([markerText])),
        [markerText],
      );
      const malformed = 'train-libre-workout-notes-v1:not-json';
      expect(WorkoutExerciseNotes.decode(malformed), [malformed]);
    },
  );
}
