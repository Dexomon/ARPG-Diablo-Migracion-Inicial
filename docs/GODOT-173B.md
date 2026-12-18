# GODOT-173B · Acceso peatonal al Refugio y puestos regionales

Base de B `dbf6e2218fa5b959367951c5dfbf20808a5d9632`. Ensayo en `616c5af62b8cb1fd9f5dddc46f3b634c47845ae6` con Godot 4.7.2 en Linux.
Copiar `scripts/world_v2/npc_route_service_access/` y `tests/world_v2/npc_route_service_access/` a la raíz Godot de una copia aislada del montaje.
Desde esa raíz, tras importar los recursos, ejecutar

    godot --headless --path . --script tests/world_v2/npc_route_service_access/smoke.gd

146 rutas, 176 posibles esperas y cero obstrucciones de circuito. Refugio con 11 destinos y 15 hubs con 9 destinos cada uno, semillas 0, 7 y 42. Clausura artificial del alijo detectada en cada hub. Verificación geométrica discreta, sin simular física de multitudes. 140B aún no entregado.

[Contrato y consumo](../contracts/GODOT-173B.md). Pendiente de integración y validación acumulativa de A.
