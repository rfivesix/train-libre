import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:train_libre/core/infrastructure/basis_data_manager.dart';
import 'package:train_libre/data/database_helper.dart';
import 'package:train_libre/data/drift_database.dart' as db;
import 'package:train_libre/features/exercise_catalog/data/exercise_catalog_repository.dart';
import 'package:train_libre/features/exercise_catalog/data/sources/exercise_catalog_local_data_source.dart';
import 'package:train_libre/features/exercise_catalog/domain/exercise_locale_chain.dart';
import 'package:train_libre/features/exercise_catalog/domain/exercise_search_index.dart';
import 'package:train_libre/features/exercise_catalog/presentation/exercise_catalog_screen.dart';
import 'package:train_libre/features/workout/data/sources/workout_local_data_source.dart';
import 'package:train_libre/generated/app_localizations.dart';
import 'package:train_libre/l10n/app_localization_delegates.dart';
import 'package:train_libre/widgets/common/database_placeholder_widget.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'ExerciseCatalogScreen never flashes placeholder or empty text when initialized and clears immediately',
    (tester) async {
      SharedPreferences.setMockInitialValues({
        'is_exercise_catalog_initialized': true,
      });
      final database = db.AppDatabase(NativeDatabase.memory());
      DatabaseHelper.setDriftDb(database);
      BasisDataManager.instance.invalidateCatalogPresenceCache();
      ExerciseLocaleChain.invalidate();
      ExerciseSearchIndex.invalidateAll();
      addTearDown(DatabaseHelper.closeAndResetDriftDb);

      await tester.runAsync(() async {
        await database.into(database.exercises).insert(
          db.ExercisesCompanion.insert(
            id: const drift.Value('ex-bench'),
            source: const drift.Value('wger'),
            status: const drift.Value('active'),
            categoryName: const drift.Value('Chest'),
          ),
        );
        await database.into(database.exerciseTranslations).insert(
          db.ExerciseTranslationsCompanion.insert(
            exerciseId: 'ex-bench',
            languageCode: 'de',
            name: 'Bankdrücken',
          ),
        );
        await database.into(database.exercises).insert(
          db.ExercisesCompanion.insert(
            id: const drift.Value('ex-squat'),
            source: const drift.Value('wger'),
            status: const drift.Value('active'),
            categoryName: const drift.Value('Legs'),
          ),
        );
        await database.into(database.exerciseTranslations).insert(
          db.ExerciseTranslationsCompanion.insert(
            exerciseId: 'ex-squat',
            languageCode: 'de',
            name: 'Kniebeugen',
          ),
        );
      });

      final repo = ExerciseCatalogRepository(
        localDataSource: ExerciseCatalogLocalDataSource(
          database,
          workoutDbHelper: WorkoutLocalDataSource.forTesting(database),
        ),
      );

      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('de'),
          localizationsDelegates: appLocalizationDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: ExerciseCatalogScreen(
            isSelectionMode: true,
            repository: repo,
          ),
        ),
      );

      // Frame 1: must NOT show DatabasePlaceholderWidget or empty-state text.
      expect(find.byType(DatabasePlaceholderWidget), findsNothing);
      expect(find.text('Keine Übungen gefunden.'), findsNothing);

      // Allow async DB queries to settle.
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();

      expect(find.byType(DatabasePlaceholderWidget), findsNothing);
      expect(find.text('Bankdrücken'), findsOneWidget);
      expect(find.text('Kniebeugen'), findsOneWidget);

      // Search by semantic category ("Brust") -> shows Bankdrücken, hides Kniebeugen.
      final field = find.byType(TextField);
      await tester.enterText(field, 'Brust');
      await tester.pump(const Duration(milliseconds: 150));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Bankdrücken'), findsOneWidget);
      expect(find.text('Kniebeugen'), findsNothing);

      // Tap Clear -> immediately restores full list without waiting for debounce.
      final l10n = AppLocalizations.of(tester.element(field))!;
      await tester.tap(find.byTooltip(l10n.clearSearch));
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      await tester.pumpAndSettle();

      expect(tester.widget<TextField>(field).controller!.text, isEmpty);
      expect(find.text('Bankdrücken'), findsOneWidget);
      expect(find.text('Kniebeugen'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
    },
  );
}
