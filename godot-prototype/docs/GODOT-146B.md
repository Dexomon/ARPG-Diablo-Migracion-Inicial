# GODOT-146B · Validación de cuatro familias con el estado regional real

Base de B `d5f5825960dc2d25d02ffeb7f204c326db07f021`. Ensayo en `965ccd1c28c3691225d1dbe4ab4fd968f1161ca0` con Godot 4.7.2 en Linux.
Copiar `scripts/world_v2/regional_event_consumability/` y `tests/world_v2/regional_event_consumability/` a la raíz Godot de una copia aislada del montaje. Usar el HEAD de esta entrega con las dependencias acumuladas. El servicio de A pasa el estado tras confirmar cada operación. Descartar la vista vacía y nunca generar por la interfaz un evento de tiempo agotado o de abandono.
Desde esa raíz, tras importar los recursos, ejecutar

    godot --headless --path . --script tests/world_v2/regional_event_consumability/smoke.gd

Cuatro ciclos completos con RegionalEventState en pruebas aisladas, incluidas repetición idempotente, historial duplicado, vencimiento, cambio de zona, muerte y bajas sin acreditar. Los recibos usados en las pruebas son sintéticos.

[Contrato y consumo](../contracts/GODOT-146B.md). Pendiente de integración y validación acumulativa de A.
