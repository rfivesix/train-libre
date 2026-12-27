import 'package:flutter/services.dart' show rootBundle;
import 'package:archive/archive.dart';
import 'package:drift/drift.dart';
import 'package:drift/wasm.dart';
import 'package:http/http.dart' as http;
import 'package:sqlite3/wasm.dart';

import 'sqlite_web.dart' show sqlite3;
import 'seed_time_zone.dart';

final _files = InMemoryFileSystem();

void mount(String name, Uint8List data) {
  final file = _files
      .xOpen(
        Sqlite3Filename(name),
        SqlFlag.SQLITE_OPEN_CREATE | SqlFlag.SQLITE_OPEN_READWRITE,
      )
      .file;
  try {
    file.xWrite(data, 0);
  } finally {
    file.xClose();
  }
}

LazyDatabase openConnection() => LazyDatabase(() async {
  final version = Uri.base.queryParameters['v'];
  final seedPath = version != null && version.isNotEmpty
      ? 'demo.sqlite.gzbin?v=${Uri.encodeQueryComponent(version)}'
      : 'demo.sqlite.gzbin';
  final (engine, seed) = await (
    WasmSqlite3.loadFromUrl(Uri.base.resolve('sqlite3.wasm')),
    http.readBytes(Uri.base.resolve(seedPath)),
  ).wait;
  sqlite3 = engine;
  engine.registerVirtualFileSystem(_files, makeDefault: true);
  mount('/demo', GZipDecoder().decodeBytes(seed));
  final db = engine.open('/demo');
  try {
    localizeDemoSeed(db, DateTime(2026, 6, 1).timeZoneOffset);
  } catch (_) {
    db.close();
    rethrow;
  }
  return WasmDatabase.opened(db);
});

Future<String>? _supplementPath;
Future<String> supplements() => _supplementPath ??= () async {
  final data = await rootBundle.load('assets/db/opensupplementdb.sqlite');
  mount(
    '/supplements',
    data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
  );
  return '/supplements';
}();
