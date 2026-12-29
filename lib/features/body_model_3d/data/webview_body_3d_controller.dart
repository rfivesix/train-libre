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
                    const motion = await resp.json();
                    const eq = p.equipment;
                    const setups = motion && motion.setups ? motion.setups : {};
                    for (const [name, setup] of Object.entries(setups)) {
                      let props = setup && Array.isArray(setup.props) ? setup.props : null;
                      if (!props) continue;
                      if (name === 'barbell_deadlift' || name === 'barbell_deadlift_deficit' || name === 'barbell_squat' || name === 'incline_bench_bb') {
                        const count = Math.round(Math.min(6, Math.max(1, Number(eq.barbellPlates) || 2)));
                        props = props.filter((pr) => !String(pr.id || '').startsWith('plate_'));
                        for (const [side, sign] of [['r', -1], ['l', 1]]) {
                          for (let i = 0; i < count; i++) {
                            props.push({
                              id: 'plate_' + (i + 1) + '_' + side,
                              kind: 'cylinder',
                              attach: ['palm_r', 'palm_l'],
                              at: [sign * (0.706 + i * 0.052), 0, 0],
                              axis: 'x',
                              radius: 0.225,
                              length: 0.05,
                              finish: 'rubber',
                              edge: 0.006,
                            });
                          }
                        }
                      }
                      if (name === 'dumbbells_pair' || name === 'incline_bench_db' || name === 'upright_bench_db' || name === 'dumbbell_sumo_vertical') {
                        const radius = Math.min(0.16, Math.max(0.06, Number(eq.dumbbellRadius) || 0.09));
                        const length = Math.min(0.18, Math.max(0.04, Number(eq.dumbbellLength) || 0.075));
                        const handleHalf = name === 'dumbbell_sumo_vertical' ? 0.098 : 0.073;
                        for (const pr of props) {
                          if (!String(pr.id || '').startsWith('db_head_')) continue;
                          const sign = pr.at && pr.at[0] < 0 ? -1 : 1;
                          pr.radius = radius;
                          pr.length = length;
                          if (Array.isArray(pr.at)) {
                            pr.at[0] = sign * (handleHalf + length / 2);
                          }
                        }
                      }
                      if (name === 'cable_tower_high_bar' || name.startsWith('dual_cable_crossover')) {
                        const stack = Math.round(Math.min(20, Math.max(1, Number(eq.stackPlates) || 6)));
                        const sides = name === 'dual_cable_crossover_single'
                          ? ['_r']
                          : name.startsWith('dual_cable_crossover')
                            ? ['_r', '_l']
                            : [''];
                        for (const side of sides) {
                          const cable = side ? 'cable' + side : 'cable_main';
                          for (let i = 1; i <= 20; i++) {
                            const plate = props.find((pr) => pr.id === 'stack_plate_' + i + side);
                            if (!plate) continue;
                            if (i > 20 - stack) {
                              plate.slide = {
                                cable,
                                axis: 'y',
                                ratio: side ? 0.45 : 0.5,
                                rest: side ? 0.45 : 0.68,
                                max: side ? 0.72 : 0.75,
                              };
                            } else {
                              delete plate.slide;
                            }
                          }
                        }
                      }
                      setup.props = props;
                    }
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
            if (h.play) {
              h.play();
            } else {
              h.setPlaying?.(true);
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
                if (document.hidden || window.__suspended) return;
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
