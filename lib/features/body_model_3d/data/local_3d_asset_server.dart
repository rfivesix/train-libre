import 'animation_repository.dart';

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:path/path.dart' as p;

/// Lightweight offline loopback HTTP server that serves `assets/3d/` directly
/// from Flutter's [rootBundle] to embedded WebViews.
///
/// Using `127.0.0.1:<ephemeral-port>` guarantees that ES modules, `fetch()`,
/// `DecompressionStream`, and WebGL textures work identically on iOS WKWebView
/// and Android WebView with zero `file://` CORS issues and zero network access.
class Local3dAssetServer {
  Local3dAssetServer._();

  static final Local3dAssetServer instance = Local3dAssetServer._();

  HttpServer? _server;
  Future<Uri>? _starting;
  Uri? _baseUri;

  /// Ensures the loopback server is running and returns its base [Uri],
  /// e.g. `http://127.0.0.1:54321/`.
  Future<Uri> ensureStarted() {
    final current = _baseUri;
    if (current != null) return Future.value(current);
    return _starting ??= _start();
  }

  Future<Uri> _start() async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    _server = server;
    final uri = Uri(
      scheme: 'http',
      host: InternetAddress.loopbackIPv4.address,
      port: server.port,
      path: '/',
    );
    _baseUri = uri;

    server.listen(_handleRequest, onError: (_) {});
    return uri;
  }

  Future<void> _handleRequest(HttpRequest request) async {
    if (request.method != 'GET' && request.method != 'HEAD') {
      request.response.statusCode = HttpStatus.methodNotAllowed;
      await request.response.close();
      return;
    }

    final rawPath = Uri.decodeComponent(request.uri.path);
    final relative = rawPath == '/' || rawPath.isEmpty
        ? 'index.html'
        : rawPath.replaceFirst(RegExp(r'^/+'), '');
    final normalized = p.posix.normalize(relative);

    // Reject path traversal outside assets/3d/.
    if (normalized.startsWith('..') || normalized.startsWith('/')) {
      request.response.statusCode = HttpStatus.forbidden;
      await request.response.close();
      return;
    }

    final assetKey = 'assets/3d/$normalized';
    try {
      final update = AnimationRepository.instance.active?.files[normalized];
      final data = update == null
          ? await rootBundle.load(assetKey)
          : ByteData.sublistView(update);
      final bytes = data.buffer.asUint8List(
        data.offsetInBytes,
        data.lengthInBytes,
      );
      final response = request.response;
      response.statusCode = HttpStatus.ok;
      response.headers.set('Content-Type', _contentTypeFor(normalized));
      response.headers.set(
        'Cache-Control',
        'public, max-age=31536000, immutable',
      );
      response.headers.set('X-Content-Type-Options', 'nosniff');
      response.contentLength = bytes.length;
      if (request.method == 'GET') {
        response.add(bytes);
      }
      await response.close();
    } catch (_) {
      request.response.statusCode = HttpStatus.notFound;
      await request.response.close();
    }
  }

  static String _contentTypeFor(String path) {
    final ext = p.posix.extension(path).toLowerCase();
    switch (ext) {
      case '.html':
        return 'text/html; charset=utf-8';
      case '.js':
      case '.mjs':
        return 'application/javascript; charset=utf-8';
      case '.css':
        return 'text/css; charset=utf-8';
      case '.json':
        return 'application/json; charset=utf-8';
      case '.glb':
        return 'model/gltf-binary';
      case '.woff2':
        return 'font/woff2';
      case '.md':
      case '.txt':
        return 'text/plain; charset=utf-8';
      case '.svg':
        return 'image/svg+xml';
      case '.png':
        return 'image/png';
      case '.jpg':
      case '.jpeg':
        return 'image/jpeg';
      case '.bin':
      case '.deflate':
      default:
        return 'application/octet-stream';
    }
  }

  Future<void> dispose() async {
    final server = _server;
    _server = null;
    _baseUri = null;
    _starting = null;
    await server?.close(force: true);
  }
}
