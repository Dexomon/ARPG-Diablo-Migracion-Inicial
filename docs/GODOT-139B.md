# GODOT-139B · Acceso y salida de las cinco guaridas

Base de B `8fc8c59824034420020c6fc5a230d098308b1d7d`. Ensayo en `965ccd1c28c3691225d1dbe4ab4fd968f1161ca0` con Godot 4.7.2 en Linux.
Copiar `scripts/world_v2/campaign_boss_route_acceptance/` y `tests/world_v2/campaign_boss_route_acceptance/` a la raíz Godot de una copia aislada del montaje. Usar el HEAD de B de esta entrega, con las dependencias acumuladas sobre la referencia. A aporta IDs de puerta permitidos tras comprobar las llaves de la visita y revalida el contacto antes del viaje. No inferir acceso a una región bloqueada.
Desde esa raíz, tras importar los recursos, ejecutar

    godot --headless --path . --script tests/world_v2/campaign_boss_route_acceptance/smoke.gd

Cinco guardianes y cinco rutas alternativas tras bloquear una zona intermedia con semilla 42. Rechazados el corte obligatorio del campo, nivel insuficiente y ausencia de permisos de puerta.

[Contrato y consumo](../contracts/GODOT-139B.md). Pendiente de integración y validación acumulativa de A.
