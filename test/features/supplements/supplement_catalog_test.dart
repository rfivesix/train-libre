import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;

import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:train_libre/features/supplements/catalog/supplement_catalog.dart';
import 'package:train_libre/util/util_convert.dart';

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
    db.execute(
      "UPDATE catalog_metadata SET value = '2099-01-01T00:00:00+00:00' WHERE key = 'generated_at'",
    );
    db.close();
    var update = await candidate.readAsBytes();
    final catalog = SupplementCatalog(
      fileProvider: () async => installed,
      get: (uri) async {
        if (uri.path.endsWith('manifest.json')) {
          return http.Response(
            jsonEncode({
              'schema_version': 2,
              'min_app_schema_version': 2,
              'generated_at': '2099-01-01T00:00:00+00:00',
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

    // Even a checksummed release must remain usable by the app.
    final accepted = update;
    await installed.writeAsBytes(bytes);
    final broken = sqlite3.open(candidate.path);
    broken.execute("UPDATE sources SET record_json = '[]'");
    broken.close();
    update = await candidate.readAsBytes();
    expect(update, isNot(accepted));
    await catalog.refresh();
    expect(await installed.readAsBytes(), bytes);
  });

  test(
    'rejects older or equal remote catalogs and protects newer bundled DBs',
    () async {
      final directory = await Directory.systemTemp.createTemp(
        'supplement-downgrade-guard-',
      );
      addTearDown(() => directory.delete(recursive: true));
      final bundledBytes = await File('assets/db/opensupplementdb.sqlite')
          .readAsBytes();

      // Prepare an older candidate database and an equal-timestamp candidate database.
      final olderCandidate = File('${directory.path}/older.sqlite');
      await olderCandidate.writeAsBytes(bundledBytes);
      var db = sqlite3.open(olderCandidate.path);
      db.execute(
        "UPDATE translations SET name = 'Older caffeine' WHERE substance_id = 'caffeine'",
      );
      db.execute(
        "UPDATE catalog_metadata SET value = '2020-01-01T00:00:00+00:00' WHERE key = 'generated_at'",
      );
      db.close();
      final olderBytes = await olderCandidate.readAsBytes();

      final installed = File('${directory.path}/opensupplementdb.sqlite');
      await installed.writeAsBytes(bundledBytes);

      var downloadCount = 0;
      var remoteManifestDate = '2020-01-01T00:00:00+00:00';
      final catalog = SupplementCatalog(
        fileProvider: () async => installed,
        get: (uri) async {
          if (uri.path.endsWith('manifest.json')) {
            return http.Response(
              jsonEncode({
                'schema_version': 2,
                'min_app_schema_version': 2,
                'generated_at': remoteManifestDate,
                'db_url': 'https://github.com/rfivesix/OpenSupplementDB/releases/download/old/opensupplementdb.sqlite',
                'sha256': sha256.convert(olderBytes).toString(),
              }),
              200,
            );
          }
          downloadCount++;
          return http.Response.bytes(olderBytes, 200);
        },
      );

      // 1. Manifest generated_at is older: skipped without downloading SQLite.
      await catalog.refresh();
      expect(downloadCount, 0);
      expect(await installed.readAsBytes(), bundledBytes);

      // 2. Spoofed newer manifest generated_at wrapping an older SQLite: still rejected!
      remoteManifestDate = '2099-01-01T00:00:00+00:00';
      await catalog.refresh();
      expect(downloadCount, 1);
      expect(await installed.readAsBytes(), bundledBytes);

      // 3. Bundled upgrade replaces older installed local DB, but never downgrades a newer one.
      await installed.writeAsBytes(olderBytes);
      final upgradeCatalog = SupplementCatalog(
        directoryProvider: () async => directory,
        bundledAssetLoader: () async => bundledBytes,
      );
      final preparedUpgraded = await upgradeCatalog.entries();
      expect(
        preparedUpgraded.firstWhere((e) => e.id == 'caffeine').name,
        'Caffeine',
      );
      expect(await installed.readAsBytes(), bundledBytes);

      final noDowngradeCatalog = SupplementCatalog(
        directoryProvider: () async => directory,
        bundledAssetLoader: () async => olderBytes,
      );
      final keptEntries = await noDowngradeCatalog.entries();
      expect(
        keptEntries.firstWhere((e) => e.id == 'caffeine').name,
        'Caffeine',
      );
      expect(await installed.readAsBytes(), bundledBytes);
    },
  );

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
      expect((await catalog.entries()).length, 40);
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
      expect(rows.length, 40);
      final byId = <String, CatalogSubstance>{};
      for (final row in rows) {
        final entry = CatalogSubstance(
          row['id'] as String,
          jsonDecode(row['substance'] as String),
          jsonDecode(row['translation'] as String),
        );
        byId[entry.id] = entry;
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
        byId.keys,
        containsAll([
          'caffeine',
          'creatine-monohydrate',
          'testosterone',
          'beta-alanine',
          'l-citrulline',
          'citrulline-malate',
          'omega-3-fatty-acids',
          'fish-oil',
          'magnesium',
          'magnesium-citrate',
          'magnesium-bisglycinate',
          'magnesium-oxide',
          'vitamin-d',
          'vitamin-d3',
          'vitamin-d2',
          'ashwagandha',
          'bcaa',
          'eaa',
          'dietary-nitrate',
          'sodium-bicarbonate',
          'zinc',
          'taurine',
          'vitamin-b12',
          'vitamin-c',
          'vitamin-k',
          'vitamin-k1',
          'vitamin-k2',
          'iron',
          'calcium',
          'l-glutamine',
          'l-carnitine',
          'l-arginine',
          'collagen',
          'coenzyme-q10',
          'melatonin',
          'probiotics',
        ]),
      );
      expect(byId.containsKey('whey-protein'), isFalse);
      expect(byId.containsKey('vegan-protein'), isFalse);
      expect(byId.containsKey('electrolytes'), isFalse);
      expect(byId.containsKey('multivitamin'), isFalse);
      expect(
        byId['omega-3-fatty-acids']?.trackingBasis?['kind'],
        'active_ingredient',
      );
      expect(byId['fish-oil']?.trackingBasis?['kind'], 'product_mass');
      expect(
        byId['citrulline-malate']?.trackingBasis?['kind'],
        'compound_with_ratio',
      );
      expect(byId['magnesium']?.trackingBasis?['kind'], 'elemental');
      expect(byId['ashwagandha']?.trackingBasis?['kind'], 'product_mass');
      expect(byId['bcaa']?.trackingBasis?['kind'], 'compound_with_ratio');
      expect(byId['eaa']?.trackingBasis?['kind'], 'compound_with_ratio');
      expect(
        byId['dietary-nitrate']?.trackingBasis?['kind'],
        'active_ingredient',
      );
      expect(byId['sodium-bicarbonate']?.trackingBasis?['kind'], 'substance');
      expect(byId['zinc']?.trackingBasis?['kind'], 'elemental');
      expect(byId['taurine']?.trackingBasis?['kind'], 'substance');
      expect(byId['vitamin-b12']?.trackingBasis?['kind'], 'substance');
      expect(byId['vitamin-c']?.trackingBasis?['kind'], 'substance');
      expect(byId['vitamin-k']?.trackingBasis?['kind'], 'substance');
      expect(byId['vitamin-k1']?.trackingBasis?['kind'], 'active_ingredient');
      expect(byId['vitamin-k2']?.trackingBasis?['kind'], 'active_ingredient');
      expect(byId['iron']?.trackingBasis?['kind'], 'elemental');
      expect(byId['calcium']?.trackingBasis?['kind'], 'elemental');
      expect(byId['l-glutamine']?.trackingBasis?['kind'], 'substance');
      expect(
        byId['l-carnitine']?.trackingBasis?['kind'],
        'compound_with_ratio',
      );
      expect(byId['l-arginine']?.trackingBasis?['kind'], 'substance');
      expect(byId['collagen']?.trackingBasis?['kind'], 'product_mass');
      expect(byId['coenzyme-q10']?.trackingBasis?['kind'], 'substance');
      expect(byId['melatonin']?.trackingBasis?['kind'], 'substance');
      expect(byId['probiotics']?.trackingBasis?['kind'], 'product_mass');
      expect((byId['probiotics']?.substance['tracking'] as Map)['units'], [
        'unit',
      ]);
      expect((byId['vitamin-d']?.substance['tracking'] as Map)['units'], [
        'mcg',
        'iu',
      ]);
      expect(normalizeSupplementUnit('iu'), 'IU');
      expect(normalizeSupplementUnit('mcg'), 'mcg');
      expect(normalizeSupplementUnit('unit'), 'unit');
      expect(normalizeSupplementUnit('capsule'), 'capsule');
      for (final entry in byId.values) {
        final tracking = entry.substance['tracking'] as Map<String, dynamic>?;
        for (final unit
            in (tracking?['units'] as List? ?? []).whereType<String>()) {
          expect(
            allowedUnits,
            contains(normalizeSupplementUnit(unit)),
            reason: '${entry.id}: $unit',
          );
        }
      }
      expect(convert(1.0, 'mg', 'mcg'), 1000.0);
      expect(convert(25.0, 'mcg', 'mg'), 0.025);
    },
  );
}
