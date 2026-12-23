# Informe de la consola. SOLO LECTURA.
principal() {
  es_thor
  titulo SISTEMA
  for p in ro.product.model ro.soc.model ro.build.version.release ro.build.version.security_patch ro.build.display.id; do
    info "$p = $(getprop $p)"
  done
  info "$(grep MemTotal /proc/meminfo)"
  titulo BATERIA
  dumpsys battery | grep -E '^ +(level|temperature|health):'
  titulo ALMACENAMIENTO
  SD=$(microsd)
  df -h "$SDCARD" ${SD:+"$SD"}
  titulo PANTALLA
  for k in peak_refresh_rate min_refresh_rate screen_off_timeout; do info "$k = $(settings get system $k)"; done
  titulo APPS
  pm list packages -3 | sed 's/package://' | sort | while read -r p; do
    info "$p $(dumpsys package "$p" | grep -m1 versionName | sed 's/.*=//')"
  done
  [ -n "$SD" ] || { aviso "No hay microSD"; return 0; }
  titulo "CARPETAS DE JUEGOS"
  for d in "$SD"/ROMs/*/; do
    [ -d "$d" ] || continue
    n=$(find "$d" -type f ! -name systeminfo.txt ! -name '*.sav' | wc -l)
    [ "$n" -gt 0 ] && info "$(basename "$d"): $n archivos"
  done
  return 0
}
principal </dev/null
