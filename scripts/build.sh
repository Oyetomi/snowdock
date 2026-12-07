#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SRC_DIR="$ROOT_DIR/Sources/SnowDock"
BUILD_DIR="$ROOT_DIR/build"
APP="$BUILD_DIR/SnowDock.app"
BIN="$APP/Contents/MacOS/SnowDock"
VERSION="1.0.0"

UNIVERSAL=0
if [[ "${1:-}" == "--universal" ]]; then
  UNIVERSAL=1
fi

if ! command -v swiftc >/dev/null 2>&1; then
  echo "Error: swiftc not found. Install macOS Command Line Tools with: xcode-select --install" >&2
  exit 1
fi

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"

cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>SnowDock</string>
    <key>CFBundleIdentifier</key>
    <string>dev.oyetomi.snowdock</string>
    <key>CFBundleName</key>
    <string>SnowDock</string>
    <key>CFBundleDisplayName</key>
    <string>SnowDock</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleVersion</key>
    <string>${VERSION}</string>
    <key>CFBundleShortVersionString</key>
    <string>${VERSION}</string>
    <key>LSMinimumSystemVersion</key>
    <string>13.0</string>
    <key>LSUIElement</key>
    <true/>
    <key>NSHighResolutionCapable</key>
    <true/>
</dict>
</plist>
PLIST

SOURCES=(
  "$SRC_DIR/WindowTracker.swift"
  "$SRC_DIR/SnowEngine.swift"
  "$SRC_DIR/WinterArt.swift"
  "$SRC_DIR/WinterDogs.swift"
  "$SRC_DIR/DogArt.swift"
  "$SRC_DIR/SnowOverlayView.swift"
  "$SRC_DIR/AppDelegate.swift"
  "$SRC_DIR/main.swift"
)

FRAMEWORKS=(
  -framework AppKit
  -framework CoreGraphics
  -framework QuartzCore
  -framework Foundation
)

if [[ "$UNIVERSAL" -eq 1 ]]; then
  echo "Building universal binary (arm64 + x86_64)..."
  swiftc -O -target arm64-apple-macos13.0 "${FRAMEWORKS[@]}" "${SOURCES[@]}" -o "$BUILD_DIR/SnowDock-arm64"
  swiftc -O -target x86_64-apple-macos13.0 "${FRAMEWORKS[@]}" "${SOURCES[@]}" -o "$BUILD_DIR/SnowDock-x86_64"
  lipo -create "$BUILD_DIR/SnowDock-arm64" "$BUILD_DIR/SnowDock-x86_64" -output "$BIN"
  rm -f "$BUILD_DIR/SnowDock-arm64" "$BUILD_DIR/SnowDock-x86_64"
else
  echo "Building SnowDock.app..."
  swiftc -O "${FRAMEWORKS[@]}" "${SOURCES[@]}" -o "$BIN"
fi

codesign --force --sign - "$APP" >/dev/null 2>&1 || true
echo "Built $APP"
