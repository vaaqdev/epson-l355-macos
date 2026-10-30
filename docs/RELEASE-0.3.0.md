# Epson L355 Manager 0.3.0 — Sequoia Intel

Instalador compilado y empaquetado en un runner **macOS 15 Intel**.

## Descarga

Instala `Epson-L355-Manager-0.3.0.pkg`. Añade **Epson L355 Manager** a Aplicaciones.
No instala los drivers Epson automáticamente: abre el gestor y elige el componente.

1. **Instalar / actualizar impresión Epson 13.45**: descarga el paquete original Epson,
   comprueba SHA-256 y firma `TXAEAV5RN4`, y abre el instalador de Apple.
2. **Instalar escáner Epson ICA 5.8.23**: mismo proceso para el escáner.
3. **Abrir utilidad de mantenimiento Epson**: abre Epson Printer Utility 4 una vez
   instalado el driver. Selecciona la L355 para limpieza, prueba de inyectores o alineación.
4. **Configurar impresora Wi-Fi**: abre ajustes; elige el controlador EPSON L355 Series.

El driver oficial puede actualizar sus componentes antiguos según las reglas del propio
instalador. Este gestor no los elimina ni reemplaza por implementaciones experimentales.
No borres manualmente los drivers viejos antes de ejecutar el instalador oficial.

## Verificación realizada

- Build: https://github.com/vaaqdev/epson-l355-macos/actions/runs/40985142969
- 8 pruebas de código aprobadas; compilación de AppleScript y empaquetado `.pkg` exitosos.
- Firma ad-hoc de integridad del gestor verificada; no es firma Developer ID.
- Paquetes oficiales inspeccionados sin ejecutar código Epson; firmas verificadas.
- Presencia de perfil L355, utilidad Intel x86_64 y recursos de limpieza, prueba de
  inyectores y alineación comprobada.
- El paquete del gestor se descargó de CI y se comprobó su SHA-256.

## Limitaciones

**No es un driver nuevo ni una reimplementación de Epson.** Instala un gestor que
descarga y abre los controladores reales y actuales del fabricante.
No incluye binarios propietarios; requiere conexión a internet y consentimiento en
el instalador oficial. No se ejecutó el flujo interactivo en un Mac físico ni se probaron
impresión, escaneo o mantenimiento Wi-Fi con una L355.

Nuestro `.pkg` no tiene firma Developer ID ni notarización Apple. La app solo tiene sello
ad-hoc de integridad. Si Gatekeeper bloquea el gestor, utiliza los enlaces oficiales de
`official-packages.json` directamente; no hace falta desactivar la seguridad de macOS.
Los paquetes Epson conservan sus firmas y licencias originales.
