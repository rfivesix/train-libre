import 'dart:convert';
import '../../../data/native_connection.dart' if (dart.library.js_interop) 'package:train_libre/demo/web_connection.dart' as demo;
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart'
    if (dart.library.js_interop) 'package:train_libre/demo/sqlite_web.dart';

/// The catalog is separate from the user's supplements and their history.
class SupplementCatalog {
  SupplementCatalog({
    this.fileProvider,
    Future<http.Response> Function(Uri)? get,
    this.bundledAssetLoader,
    this.directoryProvider,
  }) : _get = get ?? http.get;

  final Future<File> Function()? fileProvider;
  final Future<http.Response> Function(Uri) _get;
  final Future<Uint8List> Function()? bundledAssetLoader;
  final Future<Directory> Function()? directoryProvider;
  static const manifestUrl =
      'https://github.com/rfivesix/OpenSupplementDB/releases/latest/download/manifest.json';
  static const asset = 'assets/db/opensupplementdb.sqlite';
  static const schemaVersion = 2;
  Future<File>? _opening;

  Future<File> _file() => _opening ??= (fileProvider?.call() ?? _prepare());

  Future<Uint8List> _loadBundledBytes() async {
    final loader = bundledAssetLoader;
    if (loader != null) return loader();
    final data = await rootBundle.load(asset);
    return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
  }

  DateTime? _readGeneratedAt(File file) {
    try {
      final db = sqlite3.open(file.path, mode: OpenMode.readOnly);
      try {
        final rows = db.select(
          "SELECT value FROM catalog_metadata WHERE key = 'generated_at' LIMIT 1",
        );
        if (rows.isEmpty) return null;
        return DateTime.tryParse(rows.first['value']?.toString() ?? '')
            ?.toUtc();
      } finally {
        db.close();
      }
    } catch (_) {
      return null;
    }
  }

  bool _validateCandidateDb(File candidate) {
    try {
      final db = sqlite3.open(candidate.path, mode: OpenMode.readOnly);
      try {
        final integrity = db.select('PRAGMA integrity_check');
        if (integrity.length != 1 || integrity.first.values.first != 'ok') {
          return false;
        }
        if (db.select('PRAGMA foreign_key_check').isNotEmpty) return false;
        final version = db
            .select(
              "SELECT value FROM catalog_metadata WHERE key = 'schema_version'",
            )
            .single['value'];
        if (version.toString() != schemaVersion.toString()) return false;
        final rows = db.select(
          "SELECT id, record_json FROM substances WHERE status = 'published'",
        );
        if (rows.isEmpty) return false;
        final missingEnglish = <String>{};
        final codes = <String>{};
        for (final row in rows) {
          final id = row['id'] as String;
          final record =
              jsonDecode(row['record_json'] as String) as Map<String, dynamic>;
          final code = CatalogSubstance(id, record, const {}).code;
          if (code.trim().isEmpty || !codes.add(code)) return false;
          missingEnglish.add(id);
        }
        final translations = db.select(
          'SELECT substance_id, language, name, status, record_json FROM translations',
        );
        for (final row in translations) {
          final record =
              jsonDecode(row['record_json'] as String) as Map<String, dynamic>;
          if ((record['name'] as String).trim().isEmpty) return false;
          if (row['language'] == 'en') {
            missingEnglish.remove(row['substance_id']);
          }
        }
        if (missingEnglish.isNotEmpty) return false;
        for (final row in db.select(
          'SELECT id, title, url, record_json FROM sources',
        )) {
          if (jsonDecode(row['record_json'] as String)
              is! Map<String, dynamic>) {
            return false;
          }
        }
        return true;
      } finally {
        db.close();
      }
    } catch (_) {
      return false;
    }
  }

  Future<File> _prepare() async {
    final directory =
        await (directoryProvider?.call() ?? getApplicationSupportDirectory());
    final file = File(p.join(directory.path, 'opensupplementdb.sqlite'));
    final bundledBytes = await _loadBundledBytes();
    if (!await file.exists()) {
      await file.writeAsBytes(bundledBytes, flush: true);
      return file;
    }
    final installedBytes = await file.readAsBytes();
    if (sha256.convert(installedBytes).toString() ==
        sha256.convert(bundledBytes).toString()) {
      return file;
    }
    final temp = File(
      '${file.path}.${DateTime.now().microsecondsSinceEpoch}.bundled',
    );
    try {
      await temp.writeAsBytes(bundledBytes, flush: true);
      if (!_validateCandidateDb(temp)) return file;
      final bundledGeneratedAt = _readGeneratedAt(temp);
      final installedGeneratedAt = _readGeneratedAt(file);
      final shouldInstallBundled =
          !_validateCandidateDb(file) ||
          installedGeneratedAt == null ||
          (bundledGeneratedAt != null &&
              bundledGeneratedAt.isAfter(installedGeneratedAt));
      if (shouldInstallBundled) {
        await temp.rename(file.path);
      }
    } finally {
      if (await temp.exists()) await temp.delete();
    }
    return file;
  }

  /// Keeps the installed database unless a newer complete compatible update
  /// passes the timestamp, checksum, and SQLite integrity checks.
  Future<void> refresh() async {
    if (kIsWeb) return;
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
      final installedGeneratedAt = _readGeneratedAt(file);
      final manifestGeneratedAt = DateTime.tryParse(
        manifest['generated_at']?.toString() ?? '',
      )?.toUtc();
      if (installedGeneratedAt != null &&
          manifestGeneratedAt != null &&
          !manifestGeneratedAt.isAfter(installedGeneratedAt)) {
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
      if (!_validateCandidateDb(temp)) return;
      final candidateGeneratedAt = _readGeneratedAt(temp);
      if (candidateGeneratedAt == null ||
          (installedGeneratedAt != null &&
              !candidateGeneratedAt.isAfter(installedGeneratedAt))) {
        return;
      }
      await temp.rename(file.path);
    } catch (e) {
      debugPrint('Supplement catalog update skipped: $e');
    } finally {
      if (temp != null && await temp.exists()) await temp.delete();
    }
  }

  Future<String> _catalogPath() async {
    if (kIsWeb) return demo.supplements();
    return (await _file()).path;
  }

  Future<List<CatalogSubstance>> entries({String language = 'en'}) async {
    final db = sqlite3.open(await _catalogPath(), mode: OpenMode.readOnly);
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
    final db = sqlite3.open(await _catalogPath(), mode: OpenMode.readOnly);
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
  Map<String, dynamic>? get trackingBasis =>
      (substance['tracking'] as Map<String, dynamic>?)?['basis']
          as Map<String, dynamic>?;
}

class CatalogSource {
  CatalogSource(this.title, this.url, [this.record = const {}]);
  final Map<String, dynamic> record;
  final String title;
  final String url;
}
