#!/bin/bash
set -euo pipefail

SUPPORT_URL='https://www.epson.eu/en_EU/support/sc/epson-l355/s/s1164'

usage() {
  printf '%s\n' 'Epson L355: asistente no oficial (no incluye drivers).' \
    'Uso: bash l355.sh {help|info|support|settings|diagnose IPv4}'
}

require_mac() {
  if [[ "$(uname -s)" != Darwin ]]; then
    printf '%s\n' 'Este comando requiere macOS.' >&2
    exit 1
  fi
}

validate_ip() {
  local ip="$1" octet
  local -a parts
  [[ "$ip" =~ ^[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}\.[0-9]{1,3}$ ]] || return 1
  IFS='.' read -r -a parts <<< "$ip"
  for octet in "${parts[@]}"; do
    (( 10#$octet <= 255 )) || return 1
  done
}

case "${1:-help}" in
  help|--help|-h) usage ;;
  info)
    require_mac
    printf 'Arquitectura: %s\n' "$(uname -m)"
    sw_vers
    printf '%s\n' 'Destino: macOS 15 (Sequoia), Intel o Apple Silicon. Compatibilidad física no verificada.'
    ;;
  support)
    require_mac
    open "$SUPPORT_URL"
    ;;
  settings)
    require_mac
    open 'x-apple.systempreferences:com.apple.Print-Scan-Settings.extension'
    ;;
  diagnose)
    # Validar antes de cualquier acceso a la red.
    if [[ "$#" != 2 ]] || ! validate_ip "${2:-}"; then
      printf '%s\n' 'Indica una dirección IPv4 válida de tu impresora.' >&2
      exit 2
    fi
    require_mac
    printf 'Destino: %s (solo comprobación TCP; sin trabajos de impresión)\n' "$2"
    for port in 515 631 9100 1865; do
      if /usr/bin/nc -z -G 2 -w 2 "$2" "$port" >/dev/null 2>&1; then
        printf 'TCP %s: accesible\n' "$port"
      else
        printf 'TCP %s: sin respuesta o cerrado\n' "$port"
      fi
    done
    printf '%s\n' 'Esto no confirma compatibilidad del driver ni del escáner.'
    ;;
  *) usage >&2; exit 2 ;;
esac
