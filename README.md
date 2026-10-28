# Epson L355 — asistente para macOS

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

La primera prerelease se empaqueta desde Windows y no ha sido ejecutada en macOS. El workflow de validación y publicación está preparado localmente, pero su subida está bloqueada por la falta del permiso OAuth `workflow`. No hay CI activa todavía. La build no tiene firma de Apple. Las futuras pruebas de CI tampoco certificarán compatibilidad con el hardware.

Fuente oficial: https://www.epson.eu/en_EU/support/sc/epson-l355/s/s1164

Epson es una marca de sus propietarios. Este proyecto no está afiliado a Epson.
