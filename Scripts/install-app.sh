#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP="$ROOT/.build/Simprecord.app"
DEST="/Applications/Simprecord.app"

"$ROOT/Scripts/package-dmg.sh"
ditto "$APP" "$DEST"
codesign --verify --deep --strict "$DEST"
codesign -dv "$DEST"
echo "$DEST"
