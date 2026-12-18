# GODOT-171B · Una búsqueda por mapa y paridad de rutas de 095B

Base de B `38d3a8f916190045898f369f081363d1308b3d69`. Ensayo en `8c7e17dc982abeb20efc4661fcfd436f69680ede` con Godot 4.7.2 en Linux.
Copiar `scripts/world_v2/waypoint_route_acceptance/` y `tests/world_v2/waypoint_route_acceptance/` a la raíz Godot de una copia aislada del montaje. Las referencias son SHA-256 de JSON.stringify de project anterior, semilla 7, nivel actIndex × 14 + 1, dificultad 2, acceso sólo al propio ID y listas de descubrimiento y capacidades vacías. original.json se generó en 098B y expanded.json en 132A.1. El smoke elige según el generador de Fixture.
Desde esa raíz, tras importar los recursos, ejecutar

    godot --headless --path . --script tests/world_v2/waypoint_route_acceptance/smoke.gd

La suite de B sobre 098B con el parche tardó 285793 ms. En 135A.1 con el parche tardó 294680 ms. En cada una se probaron 1050 casos con 1050 generaciones y 1050 búsquedas de rutas más 1050 bloqueos explícitos. Aceptadas 1019 y 986 respectivamente, las demás devolvieron causas geométricas. Paridad 40/40 por variante frente al código anterior. También node tests/world_v2/waypoint_route_acceptance/oracle.mjs dio 4200 comprobaciones sintéticas. Son tiempos locales concurrentes, falta el gate de A.

[Contrato y consumo](../contracts/GODOT-171B.md). Pendiente de integración y validación acumulativa de A.
