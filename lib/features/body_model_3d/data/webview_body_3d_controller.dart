import 'package:flutter/foundation.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../domain/body_3d_controller.dart';

class WebViewBody3dController implements Body3dController {
  WebViewBody3dController(this.controller);

  final WebViewController controller;
  int _sequence = 0;

  /// Normalises a JS numeric status returned by either iOS WKWebView
  /// (`double` like `1.0` / `-1.0` via `NSNumber`) or Android WebView
  /// (`int` or JSON-quoted `String` like `"1"`).
  @visibleForTesting
  static int parseResultCode(Object? raw) {
    if (raw is num) return raw.toInt();
    final text = raw?.toString().trim() ?? '';
    if (text.isEmpty) return 0;
    final cleaned = text.replaceAll('"', '').trim();
    return num.tryParse(cleaned)?.toInt() ?? 0;
  }

  @override
  Future<void> suspend(bool paused) => controller.runJavaScript(
    'window.__suspended = $paused; window.hmr?.suspend?.($paused); void 0;',
  );

  @override
  Future<void> dispose() => controller.runJavaScript(
    'clearInterval(window.__loopGuard);window.__loopGuard=null;window.hmr?.dispose?.();void 0;',
  );

  @override
  Future<void> apply(String payload) async {
    final id = ++_sequence;
    await controller.runJavaScript('''
        window.__results = window.__results || {};
        window.__errors = window.__errors || {};
        window.__sync = (window.__sync || Promise.resolve()).catch(() => {}).then(async () => {
          const h = window.hmr;
          if (!h) throw Error("missing viewer");
          if (h.ready) {
            await h.ready;
          }
          clearInterval(window.__loopGuard);
          window.__loopGuard = null;
          window.__suspended = false;
          h.suspend?.(false);
          const p = $payload;
          h.setTransparent?.(true);
          h.setPicking?.(Boolean(p.picking));
          h.setCentre?.(Boolean(p.centre));
          if (typeof p.speed === 'number' && p.speed > 0) {
            h.setSpeed?.(p.speed);
          }
          h.setMode?.(p.mode, typeof p.opacity === 'number' ? p.opacity : undefined);
          if (p.morphs) {
            if (h.setBodyComposition) {
              h.setBodyComposition(p.morphs);
            } else {
              h.setMorphPreset?.(p.morphs);
            }
          }
          if (h.setDynamicSkin) h.setDynamicSkin(Boolean(p.dynamicSkin));
          if (h.setSurface) await h.setSurface(Boolean(p.surface));
          if (typeof p.bodyFat === 'number' && h.setBodyFat) {
            h.setBodyFat(p.bodyFat, false);
          }
          if (h.setSkinOpacity) {
            h.setSkinOpacity('normal', p.skinOpacity);
            h.setSkinOpacity('xray', p.skinXrayOpacity);
          }
          const applyHighlights = (roles) => {
            if (h.setMuscleHighlights) {
              h.setMuscleHighlights(roles);
            } else {
              h.setRoles?.(roles);
            }
          };
          const applyRecovery = (colors) => {
            if (h.setRecoveryColors) {
              h.setRecoveryColors(colors);
            } else {
              h.setCustomColors?.(colors);
            }
          };
          if (p.isClip) {
            if (p.needsClipLoad && p.motionUrl) {
              // Detach any active `file/*` clip before openFile() removes old
              // `file/*` entries from `model.clips`; otherwise `#reshow()` ->
              // `closeClip()` throws `unknown clip file/...` and poisons the view.
              if (h.pause) {
                h.pause();
              } else {
                h.setPlaying?.(false);
              }
              if (h.setPose) {
                await h.setPose({ pose: 'stand' });
              }
              let loadUrl = p.motionUrl;
              let blobUrl = null;
              if (p.equipment) {
                try {
                  const resp = await fetch(p.motionUrl);
                  if (resp.ok) {
                    const motion = window.configurePreviewEquipment(await resp.json(), p.equipment);
                    blobUrl = URL.createObjectURL(new Blob([JSON.stringify(motion)], { type: 'application/json' }));
                    loadUrl = blobUrl;
                  }
                } catch (_) {}
              }
              try {
                if (h.loadExercise) {
                  await h.loadExercise(loadUrl, p.clipName || null, Boolean(p.showClipUse));
                } else if (h.loadMotion) {
                  await h.loadMotion(loadUrl, p.clipName || null, Boolean(p.showClipUse));
                }
              } finally {
                if (blobUrl) URL.revokeObjectURL(blobUrl);
              }
            }
            if (p.playing === false) {
              if (h.pause) {
                h.pause();
              } else {
                h.setPlaying?.(false);
              }
            } else {
              if (h.play) {
                h.play();
              } else {
                h.setPlaying?.(true);
              }
            }
            const st = h.state?.();
            const clips = st?.file?.motion?.clips;
            const targetClip = p.clipName && clips?.[p.clipName]
              ? clips[p.clipName]
              : clips && Object.values(clips)[0];
            const dur = targetClip?.keys?.[targetClip.keys.length - 1]?.time;
            if (targetClip && !targetClip.loop && typeof dur === 'number' && dur > 0) {
              let atEndTicks = 0;
              window.__loopGuard = setInterval(() => {
                if (document.hidden || window.__suspended || h.state?.()?.playing === false) return;
                const cur = h.state?.()?.clip;
                if (!cur) return;
                if (cur.time >= dur - 0.02) {
                  atEndTicks++;
                  if (atEndTicks >= 2) {
                    atEndTicks = 0;
                    h.seek?.(0);
                    h.play?.();
                  }
                } else {
                  atEndTicks = 0;
                }
              }, 300);
            }
            applyHighlights(p.roles || {});
            applyRecovery(p.customColors || {});
          } else {
            if (h.pause) {
              h.pause();
            } else {
              h.setPlaying?.(false);
            }
            h.setUseShown?.(false);
            if (p.pose && h.setPose) {
              await h.setPose({ pose: p.pose });
            }
            applyHighlights(p.roles || {});
            applyRecovery(p.customColors || {});
          }
          if (p.applyZoom && typeof p.targetSpanMeters === 'number' && h.state && h.setState) {
            try {
              const st = h.state();
              const cam = st && st.camera;
              if (cam && cam.type === 'perspective' && Array.isArray(cam.position) && Array.isArray(cam.target)) {
                const dx = cam.position[0] - cam.target[0];
                const dy = cam.position[1] - cam.target[1];
                const dz = cam.position[2] - cam.target[2];
                const len = Math.hypot(dx, dy, dz) || 1;
                const fovRad = ((cam.fov || 35) * Math.PI) / 180;
                const targetDist = p.targetSpanMeters / (2 * Math.tan(fovRad / 2));
                const nextTarget = [0, typeof p.targetY === 'number' ? p.targetY : 0.92, 0];
                const nextPos = [
                  nextTarget[0] + (dx / len) * targetDist,
                  nextTarget[1] + (dy / len) * targetDist,
                  nextTarget[2] + (dz / len) * targetDist,
                ];
                await h.setState({ camera: { ...cam, target: nextTarget, position: nextPos } });
              }
            } catch (_) {}
          }
        }).then(
          () => { window.__results[$id] = 1; },
          (err) => {
            window.__errors[$id] = String(err?.message || err || 'unknown error');
            window.__results[$id] = -1;
          },
        );
        void 0;
      ''');

    for (var i = 0; i < 250; i++) {
      final result = await controller.runJavaScriptReturningResult(
        'window.__results?.[$id] || 0',
      );
      final value = parseResultCode(result);
      if (value < 0) {
        final err = await controller
            .runJavaScriptReturningResult(
              '(() => { const e = window.__errors?.[$id] || ""; if (window.__results) delete window.__results[$id]; if (window.__errors) delete window.__errors[$id]; return e; })()',
            )
            .catchError((Object _) => '');
        final detail = err.toString().replaceAll('"', '').trim();
        throw StateError(
          detail.isEmpty
              ? 'Viewer rejected request'
              : 'Viewer rejected request: $detail',
        );
      }
      if (value > 0) {
        await controller
            .runJavaScript(
              'if (window.__results) delete window.__results[$id]; if (window.__errors) delete window.__errors[$id]; void 0;',
            )
            .catchError((Object _) {});
        return;
      }
      await Future<void>.delayed(const Duration(milliseconds: 80));
    }
    throw StateError('Viewer timed out');
  }
}
