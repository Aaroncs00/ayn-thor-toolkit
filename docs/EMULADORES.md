# Emuladores en la Thor

## Eden (Switch) · tarea 04

| Ajuste | Valor | Para qué |
|---|---|---|
| `gpu_accuracy` | `0` | Menos precisión gráfica a cambio de velocidad |
| `dyna_state` | `2` | Menos trabajo al crear *shaders*, menos tirones |
| `vertex_input_dynamic_state` | `true` | Igual que el anterior |

Si un juego muestra fallos gráficos, sube `gpu_accuracy` solo para ese juego.

## Dolphin (GameCube y Wii) · tarea 04

**No uses ubershaders con OpenGL.** Los recomiendan para evitar tirones, y en una prueba corta parecían ir bien. Pero en la Adreno 740 aparecía el aviso *Failed to link shaders* y se generaban **54 errores en un solo arranque**. Al volver a `ShaderCompilationMode = 0` desaparecieron. La tarea 04 lo corrige si lo tienes activado.

- **Resolución interna 3x:** en un juego de Wii se mantuvo a unos 60 FPS sin perder fotogramas durante 20 segundos.
- **¿Falta una consola?** Dolphin necesita que añadas **cada carpeta** por separado (GameCube y Wii).

## ¿Quitar el límite de FPS?

No. En muchos juegos emulados la velocidad va ligada a los FPS: sin límite no van más fluidos, van **acelerados**. Además gastan más batería.

## Dónde está el menú de trucos

Este repo no incluye trucos, solo dónde se activan los tuyos.

| Emulador | Dónde |
|---|---|
| Dolphin | Mantén pulsado el juego → **Edit Cheats** |
| Azahar | Mantén pulsado el juego → **Trucos** |
| Eden | Mantén pulsado el juego → **Complementos** |
| melonDS | Con el juego abierto: menú → **Trucos** |
| PPSSPP | Con el juego abierto: pausa → **Trucos** |

- En Dolphin sal con **atrás**: si cierras la app de golpe, no se guardan.
- Actívalos de uno en uno. Un código de otra región puede colgar el juego.
- Muchos cambios se quedan en la partida aunque luego apagues el truco.
