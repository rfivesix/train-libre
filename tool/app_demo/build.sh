#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/../.."
work=build/app_demo
mkdir -p "$work"
# Match pubspec.lock. Never package data from a device, backup or working database.
wasm="$work/sqlite3.wasm"
if ! test -f "$wasm"; then
  curl -fLsS --retry 3 https://github.com/simolus3/sqlite3.dart/releases/download/sqlite3-3.9.3/sqlite3.wasm -o "$wasm"
fi
echo "e7451780e78c56ff864fe9317a0fbcd6aeb2e8de3beba7f5efd963202f7ec3d9  $wasm" | shasum -a 256 -c -
TZ=UTC flutter test --no-pub tool/app_demo/seed_test.dart --reporter expanded
python3 tool/app_demo/prepare.py
flutter test --no-pub tool/app_demo/seed_time_zone_test.dart --reporter expanded
flutter build web --no-pub --no-wasm-dry-run --no-web-resources-cdn --release --base-href /demo/
rm -rf docs/demo
mkdir -p docs/demo
cp -R build/web/. docs/demo/
cp "$wasm" "$work/demo.sqlite.gzbin" docs/demo/
# Cache-bust main.dart.js, demo.js, and flutter_bootstrap.js by content hash so
# browsers never execute a stale cached demo bundle after a rebuild.
hash=$(shasum -a 256 docs/demo/main.dart.js | cut -c1-10)
python3 - "$hash" <<'PY'
import sys
from pathlib import Path
h = sys.argv[1]
idx = Path('docs/demo/index.html')
idx.write_text(
    idx.read_text()
       .replace('src="demo.js"', f'src="demo.js?v={h}"')
       .replace('src="flutter_bootstrap.js"', f'src="flutter_bootstrap.js?v={h}"')
)
boot = Path('docs/demo/flutter_bootstrap.js')
boot.write_text(boot.read_text().replace('"mainJsPath":"main.dart.js"', f'"mainJsPath":"main.dart.js?v={h}"'))
PY
