# Pantalla y microSD

## 60 Hz · tarea 03

Casi todos los sistemas emulados van a 60 FPS o menos, así que 120 Hz solo gasta batería. Si juegas a algo que llegue a 120, deshazlo o cámbialo en Ajustes.

## Ajustes OLED (a mano, en los ajustes propios de la Thor)

- **OLED Ultra Black:** negros puros.
- **Pixel refresher:** es la animación que aparece cada pocos segundos. Se puede espaciar; 300 segundos resulta mucho menos molesto que 30. **Existe para proteger el panel** de marcas permanentes: no la quites del todo y baja el brillo en juegos con marcadores fijos.

## microSD: "no se desmontó correctamente"

La consola puede dar la tarjeta por buena sin quitar ese aviso. La solución fue comprobarla en Windows:

1. Apaga la Thor y pon la tarjeta en el PC.
2. Abre `herramientas\revisar_microsd.bat`. Busca una tarjeta exFAT llamada `THOR`; si la tuya se llama de otra forma: `revisar_microsd.bat NOMBRE`.
3. Si pide desmontar el volumen, responde **S**.
4. **Expulsa** la tarjeta desde Windows antes de sacarla.

Para evitarlo, no la saques con la consola encendida ni fuerces el apagado.
