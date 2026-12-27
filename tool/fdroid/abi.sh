#!/usr/bin/env bash
# Flutter adds 1000, 2000 or 4000 to the split's base version code.
set -euo pipefail
case "$1" in
  armeabi-v7a) target=android-arm; digit=1 ;;
  arm64-v8a) target=android-arm64; digit=2 ;;
  x86_64) target=android-x64; digit=4 ;;
  *) exit 2 ;;
esac
code=$(sed -nE 's/^version: [^+]+\+([0-9]+)$/\1/p' pubspec.yaml)
[[ "$code" =~ ^[0-9]+$ ]]
"${2:-flutter}" build apk --no-pub --dart-define=DISABLE_TELEMETRY=true \
  --release --split-per-abi --target-platform="$target" \
  --build-number="$((10 * code + digit - 1000 * digit))"
