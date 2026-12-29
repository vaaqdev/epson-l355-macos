#!/bin/bash
# Build real upstream epson2, NOT a new implementation of the L355 protocol.
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PREFIX=/Library/EpsonL355Open/sane
REV=1052d69a6f5e9aab2032b1de27ab1f364c9b6553
URL=https://gitlab.com/sane-project/backends.git

if [[ "$(uname -s)" != Darwin || "$(uname -m)" != x86_64 ]]; then
  echo 'Requiere un entorno macOS Intel. No ejecuta emulación desde Windows.' >&2
  exit 1
fi
for tool in git autoreconf automake glibtoolize gettextize pkg-config make xcrun; do
  command -v "$tool" >/dev/null || {
    echo "Falta $tool. Dependencias: Xcode CLI Tools; autoconf automake libtool gettext pkgconf." >&2
    exit 1
  }
done
mkdir -p "$ROOT/build" "$ROOT/dist"
WORK="$(mktemp -d "$ROOT/build/sane.XXXXXX")"
echo "Directorio de trabajo: $WORK"
git init "$WORK/source"
git -C "$WORK/source" remote add origin "$URL"
git -C "$WORK/source" fetch --depth 1 origin "$REV"
git -C "$WORK/source" checkout --detach FETCH_HEAD
[[ "$(git -C "$WORK/source" rev-parse HEAD)" == "$REV" ]]
cd "$WORK/source"
export MACOSX_DEPLOYMENT_TARGET=14.0
export SDKROOT="$(xcrun --sdk macosx --show-sdk-path)"
export CC="$(xcrun --find clang)"
export CFLAGS='-O2 -arch x86_64 -mmacosx-version-min=14.0'
export LDFLAGS='-arch x86_64 -mmacosx-version-min=14.0'
export LIBTOOLIZE=glibtoolize
autoreconf -fi
# Static backend avoids depending on Homebrew's runtime loader paths.
./configure --prefix="$PREFIX" --disable-shared --enable-static \
  --disable-dynamic --disable-nls --without-usb --without-avahi \
  --without-snmp --without-libcurl --without-poppler-glib \
  BACKENDS=epson2 PRELOADABLE_BACKENDS=epson2
make -j2
make DESTDIR="$WORK/stage" install
BIN="$WORK/stage$PREFIX/bin/scanimage"
file "$BIN" | tee "$WORK/architecture.txt"
file "$BIN" | grep -q 'Mach-O 64-bit executable x86_64'
otool -L "$BIN" | tee "$WORK/dependencies.txt"
# Fail rather than ship a package silently dependent on build-machine libraries.
if tail -n +2 "$WORK/dependencies.txt" | grep -vE '^[[:space:]]+(/usr/lib/|/System/Library/)' | grep -q .; then
  echo 'Dependencias no incluidas en macOS; no se publica paquete incompleto.' >&2
  exit 1
fi
"$BIN" --version
mkdir -p "$WORK/stage/Library/EpsonL355Open/licenses"
cp COPYING LICENSE* "$WORK/stage/Library/EpsonL355Open/licenses/" 2>/dev/null || cp COPYING "$WORK/stage/Library/EpsonL355Open/licenses/"
cp "$ROOT/tools/scan.py" "$WORK/stage/Library/EpsonL355Open/scan.py"
pkgbuild --root "$WORK/stage" --identifier dev.vaaqdev.l355.sane.experimental \
  --version 0.2.0 --install-location / "$ROOT/dist/l355-sane-intel-experimental.pkg"
# Publish the corresponding source alongside any GPL backend binary.
git archive --format=tar --prefix=sane-source/ HEAD | gzip > "$ROOT/dist/sane-corresponding-source.tar.gz"
cp "$WORK/architecture.txt" "$WORK/dependencies.txt" "$ROOT/dist/"
echo 'Compilación completada; L355 Wi-Fi NO probada. Paquete sin firma/notarización.'
