# Epson L355 — asistente para macOS

## Ruta recomendada: Sequoia 15 Intel, driver oficial actual

Se encontró en **Epson Europa, con macOS 15 (Sequoia) seleccionado**, el driver de
impresión **13.45 (30-Jun-2026)** y el escáner ICA **5.8.23**.
[Paquetes oficiales, evidencias y limitaciones](docs/OFFICIAL-SEQUOIA.md).

El gestor v0.3.0 instala una aplicación en `/Applications/Epson L355 Manager.app`.
Desde ella puedes descargar y abrir los **instaladores originales de Epson**:

**Build completado en Sequoia Intel:** [run verificado](https://github.com/vaaqdev/epson-l355-macos/actions/runs/40985142969).
[Instalación, alcance y limitaciones de v0.3.0](docs/RELEASE-0.3.0.md).

- Comprueba SHA-256 y firma del paquete; no modifica sus binarios ni su licencia.
- El instalador Epson/Apple gestiona la actualización de sus componentes existentes.
- Abre los ajustes de impresora e indica cómo abrir la utilidad oficial para limpieza
  de cabezales y prueba de inyectores, si esa utilidad está disponible.
- No ejecuta limpiezas, reseteos de tinta ni trabajos automáticamente.
- No incluye software propietario dentro del gestor. Necesita internet.

Nuestro `.pkg` y nuestra aplicación no están firmados/notarizados por Apple.
Los paquetes Epson se verifican por separado. Si macOS bloquea el gestor, puedes
descargar directamente los originales desde la página oficial, sin desactivar Gatekeeper.
El gestor no reemplaza el driver: facilita instalar el driver real y actualizado de Epson.
La impresión, el escaneo y el mantenimiento Wi-Fi no se han probado en una L355 física.

### Historial experimental (no es la ruta recomendada actual)

> **Actualización v0.2.0-source-preview:** este repositorio investiga un port real,
> no ofrece todavía un driver L355 completo. La impresión sigue sin resolver.
> Véase [el informe de fuentes y limitaciones](docs/FEASIBILITY.md).

## Backend real de escáner (experimental)

Se añadió una receta para compilar **SANE epson2** desde un commit fijado, con destino
macOS Intel 14+. No es otro enlace al instalador Epson: compila código C del backend.
Todavía no se ha ejecutado la compilación ni verificado el escaneo L355 por Wi-Fi.

- `scripts/build-sane-macos.sh`: genera un `.pkg` solo en un entorno macOS Intel,
  comprueba arquitectura y dependencias y conserva el código fuente correspondiente.
- `tools/scan.py`: invoca `scanimage` con configuración privada, timeout y sin sobrescribir archivos.
- `sources.json`: revisiones exactas investigadas.
- `.github/workflows/macos.yml`: workflow activo de compilación macOS Intel, ejecutable manualmente desde GitHub Actions.

En un entorno macOS Intel con Xcode CLI Tools y las herramientas de compilación indicadas en el script:

```sh
bash scripts/build-sane-macos.sh
```

Tras instalar el paquete generado (si la compilación termina correctamente), con Python 3.9+ instalado:

```sh
# Consulta capacidades del backend; sí contacta al escáner indicado.
python3 tools/scan.py 192.168.1.50
# Intenta escanear a un archivo NUEVO; resultado Wi-Fi no garantizado.
python3 tools/scan.py 192.168.1.50 --output pagina.pnm --dpi 150
```

No hay binario macOS publicado. La prerelease de fuentes **no es un instalador funcional**.
La CLI no agrega un escáner a Captura de Imagen. No se instala un perfil L375 haciéndolo pasar por L355.

### ¿Actualiza los drivers viejos de Epson?

No. El `.pkg` previsto instala SANE en `/Library/EpsonL355Open/`, por separado.
No desinstala ni reemplaza los paquetes de Epson, no modifica colas de impresión y no
actualiza sus componentes de escáner/ICA. Instalar una versión futura de nuestro paquete
podría actualizar nuestros propios archivos, no los controladores oficiales.
No es todavía un reemplazo completo del software Epson.

Pruebas disponibles desde Windows: `python -m unittest discover -s tests -v`.
Usan un backend simulado, no una impresora real.

## Asistente original (v0.1.0)

Utilidad no oficial para preparar y diagnosticar una Epson **L355** por Wi-Fi en un Mac Intel. **No es un driver nuevo ni contiene software de Epson.** No confundir L355 con L3550.

## Estado y compatibilidad

- Base prevista: macOS Sonoma 14, Intel (x86_64).
- macOS posteriores: no verificados; no se garantiza compatibilidad.
- Impresión y escáner físicos: pendientes de prueba con una L355 real.
- La release contiene un asistente sin firma ni notarización, no un instalador de controladores.

## Uso

1. Descarga y descomprime el ZIP de Releases en el Mac.
2. Desde Terminal, ejecuta `bash l355.sh support`.
3. En la página **oficial de Epson**, selecciona tu versión exacta de macOS. Descarga el controlador de impresión y el software/controlador de escáner que Epson ofrezca para la L355. Si no aparecen para tu versión, no instales paquetes de otro modelo.
4. Instala los paquetes originales conservando sus firmas. No desactives Gatekeeper ni SIP.
5. Conecta el Mac y la impresora a la misma red local, sin aislamiento de clientes. Consulta la IP de la impresora en el router o en su hoja de estado de red.
6. Ejecuta `bash l355.sh diagnose 192.168.1.50`, sustituyendo la IP.
7. Ejecuta `bash l355.sh settings` y añade la impresora. Selecciona el controlador L355 instalado; no presupongas compatibilidad AirPrint.
8. Para escanear por red, utiliza la utilidad que proporcione Epson y registra la IP si no la detecta. Captura de Imagen solo funcionará si el paquete instalado ofrece soporte ICA compatible.

El diagnóstico comprueba conectividad TCP, no valida impresión ni escaneo. Un puerto cerrado no demuestra que el dispositivo sea incompatible. No crea colas, no modifica controladores y no envía trabajos.

## Privacidad y seguridad

No requiere sudo, no envía telemetría y no descarga ni ejecuta paquetes automáticamente. El diagnóstico solo conecta a la IPv4 indicada (puertos 515, 631, 9100 y 1865); no explora la red. No publiques informes que contengan tu IP local si prefieres mantenerla privada.

## Desarrollo y releases

La primera prerelease se empaquetó desde Windows. Desde el 29 de octubre de 2026 hay un workflow activo para intentar compilar SANE en macOS Intel y generar un paquete sin firma de Apple. El resultado debe comprobarse en GitHub Actions; una compilación exitosa no certifica compatibilidad con el hardware.

Fuente oficial: https://www.epson.eu/en_EU/support/sc/epson-l355/s/s1164

Epson es una marca de sus propietarios. Este proyecto no está afiliado a Epson.
