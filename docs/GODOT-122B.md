# GODOT-122B · Cruce de objetivos de temporada y evidencia de campaña

Base de B `29913f40e917d7a0bda149b21e7c4e4e6fff6b14`. Ensayo en `965ccd1c28c3691225d1dbe4ab4fd968f1161ca0` con Godot 4.7.2 en Linux.
Copiar `scripts/world_v2/season_objective_compatibility/` y `tests/world_v2/season_objective_compatibility/` a la raíz Godot de una copia aislada del montaje. Usar el HEAD de B de esta entrega, con las dependencias acumuladas sobre la referencia. Ejecutar `node tests/world_v2/season_objective_compatibility/legacy.mjs` para contrastar la extracción con el navegador. Consulta interna de A, sin calendario, reclamaciones ni premios.
Desde esa raíz, tras importar los recursos, ejecutar

    godot --headless --path . --script tests/world_v2/season_objective_compatibility/smoke.gd

58 referencias ACH sin duplicados, 21 compartidas y 37 exclusivas del navegador. En Godot se verificaron 33 referencias, incluidas diez de temporada con factor 100 y dos objetivos piloto. Rechazados umbrales alterados, evento duplicado y tier extremo inválido.

[Contrato y consumo](../contracts/GODOT-122B.md). Pendiente de integración y validación acumulativa de A.
