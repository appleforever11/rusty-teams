#!/bin/bash
set -eu
repoRoot="$(cd "$(dirname "$0")/.." && pwd)"
cd "$repoRoot"
export CARGO_PROFILE_DEV_DEBUG=0
cargo build --locked -p app
version="$(awk '/^version = "/ {gsub(/"/,"",$3);print $3;exit}' Cargo.toml)"
binary=RustyTeamsDev
MACOSX_DEPLOYMENT_TARGET=14.0
app="$HOME/Applications/Rusty Teams Dev.app"
if [[ -d "$app" ]] && [[ "$(plutil -extract CFBundleIdentifier raw "$app/Contents/Info.plist")" != local.ribbon.RustyTeamsDev ]]; then
  echo "Unexpected app at $app" >&2
  exit 1
fi
mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
cp "${CARGO_TARGET_DIR:-target}/debug/teams" "$app/Contents/MacOS/$binary.new"
mv "$app/Contents/MacOS/$binary.new" "$app/Contents/MacOS/$binary"
cat > "$app/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>CFBundleName</key>
    <string>Rusty Teams Dev</string>
    <key>CFBundleDisplayName</key>
    <string>Rusty Teams Dev</string>
    <key>CFBundleIdentifier</key>
    <string>local.ribbon.RustyTeamsDev</string>
    <key>CFBundleExecutable</key>
    <string>$binary</string>
    <key>CFBundleIconFile</key>
    <string>icon</string>
    <key>CFBundlePackageType</key>
    <string>APPL</string>
    <key>CFBundleShortVersionString</key>
    <string>$version</string>
    <key>CFBundleVersion</key>
    <string>$version</string>
    <key>LSMinimumSystemVersion</key>
    <string>$MACOSX_DEPLOYMENT_TARGET</string>
    <key>NSHighResolutionCapable</key>
    <true/>
    <key>NSMicrophoneUsageDescription</key>
    <string>Rusty Teams Dev uses your microphone for calls.</string>
    <key>NSCameraUsageDescription</key>
    <string>Rusty Teams Dev uses your camera for video calls.</string>
    <key>NSScreenCaptureUsageDescription</key>
    <string>Rusty Teams Dev shares your screen in meetings.</string>
    <key>NSBluetoothAlwaysUsageDescription</key>
    <string>Rusty Teams Dev' sign-in browser uses Bluetooth to reach your phone when you sign in with a passkey.</string>
</dict>
</plist>
PLIST

# The same icon the Windows exe embeds (assets/icon/app.rc); iconutil compiles
# whatever sizes the set has, all downscaled from the 1024px original with the
# margin Apple's icon grid expects (the other platforms get it edge to edge).
iconset="$(mktemp -d)/teams.iconset"
mkdir -p "$iconset"
png="$repoRoot/crates/app/assets/icon/teams-fast-256.png"
for size in 16 32 64 128 256 512 1024; do
  sips -z "$size" "$size" "$png" --out "$iconset/icon_${size}x${size}.png" >/dev/null
done
cp "$iconset/icon_32x32.png" "$iconset/icon_16x16@2x.png"
cp "$iconset/icon_64x64.png" "$iconset/icon_32x32@2x.png"
cp "$iconset/icon_256x256.png" "$iconset/icon_128x128@2x.png"
cp "$iconset/icon_512x512.png" "$iconset/icon_256x256@2x.png"
mv "$iconset/icon_1024x1024.png" "$iconset/icon_512x512@2x.png"
iconutil -c icns "$iconset" -o "$app/Contents/Resources/icon.icns"
codesign --force --sign - "$app"
codesign --verify --deep --strict "$app"
echo "$app"
