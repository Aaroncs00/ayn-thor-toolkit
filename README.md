# AYN Thor Toolkit 🎮🔒

![No root](https://img.shields.io/badge/root-not%20needed-success) ![Android](https://img.shields.io/badge/Android-13-3DDC84) ![PowerShell](https://img.shields.io/badge/PowerShell-5.1%2B-5391FE) ![License: MIT](https://img.shields.io/badge/license-MIT-blue)

**🌐 Language:** **English** · [Español](README.es.md)

Set up an **AYN Thor** from Windows over USB: security audit, display, emulators and **native Steam**. No root, fully reversible.

- 🔒 **Safe bridge:** only runs scripts whose hash matches, only on your console, and logs everything.
- 👀 **Dry run:** see what it would do before anything changes.
- ↩️ **Undo:** stores every original value and restores it with one option.
- 📚 **Guides** that explain each setting, including the ones that went wrong.

*(Menus and guides are in Spanish; this README summarises them.)*

## 🚀 Quick start

1. Install ADB: `winget install Google.PlatformTools`
2. On the Thor: Settings → device information → tap **Build number** 7 times → Developer options → **USB debugging**.
3. Connect a **data** cable and accept the prompt on the console.
4. Download this repo and open **`thor.bat`**.

```powershell
.\thor.ps1                      # menu
.\thor.ps1 -Tarea 02            # security audit
.\thor.ps1 -Tarea 04 -Simular   # show the changes without making them
```

## 🛠 Tasks

| No. | What it does | Changes anything? |
|---|---|---|
| `01` | Diagnostics: system, battery, storage, apps and games | No |
| `02` | **Security audit:** patch level, encryption, debugging, screen lock, sensitive permissions, sideloaded apps | No |
| `03` | 60 Hz display, screen off after 5 minutes | Yes |
| `04` | Eden and Dolphin: [settings explained](docs/EMULADORES.md) | Yes |
| `05` | Moves empty system folders aside (never deletes) | Yes |
| `06` | Cocoon as home screen | Yes |
| `07` | Installs GameNative after checking its hash: [Steam guide](docs/STEAM.md) | Yes |
| `99` | Undoes everything above except GameNative | Yes |

**Your own scripts:** put them in `propios/` and run `.\thor.ps1 -Propio mine.sh`. It shows you the script and asks for approval the first time, and again if it changes.

## 🔐 Security model

The first version of this bridge ran any script dropped into a folder. That is remote code execution for anything able to write there, so it was redesigned: SHA-256 allowlist, device pinning, explicit approval for custom scripts, and an audit log. [SECURITY.md](SECURITY.md) covers the design and, just as important, **what it does not protect against**.

## 🧪 Tests

`sh tests/probar.sh` runs every task and the bridge against a simulated Thor. Among other things, it checks that a dry run changes nothing and that undo restores the exact initial state.

**Status:** the settings come from configuring a real Thor (Snapdragon 8 Gen 2, Android 13, firmware 1.0.0.377). This packaged version has been tested in the simulation, not yet on the console. Start with `01` and use `-Simular`.

## ⚠️ Notes

- Personal project, not affiliated with AYN, Valve, GameNative or any emulator.
- **Contains no games, BIOS files, keys or cheats**, and no help obtaining them. Use copies of games you own.
- Turn USB debugging off when you finish.

[MIT](LICENSE) licence · [Changelog](CHANGELOG.md)
