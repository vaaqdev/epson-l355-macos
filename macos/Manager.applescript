on run
  set actionList to {"Instalar / actualizar impresión Epson 13.45", "Instalar escáner Epson ICA 5.8.23", "Abrir utilidad de mantenimiento Epson", "Ver soporte oficial", "Configurar impresora Wi-Fi"}
  set selectedAction to choose from list actionList with title "Epson L355 — Sequoia" with prompt "Gestor no oficial. Usa paquetes originales Epson; no es un driver nuevo. Compatibilidad física sin probar." default items {item 1 of actionList}
  if selectedAction is false then return
  set selectedAction to item 1 of selectedAction
  if selectedAction is item 4 of actionList then
    open location "https://www.epson.eu/en_EU/support/sc/epson-l355/s/s1164?selected-os=macOS%2015%20%28Sequoia%29"
    return
  end if
  if selectedAction is item 3 of actionList then
    display dialog "Se abrirá Epson Printer Utility 4. Selecciona la L355 antes de ejecutar una limpieza de cabezales o prueba de inyectores. La limpieza consume tinta: no la repitas innecesariamente. Este gestor no envía comandos de limpieza automáticamente." buttons {"Continuar"} default button "Continuar" with title "Mantenimiento Epson"
    set actionName to "maintenance"
  else if selectedAction is item 5 of actionList then
    display dialog "Conecta el Mac y la impresora a la misma red. Añade la L355 en Impresoras y escáneres y selecciona el controlador EPSON L355 Series instalado, no un modelo diferente. El gestor no cambia colas existentes." buttons {"Continuar"} default button "Continuar" with title "Conexión Wi-Fi"
    set actionName to "settings"
  else
    display dialog "Se descargará el paquete original desde Epson y se comprobarán su hash y firma. El instalador de Apple solicitará tu consentimiento y, si hace falta, credenciales. No borres los drivers anteriores manualmente. Una descarga correcta no demuestra que la instalación haya terminado." buttons {"Cancelar", "Continuar"} default button "Continuar" cancel button "Cancelar" with title "Instalación oficial"
    if selectedAction is item 1 of actionList then
      set actionName to "print"
    else
      set actionName to "scanner"
    end if
  end if
  set resourcePath to POSIX path of (path to resource "vendor-install.sh")
  try
    do shell script "/bin/bash " & quoted form of resourcePath & " " & quoted form of actionName
  on error errorMessage number errorNumber
    display dialog errorMessage buttons {"Cerrar"} default button "Cerrar" with title "No se pudo completar la operación" with icon caution
  end try
end run
