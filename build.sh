#!/bin/bash
set -e

PROJECT_DIR="$(cd "$(dirname "$0")" && pwd)"
SDK=$(xcrun --show-sdk-path --sdk macosx)
TARGET="arm64-apple-macosx12.0"
BUILD_DIR="$PROJECT_DIR/.build"
APP_DIR="$PROJECT_DIR/PomodoroTimer.app"
SOURCES_DIR="$PROJECT_DIR/Sources"

echo "==> Cleaning..."
rm -rf "$APP_DIR" "$BUILD_DIR"
mkdir -p "$BUILD_DIR"

echo "==> Compiling..."
find "$SOURCES_DIR" -name '*.swift' -print0 | xargs -0 swiftc \
  -o "$BUILD_DIR/PomodoroTimer" \
  -sdk "$SDK" \
  -target "$TARGET" \
  -framework SwiftUI \
  -framework AppKit \
  -framework UserNotifications \
  -framework Combine \
  -parse-as-library \
  -O

echo "==> Creating app bundle..."
mkdir -p "$APP_DIR/Contents/MacOS"
mkdir -p "$APP_DIR/Contents/Resources"
cp "$BUILD_DIR/PomodoroTimer" "$APP_DIR/Contents/MacOS/PomodoroTimer"
chmod +x "$APP_DIR/Contents/MacOS/PomodoroTimer"

cat > "$APP_DIR/Contents/Info.plist" << 'PLISTEOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleExecutable</key>
    <string>PomodoroTimer</string>
    <key>CFBundleIdentifier</key>
    <string>com.pomodoro.timer</string>
    <key>CFBundleName</key>
    <string>Pomodoro Timer</string>
    <key>CFBundleVersion</key>
    <string>1.0</string>
    <key>CFBundleShortVersionString</key>
    <string>1.0</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>LSMinimumSystemVersion</key>
    <string>12.0</string>
    <key>NSHighResolutionCapable</key>
    <true/>
</dict>
</plist>
PLISTEOF

echo "==> Signing..."
codesign --force --deep --sign - "$APP_DIR"

echo "==> Build complete: $APP_DIR"
echo "    Run: open $APP_DIR"
