# Official F-Droid preparation

This directory targets a future merge request to [fdroiddata](https://gitlab.com/fdroid/fdroiddata).
The separate GitHub Pages repository still uses `fdroid/` and `fdroid-config/`.
Do not replace either with the generated file.

## Local preflight

Use Flutter 3.50.0 (revision in `flutter.version`), JDK 17 or a compatible
Android Studio JDK, Android platform 37.0 and NDK 28.2.13676358.
Run from the root. Only committed app sources are archived. The script removes
the release signing assignment in that copy, leaves the original checkout and
keystores untouched, and prints the temporary output path. Keep the two APKs
until the comparison is complete.

```sh
FDROID_TEST_DATABASE=1 FDROID_TEST_SURVEY=1 tool/fdroid/build.sh HEAD
tool/fdroid/build.sh HEAD
cmp /path/to/first.apk /path/to/second.apk
```

The manual workflow runs this comparison on Linux without publishing or signing.
A local match alone does not establish reproducibility on F-Droid's builder.
Compare each matching ABI pair. For a local preview add FDROID_WORKTREE=1
to include tracked app changes, and use HEAD --preview --worktree for metadata.
Preview metadata alone cannot reproduce uncommitted changes on a remote builder.
The official repository signs its own APKs. Keep developer signing keys and
Binaries out of this recipe. The separate GitHub feed retains its own signature.
An installation from a differently signed feed needs a backup before uninstalling.

| ABI | Flutter target | F-Droid version code for 1.8.1 |
| --- | --- | --- |
| armeabi-v7a | android-arm | 10080201 |
| arm64-v8a | android-arm64 | 10080202 |
| x86_64 | android-x64 | 10080204 |

The low digit identifies the ABI. abi.sh compensates for Flutter's split offsets.
Check these offsets again when upgrading Flutter. Each base build increment
places all three APKs above every previous split.

Both the local script and the fdroiddata recipe apply `no-sdk.patch` only in
the isolated F-Droid tree. The patch removes posthog_flutter from the package
graph and switches the telemetry service to its no-op implementation. Optional
analytics and direct diagnostic submission are unavailable in this build.
The community survey still sends explicitly submitted answers via HTTPS to
eu.i.posthog.com. The first pass tests this with a mock HTTP client.
During prebuild, `sqlite-source.sh` verifies the SHA-256 of the SQLite 3.54.1
source archive and extracts only sqlite3.c. The sqlite3 package compiles it
with its default options and Android batch atomic writes. When upgrading the
package, compare sqlite_source_id() and PRAGMA compile_options against the
regular Android library before changing the source pin. FDROID_TEST_DATABASE=1
runs host migration and database tests after building the APK.

The local script uses the working copy of the patch. The release tag must
include it for the fdroiddata recipe to work. After dependency updates, check
the patch against the new lockfile and run `fdroid scanner --exit-code` on
the resulting APK.

## Release preview for 1.8.1+1008020

The local Flutter builds and the official F-Droid buildserver container both
produced all three unsigned APKs. The container reported three successes.
All six matched the version and ABI table and passed the binary scanner.
The host ran 33 survey and release-note tests and 91 database tests.
See the [policy review](review-1.8.1.md) for limitations and remaining checks.
Each local split uses a fresh checkout. The SQLite hook tracks only its own
source folder to avoid treating Gradle outputs as compiler inputs.

## Earlier results for 0279c61a (1.8.1-beta.1, ARM64 code 1010019)

- Full local `fdroid build --stop com.rfivesix.trainlibre` succeeded in the
  official linux/amd64 buildserver image with NDK r28c, local Git mirrors
  and the uncommitted F-Droid scripts copied into the preview checkout.
  The scanner warned about binary files including fonts and a test database.
  The unsigned APK SHA-256 was
  `e438d446d47470f08bce7941c59808fe9e3882f90368bc29d1181a87a903e933`.
  Repeat against the public release tag before submitting.
- On the 7.75 GiB Docker VM use three container CPUs and these settings in
  the isolated builder's `GRADLE_USER_HOME/gradle.properties`:

  ```properties
  org.gradle.jvmargs=-Xmx2560m -XX:MaxMetaspaceSize=768m -XX:ReservedCodeCacheSize=256m -XX:ActiveProcessorCount=2 -XX:+UseSerialGC -XX:ErrorFile=/build/hs_err_pid%p.log
  org.gradle.workers.max=1
  org.gradle.parallel=false
  kotlin.compiler.execution.strategy=in-process
  ```

- The patched source archive passed scan_source before fetching dependencies.
  The APK scanner reported no hits. Two local unsigned builds matched.
- A debug-signed copy started offline on a clean API 37 ARM64 emulator via
  the default launcher alias and again via launcher discovery. Both reached
  Welcome & Privacy. No consent was given. Later screens remain untested on device.
- To repeat the launch, wait for sys.boot_completed=1, then run
  `adb shell monkey -p com.rfivesix.trainlibre -c android.intent.category.LAUNCHER 1`.
- With the source build, 91 host database and migration tests passed. The two
  ARM64 libraries extracted from the previous and new APKs reported identical
  source IDs and compile options on API 37. Both passed WAL, FTS5, rollback,
  reopen and integrity checks on disposable databases. The new APK passed
  the binary scanner. The repeated source scan included sqlite3.c and the
  F-Droid scripts and excluded generated assets and the dependency cache.

## Submission checklist

- [x] Maintainer confirmed `GPL-3.0-or-later` for Train Libre.
- [ ] Check the SQLite source download in the official builder, native dependencies, bundled data,
  AI providers, PostHog, optional integrations and any necessary anti-features.
- [x] Use F-Droid signing with three independent ABI builds.
- [ ] Verify all three version codes from the public tag.
- [ ] Finalize the matching stable vX.Y.Z tag and Fastlane changelogs for the
  base version code and each split. Verify that the tag includes the SDK pin,
  no-sdk.patch, abi.sh and sqlite-source.sh.
- [ ] Generate metadata outside this repo. Preview mode accepts HEAD for
  local checks only.

```sh
python3 tool/fdroid/metadata.py HEAD --preview > /tmp/com.rfivesix.trainlibre.yml
python3 tool/fdroid/metadata.py v1.8.1 > ../fdroiddata/metadata/com.rfivesix.trainlibre.yml
```

- [ ] In a current fdroiddata checkout, run `fdroid rewritemeta com.rfivesix.trainlibre`,
  inspect changes, run `fdroid lint com.rfivesix.trainlibre` and
  `fdroid build com.rfivesix.trainlibre`. Review scanner output, APK permissions,
  and core offline flows on a disposable device. Never overwrite user data.
- [ ] Only after review, submit the metadata merge request and inspect CI.

[Guide](https://f-droid.org/en/docs/Submitting_to_F-Droid_Quick_Start_Guide/) ·
[Build template](https://gitlab.com/fdroid/fdroiddata/-/blob/master/templates/build-flutter.yml) ·
[Signing](https://f-droid.org/en/docs/Reproducible_Builds/)
