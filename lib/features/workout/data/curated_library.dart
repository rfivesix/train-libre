import 'dart:convert';

import 'package:drift/drift.dart' as drift;

import '../../../data/database_helper.dart';
import '../../sharing/share_link_codec.dart';
import '../../sharing/share_link_repository.dart';

enum CuratedDifficulty { beginner, intermediate, advanced }

/// A published, immutable edition. Identity is independent of its title.
class CuratedTemplate {
  const CuratedTemplate({
    required this.id,
    required this.version,
    required this.authorId,
    required this.author,
    required this.type,
    required this.titles,
    required this.descriptions,
    required this.payload,
    this.source,
    this.difficulty,
  });

  final String id;
  final int version;
  final String authorId;
  final String author;
  final String type;
  final Map<String, String> titles;
  final Map<String, String> descriptions;
  final ShareLinkPayload payload;
  final String? source;
  final CuratedDifficulty? difficulty;

  String title(String languageCode) => titles[languageCode] ?? titles['en']!;
  String description(String languageCode) =>
      descriptions[languageCode] ?? descriptions['en']!;
}

/// Bundled source of published editions. A future remote source can provide
/// the same immutable editions without changing personal training records.
class CuratedLibrary {
  CuratedLibrary._();

  static Map<String, dynamic> _exercise(String id, String name) => {
    'uuid': id,
    'name': name,
    'pause': 90,
    'sets': [
      {'type': 'normal', 'reps': '8-12'},
      {'type': 'normal', 'reps': '8-12'},
    ],
  };

  static final _routineA = ShareLinkPayload('routine', 'Test routine A', {
    'exercises': [
      _exercise('1551', 'Push-Up'),
      _exercise('1312', 'Bodyweight Squat'),
    ],
  });
  static final _routineB = ShareLinkPayload('routine', 'Test routine B', {
    'exercises': [
      _exercise('475', 'Pull-Up'),
      _exercise('81', 'One-Arm Dumbbell Row'),
    ],
  });

  static final List<CuratedTemplate> templates = List.unmodifiable([
    CuratedTemplate(
      id: 'r56.test-plan',
      version: 1,
      authorId: 'r56',
      author: 'rfivesix',
      difficulty: CuratedDifficulty.intermediate,
      type: 'plan',
      titles: const {'en': 'Test plan', 'de': 'Testplan'},
      descriptions: const {
        'en': 'A simple test plan with two routines and two exercises each.',
        'de': 'Ein einfacher Testplan mit zwei Routinen und je zwei Übungen.',
      },
      payload: ShareLinkPayload('plan', 'Test plan', {
        'kind': 'week',
        'days': [
          {
            ..._routineA.toJson(),
            'titles': {'en': 'Test routine A', 'de': 'Testroutine A'},
          },
          null,
          {
            ..._routineB.toJson(),
            'titles': {'en': 'Test routine B', 'de': 'Testroutine B'},
          },
          null,
          null,
          null,
          null,
        ],
      }),
    ),
    CuratedTemplate(
      id: 'r56.test-routine-a',
      version: 1,
      authorId: 'r56',
      author: 'rfivesix',
      difficulty: CuratedDifficulty.beginner,
      type: 'routine',
      titles: const {'en': 'Test routine A', 'de': 'Testroutine A'},
      descriptions: const {
        'en': 'Two exercises from the test plan.',
        'de': 'Zwei Übungen aus dem Testplan.',
      },
      payload: _routineA,
    ),
    CuratedTemplate(
      id: 'r56.test-routine-b',
      version: 1,
      authorId: 'r56',
      author: 'rfivesix',
      difficulty: CuratedDifficulty.intermediate,
      type: 'routine',
      titles: const {'en': 'Test routine B', 'de': 'Testroutine B'},
      descriptions: const {
        'en': 'Two exercises from the test plan.',
        'de': 'Zwei Übungen aus dem Testplan.',
      },
      payload: _routineB,
    ),
  ]);
}

class CuratedLibraryRepository {
  const CuratedLibraryRepository();

  /// Returns a still-existing personal copy of this exact edition.
  Future<String?> findImported(CuratedTemplate template) async {
    final database = DatabaseHelper.instance.dbInstance;
    final targetTable = template.type == 'plan' ? 'training_plans' : 'routines';
    final rows = await database
        .customSelect(
          'SELECT i.entity_id FROM curated_template_imports i '
          'JOIN $targetTable t ON t.id = i.entity_id '
          'WHERE i.template_id = ? AND i.template_version = ? '
          'AND i.entity_type = ? LIMIT 1',
          variables: [
            drift.Variable.withString(template.id),
            drift.Variable.withInt(template.version),
            drift.Variable.withString(template.type),
          ],
        )
        .get();
    return rows.isEmpty ? null : rows.first.read<String>('entity_id');
  }

  /// Highest older edition that still has a personal copy.
  Future<int?> findPreviousImported(CuratedTemplate template) async {
    final database = DatabaseHelper.instance.dbInstance;
    final targetTable = template.type == 'plan' ? 'training_plans' : 'routines';
    final rows = await database
        .customSelect(
          'SELECT i.template_version FROM curated_template_imports i '
          'JOIN $targetTable t ON t.id = i.entity_id '
          'WHERE i.template_id = ? AND i.template_version < ? '
          'AND i.entity_type = ? ORDER BY i.template_version DESC LIMIT 1',
          variables: [
            drift.Variable.withString(template.id),
            drift.Variable.withInt(template.version),
            drift.Variable.withString(template.type),
          ],
        )
        .get();
    return rows.isEmpty ? null : rows.first.read<int>('template_version');
  }

  /// Validation, copy creation and provenance are committed together.
  Future<String> importTemplate(
    CuratedTemplate template, {
    String languageCode = 'en',
    bool createAnotherCopy = false,
  }) async {
    final database = DatabaseHelper.instance.dbInstance;
    if (template.type != template.payload.type ||
        !const {'plan', 'routine'}.contains(template.type) ||
        template.version < 1 ||
        template.id.isEmpty ||
        template.authorId.isEmpty) {
      throw const FormatException('Invalid curated template');
    }
    final serialized = Map<String, dynamic>.from(
      jsonDecode(jsonEncode(template.payload.toJson())) as Map,
    );
    serialized['n'] = template.title(languageCode);
    if (template.type == 'plan') {
      final data = Map<String, dynamic>.from(serialized['d'] as Map);
      data['days'] = (data['days'] as List).map((day) {
        if (day is! Map) return day;
        final localized = Map<String, dynamic>.from(day);
        final titles = localized.remove('titles');
        if (titles is Map) {
          localized['n'] =
              titles[languageCode] ?? titles['en'] ?? localized['n'];
        }
        return localized;
      }).toList();
      serialized['d'] = data;
    }
    final payload = ShareLinkPayload.fromJson(serialized);
    return database.transaction(() async {
      final existing = await findImported(template);
      if (existing != null && !createAnotherCopy) return existing;

      final routines = payload.type == 'plan'
          ? (payload.data['days'] as List).whereType<Map>().map(
              (day) =>
                  ShareLinkPayload.fromJson(Map<String, dynamic>.from(day)),
            )
          : [payload];
      for (final routine in routines) {
        for (final raw in routine.data['exercises'] as List) {
          final entry = raw as Map;
          final id = entry['uuid'];
          if (id is! String || id.isEmpty) {
            throw const FormatException('A catalog exercise ID is required');
          }
          var resolved = id;
          final visited = <String>{};
          while (visited.add(resolved)) {
            final exercise = await (database.select(
              database.exercises,
            )..where((row) => row.id.equals(resolved))).getSingleOrNull();
            if (exercise != null &&
                (exercise.status == null || exercise.status == 'active')) {
              break;
            }
            final alias = await (database.select(
              database.exerciseAliases,
            )..where((row) => row.oldId.equals(resolved))).getSingleOrNull();
            if (alias == null ||
                !const {'merged', 'renamed_id'}.contains(alias.reason) ||
                alias.newId.isEmpty ||
                visited.contains(alias.newId)) {
              throw FormatException('Catalog exercise unavailable: $id');
            }
            resolved = alias.newId;
          }
          entry['uuid'] = resolved;
        }
      }

      const importer = ShareLinkRepository();
      final String id;
      if (payload.type == 'plan') {
        id = await importer.importPlan(payload);
      } else {
        final routine = await importer.importRoutine(payload);
        final row = await (database.select(
          database.routines,
        )..where((row) => row.localId.equals(routine.id!))).getSingle();
        id = row.id;
      }
      await database.customStatement(
        'INSERT INTO curated_template_imports '
        '(template_id, template_version, entity_type, entity_id, author_id, imported_at) '
        'VALUES (?, ?, ?, ?, ?, ?)',
        [
          template.id,
          template.version,
          template.type,
          id,
          template.authorId,
          DateTime.now().millisecondsSinceEpoch ~/ 1000,
        ],
      );
      return id;
    });
  }
}
