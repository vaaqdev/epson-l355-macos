# Investigación verificada — 2026-10-27

## No confundir disponibilidad de código con un driver completo

El paquete específico de la L355 es **epson-inkjet-printer-201207w**.
El [README publicado por Endless](https://github.com/endlessm/epson-inkjet-printer/blob/master/201207w/README)
enumera expresamente la L355, pero declara que enlaza dos bibliotecas bajo la licencia propietaria de Epson:

- `libEpson_201207w.so.1.0.0`
- `libEpson_201207w.MT.so.1.0.0`

El wrapper LGPL no contiene el código fuente de esas bibliotecas.
Un ELF Linux x86_64 no es un Mach-O macOS x86_64: compartir CPU no resuelve el ABI ni las dependencias.
Modificar un PPD o un RPM no convierte estos binarios en drivers macOS.

Otro repositorio específico encontrado:
https://github.com/Leydansantino/epson-fixed-drivers
Contiene arreglos de empaquetado Linux para esa familia; no demuestra un port macOS ni elimina las bibliotecas propietarias.

## ESC/P-R

Se inspeccionó el árbol completo del commit indicado en `sources.json`.
`configure.ac` declara la versión 1.8.9. No existe un PPD L355.
Existe `ppd/Epson-L375_Series-epson-escpr-en.ppd`, pero **no se renombra ni se instala como L355**.
Hay un [informe comunitario de impresión L355 usando L375](https://wiki.gentoo.org/wiki/User:Jens3/Epson_L355),
insuficiente para certificar colores, márgenes, resolución o funcionamiento en macOS.

## Escáner

En el commit fijado de SANE:

- `backend/epson2_usb.c` contiene el ID `0x08a8` de L355/L358.
- `doc/descriptions/epson2.desc` lista L355 con soporte USB completo.
- Esa misma entrada advierte que la interfaz de red está soportada mediante `iscan-network-nt`, no libre.
- `backend/epson2_net.c` contiene un transporte de red abierto, pero su existencia **no prueba** que hable correctamente con la L355 por Wi-Fi.

Se proporciona una receta para compilar el backend real `epson2` en macOS Intel,
y una herramienta que lo invoca en una configuración privada y sin sobrescribir la configuración global.
No implementa un plugin ICA ni garantiza integración con Captura de Imagen.

## Estado comprobable

| Elemento | Estado |
|---|---|
| Fuentes de upstream y modelo | Inspeccionados desde Windows |
| Herramienta de escaneo y validación de argumentos | Probada con backend simulado; no hardware |
| Receta de compilación Intel Sonoma | Escrita, no ejecutada |
| Binarios Mach-O / paquete macOS | No generados |
| Impresión real L355 | No resuelta |
| Escaneo Wi-Fi L355 | No verificado |
| CI macOS | Activada el 2026-10-29; resultado en GitHub Actions |

No se llama “driver terminado” a esta entrega. Sin un entorno de compilación macOS accesible
no se puede afirmar que el port compila; sin hardware tampoco se certifica impresión/escaneo.
La solución completa requiere un renderizador libre compatible demostrado o implementar el protocolo
específico y validar su salida. No se redistribuyen binarios propietarios ni se eluden firmas de Apple.
