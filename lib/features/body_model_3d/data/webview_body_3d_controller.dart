import 'package:webview_flutter/webview_flutter.dart';

import '../domain/body_3d_controller.dart';

class WebViewBody3dController implements Body3dController {
  WebViewBody3dController(this.controller);

  final WebViewController controller;
  int _sequence = 0;

  @override
  Future<void> suspend(bool paused) =>
      controller.runJavaScript('window.hmr?.suspend?.($paused);void 0;');

  @override
  Future<void> dispose() =>
      controller.runJavaScript('window.hmr?.dispose?.();void 0;');

  @override
  Future<void> apply(String payload) async {
    final id = ++_sequence;
    await controller.runJavaScript('''
        window.__results = window.__results || {};
        window.__sync = (window.__sync || Promise.resolve()).catch(() => {}).then(async () => {
          const h = window.hmr;
          if (!h) throw Error("missing viewer");
          if (h.ready) {
            await h.ready;
          }
          const p = $payload;
          h.setTransparent?.(true);
          h.setPicking?.(Boolean(p.picking));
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
              if (h.loadExercise) {
                await h.loadExercise(p.motionUrl, p.clipName || null, Boolean(p.showClipUse));
              } else if (h.loadMotion) {
                await h.loadMotion(p.motionUrl, p.clipName || null, Boolean(p.showClipUse));
              }
            }
            if (h.play) {
              h.play();
            } else {
              h.setPlaying?.(true);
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
        }).then(() => { window.__results[$id] = 1; }, () => { window.__results[$id] = -1; });
        void 0;
      ''');

    for (var i = 0; i < 120; i++) {
      final result = await controller.runJavaScriptReturningResult(
        '(() => { const v = window.__results?.[$id] || 0; if (v) delete window.__results[$id]; return v; })()',
      );
      final value = int.tryParse(result.toString()) ?? 0;
      if (value < 0) {
        throw StateError('Viewer rejected request');
      }
      if (value > 0) {
        return;
      }
      await Future<void>.delayed(const Duration(milliseconds: 80));
    }
    throw StateError('Viewer timed out');
  }
}
