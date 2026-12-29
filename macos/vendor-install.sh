#!/bin/bash
# Download and open ORIGINAL vendor installers. Does not run maintenance jobs.
set -euo pipefail
[[ "$(uname -s)" == Darwin ]] || { echo 'Requiere macOS.' >&2; exit 1; }
MAJOR="$(sw_vers -productVersion | cut -d. -f1)"
(( MAJOR >= 15 )) || { echo 'Esta entrega está destinada a macOS Sequoia 15 o posterior.' >&2; exit 1; }
case "${1:-}" in
  print)
    URL=https://download.epson-europe.com/pub/download/6791/epson679101eu.dmg
    HASH=8c37286744ffecfdad4281854b7be4f753c3208a3d0a7f77bf84ae5363848e9e
    ;;
  scanner)
    URL=https://download.epson-europe.com/pub/download/6626/epson662670eu.dmg
    HASH=3dee4cd767cb069e2dbe84397f91aebd12061a2181f517a59a28efa52ed0b1e2
    ;;
  settings)
    open 'x-apple.systempreferences:com.apple.Print-Scan-Settings.extension'
    exit 0
    ;;
  maintenance)
    UTILITY='/Library/Printers/EPSON/InkjetPrinter2/Utility/UT4/Epson Printer Utility 4.app'
    if [[ -d "$UTILITY" ]]; then
      open "$UTILITY"
    else
      echo 'Instala primero el driver Epson. No se encontró Epson Printer Utility 4.' >&2
      exit 1
    fi
    exit 0
    ;;
  *) echo 'Uso: vendor-install.sh print|scanner|settings|maintenance' >&2; exit 2 ;;
esac

WORK="$(mktemp -d "${TMPDIR:-/tmp}/l355-official.XXXXXX")"
IMAGE="$WORK/epson.dmg"
MOUNT="$WORK/mount"
mkdir "$MOUNT"
MOUNTED=no
cleanup() {
  if [[ "$MOUNTED" == yes ]]; then
    hdiutil detach "$MOUNT" >/dev/null || true
  fi
}
trap cleanup EXIT
curl --fail --location --proto '=https' --tlsv1.2 --retry 2 \
  --connect-timeout 20 --max-time 600 --output "$IMAGE" "$URL"
printf '%s  %s\n' "$HASH" "$IMAGE" | shasum -a 256 -c -
hdiutil verify "$IMAGE" >/dev/null
hdiutil attach -readonly -nobrowse -mountpoint "$MOUNT" "$IMAGE" >/dev/null
MOUNTED=yes
PKG="$(find "$MOUNT" -maxdepth 3 -name '*.pkg' -print -quit)"
[[ -n "$PKG" ]] || { echo 'No se encontró el paquete Epson esperado.' >&2; exit 1; }
# check-signature must succeed; the download is also pinned to inspected bytes.
pkgutil --check-signature "$PKG" > "$WORK/signature.txt"
grep -q 'Seiko Epson Corporation (TXAEAV5RN4)' "$WORK/signature.txt" || {
  echo 'La firma no identifica a Epson; no se abre el instalador.' >&2; exit 1;
}
# Apple Installer handles licensing, privileges and upgrading old Epson components.
# -W keeps the read-only image mounted until the Installer application exits.
open -W -a Installer "$PKG"
