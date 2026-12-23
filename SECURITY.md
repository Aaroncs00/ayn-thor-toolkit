# Seguridad

## El problema de partida

La primera versión del puente vigilaba una carpeta y ejecutaba en la consola **cualquier** `.sh` que apareciera. Cómodo, pero cualquier programa capaz de escribir ahí podía ejecutar código en la Thor. Esta versión lo corrige.

## Qué hace ahora

| Riesgo | Medida |
|---|---|
| Un script modificado o dañado | Cada tarea se compara con `SHA256SUMS`. Si no coincide, no se ejecuta |
| Que cambie entre comprobar y ejecutar | Se lee una vez: se ejecuta el mismo texto que se comprobó |
| Un script ajeno en la carpeta | Los propios se muestran y piden permiso; se recuerda su huella, no su nombre |
| Ejecutarlo en otro móvil conectado | Solo acepta el modelo `AYN Thor` y recuerda tu consola |
| Un instalador manipulado | GameNative se descarga por HTTPS y se compara con una huella fija |
| Un cambio que no te convence | Simulación previa y opción de deshacer |
| No saber qué pasó | `local/registro.csv`: fecha, tarea, huella, modo y resultado |

## Qué NO protege

- **Un PC ya comprometido.** Quien pueda modificar los scripts puede modificar también `SHA256SUMS`. La lista detecta errores y archivos sueltos, no a un atacante con control de tu carpeta.
- **La huella de GameNative** se tomó de la primera descarga de su web oficial. Garantiza que recibes el mismo archivo que yo probé, no que alguien lo haya auditado.
- **La depuración USB** da mucho control sobre la consola a cualquier PC autorizado. Apágala al terminar y revoca las autorizaciones si dejas de usar un PC.
- **El sistema de la consola:** el firmware 1.0.0.377 lleva el parche de seguridad de enero de 2024. Este kit no puede actualizarlo.

## Datos personales

Informes, registro y huella de tu consola se quedan en `local/`, que Git ignora. Los informes incluyen la lista de tus apps: revísalos antes de compartirlos.

## Avisar de un fallo

Usa **Security → Report a vulnerability** en GitHub, no una incidencia pública.
