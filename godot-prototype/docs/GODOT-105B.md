# GODOT-105B · Comparación de adaptadores y orden de integración por acto

Base de B `1260525ac297f2f8082b24d3b72eec8b08299c0d`. Ensayo en `8c7e17dc982abeb20efc4661fcfd436f69680ede` con Godot 4.7.2 en Linux.
Copiar `scripts/world_v2/integration_ready_review/` y `tests/world_v2/integration_ready_review/` a la raíz Godot de una copia aislada del montaje. Montar 104B y 105B en una copia de A. Añadir `-- 1` al comando para aislar el primer acto y repetir hasta 5. Primero conciliar dependencias, luego probar 171B y geometría. En A ejecutar con el mismo lanzador `tests/world_v2_import_smoke.gd`, `tests/world_v2_population_smoke.gd` y `tests/world_v2_journey_codec_smoke.gd`. Revisar servicios, misiones y compatibilidad de guardado en perfiles aislados antes del recorrido visual. No reutilizar la aceptación histórica de 065B.
Desde esa raíz, tras importar los recursos, ejecutar

    godot --headless --path . --script tests/world_v2/integration_ready_review/smoke.gd

Cinco muestras en B y cinco en 135A.1. De 49 dependencias únicas, 47 coinciden. Preservar `scripts/activities/activity_rules.gd` de A por la ubicación `region` y `scripts/world_v2/integration_fixtures/world_fixture.gd` por `Density.expand`. En 135A.1 pasaron importación 246/246, población 935/935 y códec de viaje 26/26. Falta validar el conjunto integrado en el gate de A y en pantalla.

[Contrato y consumo](../contracts/GODOT-105B.md). Pendiente de integración y validación acumulativa de A.
