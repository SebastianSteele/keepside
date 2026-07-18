#!/bin/zsh
# Build, sign, verify, and install the one canonical Client HQ app bundle.
set -euo pipefail

CONFIG="${1:-release}"
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
APP_NAME="Client HQ.app"
DEST="/Applications/$APP_NAME"
VERSION_CONFIG="$ROOT/Config/Version.xcconfig"
CHANGELOG="$ROOT/CHANGELOG.md"
MARKETING_VERSION="$(awk -F= '/^[[:space:]]*MARKETING_VERSION[[:space:]]*=/{gsub(/[[:space:]]/, "", $2); print $2; exit}' "$VERSION_CONFIG")"
BUILD_VERSION="$(awk -F= '/^[[:space:]]*CURRENT_PROJECT_VERSION[[:space:]]*=/{gsub(/[[:space:]]/, "", $2); print $2; exit}' "$VERSION_CONFIG")"
CHANGELOG_VERSION="$(awk '/^## [0-9]+\.[0-9]+/{print $2; exit}' "$CHANGELOG")"

[[ -n "$MARKETING_VERSION" && -n "$BUILD_VERSION" ]] || { echo "Missing release version" >&2; exit 1; }
[[ "$CHANGELOG_VERSION" == "$MARKETING_VERSION" ]] || { echo "Version and changelog do not match" >&2; exit 1; }

STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT
APP="$STAGE/$APP_NAME"

cd "$ROOT"
swift build -c "$CONFIG"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
cp ".build/$CONFIG/ClientHQ" "$APP/Contents/MacOS/Client HQ"

if [[ ! -f "$ROOT/Resources/AppIcon.icns" ]]; then
  ICON_TMP="$(mktemp -d)"
  swift "$ROOT/Scripts/make_icon.swift" "$ICON_TMP/icon_1024.png"
  ICONSET="$ICON_TMP/AppIcon.iconset"
  mkdir -p "$ICONSET"
  for size in 16 32 128 256 512; do
    sips -z $size $size "$ICON_TMP/icon_1024.png" --out "$ICONSET/icon_${size}x${size}.png" >/dev/null
    double=$((size * 2))
    sips -z $double $double "$ICON_TMP/icon_1024.png" --out "$ICONSET/icon_${size}x${size}@2x.png" >/dev/null
  done
  iconutil -c icns "$ICONSET" -o "$ROOT/Resources/AppIcon.icns"
fi
cp "$ROOT/Resources/AppIcon.icns" "$APP/Contents/Resources/AppIcon.icns"

cat > "$APP/Contents/Info.plist" << PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleName</key><string>Client HQ</string>
<key>CFBundleDisplayName</key><string>Client HQ</string>
<key>CFBundleIdentifier</key><string>com.sebastiansepulveda.clienthq</string>
<key>CFBundleExecutable</key><string>Client HQ</string>
<key>CFBundleIconFile</key><string>AppIcon</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>$MARKETING_VERSION</string>
<key>CFBundleVersion</key><string>$BUILD_VERSION</string>
<key>LSMinimumSystemVersion</key><string>14.0</string>
<key>NSHighResolutionCapable</key><true/>
<key>LSApplicationCategoryType</key><string>public.app-category.business</string>
<key>NSHumanReadableCopyright</key><string>Copyright 2026 Sebastian Sepulveda.</string>
</dict></plist>
PLIST

SIGNING_IDENTITY="${CLIENTHQ_SIGNING_IDENTITY:-$(security find-identity -v -p codesigning 2>/dev/null | awk -F\" '/Apple Development:|Developer ID Application:/{print $2; exit}')}"
if [[ -n "$SIGNING_IDENTITY" ]]; then
  codesign --force --deep --options runtime --timestamp=none --sign "$SIGNING_IDENTITY" "$APP"
else
  codesign --force --deep --sign - "$APP"
fi

INSTALLING="/Applications/.Client HQ.app.installing.$$"
BACKUP="/Applications/.Client HQ.app.previous.$$"
rm -rf "$INSTALLING" "$BACKUP"
ditto "$APP" "$INSTALLING"
codesign --verify --deep --strict "$INSTALLING"
if [[ -d "$DEST" ]]; then mv "$DEST" "$BACKUP"; fi
if mv "$INSTALLING" "$DEST"; then
  rm -rf "$BACKUP"
else
  [[ -d "$BACKUP" ]] && mv "$BACKUP" "$DEST"
  exit 1
fi
/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -f "$DEST"
echo "Installed: $DEST"
