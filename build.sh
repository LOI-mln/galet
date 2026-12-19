#!/bin/bash
# Builds Galet.app into ./build. Usage: ./build.sh
set -euo pipefail
cd "$(dirname "$0")"

swift build -c release

APP="build/Galet.app"
mkdir -p "$APP/Contents/MacOS"
cp .build/release/Galet "$APP/Contents/MacOS/Galet"

# The icon is drawn by the app itself, then scaled to every size macOS asks for.
ICONSET="$(mktemp -d)/AppIcon.iconset"
mkdir -p "$ICONSET" "$APP/Contents/Resources"
.build/release/Galet --icon "$ICONSET/icon_512x512@2x.png" 1024
for s in 16 32 128 256 512; do
    sips -z $s $s "$ICONSET/icon_512x512@2x.png" --out "$ICONSET/icon_${s}x${s}.png" >/dev/null
    [ $s = 512 ] || sips -z $((s * 2)) $((s * 2)) "$ICONSET/icon_512x512@2x.png" --out "$ICONSET/icon_${s}x${s}@2x.png" >/dev/null
done
iconutil -c icns "$ICONSET" -o "$APP/Contents/Resources/AppIcon.icns"
rm -rf "$(dirname "$ICONSET")"
cat > "$APP/Contents/Info.plist" <<'EOF'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleIdentifier</key><string>local.galet.bar</string>
    <key>CFBundleName</key><string>Galet</string>
    <key>CFBundleExecutable</key><string>Galet</string>
    <key>CFBundleIconFile</key><string>AppIcon</string>
    <key>CFBundlePackageType</key><string>APPL</string>
    <key>CFBundleShortVersionString</key><string>1.0</string>
    <key>LSMinimumSystemVersion</key><string>14.0</string>
    <key>LSUIElement</key><true/>
    <key>NSCalendarsFullAccessUsageDescription</key><string>Galet shows the events of the day in the date menu.</string>
    <key>NSHighResolutionCapable</key><true/>
</dict>
</plist>
EOF
# Signed with the local certificate "Galet Local Code Signing" (self-signed, in the login
# keychain) when it is there: macOS then recognises every build as the same app, and the
# Accessibility permission survives a rebuild.
# "Ilots Local Code Signing" is the same certificate under the project's former name.
IDENTITY=""
for name in "Galet Local Code Signing" "Ilots Local Code Signing"; do
    if security find-identity -p codesigning 2>/dev/null | grep -q "\"$name\""; then
        IDENTITY="$name"
        break
    fi
done
if [ -n "$IDENTITY" ]; then
    codesign --force --sign "$IDENTITY" "$APP"
else
    # Ad-hoc signature: it changes with every build, which silently voids the Accessibility
    # grant (the switch stays on in System Settings but no longer counts). Clearing the
    # stale entry makes the bar ask again.
    codesign --force --sign - "$APP"
    tccutil reset Accessibility local.galet.bar >/dev/null 2>&1 || true
fi
echo "OK: $PWD/$APP"

# Restart the running bar on the new build when the login agent is installed.
launchctl kickstart -k "gui/$(id -u)/local.galet.bar" 2>/dev/null || true
