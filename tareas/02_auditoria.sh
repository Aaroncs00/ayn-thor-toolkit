# Auditoría de seguridad. SOLO LECTURA: avisa, no cambia nada.
permiso() { # permiso OPERACION DESCRIPCION
  echo "  $2:"
  n=0
  for p in $APPS; do
    if appops get "$p" "$1" | grep -q allow; then echo "    - $p"; n=$((n+1)); fi
  done
  [ $n = 0 ] && echo "    (ninguna)"
  return 0
}
principal() {
  es_thor
  APPS=$(pm list packages -3 | sed 's/package://' | sort)

  titulo SISTEMA
  parche=$(getprop ro.build.version.security_patch)
  mes=$(echo "$parche" | cut -d- -f2)
  hoy=$(date +%m)
  meses=$(( ($(date +%Y) - ${parche%%-*}) * 12 + ${hoy#0} - ${mes#0} ))
  if [ $meses -gt 6 ]; then aviso "Parche de seguridad $parche: tiene $meses meses. Evita usar la consola para banca o tu correo principal."
  else bien "Parche de seguridad $parche"; fi
  if [ "$(getprop ro.crypto.state)" = encrypted ]; then bien "Almacenamiento cifrado"; else aviso "Almacenamiento sin cifrar"; fi
  case "$(getprop ro.boot.verifiedbootstate)" in
    green) bien "Arranque verificado" ;;
    '') info "Arranque verificado: la consola no lo indica" ;;
    *) aviso "Arranque verificado: $(getprop ro.boot.verifiedbootstate)" ;;
  esac
  [ "$(getprop ro.debuggable)" = 1 ] && aviso "Sistema en modo depurable"

  titulo ACCESO
  [ "$(settings get global adb_enabled)" = 1 ] && aviso "Depuración USB activada: apágala cuando termines de usar este kit"
  [ "$(settings get global adb_wifi_enabled)" = 1 ] && aviso "Depuración por wifi activada: apágala si no la usas"
  if [ "$(locksettings get-disabled)" = true ]; then aviso "Sin bloqueo de pantalla: quien coja la consola entra en tus cuentas"
  else info "Bloqueo de pantalla: no está desactivado (comprueba que tenga PIN)"; fi
  acc=$(settings get secure enabled_accessibility_services)
  case "$acc" in ''|null) bien "Ningún servicio de accesibilidad activo" ;; *) aviso "Accesibilidad (puede leer la pantalla): $acc" ;; esac

  titulo "PERMISOS DELICADOS (apps que has instalado)"
  permiso MANAGE_EXTERNAL_STORAGE "Acceso a TODOS los archivos"
  permiso REQUEST_INSTALL_PACKAGES "Pueden instalar otras apps"
  permiso SYSTEM_ALERT_WINDOW "Pueden dibujar encima de otras apps"

  titulo "APPS INSTALADAS FUERA DE GOOGLE PLAY"
  pm list packages -3 -i | grep -v 'installer=com.android.vending' | sed 's/package:/  /'
  info "Es normal en emuladores. Comprueba que cada una salió de su web o repositorio oficial."
}
principal </dev/null
