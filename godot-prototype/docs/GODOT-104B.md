# GODOT-104B · Dependencias mínimas y prueba aislada por acto

Base de B `bdbf5b7d87412a4e9c97353790df71db56ddb47b`. Ensayo en `965ccd1c28c3691225d1dbe4ab4fd968f1161ca0` con Godot 4.7.2 en Linux.
Copiar `scripts/world_v2/minimal_import_bundle/` y `tests/world_v2/minimal_import_bundle/` a la raíz Godot de una copia aislada del montaje. Verificar el manifiesto con `python3 tests/world_v2/minimal_import_bundle/manifest.py` en B. Reservar `--write` para una regeneración revisada. En un proyecto de prueba limpio conservar la estructura de cada `acts[i].paths`, añadir las dos carpetas de 104B y `project.godot` mínimo. Agregar `-- 1` al comando de abajo y repetir con 2, 3, 4 y 5. No copiar el proyecto de B encima del montaje de A.
Desde esa raíz, tras importar los recursos, ejecutar

    godot --headless --path . --script tests/world_v2/minimal_import_bundle/smoke.gd

49 archivos únicos, 40 para I y 42 por acto para II–V. Los cinco adaptadores cargaron tanto en B como en cinco proyectos mínimos separados con sus dependencias declaradas. Rechazados actos 0 y 6. La comparación es estática para referencias literales y no garantiza cobertura de carga dinámica fuera de esas entradas.

[Contrato y consumo](../contracts/GODOT-104B.md). Pendiente de integración y validación acumulativa de A.
