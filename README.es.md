# AYN Thor Toolkit 🎮🔒

![Sin root](https://img.shields.io/badge/root-sin%20root-success) ![Android](https://img.shields.io/badge/Android-13-3DDC84) ![PowerShell](https://img.shields.io/badge/PowerShell-5.1%2B-5391FE) ![License: MIT](https://img.shields.io/badge/license-MIT-blue)

**🌐 Idioma:** [English](README.md) · **Español**

Configura una **AYN Thor** desde Windows por USB: auditoría de seguridad, pantalla, emuladores y **Steam nativo**. Sin root, y con todo reversible.

- 🔒 **Puente seguro:** solo ejecuta scripts cuya huella coincide, solo en tu consola, y deja registro de todo.
- 👀 **Simulación:** mira lo que haría antes de tocar nada.
- ↩️ **Deshacer:** guarda cada valor original y lo restaura con una opción.
- 📚 **Guías** con ajustes explicados, incluidos los que salieron mal.

## 🚀 Empezar

1. Instala ADB: `winget install Google.PlatformTools`
2. En la Thor: Ajustes → información del dispositivo → toca 7 veces **Número de compilación** → Opciones para desarrolladores → **Depuración USB**.
3. Conecta un cable de **datos** y acepta el aviso en la consola.
4. Descarga este repo y abre **`thor.bat`**.

```powershell
.\thor.ps1                      # menú
.\thor.ps1 -Tarea 02            # auditoría de seguridad
.\thor.ps1 -Tarea 04 -Simular   # enseña los cambios sin hacerlos
```

## 🛠 Tareas

| Nº | Qué hace | ¿Cambia algo? |
|---|---|---|
| `01` | Diagnóstico: sistema, batería, espacio, apps y juegos | No |
| `02` | **Auditoría de seguridad:** parche, cifrado, depuración, bloqueo, permisos delicados, apps de fuera de Play | No |
| `03` | Pantalla a 60 Hz y apagado a los 5 minutos | Sí |
| `04` | Eden y Dolphin: [ajustes explicados](docs/EMULADORES.md) | Sí |
| `05` | Aparta las carpetas de sistemas vacías (no borra) | Sí |
| `06` | Cocoon como pantalla de inicio | Sí |
| `07` | Instala GameNative y comprueba su huella: [guía de Steam](docs/STEAM.md) | Sí |
| `99` | Deshace todo lo anterior, salvo GameNative | Sí |

**Tus propios scripts:** ponlos en `propios/` y usa `.\thor.ps1 -Propio mio.sh`. Te los enseña y pide permiso la primera vez, y otra vez si cambian.

## 📚 Guías

| Guía | Contenido |
|---|---|
| [STEAM.md](docs/STEAM.md) | GameNative, mando, pantalla de arriba, e Isaac con mods |
| [EMULADORES.md](docs/EMULADORES.md) | Eden, Dolphin, FPS y dónde están los menús de trucos |
| [PANTALLA.md](docs/PANTALLA.md) | OLED, limpieza de píxeles y microSD |
| [SECURITY.md](SECURITY.md) | Qué protege el puente y qué no |

## 🧪 Pruebas

`sh tests/probar.sh` ejecuta todas las tareas y el puente contra una Thor simulada. Comprueba, entre otras cosas, que simular no cambia nada y que deshacer lo deja todo exactamente como estaba.

**Estado:** los ajustes salen de configurar una Thor real (Snapdragon 8 Gen 2, Android 13, firmware 1.0.0.377). El kit se comprueba con 33 pruebas automáticas sobre una Thor simulada. Empieza por `01` y usa `-Simular` antes de cada cambio.

## ⚠️ Avisos

- Proyecto personal, sin relación con AYN, Valve, GameNative ni los emuladores.
- **No incluye juegos, BIOS, claves ni trucos**, ni ayuda a conseguirlos. Usa copias de tus propios juegos.
- Apaga la depuración USB cuando termines.

Licencia [MIT](LICENSE) · [Cambios](CHANGELOG.md)
