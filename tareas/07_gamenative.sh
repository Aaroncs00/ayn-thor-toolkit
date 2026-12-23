# Instala GameNative (Steam nativo) desde su web oficial, comprobando la huella del archivo.
VERSION=1.4.2
URL="https://downloads.gamenative.app/releases/$VERSION/gamenative-v$VERSION.apk"
SHA=f23baa74239ece5ff8cc728655ea7ef4167950f679986287b426f88da6d959c8
APP=app.gamenative
principal() {
  es_thor
  titulo GAMENATIVE
  if pm list packages | grep -qx "package:$APP"; then
    bien "Ya instalado: $(dumpsys package $APP | grep -m1 versionName | sed 's/.*=//'). Actualízalo desde la propia app u Obtainium."
    return 0
  fi
  info "Se descargan unos 575 MB de $URL"
  F=${TMPDIR:-/data/local/tmp}/ayn-thor-toolkit.apk
  if [ "$SIMULAR" = 1 ]; then echo "  [simulado] descargar, comprobar SHA-256 e instalar"; return 0; fi
  if ! curl -fsSL --retry 2 -o "$F" "$URL"; then rm -f "${F:?}"; parar "Falló la descarga. ¿Hay wifi?"; fi
  real=$(sha256sum "$F" | cut -d' ' -f1)
  if [ "$real" != "$SHA" ]; then rm -f "${F:?}"; parar "La huella no coincide ($real). No instalo."; fi
  bien "Huella SHA-256 correcta"
  r=$(pm install "$F" 2>&1); rm -f "${F:?}"
  case "$r" in *Success*) bien "GameNative $VERSION instalado. Sigue en docs/STEAM.md" ;; *) parar "$r" ;; esac
}
principal </dev/null
