# Eden (Switch) y Dolphin (GameCube/Wii). Explicación en docs/EMULADORES.md
eden() {
  F="$DATOS/dev.eden.eden_emulator/files/config/config.ini"
  titulo EDEN
  [ -f "$F" ] || { info "No instalado o nunca abierto"; return 0; }
  hacer am force-stop dev.eden.eden_emulator
  while read -r clave valor; do
    antes=$(leer_ini "$F" "$clave")
    [ -n "$antes" ] || { aviso "$clave no existe en esta versión: la salto"; continue; }
    if [ "$antes" = "$valor" ]; then bien "$clave ya estaba en $valor"; continue; fi
    anotar eden.txt "$clave" "$(leer_ini "$F" "$clave\\\\default")|$antes"
    info "$clave: $antes -> $valor"
    [ "$SIMULAR" = 1 ] && continue
    sed -e "s/^$clave\\\\default=.*/$clave\\\\default=false/" -e "s/^$clave=.*/$clave=$valor/" "$F" | escribir "$F"
  done <<X
gpu_accuracy 0
dyna_state 2
vertex_input_dynamic_state true
X
}
dolphin() {
  F="$DATOS/org.dolphinemu.dolphinemu/files/Config/GFX.ini"
  titulo DOLPHIN
  [ -f "$F" ] || { info "No instalado o nunca abierto"; return 0; }
  modo=$(sed -n 's/^ShaderCompilationMode *= *//p' "$F")
  case "$modo" in
    1|2)
      aviso "Ubershaders activados (modo $modo): en la Adreno 740 con OpenGL dan errores"
      hacer am force-stop org.dolphinemu.dolphinemu
      anotar dolphin.txt ShaderCompilationMode "$modo"
      [ "$SIMULAR" = 1 ] || sed 's/^ShaderCompilationMode *=.*/ShaderCompilationMode = 0/' "$F" | escribir "$F"
      info "ShaderCompilationMode: $modo -> 0" ;;
    *) bien "Sin ubershaders" ;;
  esac
}
principal() { es_thor; sin_juego_abierto; eden; dolphin; }
principal </dev/null
