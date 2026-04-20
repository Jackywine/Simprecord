#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP="$ROOT/.build/Simprecord.app"
DMG="$ROOT/.build/Simprecord.dmg"
STAGING="$ROOT/.build/dmg-staging"

"$ROOT/Scripts/package-app.sh"
rm -rf "$STAGING" "$DMG"
mkdir -p "$STAGING"
cp -R "$APP" "$STAGING/Simprecord.app"
ln -s /Applications "$STAGING/Applications"

hdiutil create \
  -volname "Simprecord" \
  -srcfolder "$STAGING" \
  -ov \
  -format UDZO \
  "$DMG"

hdiutil verify "$DMG"
echo "$DMG"
