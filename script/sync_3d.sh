#!/bin/sh
set -eu
cd "$(dirname "$0")/.."
exec python3 script/sync_3d.py "$@"
