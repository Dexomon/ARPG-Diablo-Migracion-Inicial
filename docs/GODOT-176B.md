# GODOT-176B · Previsualización segura de formaciones mixtas

Base de B `6c37cce7145eb4252ef4305319179c9fb9fc5f11`. Ensayo en `616c5af62b8cb1fd9f5dddc46f3b634c47845ae6` con Godot 4.7.2 en Linux.
Copiar `scripts/world_v2/mixed_pack_revisit_placement/` y `tests/world_v2/mixed_pack_revisit_placement/` a la raíz Godot de una copia aislada del montaje. Añadir balance/ y loot/ de la distribución 92d04d59334175554eed7973d7ea54b43cc45c48.
Desde esa raíz, tras importar los recursos, ejecutar

    godot --headless --path . --script tests/world_v2/mixed_pack_revisit_placement/smoke.gd

Grupo real f0 semilla 42, 11 integrantes tras una baja, herido desplazado con estado conservado y resto pendiente en una revisita parcial de prueba. Identidad, vecinos, repetibilidad, exclusión del muerto, rechazo de puerta y borde, y tick de restauración de WorldV2Population comprobados. La revisita parcial se construyó en memoria con estado obtenido del actor, sin guardar.

[Contrato y consumo](../contracts/GODOT-176B.md). Pendiente de integración y validación acumulativa de A.
