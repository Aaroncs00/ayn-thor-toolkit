# Pone Cocoon como pantalla de inicio.
APP=rip.moth.cocoonshell
inicio() { cmd package resolve-activity --brief -a android.intent.action.MAIN -c android.intent.category.HOME | tail -n 1 | cut -d/ -f1; }
principal() {
  es_thor
  titulo "PANTALLA DE INICIO"
  pm list packages | grep -qx "package:$APP" || parar "Cocoon no está instalado"
  antes=$(inicio)
  if [ "$antes" = "$APP" ]; then bien "Cocoon ya es la pantalla de inicio"; return 0; fi
  anotar inicio.txt HOME "$antes"
  hacer cmd role add-role-holder android.app.role.HOME "$APP"
  info "$antes -> $APP"
}
principal </dev/null
