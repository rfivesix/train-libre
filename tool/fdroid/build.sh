#!/usr/bin/env bash
# Build from tracked source only. Never copy a developer's signing credentials.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
rev=$(git rev-parse --verify "${1:-HEAD}^{commit}")
# The Flutter registrant URI and native linker build IDs depend on the
# absolute checkout path. Reserve it exclusively and never reuse a stale tree.
tools=$PWD/tool/fdroid
root=/tmp/train-libre-fdroid-source
archive=$(mktemp -d /tmp/train-libre-fdroid.XXXXXXXX)
for abi in armeabi-v7a arm64-v8a x86_64; do
  (
    mkdir -m 700 "$root" || {
      echo "Build path occupied: $root. Check for an active build before moving it." >&2
      exit 1
    }
    trap 'cd / && mv "$root" "$archive/source-$abi"' EXIT
    echo "Source: $rev"
    echo "Isolated checkout: $root"
    git archive "$rev" android assets documentation lib test l10n.yaml pubspec.yaml pubspec.lock pubspec_overrides.yaml .metadata | tar -xf - -C "$root"
    if [[ ${FDROID_WORKTREE:-0} == 1 ]]; then
      [[ "$rev" == "$(git rev-parse HEAD)" ]]
      git diff --binary HEAD -- android assets documentation lib test l10n.yaml pubspec.yaml pubspec.lock pubspec_overrides.yaml .metadata | (cd "$root" && git apply --allow-empty)
    fi
    cd "$root"
    export CI=true FLUTTER_SUPPRESS_ANALYTICS=true
    # F-Droid must be able to build without key.properties.
    sed -i.bak '/signingConfig = signingConfigs.getByName("release")/d' android/app/build.gradle.kts
    git apply "$tools/no-sdk.patch"
    bash "$tools/sqlite-source.sh"
    flutter pub get --enforce-lockfile
    if [[ $abi == armeabi-v7a && ${FDROID_TEST_SURVEY:-0} == 1 ]]; then
      flutter test --no-pub --dart-define=DISABLE_TELEMETRY=true test/community_survey_test.dart test/whats_new_service_test.dart test/widgets/whats_new_sheet_test.dart --fail-fast -r expanded
    fi
    bash "$tools/abi.sh" "$abi"
    apk="app-$abi-release.apk"
    cp "build/app/outputs/flutter-apk/$apk" "$archive/$apk"
    echo "APK: $archive/$apk"
    if [[ $abi == armeabi-v7a && ${FDROID_TEST_DATABASE:-0} == 1 ]]; then
      flutter test --no-pub --dart-define=DISABLE_TELEMETRY=true -r expanded --fail-fast test/data/*migration_test.dart test/*database*test.dart
    fi
  )
done
