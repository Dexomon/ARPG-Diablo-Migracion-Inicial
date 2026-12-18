# GODOT-111B · Rotación por visita con límites por familia

Base de B `2300e0d73a6d24dc66bd284e6c413817ba2013d3`. Ensayo en `965ccd1c28c3691225d1dbe4ab4fd968f1161ca0` con Godot 4.7.2 en Linux.
Copiar `scripts/world_v2/regional_event_rotation/` y `tests/world_v2/regional_event_rotation/` a la raíz Godot de una copia aislada del montaje. Usar el HEAD de B de esta entrega, con las dependencias acumuladas sobre la referencia. Antes de colocar en `scripts/integration/region_population.gd`, filtrar por zona y pasar los IDs y el presupuesto de A. Una selección válida puede quedar vacía.
Desde esa raíz, tras importar los recursos, ejecutar

    godot --headless --path . --script tests/world_v2/regional_event_rotation/smoke.gd

3.500 combinaciones de región y semilla con peticiones de prueba. Orden estable al invertir la entrada y exclusión de IDs recientes. Cambiaron 3.345 selecciones al variar la visita. También se validó la colocación con cinco campos generados.

[Contrato y consumo](../contracts/GODOT-111B.md). Pendiente de integración y validación acumulativa de A.
