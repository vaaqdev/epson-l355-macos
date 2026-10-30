# L355 en Sequoia Intel: controlador oficial localizado

La premisa de que no existe soporte oficial actual no se sostiene para la página europea
consultada el 29 de octubre de 2026. El formulario HTML selecciona expresamente
**macOS 15 (Sequoia)** y lista para **Epson L355**, producto 1164:

- Driver **13.45**, 30-Jun-2026, `epson679101eu.dmg`.
- ICA Scanner Driver for Image Capture **5.8.23**, 22-May-2024, `epson662670eu.dmg`.

Enlace exacto y hashes de las descargas: `official-packages.json`.
La disponibilidad en la web del fabricante no sustituye una prueba física en Wi-Fi.

## REA

Se abrió el DMG de impresión con REA. Su SHA-256 observado es
`8c37286744ffecfdad4281854b7be4f753c3208a3d0a7f77bf84ae5363848e9e`.

- Inspección retenida: `ev_9409231726b859d216ba7392fcc36341bea58373bf3d7f513b6544d27fcdc2eb`.
- Vista resumen: `ev_976ee5a22701750e641964788f1abf5e1952af76e7b6cb60e1342f55975d70f1`.
- Limitación explícita: en Windows REA identifica y hashea el DMG, pero no inventaría
  los archivos internos; para ello requiere el adaptador nativo macOS.

Por eso se activa el workflow `official-sequoia.yml` en un runner macOS 15 Intel.
Monta el DMG en solo lectura, comprueba el paquete, lo expande sin ejecutar su instalador
y conserva informes sobre archivos, versiones, arquitecturas y referencias de mantenimiento.
No ejecuta limpiezas, no envía trabajos ni redistribuye los binarios propietarios en sus artifacts.

## Actualizar o reemplazar

El driver original de Epson debe instalarse con su propio instalador firmado y su licencia.
Ese instalador puede actualizar los componentes Epson correspondientes según sus reglas;
el asistente SANE anterior **no** lo hacía. No se renombra un driver L375 como L355,
no se elude Gatekeeper y no se parchean ejecutables firmados.

## Primera inspección nativa completada

Run: https://github.com/vaaqdev/epson-l355-macos/actions/runs/40984244879

- El paquete `EPSON Printer.pkg` tiene firma Developer ID Installer de
  **Seiko Epson Corporation (TXAEAV5RN4)**, con timestamp de confianza.
- Contiene `EPSON L355 Series.gz`, `SupportPrinters/L355 Series.data`,
  `CommandFilterInfo.xml` y bundles de utilidad `UTL355 Series_A` y `UTL355 Series_W`.
- `Epson Printer Utility 4.app` incluye ejecutable Mach-O universal x86_64/arm64
  en el componente `L200.W.Module_110_and_later.pkg`.
- Ruta de instalación de la utilidad observada en el payload:
  `/Library/Printers/EPSON/InkjetPrinter2/Utility/UT4/Epson Printer Utility 4.app`.

Esto establece presencia de componentes, no que sus funciones hayan sido ejecutadas
con una impresora ni que la red del usuario permita detectarla.

## Verificación adicional del mantenimiento y escáner

Run: https://github.com/vaaqdev/epson-l355-macos/actions/runs/40984568892

- El instalador ICA tiene firma Epson `TXAEAV5RN4` y `pkgutil` informa notarización
  de confianza de Apple.
- El recurso L355 `CommandFilterInfo.xml` es realmente un plist binario:
  `HeadCleaningPatternNum=3`, `NozzleCheckPatternNum=14`, `SuppliesLevelPatternNum=1000`.
  Estos números son referencias internas: no se usan como comandos de red inventados.
- Los recursos de texto de `UTL355 Series_A.bundle` incluyen Head Cleaning,
  Nozzle Check y Print Head Alignment. Esto respalda la existencia de interfaz de
  mantenimiento para ese modelo, no su funcionamiento físico comprobado.
- REA identifica el plist extraído por SHA-256
  `c86769703d536e61f0e80be97ed340e6a1030c012733dc7023811f1224e2e8db`,
  pero su operación `inspect_plist` está bloqueada en este host por requerir macOS.
  Los valores anteriores se corroboraron localmente con `plistlib`, sin ejecutar código Epson.
