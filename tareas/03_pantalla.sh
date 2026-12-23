# Pantalla: 60 Hz y apagado a los 5 minutos.
# Casi todos los sistemas emulados van a 60 FPS o menos, así que 120 Hz solo gasta batería.
principal() {
  es_thor
  titulo PANTALLA
  ajuste system min_refresh_rate 60.0
  ajuste system peak_refresh_rate 60.0
  ajuste system screen_off_timeout 300000
}
principal </dev/null
