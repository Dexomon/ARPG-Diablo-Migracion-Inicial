# GODOT-175B · Rutas de ida y vuelta por nivel y geometría

Base de B `3f31c5a2776ba51484566feea890d52a1789b983`. Ensayo en `616c5af62b8cb1fd9f5dddc46f3b634c47845ae6` con Godot 4.7.2 en Linux.
Copiar `scripts/world_v2/region_route_stress/` y `tests/world_v2/region_route_stress/` a la raíz Godot de una copia aislada del montaje. Aplicar primero 171B en scripts/world_v2/waypoint_route_acceptance/.
Desde esa raíz, tras importar los recursos, ejecutar

    godot --headless --path . --script tests/world_v2/region_route_stress/smoke.gd

27 recorridos en cinco actos y tres semillas. 102 de 108 trayectos verificables con miembros fijos. Dos casos con entry_path en h0 semilla 7 y f4 semilla 0. Ambos recuperan conectividad sin tratar miembros como obstáculos. También se detectó destino sin acceso o por debajo del nivel. Estos resultados no demuestran un bloqueo en juego.

[Contrato y consumo](../contracts/GODOT-175B.md). Pendiente de integración y validación acumulativa de A.
