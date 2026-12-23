#!/bin/sh
# Prueba todas las tareas contra una Thor simulada. Uso: sh tests/probar.sh
# Con PowerShell instalado (pwsh) prueba también el puente.
R=$(cd "$(dirname "$0")/.." && pwd)
W=$(mktemp -d)
F="$W/consola"; B="$W/bin"
export FALSA="$F" SDCARD="$F/sdcard" STORAGE="$F/storage" TMPDIR="$W"
mkdir -p "$B" "$F"
cp "$R/tests/falso/orden" "$B/orden"; chmod +x "$B/orden"
for o in getprop settings pm appops locksettings dumpsys cmd am curl adb; do ln -s orden "$B/$o"; done
PATH="$B:$PATH"
fallos=0; total=0
comprueba() { total=$((total+1)); d=$1; shift; if "$@"; then echo "ok    $d"; else echo "FALLO $d"; fallos=$((fallos+1)); fi; }
tiene() { grep -qF -- "$2" "$1"; }
notiene() { ! grep -qF -- "$2" "$1"; }
tarea() { { echo "SIMULAR=${2:-0}"; cat "$R/lib/comun.sh" "$R"/tareas/"$1"_*.sh; } | sh -s > "$W/sal" 2>&1; }
foto() { (cd "$F" && find . -type f ! -name am -exec sha256sum {} + | sort -k2; cd "$F" && find . ! -name am | sort); }

E="$SDCARD/Android/data/dev.eden.eden_emulator/files/config"; D="$SDCARD/Android/data/org.dolphinemu.dolphinemu/files/Config"
SD="$STORAGE/AAAA-0001"
mkdir -p "$E" "$D" "$SD/ROMs/gc" "$SD/ROMs/con espacio" "$SD/ROMs/nds"
printf 'ro.product.model=AYN Thor\nro.build.version.security_patch=2024-01-01\nro.crypto.state=encrypted\nro.boot.verifiedbootstate=green\n' > "$F/props"
printf 'package:app.prueba\npackage:rip.moth.cocoonshell\n' > "$F/paquetes"
echo com.android.launcher3 > "$F/inicio"; echo vacio > "$F/actividad"
echo 120.0 > "$F/settings_system_peak_refresh_rate"; echo 1800000 > "$F/settings_system_screen_off_timeout"
echo 1 > "$F/settings_global_adb_enabled"
printf '[Renderer]\ngpu_accuracy\\default=true\ngpu_accuracy=1\ndyna_state\\default=true\ndyna_state=0\nvertex_input_dynamic_state\\default=true\nvertex_input_dynamic_state=false\notra=1\n' > "$E/config.ini"
printf '[Settings]\nShaderCompilationMode = 2\nInternalResolution = 3\n' > "$D/GFX.ini"
touch "$SD/ROMs/gc/systeminfo.txt" "$SD/ROMs/con espacio/systeminfo.txt" "$SD/ROMs/nds/juego.txt"
inicial=$(foto)

echo "# Solo lectura y simulación: no pueden cambiar nada"
tarea 01; comprueba "diagnóstico cuenta juegos" tiene "$W/sal" "nds: 1 archivos"
tarea 02
comprueba "auditoría: parche antiguo" tiene "$W/sal" "Parche de seguridad 2024-01-01: tiene"
comprueba "auditoría: sin bloqueo" tiene "$W/sal" "Sin bloqueo de pantalla"
comprueba "auditoría: acceso a todos los archivos" tiene "$W/sal" "- app.prueba"
comprueba "auditoría: app fuera de Play" tiene "$W/sal" "app.prueba  installer=null"
comprueba "auditoría: no marca la de Play" notiene "$W/sal" "app.tienda"
for t in 03 04 05 06 07 99; do tarea $t 1; done
comprueba "simular no cambia nada" [ "$(foto)" = "$inicial" ]

echo "# Aplicar"
tarea 03; comprueba "60 Hz" [ "$(settings get system peak_refresh_rate)" = 60.0 ]
tarea 04
comprueba "Eden: valor" tiene "$E/config.ini" "dyna_state=2"
comprueba "Eden: marca de defecto" tiene "$E/config.ini" 'gpu_accuracy\default=false'
comprueba "Eden: respeta lo demás" tiene "$E/config.ini" "otra=1"
comprueba "Dolphin: sin ubershaders" tiene "$D/GFX.ini" "ShaderCompilationMode = 0"
tarea 05
comprueba "aparta la vacía con espacios" [ -d "$SD/.sistemas_vacios/con espacio" ]
comprueba "no toca la que tiene juegos" [ -f "$SD/ROMs/nds/juego.txt" ]
tarea 06; comprueba "Cocoon de inicio" tiene "$F/inicio" cocoonshell
tarea 07; comprueba "GameNative: rechaza una huella distinta" tiene "$W/sal" "La huella no coincide"
comprueba "GameNative: borra la descarga mala" [ ! -e "$W/ayn-thor-toolkit.apk" ]
for t in 03 04 05 06; do tarea $t; done
comprueba "repetir no pisa los originales" tiene "$SDCARD/ayn-thor-toolkit/original/ajustes.txt" "peak_refresh_rate|120.0"

echo "# Deshacer"
tarea 99
rm -r "${SDCARD:?}/ayn-thor-toolkit"; rmdir "$SD/.sistemas_vacios"
foto > "$W/ahora"; echo "$inicial" | diff - "$W/ahora"
comprueba "vuelve exactamente al principio" [ "$(foto)" = "$inicial" ]

echo "# Protecciones"
echo 'Hist #0: EmulationActivity' > "$F/actividad"; tarea 04
comprueba "no edita con un juego abierto" tiene "$W/sal" "Hay un juego abierto"
echo vacio > "$F/actividad"
sed -i 's/AYN Thor/Otro Movil/' "$F/props"; tarea 03
comprueba "ignora otros dispositivos" tiene "$W/sal" "no es una AYN Thor"
sed -i 's/Otro Movil/AYN Thor/' "$F/props"

if command -v pwsh >/dev/null; then
  echo "# Puente"
  P="$W/repo"; mkdir "$P"; cp -R "$R/lib" "$R/tareas" "$R/propios" "$R/thor.ps1" "$R/SHA256SUMS" "$P/"
  puente() { r=$1; shift; echo "$r" | pwsh -NoProfile -File "$P/thor.ps1" -Adb "$B/adb" "$@" > "$W/sal" 2>&1; }
  puente '' -Tarea 1; comprueba "ejecuta y elige la Thor, no el Xiaomi" tiene "$W/sal" "AYN Thor"
  comprueba "guarda el registro" tiene "$P/local/registro.csv" "01_diagnostico"
  comprueba "no guarda el número de serie" [ -z "$(grep -rl SERIE1 "$P/local")" ]
  puente '' -Tarea 03 -Simular; comprueba "simulación por el puente" tiene "$W/sal" "[simulado] settings put"
  echo 'echo intruso' >> "$P/tareas/01_diagnostico.sh"; puente '' -Tarea 01
  comprueba "bloquea una tarea modificada" tiene "$W/sal" "no coincide con SHA256SUMS"
  comprueba "y no la ejecuta" notiene "$W/sal" "Terminado"
  echo 'echo hola desde la consola' > "$P/propios/mio.sh"
  puente n -Propio mio.sh; comprueba "propio: sin permiso no se ejecuta" notiene "$W/sal" "Terminado"
  puente s -Propio mio.sh; comprueba "propio: con permiso sí" tiene "$W/sal" "Terminado (código 0)"
  puente n -Propio mio.sh; comprueba "propio: recuerda el permiso" tiene "$W/sal" "Terminado (código 0)"
  echo 'echo cambiado' > "$P/propios/mio.sh"
  puente n -Propio mio.sh; comprueba "propio: si cambia, vuelve a preguntar" notiene "$W/sal" "Terminado"
  puente s -Propio ../lib/comun.sh; comprueba "propio: no sale de su carpeta" tiene "$W/sal" "solo el nombre"
  touch "$F/desconectada"; puente '' -Tarea 03; comprueba "avisa si no está conectada" tiene "$W/sal" "No veo la Thor"
else
  echo "(sin pwsh: no se prueba el puente)"
fi

rm -r "${W:?}"
echo; echo "$((total-fallos)) de $total correctas"
[ $fallos = 0 ]
