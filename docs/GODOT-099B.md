# GODOT-099B · Recorridos de encuentros errantes y tesoros

Base de B `019c3655291a53c0287aad89d4f02785676d4607`. Ensayo en `4a8202efd5b3eb2b876369cba10d4c4f274a9db8` con Godot 4.7.2 en Linux.
Copiar `scripts/world_v2/wandering_encounter_fixtures/` y `tests/world_v2/wandering_encounter_fixtures/` a la raíz Godot de una copia aislada del montaje. Usar el HEAD de esta entrega sobre la base indicada.
Desde esa raíz, tras importar los recursos, ejecutar

    godot --headless --path . --script tests/world_v2/wandering_encounter_fixtures/smoke.gd

Cinco actos con semillas 0 y 42 en sus regiones de campo, dificultad 0. 36 recorridos de ida y vuelta entre campeón, cofre custodiado, tesoro y mercader errante. Rechazo de solicitudes duplicadas. Ensayo con IDs de fixture en la rama de B, sin conectar el piloto.

[Contrato y consumo](../contracts/GODOT-099B.md). Pendiente de integración y validación acumulativa de A.
