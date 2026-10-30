#!/bin/bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
[[ "$(uname -s)" == Darwin ]] || { echo 'Requiere macOS.' >&2; exit 1; }
mkdir -p "$ROOT/build" "$ROOT/dist"
WORK="$(mktemp -d "$ROOT/build/manager.XXXXXX")"
APP="$WORK/root/Applications/Epson L355 Manager.app"
mkdir -p "$WORK/root/Applications"
bash -n "$ROOT/macos/vendor-install.sh"
osacompile -o "$APP" "$ROOT/macos/Manager.applescript"
cp "$ROOT/macos/vendor-install.sh" "$APP/Contents/Resources/"
cp "$ROOT/official-packages.json" "$APP/Contents/Resources/"
/usr/libexec/PlistBuddy -c 'Add :CFBundleIdentifier string dev.vaaq.l355.manager' "$APP/Contents/Info.plist"
/usr/libexec/PlistBuddy -c 'Add :LSMinimumSystemVersion string 15.0' "$APP/Contents/Info.plist"
# Seal our own app after adding resources. Ad-hoc signing is NOT Developer ID
# signing or notarization, and does not make Gatekeeper trust this download.
codesign --force --sign - "$APP"
codesign --verify --deep --strict "$APP"
# No proprietary payload, privileged postinstall, driver replacement or cleanup job.
pkgbuild --root "$WORK/root" --identifier dev.vaaq.l355.manager \
  --version 0.3.0 --install-location / "$ROOT/dist/Epson-L355-Manager-0.3.0.pkg"
pkgutil --expand-full "$ROOT/dist/Epson-L355-Manager-0.3.0.pkg" "$WORK/check"
find "$WORK/check" -name 'vendor-install.sh' -print | grep -q .
cd "$ROOT/dist"
shasum -a 256 Epson-L355-Manager-0.3.0.pkg > manager-SHA256SUMS.txt
