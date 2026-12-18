# GODOT-128B · Recorrido de aceptación de campaña a contrato y fisura

Base de B `121190e633dca76d286584facad4bea0616c4cf9`. Ensayo en `965ccd1c28c3691225d1dbe4ab4fd968f1161ca0` con Godot 4.7.2 en Linux.
Copiar `scripts/world_v2/campaign_to_endgame_acceptance/` y `tests/world_v2/campaign_to_endgame_acceptance/` a la raíz Godot de una copia aislada del montaje. Usar el HEAD de B de esta entrega, con las dependencias acumuladas sobre la referencia. En el recorrido de A registrar cada nivel observado y comprobar la vuelta al pueblo en cada acto. Verificar que el diario confirma el acto antes de avanzar, que el tablero conserva el contrato y que la fisura sólo termina tras el guardián. Volver al pueblo y contrastar identificadores. Registrar por separado cualquier bloqueo.
Desde esa raíz, tras importar los recursos, ejecutar

    godot --headless --path . --script tests/world_v2/campaign_to_endgame_acceptance/smoke.gd

70 registros de nivel, cinco actos y dos actividades de prueba con doce controles. Rechazados salto de nivel, campaña incompleta, resultado duplicado y plazo adulterado. Es una prueba de estructura con datos sintéticos. Falta recorrido manual.

[Contrato y consumo](../contracts/GODOT-128B.md). Pendiente de integración y validación acumulativa de A.
