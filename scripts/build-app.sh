#!/usr/bin/env bash
# Builds NotchPrompter.app into ./build
set -euo pipefail
cd "$(dirname "$0")/.."

swift build -c release
BIN_DIR="$(swift build -c release --show-bin-path)"

APP="build/NotchPrompter.app"
rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp "$BIN_DIR/NotchPrompter" "$APP/Contents/MacOS/NotchPrompter"
cp Support/Info.plist "$APP/Contents/Info.plist"

# App icon: build every size macOS needs from the 1024px master.
ICONSET="build/AppIcon.iconset"
rm -rf "$ICONSET"
mkdir -p "$ICONSET"
for size in 16 32 128 256 512; do
  sips -z $size $size Support/AppIcon.png --out "$ICONSET/icon_${size}x${size}.png" >/dev/null
  sips -z $((size * 2)) $((size * 2)) Support/AppIcon.png --out "$ICONSET/icon_${size}x${size}@2x.png" >/dev/null
done
iconutil -c icns "$ICONSET" -o "$APP/Contents/Resources/AppIcon.icns"

# Ad-hoc signature with the hardened runtime (blocks code injection).
codesign --force --options runtime --sign - "$APP"

echo "Built $APP"
