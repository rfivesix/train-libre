@TestOn('vm')
library;

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:train_libre/demo/seed_time_zone.dart';

void main() {
  // Exercise the same compressed snapshot the browser receives. Never mutate
  // the file that will be published, even when a test fails.
  for (final minutes in [-420, -240, -210, 0, 120, 330, 540]) {
    test(
      'demo fixture preserves pulse and sleep samples at UTC offset $minutes min',
      () {
        final dir = Directory.systemTemp.createTempSync('demo-zone-');
        addTearDown(() => dir.deleteSync(recursive: true));
        final file = File('${dir.path}/test.sqlite');
        file.writeAsBytesSync(
          gzip.decode(
            File('build/app_demo/demo.sqlite.gzbin').readAsBytesSync(),
          ),
        );
        final db = sqlite3.open(file.path);
        addTearDown(db.close);
        const fields = {
          'demo_pulse': 'sampled_at',
          'pulse_hourly_aggregates': 'bucket_start_ms',
          'sleep_canonical_heart_rate_samples': 'sampled_at',
        };
        List<int> times(String table, String field) => [
          for (final row in db.select(
            'SELECT $field FROM $table ORDER BY $field',
          ))
            row[field] as int,
        ];
        final before = fields.map(
          (table, field) => MapEntry(table, times(table, field)),
        );
        final offset = Duration(minutes: minutes);
        localizeDemoSeed(db, offset);
        for (final entry in fields.entries) {
          final original = before[entry.key]!;
          expect(original, isNotEmpty);
          expect(
            times(entry.key, entry.value),
            orderedEquals(original.map((t) => t - offset.inMilliseconds)),
          );
        }
        expect(
          db
              .select(
                'SELECT count(DISTINCT night_date) FROM sleep_nightly_analyses',
              )
              .single
              .values
              .single,
          30,
        );
        expect(db.select('PRAGMA foreign_key_check'), isEmpty);
      },
    );
  }
}
