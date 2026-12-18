# GODOT-142B · Escoltas de rescate desde cinco refugios

Base de B `84c3699fd748075a7c1b9f29fcc7ea69656683b9`. Ensayo en `965ccd1c28c3691225d1dbe4ab4fd968f1161ca0` con Godot 4.7.2 en Linux.
Copiar `scripts/world_v2/regional_rescue_events/` y `tests/world_v2/regional_rescue_events/` a la raíz Godot de una copia aislada del montaje. Usar el HEAD de B de esta entrega, con las dependencias acumuladas sobre la referencia. A confirma sitios y visita antes de consultar. Los pasos se mantienen según el evento regional de rescate existente.
Desde esa raíz, tras importar los recursos, ejecutar

    godot --headless --path . --script tests/world_v2/regional_rescue_events/smoke.gd

Cinco recorridos y sus regresos. Se rechazaron sitio ausente y salida reservada. Cada abandono aplicado por la autoridad de prueba produjo el estado de fallo previsto.

[Contrato y consumo](../contracts/GODOT-142B.md). Pendiente de integración y validación acumulativa de A.
