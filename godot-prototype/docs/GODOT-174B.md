# GODOT-174B · Filtro atómico de eventos y presupuesto separado

Base de B `8b517b678b695cbc44882b2f4b2ad030e5120dbe`. Ensayo en `616c5af62b8cb1fd9f5dddc46f3b634c47845ae6` con Godot 4.7.2 en Linux.
Copiar `scripts/world_v2/field_event_placement_runtime/` y `tests/world_v2/field_event_placement_runtime/` a la raíz Godot de una copia aislada del montaje.
Desde esa raíz, tras importar los recursos, ejecutar

    godot --headless --path . --script tests/world_v2/field_event_placement_runtime/smoke.gd

24 casos de f0, c0, f3 y m3 con tres semillas y dificultades 0 y 3. 168 eventos reales de los cuatro tipos, sin descartes iniciales. Se rechazaron desplazamiento a puerta, miembro ausente, jefe alterado, reserva sobre el grupo y presupuesto cero.

[Contrato y consumo](../contracts/GODOT-174B.md). Pendiente de integración y validación acumulativa de A.
