# Epson-L355-Vaaq-Maintained.pkg — Epson L355 Manager 0.3.2 — Sequoia 15

Instalador compilado y empaquetado en un runner **macOS 15** con `scripts/build-manager-macos.sh`.
Instala la aplicación `/Applications/Epson L355 Manager.app` y no incluye binarios
propietarios de Epson.

## Identidad del paquete

- Archivo: `Epson-L355-Vaaq-Maintained.pkg` (suma SHA-256 en `Epson-L355-Vaaq-Maintained-SHA256SUMS.txt`).
- Identificador del paquete y del bundle: `dev.vaaqdev.l355.manager` (publisher `vaaqdev`).
- Versión del paquete: `0.3.2`.
- Applet universal (x86_64 + arm64), mínimo macOS 15.0.

## Cambios

- **Abrir ajustes de impresora corregido para Sequoia:** usa el panel real de
  macOS 13–26, `x-apple.systempreferences:com.apple.Print-Scan-Settings.extension`,
  en lugar del identificador antiguo `com.apple.preference.printfax`.
- **Publisher `vaaqdev`:** identificadores cambiados de `dev.vaaq.l355.manager`
  a `dev.vaaqdev.l355.manager`; nombre de archivo `Epson-L355-Vaaq-Maintained.pkg`.
- Textos actualizados de Sonoma a Sequoia 15.
- Pruebas automáticas que verifican el panel de Ajustes y la identidad del paquete.

## Contenido del gestor

1. **Instalar / actualizar impresión Epson 13.45**: descarga el DMG oficial europeo
   `epson679101eu.dmg`, comprueba SHA-256 y firma `TXAEAV5RN4`, y abre el instalador de Apple.
   El paquete oficial es universal (`i386,x86_64,arm64`); en macOS ≥ 11 instala el módulo
   `L200.W.Module_110_and_later`.
2. **Instalar escáner Epson ICA 5.8.23**: mismo proceso para `epson662670eu.dmg`
   (listado por Epson Europa para macOS 15 Sequoia).
3. **Abrir utilidad de mantenimiento Epson**: abre
   `/Library/Printers/EPSON/InkjetPrinter2/Utility/UT4/Epson Printer Utility 4.app`
   (universal x86_64 + arm64, mínimo macOS 11), donde están Head Cleaning, Nozzle Check
   y Print Head Alignment para la L355. No ejecuta limpiezas automáticamente.
4. **Ver soporte oficial**: página europea de la L355 con macOS 15 seleccionado.
5. **Configurar impresora Wi-Fi**: abre Ajustes → Impresoras y escáneres.

## Limitaciones

- Nuestro `.pkg` y la app no tienen firma Developer ID ni notarización Apple (solo sello
  ad-hoc de integridad). Si Gatekeeper lo bloquea: clic derecho → Abrir, o Ajustes →
  Privacidad y seguridad → Abrir de todos modos. Sin certificado de desarrollador de Apple,
  macOS no mostrará un "publisher" firmado; el identificador es `dev.vaaqdev.l355.manager`.
- No se ejecutó el flujo interactivo en un Mac físico ni se probaron impresión, escaneo
  o mantenimiento Wi-Fi con una L355 real.
- Los hashes fijados fallan si Epson reemplaza el DMG; es intencional por seguridad.
