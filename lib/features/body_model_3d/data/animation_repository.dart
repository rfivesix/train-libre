import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';

/// Data-only updates. No downloaded path is ever passed to the filesystem.
class AnimationPack {
  final Map<String, dynamic> index;
  final Map<String, Uint8List> files;
  final String digest;
  AnimationPack._(this.index, this.files, this.digest);

  static const limit = 32 * 1024 * 1024;
  static const versions = {
    'api': 2,
    'motion': 1,
    'skeleton': 1,
    'morph': 1,
    'surface': 1,
  };
  static void require(bool valid) {
    if (!valid) throw const FormatException('Incompatible animation data');
  }

  static void checkManifest(Map manifest) {
    require(
      manifest['schema_version'] == 1 &&
          mapEquals(manifest['versions'] as Map, versions) &&
          manifest['bytes'] is int &&
          manifest['bytes'] > 0 &&
          manifest['bytes'] <= limit &&
          RegExp(r'^[a-f0-9]{64}$').hasMatch(manifest['sha256'] as String),
    );
  }

  static AnimationPack parse(Map manifest, Uint8List bytes, Map bundled) {
    checkManifest(manifest);
    final digest = manifest['sha256'] as String;
    require(
      bytes.length == manifest['bytes'] &&
          sha256.convert(bytes).toString() == digest,
    );
    final data = jsonDecode(utf8.decode(bytes)) as Map;
    final index = data['index'] as Map<String, dynamic>;
    final clips = data['clips'] as Map;
    require(
      index['schema_version'] == 1 &&
          mapEquals(index['rig']['versions'] as Map, versions),
    );
    for (final sex in ['male', 'female']) {
      final rig = index['rig']['bodies'][sex];
      require(
        rig['skeleton_sha256'] ==
            bundled['rig']['bodies'][sex]['skeleton_sha256'],
      );
    }
    final entries = index['exercises'] as Map;
    require(
      entries.isNotEmpty &&
          entries.length == manifest['count'] &&
          entries.length == clips.length,
    );
    final files = <String, Uint8List>{};
    for (final id in entries.keys) {
      final e = entries[id];
      require((e['bodies'] as List).isNotEmpty);
      for (final sex in e['bodies']) {
        final motion = (sex == 'female' ? data['female'] : clips)[id] as Map;
        require((motion['body'] ?? 'male') == sex);
        final file = e[sex == 'female' ? 'female_file' : 'clip_file'] as String,
            name = e['clip_name'] as String;
        require(
          RegExp(r'^clips/[a-zA-Z0-9_-]+\.json$').hasMatch(file) &&
              RegExp(r'^[a-zA-Z0-9_-]+$').hasMatch(name),
        );
        require(
          (e['bodies'] as List).every((s) => s == 'male' || s == 'female'),
        );
        final camera = e['camera'];
        require(
          camera['span'] >= 0.1 &&
              camera['span'] <= 12 &&
              camera['targetY'] >= -5 &&
              camera['targetY'] <= 5,
        );
        require(
          motion.keys.every(
            (k) => const {
              '\$schema',
              'clips',
              'poses',
              'setups',
              'body',
              'anchors',
            }.contains(k),
          ),
        );
        final keys = motion['clips'][name]['keys'] as List;
        require(keys.isNotEmpty && keys.length <= 4096);
        num previous = -1;
        for (final key in keys) {
          final time = key['time'] as num;
          require(
            time >= 0 &&
                time >= previous &&
                time <= 3600 &&
                motion['poses'][key['pose']] is Map,
          );
          previous = time;
        }
        final path = 'updates/$digest/$file';
        final content = utf8.encode(jsonEncode(motion));
        require(!files.containsKey(path) || listEquals(files[path], content));
        files[path] = content;
      }
    }
    return AnimationPack._(index, files, digest);
  }
}

class AnimationRepository {
  static final instance = AnimationRepository();
  final Future<Directory> Function() directory;
  AnimationRepository({this.directory = getApplicationSupportDirectory});
  AnimationPack? active;
  Future<void>? _pending;

  Future<File> _file(Map bundled) async => File(
    '${(await directory()).path}/animations-${bundled["pack"]["sha256"]}.json',
  );

  Future<AnimationPack?> restore(Map bundled) async {
    try {
      final file = await _file(bundled);
      if (!await file.exists() ||
          await file.length() > AnimationPack.limit + 4096) {
        return null;
      }
      final content = await file.readAsBytes();
      final split = content.indexOf(10);
      final manifest =
          jsonDecode(utf8.decode(content.sublist(0, split))) as Map;
      return active = await compute(_decode, (
        manifest,
        Uint8List.sublistView(content, split + 1),
        bundled,
      ));
    } catch (e) {
      debugPrint('Using bundled animations: $e');
      return null;
    }
  }

  static AnimationPack _decode((Map, Uint8List, Map) args) =>
      AnimationPack.parse(args.$1, args.$2, args.$3);

  Future<void> refresh(
    http.Client client,
    Uri base,
    Map manifest, {
    bool Function()? skip,
  }) => _pending ??= _refresh(
    client,
    base,
    manifest,
    skip,
  ).whenComplete(() => _pending = null);

  Future<void> _refresh(
    http.Client client,
    Uri base,
    Map manifest,
    bool Function()? skip,
  ) async {
    try {
      AnimationPack.checkManifest(manifest);
      final bundled = jsonDecode(
        await rootBundle.loadString(
          'assets/3d/animations/animations-index.json',
        ),
      ) as Map;
      final file = await _file(bundled);
      if (active?.digest == manifest['sha256'] || skip?.call() == true) return;
      if (await file.exists()) {
        final saved = await file
            .openRead(0, 4096)
            .fold(BytesBuilder(), (b, c) => b..add(c));
        final header = saved.takeBytes();
        final split = header.indexOf(10);
        if (split > 0 &&
            utf8.decode(header.sublist(0, split)) == jsonEncode(manifest) &&
            await file.length() == split + 1 + manifest['bytes']) {
          return;
        }
      }
      final response = await client
          .send(http.Request('GET', base.resolve('animations.json')))
          .timeout(const Duration(seconds: 12));
      final buffer = BytesBuilder(copy: false);
      await for (final chunk in response.stream.timeout(
        const Duration(seconds: 12),
      )) {
        if (response.statusCode != 200 ||
            skip?.call() == true ||
            buffer.length + chunk.length > manifest['bytes']) {
          return;
        }
        buffer.add(chunk);
      }
      final bytes = buffer.takeBytes();
      await compute(_decode, (manifest, bytes, bundled));
      if (skip?.call() == true) return;
      // One atomic file. The running viewer keeps its consistent snapshot until restart.
      final tmp = File('${file.path}.tmp');
      await tmp.writeAsBytes(
        (BytesBuilder()
              ..add(utf8.encode('${jsonEncode(manifest)}\n'))
              ..add(bytes))
            .takeBytes(),
        flush: true,
      );
      await tmp.rename(file.path);
    } catch (e) {
      debugPrint('Animation update skipped: $e');
    }
  }
}
