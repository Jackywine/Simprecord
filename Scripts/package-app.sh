#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP="$ROOT/.build/Simprecord.app"
BIN="$ROOT/.build/release/Simprecord"
SIGN_IDENTITY="Simprecord Local Code Signing"
SIGN_KEYCHAIN="$HOME/Library/Keychains/simprecord-build.keychain-db"

"$ROOT/Scripts/setup-signing.sh" >/dev/null
swift build -c release --package-path "$ROOT"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS"
cp "$BIN" "$APP/Contents/MacOS/Simprecord"
cat > "$APP/Contents/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>CFBundleExecutable</key>
  <string>Simprecord</string>
  <key>CFBundleIdentifier</key>
  <string>com.jackywine.simprecord</string>
  <key>CFBundleDisplayName</key>
  <string>Simprecord</string>
  <key>CFBundleName</key>
  <string>Simprecord</string>
  <key>CFBundlePackageType</key>
  <string>APPL</string>
  <key>CFBundleShortVersionString</key>
  <string>0.1.0</string>
  <key>CFBundleVersion</key>
  <string>1</string>
  <key>LSMinimumSystemVersion</key>
  <string>13.0</string>
  <key>NSHighResolutionCapable</key>
  <true/>
  <key>NSCameraUsageDescription</key>
  <string>Simprecord uses the camera to overlay your face on screen recordings when you enable camera overlay.</string>
</dict>
</plist>
PLIST

security unlock-keychain -p simprecord "$SIGN_KEYCHAIN"
security list-keychains -d user -s "$SIGN_KEYCHAIN" "$HOME/Library/Keychains/login.keychain-db" /Library/Keychains/System.keychain
codesign --force --deep --sign "$SIGN_IDENTITY" "$APP"
codesign --verify --deep --strict "$APP"
echo "$APP"
