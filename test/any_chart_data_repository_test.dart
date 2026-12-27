import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:train_libre/data/database_helper.dart';
import 'package:train_libre/data/drift_database.dart' as db;
import 'package:train_libre/features/diary/data/sources/product_local_data_source.dart';
import 'package:train_libre/features/diary/domain/models/fluid_entry.dart';
import 'package:train_libre/features/settings/presentation/developer_lab/statistics_sample_data_seeder.dart';
import 'package:train_libre/features/statistics/data/any_chart/any_chart_data_repository.dart';
import 'package:train_libre/features/statistics/data/any_chart/any_chart_metric_catalog.dart';
import 'package:train_libre/features/statistics/domain/any_chart/any_chart_models.dart';
import 'package:train_libre/features/supplements/domain/models/supplement_log.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('AnyChartDataRepository (real SQLite integration)', () {
    late db.AppDatabase database;
    late DatabaseHelper dbHelper;
    late AnyChartDataRepository repository;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      database = db.AppDatabase(NativeDatabase.memory());
      dbHelper = DatabaseHelper.forTesting(database);
      DatabaseHelper.setDriftDb(database);
      await dbHelper.ensureStandardSupplements();
      repository = AnyChartDataRepository(
        databaseHelper: dbHelper,
        productDataSource: ProductLocalDataSource(database),
      );
    });

    tearDown(() async {
      await database.close();
    });

    test('returns clean empty series on completely empty database', () async {
      final range = DateTimeRange(
        start: DateTime(2026, 5, 1),
        end: DateTime(2026, 5, 30),
      );

      for (final metric in AnyChartMetricCatalog.builtInMetrics.take(12)) {
        final raw = await repository.fetchMetricSeries(
          metricId: metric.id,
          range: range,
        );
        expect(raw.points, isEmpty, reason: 'Expected empty for ${metric.id}');
      }
    });

    test(
      'loads accurate daily series across every domain with seeded & extra data',
      () async {
        final anchor = DateTime(2026, 6, 1, 12, 0);
        await StatisticsSampleDataSeeder.seedAll(
          dbHelper: dbHelper,
          demoDate: anchor,
        );

        // Add wellbeing entries, custom measurement, caffeine drink, supplement
        // logs, cardio activity, and an incomplete nutrition day.
        final incompleteDay = DateTime(2026, 5, 25);
        await dbHelper.setIncompleteNutritionDay(incompleteDay, true);

        await database.into(database.wellbeingEntries).insert(
          db.WellbeingEntriesCompanion.insert(
            kind: 'energy',
            occurredAt: DateTime(2026, 5, 28, 9, 0),
            timePrecision: 'exact',
            value: const drift.Value(4),
          ),
        );
        await database.into(database.wellbeingEntries).insert(
          db.WellbeingEntriesCompanion.insert(
            kind: 'sleep',
            occurredAt: DateTime(2026, 5, 28, 7, 30),
            timePrecision: 'exact',
            value: const drift.Value(5),
          ),
        );
        await database.into(database.wellbeingEntries).insert(
          db.WellbeingEntriesCompanion.insert(
            kind: 'complaint',
            symptom: const drift.Value('headache'),
            occurredAt: DateTime(2026, 5, 29, 14, 0),
            timePrecision: 'exact',
            severity: const drift.Value(2),
          ),
        );

        await database.into(database.measurements).insert(
          db.MeasurementsCompanion.insert(
            type: 'waist',
            value: 81.5,
            unit: 'cm',
            date: DateTime(2026, 5, 27, 8, 0),
          ),
        );
        await database.into(database.measurements).insert(
          db.MeasurementsCompanion.insert(
            type: 'grip_strength',
            value: 58.0,
            unit: 'kg',
            date: DateTime(2026, 5, 27, 8, 0),
          ),
        );

        await dbHelper.insertFluidEntry(
          FluidEntry(
            timestamp: DateTime(2026, 5, 28, 8, 30),
            quantityInMl: 250,
            name: 'Coffee',
            caffeinePer100ml: 40,
          ),
        );

        final supplements = await dbHelper.getAllSupplements();
        final creatine = supplements.firstWhere(
          (s) => s.code == 'creatine' || s.name.toLowerCase().contains('creatin'),
          orElse: () => supplements.first,
        );
        await dbHelper.insertSupplementLog(
          SupplementLog(
            supplementId: creatine.id!,
            dose: 5,
            unit: creatine.unit,
            timestamp: DateTime(2026, 5, 28, 10, 0),
          ),
        );

        final range = DateTimeRange(
          start: DateTime(2026, 5, 3),
          end: DateTime(2026, 6, 1),
        );

        // Sleep metrics
        for (final id in [
          'sleep.score',
          'sleep.duration',
          'sleep.efficiency',
          'sleep.deep',
          'sleep.rem',
          'sleep.light',
          'sleep.awake',
        ]) {
          final series = await repository.fetchMetricSeries(
            metricId: id,
            range: range,
          );
          expect(series.points, isNotEmpty, reason: '$id should have data');
        }

        // Pulse & HRV metrics
        for (final id in [
          'pulse.resting',
          'pulse.avg',
          'pulse.min',
          'pulse.max',
          'pulse.hrv',
        ]) {
          final series = await repository.fetchMetricSeries(
            metricId: id,
            range: range,
          );
          expect(series.points, isNotEmpty, reason: '$id should have data');
        }

        // Nutrition & incomplete day filtering
        final caloriesComparison = await repository.loadComparison(
          profile: const AnyChartProfile(
            id: 'test',
            name: 'Test',
            primaryMetricId: 'nutrition.calories',
            secondaryMetricId: 'nutrition.protein',
          ),
          range: range,
        );
        expect(caloriesComparison.primary.rawPoints, isNotEmpty);
        expect(caloriesComparison.secondary!.rawPoints, isNotEmpty);
        expect(
          caloriesComparison.primary.excludedIncompleteDays,
          contains(incompleteDay),
        );
        expect(
          caloriesComparison.primary.rawPoints.any(
            (p) =>
                p.day.year == incompleteDay.year &&
                p.day.month == incompleteDay.month &&
                p.day.day == incompleteDay.day,
          ),
          isFalse,
        );

        // Water, Caffeine, Calorie Delta
        for (final id in [
          'nutrition.water',
          'nutrition.caffeine',
          'nutrition.calorie_delta',
        ]) {
          final series = await repository.fetchMetricSeries(
            metricId: id,
            range: range,
          );
          expect(series.points, isNotEmpty, reason: '$id should have data');
        }

        // Body & dynamic custom measurements
        for (final id in [
          'body.weight',
          'body.weight_trend',
          'measurement:waist',
          'measurement:grip_strength',
        ]) {
          final series = await repository.fetchMetricSeries(
            metricId: id,
            range: range,
          );
          expect(series.points, isNotEmpty, reason: '$id should have data');
        }

        // Steps & Training
        for (final id in [
          'activity.steps',
          'training.volume',
          'training.sets',
          'training.reps',
          'training.duration',
          'training.workouts',
          'training.max_e1rm',
        ]) {
          final series = await repository.fetchMetricSeries(
            metricId: id,
            range: range,
          );
          expect(series.points, isNotEmpty, reason: '$id should have data');
        }

        // Wellbeing & Supplements
        for (final id in [
          'wellbeing.energy',
          'wellbeing.sleep_feeling',
          'wellbeing.complaints_count',
          'wellbeing.complaint_severity',
          'supplements.total_logs',
        ]) {
          final series = await repository.fetchMetricSeries(
            metricId: id,
            range: range,
          );
          expect(series.points, isNotEmpty, reason: '$id should have data');
        }

        // Dynamic catalog discovery
        final catalog = await repository.catalog.loadAvailableCatalog(
          languageCode: 'de',
        );
        expect(
          catalog.any((m) => m.id == 'measurement:grip_strength'),
          isTrue,
        );
        expect(
          catalog.any((m) => m.id.startsWith(AnyChartMetricCatalog.supplementPrefix)),
          isTrue,
        );
        expect(
          catalog.any((m) => m.id.startsWith(AnyChartMetricCatalog.exerciseE1rmPrefix)),
          isTrue,
        );
        expect(
          catalog.firstWhere((m) => m.id == 'sleep.score').hasRecordedData,
          isTrue,
        );

        // Dynamic exercise e1RM & supplement series
        final exerciseMetric = catalog.firstWhere(
          (m) => m.id.startsWith(AnyChartMetricCatalog.exerciseE1rmPrefix),
        );
        final exSeries = await repository.fetchMetricSeries(
          metricId: exerciseMetric.id,
          range: range,
        );
        expect(exSeries.points, isNotEmpty);

        // Earliest date lookup
        final earliest = await repository.getEarliestDateForMetrics([
          'sleep.score',
          'body.weight',
        ]);
        expect(earliest, isNotNull);
        expect(earliest!.isBefore(anchor), isTrue);
      },
    );
  });
}
