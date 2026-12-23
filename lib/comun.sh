# shellcheck shell=sh
# Funciones comunes. El puente pega este archivo delante de cada tarea.
SIMULAR=${SIMULAR:-0}
SDCARD=${SDCARD:-/sdcard}
STORAGE=${STORAGE:-/storage}
DATOS="$SDCARD/Android/data"
ORIGINAL="$SDCARD/ayn-thor-toolkit/original"

titulo() { echo; echo "== $*"; }
bien()   { echo "  [OK]    $*"; }
aviso()  { echo "  [AVISO] $*"; }
info()   { echo "  $*"; }
parar()  { echo "  [ALTO]  $*"; exit 1; }

# Ejecuta la orden, o solo la enseña si estamos en simulación.
hacer() { if [ "$SIMULAR" = 1 ]; then echo "  [simulado] $*"; else "$@"; fi; }

es_thor() {
  case "$(getprop ro.product.model)" in "AYN Thor"*) ;; *) parar "Esto no es una AYN Thor. No hago nada." ;; esac
}

microsd() { find "$STORAGE" -maxdepth 1 -name '????-????' 2>/dev/null | head -n 1; }

# Editar la configuración de un emulador con un juego en marcha puede perder la partida.
sin_juego_abierto() {
  if dumpsys activity activities | grep -q 'Hist.*EmulationActivity'; then
    parar "Hay un juego abierto. Guarda, ciérralo y repite."
  fi
}

# anotar ARCHIVO CLAVE TEXTO: guarda el valor original solo la primera vez.
anotar() {
  [ "$SIMULAR" = 1 ] && return 0
  mkdir -p "$ORIGINAL"
  grep -q "^$2|" "$ORIGINAL/$1" 2>/dev/null || echo "$2|$3" >> "$ORIGINAL/$1"
}

# ajuste ESPACIO CLAVE VALOR: cambia un ajuste de Android y recuerda el anterior.
ajuste() {
  antes=$(settings get "$1" "$2")
  if [ "$antes" = "$3" ]; then bien "$2 ya estaba en $3"; return 0; fi
  anotar ajustes.txt "$1 $2" "$antes"
  hacer settings put "$1" "$2" "$3"
  info "$2: $antes -> $3"
}

# escribir ARCHIVO: sustituye el contenido sin cambiar dueño ni permisos. Nunca lo deja vacío.
escribir() {
  nuevo=$(cat)
  [ -n "$nuevo" ] || parar "Resultado vacío: no toco $1"
  printf '%s\n' "$nuevo" > "$1"
}

leer_ini() { sed -n "s/^$2=//p" "$1" | head -n 1; }
