# GODOT-114B · Tres travesías y seis regiones insulares

Base de B `03309a149bc9149fed2a05d8c3d2486b6ab75016`. Ensayo en `965ccd1c28c3691225d1dbe4ab4fd968f1161ca0` con Godot 4.7.2 en Linux.
Copiar `scripts/world_v2/island_expansion_routes/` y `tests/world_v2/island_expansion_routes/` a la raíz Godot de una copia aislada del montaje. Usar el HEAD de B de esta entrega, con las dependencias acumuladas sobre la referencia. Para QA de rutas de A, comparar `embark` y la última escala de retorno. No instalar puertas ni contabilizar pasos marítimos como desplazamiento físico.
Desde esa raíz, tras importar los recursos, ejecutar

    godot --headless --path . --script tests/world_v2/island_expansion_routes/smoke.gd

Tres rutas de dos escalas con seis IDs únicos, regreso inverso y rechazo de accesos incompletos. El catálogo de regiones conservó el contenido previo.

[Contrato y consumo](../contracts/GODOT-114B.md). Pendiente de integración y validación acumulativa de A.
