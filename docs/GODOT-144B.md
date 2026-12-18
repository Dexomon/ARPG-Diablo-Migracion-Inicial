# GODOT-144B · Cinco pistas regionales y acceso a los altares

Base de B `57b7b9f106050ee32319033bdb4f546e7ac6760f`. Ensayo en `965ccd1c28c3691225d1dbe4ab4fd968f1161ca0` con Godot 4.7.2 en Linux.
Copiar `scripts/world_v2/regional_relic_events/` y `tests/world_v2/regional_relic_events/` a la raíz Godot de una copia aislada del montaje. Usar el HEAD de esta entrega con las dependencias acumuladas. Consultar desde la vista del evento regional con la visita confirmada y ambas referencias vigentes.
Desde esa raíz, tras importar los recursos, ejecutar

    godot --headless --path . --script tests/world_v2/regional_relic_events/smoke.gd

Cinco pistas distintas y cinco recorridos generados en las ruinas. Se rechazaron el altar ocupado y la ausencia de la pista.

[Contrato y consumo](../contracts/GODOT-144B.md). Pendiente de integración y validación acumulativa de A.
