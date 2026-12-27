#!/usr/bin/env bash
set -euo pipefail
# Only patch the disposable F-Droid build tree after removing the SDK.
if grep -Eq 'posthog_flutter|^hooks:' pubspec.yaml; then
  echo "Expected the patched F-Droid pubspec without existing hooks" >&2
  exit 1
fi
archive=$(mktemp)
trap 'rm -f "$archive"' EXIT
curl -fsSL --retry 3 https://sqlite.org/2026/sqlite-amalgamation-3540100.zip -o "$archive"
python3 - "$archive" <<'PY'
import hashlib, pathlib, sys, zipfile
archive = pathlib.Path(sys.argv[1])
if hashlib.sha256(archive.read_bytes()).hexdigest() != '0a9c8e34352dad46006aa82836d5383bff9dc6bc9ce5a60553c05aa30e6ad1f9':
    sys.exit('SQLite source checksum mismatch')
with zipfile.ZipFile(archive) as source:
    # The native hook tracks the entire include directory. Keep Gradle outputs out.
    pathlib.Path('fdroid-sqlite').mkdir()
    with open('fdroid-sqlite/sqlite3.c', 'xb') as output:
        output.write(source.read('sqlite-amalgamation-3540100/sqlite3.c'))
PY
cat >>pubspec.yaml <<'YAML'

hooks:
  user_defines:
    sqlite3:
      source: source
      path: fdroid-sqlite/sqlite3.c
      defines:
        android:
          - SQLITE_ENABLE_BATCH_ATOMIC_WRITE
YAML
