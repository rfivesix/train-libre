import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:train_libre/data/drift_database.dart'
    hide Supplement, SupplementLog;
import 'package:train_libre/features/supplements/data/sources/supplement_local_data_source.dart';
import 'package:train_libre/features/supplements/domain/models/supplement.dart';
import 'package:train_libre/features/supplements/domain/models/supplement_schedule.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('plan and overview changes do not rewrite previous days', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final source = SupplementLocalDataSource(db);
    await source.insertSupplement(
      Supplement(name: 'Test', defaultDose: 5, unit: 'g'),
    );
    final initial = (await source.getAllSupplements()).single;
    await source.updateSupplement(
      Supplement(
        id: initial.id,
        name: initial.name,
        defaultDose: 7,
        unit: 'g',
        isInOverview: false,
        schedule: const SupplementSchedule(kind: 'as_needed'),
      ),
    );
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    final old = (await source.getSupplementsForDate(yesterday)).single;
    expect(old.isTracked, isTrue);
    expect(old.defaultDose, 5);
    expect(old.isInOverview, isTrue);
    final current =
        (await source.watchSupplementsForDate(DateTime.now()).first).single;
    expect(current.isTracked, isFalse);
    expect(current.isInOverview, isFalse);
    expect(current.defaultDose, 7);
  });
}
