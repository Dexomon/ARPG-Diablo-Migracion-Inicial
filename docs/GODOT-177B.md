# GODOT-177B · Acceso al tablero, umbral y fisuras del piloto

Base de B `21b18fdea357556b835d8f6557bf319caa4e6eb9`. Ensayo en `616c5af62b8cb1fd9f5dddc46f3b634c47845ae6` con Godot 4.7.2 en Linux.
Copiar `scripts/world_v2/activity_access_bridge_audit/` y `tests/world_v2/activity_access_bridge_audit/` a la raíz Godot de una copia aislada del montaje. Incluir balance/ y loot/ de la distribución 92d04d59334175554eed7973d7ea54b43cc45c48.
Desde esa raíz, tras importar los recursos, ejecutar

    godot --headless --path . --script tests/world_v2/activity_access_bridge_audit/smoke.gd

El piloto real pasó de f0 al centro del acto I y de allí a las ruinas. Se revisaron 28 IDs de campaña sin completar requisitos ficticios, cinco ofertas, una fisura normal cotizable y la extrema bloqueada por nivel. Se confirmó el acceso de proximidad a crypt en site/r0/threshold. Tablero, contador de fisuras y piedras sin mutación por la consulta. También se rechazaron IDs duplicados. No se ejecutaron ni se premiaron actividades.

[Contrato y consumo](../contracts/GODOT-177B.md). Pendiente de integración y validación acumulativa de A.
