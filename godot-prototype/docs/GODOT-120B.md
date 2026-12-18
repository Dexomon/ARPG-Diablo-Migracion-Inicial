# GODOT-120B · Desvíos y modificadores compatibles por expedición

Base de B `721976334e2f69ad623ffb71bcaeec4b34cd8f77`. Ensayo en `965ccd1c28c3691225d1dbe4ab4fd968f1161ca0` con Godot 4.7.2 en Linux.
Copiar `scripts/world_v2/endgame_route_modifiers/` y `tests/world_v2/endgame_route_modifiers/` a la raíz Godot de una copia aislada del montaje. Usar el HEAD de B de esta entrega, con las dependencias acumuladas sobre la referencia. Consulta previa del tablero de expediciones. Confirmar en A las observaciones reales antes de evaluar cualquier objetivo.
Desde esa raíz, tras importar los recursos, ejecutar

    godot --headless --path . --script tests/world_v2/endgame_route_modifiers/smoke.gd

12 planes × 30 semillas con nueve modificadores observados y 7.718 pasos adicionales en total. Los 360 plazos se conservaron. Se comprobó rechazo sin métricas o sin margen de pasos en cada plan.

[Contrato y consumo](../contracts/GODOT-120B.md). Pendiente de integración y validación acumulativa de A.
