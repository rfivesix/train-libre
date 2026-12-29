import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:train_libre/features/body_model_3d/data/animation_repository.dart';
import 'package:train_libre/features/body_model_3d/data/body_3d_view_cache.dart';
import 'package:train_libre/features/body_model_3d/data/exercise_animation_index.dart';
import 'package:train_libre/features/body_model_3d/data/webview_body_3d_controller.dart';
import 'package:train_libre/features/body_model_3d/domain/body_3d_settings.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final dir = Directory('assets/3d/animations');
  Map read(String name) =>
      jsonDecode(File('${dir.path}/$name').readAsStringSync()) as Map;
  final index = read('animations-index.json');
  final entries = index['exercises'] as Map;
  Uint8List payload() => utf8.encode(
    jsonEncode({
      'index': index,
      'clips': {
        for (final id in entries.keys) id: read(entries[id]['clip_file']),
      },
      'female': {
        for (final id in entries.keys)
          if (entries[id]['female_file'] != null)
            id: read(entries[id]['female_file']),
      },
    }),
  );
  final bytes = payload();
  Map manifest(Uint8List data) => {
    'schema_version': 1,
    'count': entries.length,
    'bytes': data.length,
    'sha256': sha256.convert(data).toString(),
    'versions': AnimationPack.versions,
  };
  test('both body variants survive packaging', () {
    final pack = AnimationPack.parse(manifest(bytes), bytes, index);
    expect(pack.files.length, greaterThanOrEqualTo(entries.length));
    expect(pack.files.keys.any((key) => key.contains('/female-475-')), isTrue);
  });
  test('corrupt, oversized and incompatible updates fail closed', () {
    for (final patch in [
      {'bytes': AnimationPack.limit + 1},
      {'sha256': '0' * 64},
      {
        'versions': {'api': 3},
      },
      {
        'versions': {...AnimationPack.versions, 'motion': 1},
      },
      {'schema_version': 2},
    ]) {
      expect(
        () => AnimationPack.parse({...manifest(bytes), ...patch}, bytes, index),
        throwsFormatException,
      );
    }
  });
  test('rejects invalid keyframes, wrong body and path traversal even with matching digest', () {
    for (final mutate in <void Function(dynamic)>[
      (j) => j['index']['exercises']['475']['clip_file'] = '../index.html',
      (j) => j['female']['475']['body'] = 'male',
      (j) =>
          j['clips']['475']['clips']['pull_up']['keys'][0]['pose'] = 'missing',
    ]) {
      final j = jsonDecode(utf8.decode(bytes));
      mutate(j);
      final bad = utf8.encode(jsonEncode(j));
      expect(
        () => AnimationPack.parse(manifest(bad), bad, index),
        throwsFormatException,
      );
    }
  });
  test('catalog ids never collide with user exercises', () async {
    final catalog = await ExerciseAnimationIndex.load();
    expect(
      catalog.clipForExercise(source: 'user', uuid: '475', body: 'male'),
      isNull,
    );
    expect(
      catalog
          .clipForExercise(source: 'wger', uuid: '475', body: 'female')!
          .motionUrl('female'),
      contains('female-475-'),
    );
  });
  test('releasing nested views restores the previous owner', () {
    final cache = Body3dViewCache.instance;
    const sex = Body3dSex.male;
    final a = Object(), b = Object();
    cache.claim(sex, a);
    cache.claim(sex, b);
    expect(cache.isOwner(sex, a), isFalse);
    cache.release(sex, b);
    expect(cache.isOwner(sex, a), isTrue);
    cache.release(sex, a);
  });
  test(
    'valid update persists, a failed replacement leaves it intact',
    () async {
      final tmp = await Directory.systemTemp.createTemp();
      addTearDown(() => tmp.delete(recursive: true));
      final repo = AnimationRepository(directory: () async => tmp);
      final uri = Uri.parse('https://example.invalid/catalog_manifest.json');
      final client = MockClient(
        (request) async => http.Response.bytes(bytes, 200),
      );
      await repo.refresh(client, uri, manifest(bytes));
      expect((await repo.restore(index))?.digest, manifest(bytes)['sha256']);
      await repo.refresh(client, uri, {...manifest(bytes), 'sha256': '0' * 64});
      expect((await repo.restore(index))?.digest, manifest(bytes)['sha256']);
    },
  );
  test('parses JS bridge status codes across iOS double and Android string forms', () {
    expect(WebViewBody3dController.parseResultCode(1.0), 1);
    expect(WebViewBody3dController.parseResultCode(-1.0), -1);
    expect(WebViewBody3dController.parseResultCode(0.0), 0);
    expect(WebViewBody3dController.parseResultCode(1), 1);
    expect(WebViewBody3dController.parseResultCode(-1), -1);
    expect(WebViewBody3dController.parseResultCode('1'), 1);
    expect(WebViewBody3dController.parseResultCode('"1"'), 1);
    expect(WebViewBody3dController.parseResultCode('"-1"'), -1);
    expect(WebViewBody3dController.parseResultCode('"1.0"'), 1);
    expect(WebViewBody3dController.parseResultCode(''), 0);
    expect(WebViewBody3dController.parseResultCode(null), 0);
    expect(WebViewBody3dController.parseResultCode('not-a-number'), 0);
  });
  test('normalizes WebView ready poll results across iOS and Android', () {
    expect(Body3dViewCache.isReadyResult(true), isTrue);
    expect(Body3dViewCache.isReadyResult('true'), isTrue);
    expect(Body3dViewCache.isReadyResult('"true"'), isTrue);
    expect(Body3dViewCache.isReadyResult(1), isTrue);
    expect(Body3dViewCache.isReadyResult(1.0), isTrue);
    expect(Body3dViewCache.isReadyResult(false), isFalse);
    expect(Body3dViewCache.isReadyResult('false'), isFalse);
    expect(Body3dViewCache.isReadyResult(0), isFalse);
    expect(Body3dViewCache.isReadyResult(0.0), isFalse);
    expect(Body3dViewCache.isReadyResult(null), isFalse);
  });
}
