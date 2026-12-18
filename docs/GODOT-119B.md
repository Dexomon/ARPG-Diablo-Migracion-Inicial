# GODOT-119B · Guardianes por bioma y espacio libre en la arena

Base de B `d3e232a78b32f542bbc5a54419b360f63934bc2d`. Ensayo en `965ccd1c28c3691225d1dbe4ab4fd968f1161ca0` con Godot 4.7.2 en Linux.
Copiar `scripts/world_v2/rift_guardian_pool/` y `tests/world_v2/rift_guardian_pool/` a la raíz Godot de una copia aislada del montaje. Usar el HEAD de B de esta entrega, con las dependencias acumuladas sobre la referencia. Usar la etapa verificada de 118B en `scripts/integration/world_v2_rift_pilot.gd`. La vista no concede permiso de aparición.
Desde esa raíz, tras importar los recursos, ejecutar

    godot --headless --path . --script tests/world_v2/rift_guardian_pool/smoke.gd

Cinco referencias y 100 arenas, con 20 semillas por acto. Se rechazaron identidad ajena, fase repetida y celda de guardián ocupada.

[Contrato y consumo](../contracts/GODOT-119B.md). Pendiente de integración y validación acumulativa de A.
