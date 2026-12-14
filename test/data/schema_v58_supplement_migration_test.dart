import 'dart:io';

import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:train_libre/data/drift_database.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('v58 only links unambiguous legacy caffeine doses', () async {
    final directory = await Directory.systemTemp.createTemp('hub-drinks');
    addTearDown(() => directory.delete(recursive: true));
    final file = File('${directory.path}/legacy.sqlite');
    final old = AppDatabase(NativeDatabase(file));
    await old
        .into(old.supplements)
        .insert(
          SupplementsCompanion.insert(
            id: const drift.Value('c'),
            code: const drift.Value('caffeine'),
            name: 'Coffee',
            dose: 80,
            unit: 'mg',
          ),
        );
    for (final day in [1, 2]) {
      final date = DateTime(2026, 1, day);
      await old
          .into(old.fluidLogs)
          .insert(
            FluidLogsCompanion.insert(
              consumedAt: date,
              amountMl: 250,
              name: 'Coffee',
              caffeinePer100ml: const drift.Value(32),
            ),
          );
      for (var i = 0; i < day; i++) {
        await old
            .into(old.supplementLogs)
            .insert(
              SupplementLogsCompanion.insert(
                supplementId: 'c',
                takenAt: date,
                amount: 80,
                unit: const drift.Value('mg'),
              ),
            );
      }
    }
    await old.customStatement('DROP INDEX idx_supplement_logs_fluid');
    await old.customStatement(
      'ALTER TABLE supplement_logs DROP COLUMN source_fluid_log_id',
    );
    await old.customStatement('PRAGMA user_version = 57');
    await old.close();
    final db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    await db.delete(db.fluidLogs).go();
    final remaining = await db.select(db.supplementLogs).get();
    expect(remaining, hasLength(2));
    expect(remaining.every((log) => log.takenAt.day == 2), isTrue);
  });

  for (final version in [54, 55, 56, 57]) {
    test(
      'v$version preserves supplement history and freezes legacy units',
      () async {
        final directory = await Directory.systemTemp.createTemp('hub-upgrade');
        addTearDown(() => directory.delete(recursive: true));
        final file = File('${directory.path}/legacy.sqlite');
        final old = AppDatabase(NativeDatabase(file));
        await old
            .into(old.supplements)
            .insert(
              SupplementsCompanion.insert(
                id: const drift.Value('sample'),
                name: 'Sample',
                dose: 1,
                unit: 'g',
                isInOverview: const drift.Value(false),
              ),
            );
        await old
            .into(old.supplementLogs)
            .insert(
              SupplementLogsCompanion.insert(
                supplementId: 'sample',
                takenAt: DateTime(2026),
                amount: 0.125,
                unit: const drift.Value('g'),
              ),
            );
        const schedule = '{"kind":"as_needed"}';
        await old
            .into(old.supplementSettingsHistory)
            .insert(
              SupplementSettingsHistoryCompanion.insert(
                supplementId: 'sample',
                dose: 2,
                unit: const drift.Value('g'),
                schedule: const drift.Value(schedule),
                isInOverview: const drift.Value(true),
              ),
            );
        await old.customStatement('DROP INDEX idx_supplement_logs_fluid');
        for (final column in [
          'supplement_logs DROP COLUMN source_fluid_log_id',
          if (version < 57) ...[
            'supplement_logs DROP COLUMN unit',
            'supplement_settings_history DROP COLUMN unit',
          ],
          if (version < 56) ...[
            'supplements DROP COLUMN schedule',
            'supplement_settings_history DROP COLUMN schedule',
            'supplement_settings_history DROP COLUMN is_in_overview',
          ],
          if (version < 55) 'supplements DROP COLUMN is_in_overview',
        ]) {
          await old.customStatement('ALTER TABLE $column');
        }
        await old.customStatement('PRAGMA user_version = $version');
        await old.close();
        final db = AppDatabase(NativeDatabase(file));
        addTearDown(db.close);
        expect(
          (await db.select(db.supplements).getSingle()).isInOverview,
          version == 54,
        );
        await db
            .update(db.supplements)
            .write(const SupplementsCompanion(unit: drift.Value('mg')));
        final log = await db.select(db.supplementLogs).getSingle();
        expect(log.unit, 'g');
        expect(log.amount, 0.125);
        final history = await db
            .select(db.supplementSettingsHistory)
            .getSingle();
        expect(history.unit, 'g');
        expect(history.dose, 2);
        expect(history.schedule, version >= 56 ? schedule : null);
        expect(history.isInOverview, version != 55);
        expect(
          await db.customSelect('PRAGMA foreign_key_check').get(),
          isEmpty,
        );
        expect(await db.reconcileSchema(), isEmpty);
      },
    );
  }
}
