#!/bin/sh
# Builds a universal dist/NautaConnectPlus.app from SwiftPM release binaries.
set -eu

cd "$(dirname "$0")/.."

VERSION="${VERSION:-0.1.0}"
APP="dist/NautaConnectPlus.app"
INTEL_TRIPLE="x86_64-apple-macosx12.0"
APPLE_SILICON_TRIPLE="arm64-apple-macosx12.0"

swift build -c release --triple "$INTEL_TRIPLE"
INTEL_BINARY="$(swift build -c release --triple "$INTEL_TRIPLE" --show-bin-path)/NautaConnect"
swift build -c release --triple "$APPLE_SILICON_TRIPLE"
APPLE_SILICON_BINARY="$(swift build -c release --triple "$APPLE_SILICON_TRIPLE" --show-bin-path)/NautaConnect"

rm -rf "$APP"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"

lipo -create "$INTEL_BINARY" "$APPLE_SILICON_BINARY" \
	-output "$APP/Contents/MacOS/NautaConnect"
lipo "$APP/Contents/MacOS/NautaConnect" -verify_arch x86_64 arm64
cp "assets/AppIcon.icns" "$APP/Contents/Resources/AppIcon.icns"

cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
	<key>CFBundleExecutable</key>
	<string>NautaConnect</string>
	<key>CFBundleIconFile</key>
	<string>AppIcon</string>
	<key>CFBundleIdentifier</key>
	<string>com.nautaconnect.macos</string>
	<key>CFBundleName</key>
	<string>NautaConnectPlus</string>
	<key>CFBundlePackageType</key>
	<string>APPL</string>
	<key>CFBundleShortVersionString</key>
	<string>${VERSION}</string>
	<key>CFBundleVersion</key>
	<string>${VERSION}</string>
	<key>LSMinimumSystemVersion</key>
	<string>12.0</string>
	<key>LSUIElement</key>
	<true/>
	<key>NSPrincipalClass</key>
	<string>NSApplication</string>
</dict>
</plist>
PLIST

# Ad-hoc signature so Gatekeeper lets the local build run.
codesign --force -s - "$APP"

echo "Built $APP"
