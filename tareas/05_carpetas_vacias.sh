# Aparta (no borra) las carpetas de sistemas sin juegos, para que el lanzador salga limpio.
principal() {
  es_thor
  SD=$(microsd); [ -n "$SD" ] && [ -d "$SD/ROMs" ] || parar "No encuentro la carpeta ROMs en la microSD"
  V="$SD/.sistemas_vacios"; n=0
  titulo "CARPETAS VACIAS"
  hacer mkdir -p "$V"
  for d in "$SD"/ROMs/*/; do
    d=${d%/}; b=${d##*/}
    [ -d "$d" ] || continue
    [ -z "$(find "$d" -type f ! -name systeminfo.txt | head -n 1)" ] || continue
    if [ -e "$V/$b" ]; then aviso "$b ya estaba apartada: la dejo"; continue; fi
    hacer mv "$d" "$V/$b" && n=$((n+1))
  done
  info "Apartadas: $n. Para recuperar una, muévela de .sistemas_vacios a ROMs."
}
principal </dev/null
