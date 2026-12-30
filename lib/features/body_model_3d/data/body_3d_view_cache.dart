import '../domain/body_3d_controller.dart';
import 'webview_body_3d_controller.dart';

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../domain/body_3d_settings.dart';
import 'local_3d_asset_server.dart';

/// Holds a single warm, cached [WebViewController] per [Body3dSex] so opening
/// Recovery, Exercise Detail, or My Body switches instantaneously instead of
/// booting a fresh WebView and re-loading ~15 MB of WebGL assets every time.
///
/// Only one [WebViewWidget] may mount a given [WebViewController] at a time, so
/// callers claim ownership with an arbitrary [owner] token and listen to
/// [ownerChanges] to gracefully step aside while another route is active.
class Body3dViewCache extends ChangeNotifier with WidgetsBindingObserver {
  Body3dViewCache._() {
    WidgetsBinding.instance.addObserver(this);
  }
  bool _background = false;
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _background = state != AppLifecycleState.resumed;
    for (final sex in _entries.keys.toList()) {
      _visibility(sex);
    }
    if (state == AppLifecycleState.resumed) {
      for (final sex in _entries.keys.toList()) {
        if (_ownerStacks[sex]?.isNotEmpty == true && isReady(sex)) {
          unawaited(checkAlive(sex));
        }
      }
    }
  }

  void _visibility(Body3dSex sex) {
    final entry = _entries[sex];
    if (entry == null || !entry.ready) return;
    final idle = _ownerStacks[sex]?.isNotEmpty != true;
    entry.eviction?.cancel();
    if (idle) {
      entry.eviction = Timer(const Duration(minutes: 2), () => _evictIdle(sex));
    }
    unawaited(
      entry.bridge.suspend(idle || _background).catchError((Object error) {
        debugPrint('3D suspend: $error');
      }),
    );
  }

  @override
  void didHaveMemoryPressure() {
    for (final sex in _entries.keys.toList()) {
      _evictIdle(sex);
    }
  }

  void _evictIdle(Body3dSex sex) {
    if (_ownerStacks[sex]?.isNotEmpty == true || !isReady(sex)) return;
    invalidate(sex, notify: false);
  }

  /// Drops the cached controller for [sex] (e.g. if the OS terminated the
  /// underlying WebContent process while backgrounded) so the next attach
  /// boots a fresh viewer cleanly.
  void invalidate(Body3dSex sex, {bool notify = true}) {
    final removed = _entries.remove(sex);
    if (removed == null) return;
    removed.eviction?.cancel();
    unawaited(
      removed.bridge.dispose().catchError((Object error) {
        debugPrint('3D release: $error');
      }),
    );
    if (notify) notifyListeners();
  }

  /// Verifies that the warm WebView for [sex] still has a live `window.hmr`
  /// runtime. If the OS killed the WebContent process in the background,
  /// invalidates the dead entry and returns `false`.
  Future<bool> checkAlive(Body3dSex sex) async {
    final entry = _entries[sex];
    if (entry == null || !entry.ready) return false;
    try {
      final result = await entry.controller
          .runJavaScriptReturningResult(
            'Boolean(window.hmr?.getCapabilities?.().api === 2)',
          )
          .timeout(const Duration(seconds: 2));
      if (isReadyResult(result)) return true;
    } catch (_) {}
    invalidate(sex);
    return false;
  }

  static final Body3dViewCache instance = Body3dViewCache._();

  final Map<Body3dSex, _WarmEntry> _entries = {};
  final Map<Body3dSex, List<Object>> _ownerStacks = {};

  /// Returns true when [owner] is currently at the top of the owner stack.
  bool isOwner(Body3dSex sex, Object owner) {
    final stack = _ownerStacks[sex];
    return stack != null && stack.isNotEmpty && identical(stack.last, owner);
  }

  /// Claims ownership of the warm controller for [sex] (push onto LIFO stack).
  void claim(Body3dSex sex, Object owner) {
    final stack = _ownerStacks.putIfAbsent(sex, () => <Object>[]);
    stack.removeWhere((e) => identical(e, owner));
    stack.add(owner);
    _visibility(sex);
    notifyListeners();
  }

  /// Releases ownership; the previous mounted screen (if any) automatically
  /// becomes owner again with zero reload.
  void release(Body3dSex sex, Object owner) {
    final stack = _ownerStacks[sex];
    if (stack == null) return;
    final wasTop = stack.isNotEmpty && identical(stack.last, owner);
    stack.removeWhere((e) => identical(e, owner));
    _visibility(sex);
    if (wasTop) notifyListeners();
  }

  /// Returns the cached controller for [sex], creating & loading it once.
  Future<WebViewController> getOrCreate(Body3dSettings settings) async {
    final sex = settings.sex;
    final entry = _entries.putIfAbsent(sex, () => _WarmEntry(sex));
    if (entry.controllerCreated) {
      // Ensure the current owner mounts the WebViewWidget immediately so iOS
      // WKWebView does not throttle JS while detached during waitForReady().
      notifyListeners();
    }
    try {
      await (entry.starting ??= entry.boot(
        settings,
        onControllerCreated: notifyListeners,
      )).timeout(const Duration(seconds: 15));
      await entry.waitForReady().timeout(const Duration(seconds: 15));
      if (!entry.ready) throw StateError('Incompatible 3D viewer');
      _visibility(sex);
      notifyListeners();
      return entry.controller;
    } catch (_) {
      if (_entries[sex] == entry) _entries.remove(sex);
      rethrow;
    }
  }

  /// Whether the warm controller for [sex] has finished loading `window.hmr`.
  bool isReady(Body3dSex sex) => _entries[sex]?.ready == true;

  /// Returns the controller synchronously if already created.
  Body3dController? bridge(Body3dSex sex) {
    final entry = _entries[sex];
    return entry != null && entry.controllerCreated ? entry.bridge : null;
  }

  WebViewController? peek(Body3dSex sex) {
    final entry = _entries[sex];
    return entry != null && entry.controllerCreated ? entry.controller : null;
  }

  @visibleForTesting
  static bool isReadyResult(Object? result) {
    if (result == true) return true;
    if (result is num) return result != 0;
    final text = result?.toString().trim().replaceAll('"', '') ?? '';
    return text == 'true' || (num.tryParse(text) ?? 0) != 0;
  }

  /// Optional helper to start warming the controller ahead of time.
  void prewarm(Body3dSettings settings) {
    unawaited(
      getOrCreate(settings).then<void>((_) {}).catchError((Object error) {
        debugPrint('3D warmup: $error');
      }),
    );
  }

  /// The last clip URL loaded into the warm controller for [sex].
  String? lastClipKey(Body3dSex sex) => _entries[sex]?.lastClipKey;
  void setLastClipKey(Body3dSex sex, String? key) {
    _entries[sex]?.lastClipKey = key;
  }
}

class _WarmEntry {
  _WarmEntry(this.sex);

  final Body3dSex sex;
  late final WebViewController controller;
  late final Body3dController bridge = WebViewBody3dController(controller);
  final Completer<void> _readyCompleter = Completer<void>();
  bool controllerCreated = false;
  bool ready = false;
  Future<void>? starting;
  bool _booted = false;
  Timer? eviction;
  String? lastClipKey;

  Future<void> waitForReady() => _readyCompleter.future;

  Future<void> boot(
    Body3dSettings settings, {
    VoidCallback? onControllerCreated,
  }) async {
    if (_booted) return;
    _booted = true;

    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(Colors.transparent)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) {
            unawaited(_pollReady());
          },
        ),
      );
    controllerCreated = true;
    onControllerCreated?.call();

    // Pinches belong to the 3D camera. WebView page zoom would enlarge
    // the already rasterized canvas and leave the underlying camera unchanged.
    await controller.enableZoom(false);
    final baseUri = await Local3dAssetServer.instance.ensureStarted();
    final target = baseUri.replace(
      path: '/index.html',
      queryParameters: {
        'embed': '1',
        'bare': '1',
        'bg': 'transparent',
        'sex': sex.id,
        'muscle': (settings.morphs.muscle * 100).round().toString(),
        'shoulders': (settings.morphs.shoulders * 100).round().toString(),
        'waist': (settings.morphs.waist * 100).round().toString(),
        'hips': (settings.morphs.hips * 100).round().toString(),
        'pose': settings.staticPose.id,
      },
    );
    await controller.loadRequest(target);
  }

  Future<void> _pollReady() async {
    if (ready) return;
    try {
      for (var i = 0; i < 140; i++) {
        final result = await controller.runJavaScriptReturningResult(
          'Boolean(window.hmr?.getCapabilities?.().api === 2 && window.hmr.loadExercise && window.hmr.suspend && window.hmr.setCustomColors && window.hmr.setSurface)',
        );
        if (Body3dViewCache.isReadyResult(result)) {
          ready = true;
          if (!_readyCompleter.isCompleted) _readyCompleter.complete();
          return;
        }
        await Future<void>.delayed(const Duration(milliseconds: 100));
      }
    } catch (e) {
      debugPrint('Body3dViewCache ready poll error ($sex): $e');
    }
    if (!_readyCompleter.isCompleted) _readyCompleter.complete();
  }
}
