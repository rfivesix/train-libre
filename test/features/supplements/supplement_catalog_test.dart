import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:train_libre/features/supplements/catalog/supplement_catalog.dart';

void main() {
  test('uses requested translations and falls back to English', () async {
    final directory = await Directory.systemTemp.createTemp(
      'supplement-language-',
    );
    addTearDown(() => directory.delete(recursive: true));
    final file = await File('assets/db/opensupplementdb.sqlite')
        .copy('${directory.path}/catalog.sqlite');
    final db = sqlite3.open(file.path);
    final row = db
        .select(
          "SELECT record_json FROM translations WHERE substance_id = 'caffeine' AND language = 'en'",
        )
        .single;
    final translated =
        jsonDecode(row['record_json'] as String) as Map<String, dynamic>;
    translated['name'] = 'Koffein';
    translated['language'] = 'de';
    translated['translation_status'] = 'machine_translated';
    db.execute(
      "INSERT INTO translations (substance_id, language, name, short_description, status, content_revision, record_json) VALUES (?, ?, ?, ?, ?, ?, ?)",
      [
        'caffeine',
        'de',
        'Koffein',
        'Test',
        'machine_translated',
        1,
        jsonEncode(translated),
      ],
    );
    db.close();
    final catalog = SupplementCatalog(fileProvider: () async => file);
    final german = await catalog.entries(language: 'de');
    expect(german.firstWhere((e) => e.id == 'caffeine').name, 'Koffein');
    expect(
      german.firstWhere((e) => e.id == 'caffeine').sourceStatus,
      'ai_generated_source',
    );
    expect(
      german.firstWhere((e) => e.id == 'testosterone').name,
      'Testosterone',
    );
  });

  test('installs a verified compatible catalog update', () async {
    final directory = await Directory.systemTemp.createTemp(
      'supplement-update-',
    );
    addTearDown(() => directory.delete(recursive: true));
    final installed = File('${directory.path}/catalog.sqlite');
    final candidate = File('${directory.path}/candidate.sqlite');
    final bytes = await File('assets/db/opensupplementdb.sqlite').readAsBytes();
    await installed.writeAsBytes(bytes);
    await candidate.writeAsBytes(bytes);
    final db = sqlite3.open(candidate.path);
    db.execute(
      "UPDATE translations SET name = 'Changed caffeine' WHERE substance_id = 'caffeine'",
    );
    db.close();
    final update = await candidate.readAsBytes();
    final catalog = SupplementCatalog(
      fileProvider: () async => installed,
      get: (uri) async {
        if (uri.path.endsWith('manifest.json')) {
          return http.Response(
            jsonEncode({
              'schema_version': 2,
              'min_app_schema_version': 2,
              'db_url': 'https://github.com/rfivesix/OpenSupplementDB/releases/download/test/opensupplementdb.sqlite',
              'sha256': sha256.convert(update).toString(),
            }),
            200,
          );
        }
        return http.Response.bytes(update, 200);
      },
    );
    await catalog.refresh();
    expect(await installed.readAsBytes(), update);
  });

  test(
    'keeps installed catalog for bad checksums and incompatible schemas',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'supplement-test-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final installed = File('${directory.path}/catalog.sqlite');
      final original = await File('assets/db/opensupplementdb.sqlite')
          .readAsBytes();
      await installed.writeAsBytes(original);
      var schema = 2;
      var hash = 'invalid';
      final catalog = SupplementCatalog(
        fileProvider: () async => installed,
        get: (uri) async {
          if (uri.path.endsWith('manifest.json')) {
            return http.Response(
              jsonEncode({
                'schema_version': schema,
                'min_app_schema_version': schema,
                'db_url': 'https://github.com/rfivesix/OpenSupplementDB/releases/download/test/opensupplementdb.sqlite',
                'sha256': hash,
              }),
              200,
            );
          }
          return http.Response.bytes([1, 2, 3], 200);
        },
      );
      await catalog.refresh();
      expect(await installed.readAsBytes(), original);
      schema = 3;
      hash = sha256.convert([1, 2, 3]).toString();
      await catalog.refresh();
      expect(await installed.readAsBytes(), original);
      schema = 2;
      await catalog.refresh();
      expect(await installed.readAsBytes(), original);
      expect((await catalog.entries()).length, 7);
    },
  );

  test(
    'bundled catalog contains usable entries and every citation resolves',
    () {
      final db = sqlite3.open(
        'assets/db/opensupplementdb.sqlite',
        mode: OpenMode.readOnly,
      );
      addTearDown(db.close);
      expect(db.select('PRAGMA integrity_check').first.values.first, 'ok');
      final sources = db
          .select('SELECT id FROM sources')
          .map((r) => r['id'])
          .toSet();
      final rows = db.select(
        "SELECT s.id, s.record_json AS substance, t.record_json AS translation FROM substances s JOIN translations t ON t.substance_id = s.id WHERE t.language = 'en'",
      );
      expect(rows.length, 7);
      final names = <String>{};
      for (final row in rows) {
        final entry = CatalogSubstance(
          row['id'] as String,
          jsonDecode(row['substance'] as String),
          jsonDecode(row['translation'] as String),
        );
        names.add(entry.id);
        expect(entry.name, isNotEmpty);
        for (final section in entry.translation['sections'] as List) {
          final text = section['text'] as String;
          for (final ref in RegExp(r'\{ref:([^}]+)\}').allMatches(text)) {
            expect(
              sources,
              contains(ref.group(1)),
              reason: '${entry.id}: ${ref.group(1)}',
            );
          }
        }
        if (entry.id == 'caffeine') expect(entry.code, 'caffeine');
        if (entry.id == 'creatine-monohydrate') {
          expect(entry.code, 'creatine_monohydrate');
        }
        if (entry.id == 'testosterone') {
          expect(entry.code, 'opensupplementdb:testosterone');
        }
      }
      expect(
        names,
        containsAll(['caffeine', 'creatine-monohydrate', 'testosterone']),
      );
    },
  );
}
