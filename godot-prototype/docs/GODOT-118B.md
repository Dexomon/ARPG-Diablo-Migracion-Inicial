# GODOT-118B · Etapas de fisura sobre las quince geometrías de mazmorra

Base de B `fba9152ea878699b2fdb5b06e31ba1b6ab150c55`. Ensayo en `965ccd1c28c3691225d1dbe4ab4fd968f1161ca0` con Godot 4.7.2 en Linux.
Copiar `scripts/world_v2/rift_stage_candidates/` y `tests/world_v2/rift_stage_candidates/` a la raíz Godot de una copia aislada del montaje. Usar el HEAD de B de esta entrega, con las dependencias acumuladas sobre la referencia. A asigna índices únicos y verifica su contador y `guardianReady` antes de registrar. Conservar reloj, estado y condiciones de salida del piloto.
Desde esa raíz, tras importar los recursos, ejecutar

    godot --headless --path . --script tests/world_v2/rift_stage_candidates/smoke.gd

Quince variantes con un RiftRun de prueba por variante y etapas sucesivas hasta habilitar el guardián. Se rechazaron el registro prematuro y los límites de 64 vivos o 511 registrados. Las 15 permitieron registrar y derrotar al guardián.

[Contrato y consumo](../contracts/GODOT-118B.md). Pendiente de integración y validación acumulativa de A.
