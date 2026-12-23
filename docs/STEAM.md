# Steam nativo en la Thor (GameNative)

Los juegos se descargan y se ejecutan en la consola, sin PC ni streaming. GameNative traduce el juego de Windows a Android, así que rinde menos que un PC y no todo funciona.

## 1. Instalar

`.\thor.ps1 -Tarea 07`, o descárgalo de [gamenative.app](https://gamenative.app). Evita copias de otras webs: la app entra en tu cuenta de Steam.

## 2. Preparar

1. **Entra con el QR:** app de Steam del móvil → Steam Guard → escanear. Así no escribes la contraseña en la consola.
2. **Mando en modo Xbox:** desliza desde el borde derecho y crea un perfil para GameNative ([fuente](https://www.joeysretrohandhelds.com/?p=8350)).
3. **Pantalla de arriba:** en Cocoon, mantén pulsado el icono de GameNative → **Top Screen**. Si no, el juego puede abrirse abajo y verse pequeño.
4. **Permiso "Acceso a todos los archivos":** no hizo falta para instalar ni abrir un juego en la memoria interna. Concédelo solo si quieres instalar en la microSD.

## 3. Ajustes por defecto recomendados

| Ajuste | Valor |
|---|---|
| Auto-apply known config | Activado |
| Proton | 11 |
| Emulador de 64 bits | FEXCore |
| Controlador gráfico | Turnip |
| Display Renderer | Gamescope |
| Resolución | 720p en juegos pesados, 1080p en 2D |

Fuente: [HeldGames](https://heldgames.com/guides/gamenative-setup-guide), diciembre de 2026.

**Si algo falla, cambia una sola cosa cada vez:** pantalla negra → otro *Display Renderer*, luego Proton 10. No arranca → Box64 en vez de FEXCore, luego otro controlador.

**No funcionan** los juegos con anticheat a nivel de kernel. Para los muy exigentes, mejor streaming desde un PC.

## 4. The Binding of Isaac: Rebirth

| Ajuste | Valor | Por qué |
|---|---|---|
| Resolución (engranaje → Editar contenedor) | **1920x1080** | A 720p, la pantalla completa salía recortada por los bordes. El juego dibuja a 480x270, que cabe exacto 4 veces en 1080p |
| Options → Fullscreen | **ON** | Por defecto sale en ventana |
| Contenido | Marca **Afterbirth+** | Venía sin marcar, y Repentance se apoya en ella |

**Salir bien:** desde el menú del juego, y espera unos segundos a que se suba la partida.

### Mods con Repentance+

Muchos mods antiguos no están adaptados y dan comportamientos raros. Caso real, revisado en diciembre de 2026:

| Mod antiguo | Situación | Alternativa |
|---|---|---|
| Coming Down! [Rework] y Watch out, laser! | Su autor ya no los actualiza | [Skill Issues](https://steamcommunity.com/sharedfiles/filedetails/?id=3714313854), con fallos conocidos en salas grandes |
| Guaranteed Start | Falla con versiones recientes | [Fixed Guaranteed Start [REP+]](https://steamcommunity.com/sharedfiles/filedetails/?id=3576373043) |
| [Treasure Room Start](https://steamcommunity.com/sharedfiles/filedetails/?id=2560433301) | Hay usuarios que informan de cierres al arrancar | Quitarlo |

En el menú **Mods**, el texto **negro** es activado y el **gris**, desactivado.
