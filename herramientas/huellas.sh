#!/bin/sh
# Regenera SHA256SUMS. Ejecútalo SOLO después de revisar tus cambios.
cd "$(dirname "$0")/.." && sha256sum lib/*.sh tareas/*.sh > SHA256SUMS && cat SHA256SUMS
