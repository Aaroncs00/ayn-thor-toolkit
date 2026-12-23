# Devuelve todo lo que cambió el kit a su valor original.
principal() {
  es_thor
  sin_juego_abierto
  titulo DESHACER
  if [ -f "$ORIGINAL/ajustes.txt" ]; then
    while IFS='|' read -r clave valor; do
      # shellcheck disable=SC2086 # "espacio clave" son dos argumentos
      if [ "$valor" = null ]; then hacer settings delete $clave; else hacer settings put $clave "$valor"; fi
      info "$clave -> $valor"
    done < "$ORIGINAL/ajustes.txt"
  fi
  F="$DATOS/dev.eden.eden_emulator/files/config/config.ini"
  if [ -f "$ORIGINAL/eden.txt" ] && [ -f "$F" ]; then
    hacer am force-stop dev.eden.eden_emulator
    while IFS='|' read -r clave defecto valor; do
      info "Eden $clave -> $valor"
      [ "$SIMULAR" = 1 ] && continue
      sed -e "s/^$clave\\\\default=.*/$clave\\\\default=$defecto/" -e "s/^$clave=.*/$clave=$valor/" "$F" | escribir "$F"
    done < "$ORIGINAL/eden.txt"
  fi
  F="$DATOS/org.dolphinemu.dolphinemu/files/Config/GFX.ini"
  if [ -f "$ORIGINAL/dolphin.txt" ] && [ -f "$F" ]; then
    modo=$(cut -d'|' -f2 "$ORIGINAL/dolphin.txt")
    hacer am force-stop org.dolphinemu.dolphinemu
    [ "$SIMULAR" = 1 ] || sed "s/^ShaderCompilationMode *=.*/ShaderCompilationMode = $modo/" "$F" | escribir "$F"
    info "Dolphin ShaderCompilationMode -> $modo"
  fi
  SD=$(microsd)
  if [ -n "$SD" ] && [ -d "$SD/.sistemas_vacios" ]; then
    for d in "$SD"/.sistemas_vacios/*/; do
      d=${d%/}; b=${d##*/}
      [ -d "$d" ] || continue
      if [ -e "$SD/ROMs/$b" ]; then aviso "$b ya existe en ROMs: la dejo apartada"; else hacer mv "$d" "$SD/ROMs/$b"; fi
    done
    info "Carpetas devueltas a ROMs"
  fi
  if [ -f "$ORIGINAL/inicio.txt" ]; then
    casa=$(cut -d'|' -f2 "$ORIGINAL/inicio.txt")
    hacer cmd role add-role-holder android.app.role.HOME "$casa"; info "Pantalla de inicio -> $casa"
  fi
  # Lo guardado ya se ha usado: se archiva para que la próxima vez se anoten valores nuevos.
  if [ "$SIMULAR" != 1 ] && [ -d "$ORIGINAL" ]; then mv "$ORIGINAL" "$ORIGINAL-$(date +%Y%m%d%H%M%S)"; fi
  bien "Hecho. GameNative no se desinstala: hazlo tú si quieres (se lleva las partidas sin nube)."
}
principal </dev/null
