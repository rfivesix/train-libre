import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';

/// The catalog is separate from the user's supplements and their history.
class SupplementCatalog {
  SupplementCatalog({
    this.fileProvider,
    Future<http.Response> Function(Uri)? get,
  }) : _get = get ?? http.get;

  final Future<File> Function()? fileProvider;
  final Future<http.Response> Function(Uri) _get;
  static const manifestUrl =
      'https://github.com/rfivesix/OpenSupplementDB/releases/latest/download/manifest.json';
  static const asset = 'assets/db/opensupplementdb.sqlite';
  static const schemaVersion = 2;
  Future<File>? _opening;

  Future<File> _file() => _opening ??= (fileProvider?.call() ?? _prepare());

  Future<File> _prepare() async {
    final directory = await getApplicationSupportDirectory();
    final file = File(p.join(directory.path, 'opensupplementdb.sqlite'));
    if (!await file.exists()) {
      final data = await rootBundle.load(asset);
      await file.writeAsBytes(
        data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
        flush: true,
      );
    }
    return file;
  }

  /// Keeps the installed database unless a complete compatible update passes
  /// the checksum and SQLite integrity checks.
  Future<void> refresh() async {
    File? temp;
    try {
      final response = await _get(Uri.parse(manifestUrl))
          .timeout(const Duration(seconds: 15));
      if (response.statusCode != 200) return;
      final manifest = jsonDecode(response.body) as Map<String, dynamic>;
      if (manifest['schema_version'] != schemaVersion ||
          manifest['min_app_schema_version'] != schemaVersion) {
        return;
      }
      final uri = Uri.tryParse(manifest['db_url'] as String? ?? '');
      if (uri == null ||
          uri.scheme != 'https' ||
          uri.host != 'github.com' ||
          !uri.path.startsWith(
            '/rfivesix/OpenSupplementDB/releases/download/',
          )) {
        return;
      }
      final file = await _file();
      if (sha256.convert(await file.readAsBytes()).toString() ==
          manifest['sha256']) {
        return;
      }
      final result = await _get(uri).timeout(const Duration(seconds: 30));
      if (result.statusCode != 200 ||
          sha256.convert(result.bodyBytes).toString() != manifest['sha256']) {
        return;
      }
      temp = File(
        '${file.path}.${DateTime.now().microsecondsSinceEpoch}.download',
      );
      await temp.writeAsBytes(result.bodyBytes, flush: true);
      final db = sqlite3.open(temp.path, mode: OpenMode.readOnly);
      try {
        final integrity = db.select('PRAGMA integrity_check');
        if (integrity.length != 1 || integrity.first.values.first != 'ok') {
          return;
        }
        if (db.select('PRAGMA foreign_key_check').isNotEmpty) return;
        final rows = db.select('SELECT id, record_json FROM substances');
        if (rows.isEmpty) return;
        for (final row in rows) {
          jsonDecode(row['record_json'] as String);
        }
        final translations = db.select(
          'SELECT substance_id, language, record_json FROM translations',
        );
        if (translations.isEmpty) return;
        for (final row in translations) {
          jsonDecode(row['record_json'] as String);
        }
        db.select('SELECT id, title, url FROM sources LIMIT 1');
      } finally {
        db.close();
      }
      await temp.rename(file.path);
    } catch (e) {
      debugPrint('Supplement catalog update skipped: $e');
    } finally {
      if (temp != null && await temp.exists()) await temp.delete();
    }
  }

  Future<List<CatalogSubstance>> entries({String language = 'en'}) async {
    final file = await _file();
    final db = sqlite3.open(file.path, mode: OpenMode.readOnly);
    try {
      return db
          .select(
            "SELECT s.id, s.record_json AS substance, COALESCE(t.record_json, en.record_json) AS translation, en.status AS source_status FROM substances s JOIN translations en ON en.substance_id = s.id AND en.language = 'en' LEFT JOIN translations t ON t.substance_id = s.id AND t.language = ? WHERE s.status = ? ORDER BY COALESCE(t.name, en.name)",
            [language, 'published'],
          )
          .map((row) {
            final s =
                jsonDecode(row['substance'] as String) as Map<String, dynamic>;
            final t = jsonDecode(
              row['translation'] as String,
            ) as Map<String, dynamic>;
            return CatalogSubstance(
              row['id'] as String,
              s,
              t,
              sourceStatus: row['source_status'] as String?,
            );
          })
          .toList();
    } finally {
      db.close();
    }
  }

  Future<Map<String, CatalogSource>> sources() async {
    final file = await _file();
    final db = sqlite3.open(file.path, mode: OpenMode.readOnly);
    try {
      return {
        for (final row in db.select(
          'SELECT id, title, url, record_json FROM sources',
        ))
          row['id'] as String: CatalogSource(
            row['title'] as String,
            row['url'] as String,
            jsonDecode(row['record_json'] as String) as Map<String, dynamic>,
          ),
      };
    } finally {
      db.close();
    }
  }
}

class CatalogSubstance {
  CatalogSubstance(
    this.id,
    this.substance,
    this.translation, {
    this.sourceStatus,
  });
  final String? sourceStatus;
  final String id;
  final Map<String, dynamic> substance;
  final Map<String, dynamic> translation;
  String get name => translation['name'] as String;
  String get description => translation['short_description'] as String? ?? '';
  String get code =>
      (substance['external_ids']
              as Map<String, dynamic>?)?['train_libre_supplement_code']
          as String? ??
      'opensupplementdb:$id';
}

class CatalogSource {
  CatalogSource(this.title, this.url, [this.record = const {}]);
  final Map<String, dynamic> record;
  final String title;
  final String url;
}
