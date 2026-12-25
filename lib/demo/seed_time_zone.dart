import 'package:sqlite3/common.dart';

/// The fixture encodes local wall-clock times as UTC. Run once on a fresh copy.
void localizeDemoSeed(CommonDatabase db, Duration offset) {
  if (offset == Duration.zero) return;
  const columns = {
    'user_goals': 'start_date baseline_date target_date',
    'measurements': 'date',
    'daily_goals_history': 'created_at updated_at',
    'workout_logs': 'start_time end_time created_at updated_at',
    'set_logs': 'created_at updated_at',
    'macro_entries': 'consumed_at',
    'nutrition_logs': 'consumed_at',
    'fluid_logs': 'consumed_at',
    'health_step_segments': 'start_at end_at',
    'sleep_canonical_sessions': 'started_at ended_at',
    'sleep_canonical_stage_segments': 'started_at ended_at',
    'sleep_canonical_heart_rate_samples': 'sampled_at',
    'pulse_hourly_aggregates':
        'bucket_start_ms bucket_end_ms first_sample_ms last_sample_ms',
    'demo_pulse': 'sampled_at',
    'supplement_logs': 'taken_at',
    'pulse_hrv_samples': 'start_ms end_ms',
  };

  // Two timestamps are also INTEGER PRIMARY KEYs. Moving them in place
  // can collide with rows SQLite hasn't updated yet. Stage the positive
  // fixture keys in the negative range before assigning their final values.
  const timeKeys = {
    'pulse_hourly_aggregates': 'bucket_start_ms',
    'demo_pulse': 'sampled_at',
  };
  db.execute('BEGIN');
  try {
    for (final entry in columns.entries) {
      final table = entry.key;
      final millis =
          table == 'demo_pulse' ||
          table.startsWith('sleep_') ||
          table.startsWith('pulse_');
      final shift = millis ? offset.inMilliseconds : offset.inSeconds;
      final key = timeKeys[table];
      if (key != null) db.execute('UPDATE $table SET $key = -$key');
      final fields = entry.value
          .split(' ')
          .map((column) {
            final source = column == key ? '-$column' : column;
            return '$column = $source - ?1';
          })
          .join(', ');
      db.execute('UPDATE $table SET $fields', [shift]);
    }
    db.execute('COMMIT');
  } catch (_) {
    db.execute('ROLLBACK');
    rethrow;
  }
}
