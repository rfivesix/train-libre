# 3D Body Model & Exercise Animations

Train Libre embeds the versioned offline 3D viewer from `human-muscle-rig` alongside declarative keyframe animations from `OpenExerciseDB`. Everything ships offline inside `assets/3d/`, and new or improved exercise animations can be fetched over the existing OpenExerciseDB catalog manifest without shipping executable code.

---

## 1. Architecture & Module Layout

```text
lib/features/body_model_3d/
├── domain/
│   ├── body_3d_controller.dart         # Renderer-agnostic interface (apply / suspend / dispose)
│   └── body_3d_settings.dart           # Sex, physique presets/morphs, body fat, skin, poses
├── data/
│   ├── webview_body_3d_controller.dart # WebView bridge speaking window.hmr v2 API
│   ├── animation_repository.dart       # Fail-closed OTA data-only update validation & atomic persistence
│   ├── exercise_animation_index.dart   # Maps (source, uuid, body) -> motion URL, camera & muscle map
│   ├── local_3d_asset_server.dart      # 127.0.0.1 loopback HTTP server (assets/3d + verified updates)
│   ├── body_3d_view_cache.dart         # Warm per-sex WebView cache, LIFO ownership, suspend & idle eviction
│   └── body_3d_settings_service.dart   # Persisted user preferences & profile-gender sync
└── presentation/
    ├── body_model_settings_screen.dart # "My Body" physique, body-fat & skin configuration
    └── widgets/
        └── exercise_3d_model_view.dart # Reusable 3D view with 2D DualBodyHighlighter fallback
```

### Engine decoupling
`Exercise3dModelView` never constructs JavaScript strings. All viewer communication goes through `Body3dController` (`WebViewBody3dController`), so a future native renderer can be plugged in behind the same interface without rewriting Recovery, Exercise Detail, or My Body screens.

### Catalog ID safety
`ExerciseAnimationIndex.clipForExercise(source:, uuid:, body:)` only resolves clips when `source == 'wger'` (OpenExerciseDB catalog records) and `uuid != null`. User-created custom exercises never collide with local SQLite row IDs and always render static muscle highlights instead.

---

## 2. Data-Only Animation Updates (F-Droid Safe)

`ExerciseCatalogRefreshService` reads the optional `animations` manifest block from OpenExerciseDB's `catalog_manifest.json` over HTTPS and triggers `AnimationRepository.instance.refresh(...)`.

Every downloaded `animations.json` payload is validated **fail-closed** before touching disk:
- `schema_version == 1` and exact version contract match (`api: 2`, `motion: 1`, `skeleton: 1`, `morph: 1`, `surface: 1`).
- Exact byte length (`<= 32 MiB`) and SHA-256 digest match.
- Exact `skeleton_sha256` match for both `male` and `female` against the bundled `assets/3d/animations/animations-index.json`.
- Safe relative paths (`^clips/[a-zA-Z0-9_-]+\.json$`), bounded keyframe counts (`<= 4096`), valid camera bounds, monotonic timestamps (`0..3600`), body-tag match (`male`/`female`), and allowlisted top-level JSON keys only (pure declarative JSON, zero executable code).
- Written atomically via `.tmp` + rename; the active session keeps its consistent snapshot and picks up the verified pack on next launch. If an update fails or is corrupted, the previous valid pack or bundled `assets/3d/` assets remain intact.

---

## 3. Caching, Lifecycle & Fallbacks

### Warm WebView cache & memory management
- `Body3dViewCache` maintains at most one warm `WebViewController` per `Body3dSex`, shared across Recovery, Exercise Detail, and My Body via a LIFO owner stack.
- `WidgetsBindingObserver` automatically calls `window.hmr.suspend(true)` when the app enters background or when no screen owns the view, pausing WebGL work without losing playback state.
- Idle views are evicted after 2 minutes (`_evictIdle`), and immediately on `didHaveMemoryPressure()`, calling `window.hmr.dispose()` to release WebGL2 resources.
- `Exercise3dModelView` serializes live state pushes (`_pushInFlight` + `_pendingPush`) so rapid screen or exercise switches never race.

### Fallback matrix

| Situation | Behavior |
|---|---|
| Clip available for `(source, uuid, body)` | Looping 3D exercise animation with clip camera framing |
| Exercise has no animation | Static 3D body model with primary/secondary muscle highlights |
| Clip load fails or rejects | Automatic downgrade to static 3D body model for that screen |
| Viewer incompatible / WebView unavailable / WebGL failure | `DualBodyHighlighter` 2D fallback (preserves muscle highlights & Recovery tap-to-scroll) |
| Offline / failed OTA update | Last verified pack or bundled `assets/3d/` assets |
| Custom user exercise | Static 3D (or 2D fallback) muscle highlights; never matched to catalog clips |

---

## 4. Local Synchronization Workflow (`script/sync_3d.sh`)

Keep `assets/3d/` synchronized with sibling checkouts (`../human-muscle-rig` and `../OpenExerciseDB`):

```bash
# Sync only new/updated animation clips and index from OpenExerciseDB
./script/sync_3d.sh --animations

# Rebuild viewer + models from human-muscle-rig and sync all animations
./script/sync_3d.sh --all

# Verify bundled assets/3d/ matches both sibling repos and checksums.json
./script/sync_3d.sh --verify

# Verify assets/3d/ internal checksums.json without needing sibling repos (used in CI)
./script/sync_3d.sh --bundle-only

# Serve a staged local preview on http://127.0.0.1:8866 without overwriting assets/3d/
./script/sync_3d.sh --preview
```

`sync_3d.py` validates animations with `OpenExerciseDB/build/validate_animations.py --rig-dir`, cross-checks all viewer/model/joint hashes via `distribute_animations.package()`, and atomically swaps `assets/3d/` with an updated `assets/3d/checksums.json`.

---

## 5. Automated Checks & Device Verification

- **CI workflow:** `.github/workflows/body-3d.yml` runs `./script/sync_3d.sh --bundle-only` and executes `flutter test test/features/body_model_3d test/features/exercise_catalog/exercise_detail_screen_test.dart` on PRs touching 3D assets or code.
- **Local verification:**
  ```bash
  ./script/sync_3d.sh --verify
  dart analyze lib/features/body_model_3d lib/features/exercise_catalog/presentation/widgets/exercise_muscle_body_view.dart lib/features/analytics/presentation/recovery_tracker_screen.dart lib/services/exercise_catalog_refresh_service.dart test/features/body_model_3d
  flutter test test/features/body_model_3d test/features/exercise_catalog/exercise_detail_screen_test.dart
  ```
- **Physical device check (iPhone / Android):** Verify smooth animation playback on both `male` and `female` models, X-ray opacity slider, skin V2 toggle + body-fat slider, background/foreground resume (`suspend`), and memory usage when switching rapidly between Recovery, Exercise Detail, and My Body.
