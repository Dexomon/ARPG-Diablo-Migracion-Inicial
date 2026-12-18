# GODOT-143B · Defensa de cinco campamentos con la población disponible

Base de B `9805f8681755f399ab681796cc1c8e8a8c57ca84`. Ensayo en `965ccd1c28c3691225d1dbe4ab4fd968f1161ca0` con Godot 4.7.2 en Linux.
Copiar `scripts/world_v2/regional_defense_events/` y `tests/world_v2/regional_defense_events/` a la raíz Godot de una copia aislada del montaje. Usar el HEAD de B de esta entrega, con las dependencias acumuladas sobre la referencia. A conserva las bajas registradas y debe comprobar la disponibilidad de cada integrante antes de mostrar una oleada.
Desde esa raíz, tras importar los recursos, ejecutar

    godot --headless --path . --script tests/world_v2/regional_defense_events/smoke.gd

Cinco campamentos con 25 referencias diferentes dentro de sus respectivas defensas. Se verificaron el total del catálogo y el rechazo sin IDs elegibles.

[Contrato y consumo](../contracts/GODOT-143B.md). Pendiente de integración y validación acumulativa de A.
