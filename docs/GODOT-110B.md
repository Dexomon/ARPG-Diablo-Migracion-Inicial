# GODOT-110B · Veinticinco objetivos opcionales con retorno al pueblo

Base de B `572756c5e09639aced2ade5cc0a662d662aa8f4d`. Ensayo en `965ccd1c28c3691225d1dbe4ab4fd968f1161ca0` con Godot 4.7.2 en Linux.
Copiar `scripts/world_v2/regional_objective_variants/` y `tests/world_v2/regional_objective_variants/` a la raíz Godot de una copia aislada del montaje. Requiere `event_chains` y `campaign_objective_routes`. Tras validar la visita, consultar por ID y descartar el resultado vacío. Mantener ocultas las propuestas sin confirmar.
Desde esa raíz, tras importar los recursos, ejecutar

    godot --headless --path . --script tests/world_v2/regional_objective_variants/smoke.gd

25 IDs distintos, cinco por acto. Se construyeron rutas de inspección, exploración, defensa, rescate y búsqueda de reliquias con salida al pueblo. Cada propuesta se rechazó sin acceso a sus sitios.

[Contrato y consumo](../contracts/GODOT-110B.md). Pendiente de integración y validación acumulativa de A.
