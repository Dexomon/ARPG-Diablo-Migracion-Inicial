# GODOT-126B · Densidad regional por suelo y distancia caminable

Base de B `202e5b3368c7de1a16daa5d33c65c4fa4712b80b`. Ensayo en `965ccd1c28c3691225d1dbe4ab4fd968f1161ca0` con Godot 4.7.2 en Linux.
Copiar `scripts/world_v2/world_content_density_audit/` y `tests/world_v2/world_content_density_audit/` a la raíz Godot de una copia aislada del montaje. Usar el HEAD de B de esta entrega, con las dependencias acumuladas sobre la referencia. Usar junto a las mediciones de 096B y 111B en el análisis de A. Cada línea DENSITY es una fila JSON. No comparar directamente longitud o cobertura de rutas no emparejadas.
Desde esa raíz, tras importar los recursos, ejecutar

    godot --headless --path . --script tests/world_v2/world_content_density_audit/smoke.gd

35 regiones de cinco biomas con semilla 42. 725 ocupantes sobre 27.228 celdas transitables en el generador anterior y 21.881 sobre 137.847 en V2 de B. Sólo 27 rutas comparten destino. `observed.jsonl` identifica las ocho no emparejadas.

[Contrato y consumo](../contracts/GODOT-126B.md). Pendiente de integración y validación acumulativa de A.
