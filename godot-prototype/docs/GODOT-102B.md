# GODOT-102B · Reproducción de visitas y recibos confirmados

Base de B `c5095a9f9370555f3180929a119db38033e87723`. Ensayo en `4a8202efd5b3eb2b876369cba10d4c4f274a9db8` con Godot 4.7.2 en Linux.
Copiar `scripts/world_v2/world_replay_fixtures/` y `tests/world_v2/world_replay_fixtures/` a la raíz Godot de una copia aislada del montaje. Usar el HEAD de esta entrega.
Desde esa raíz, tras importar los recursos, ejecutar

    godot --headless --path . --script tests/world_v2/world_replay_fixtures/smoke.gd

Cinco regresos por hub, una baja, un sitio y un registro de refuerzo por acto en memoria. 25 negativos incluyendo repetición, orden incorrecto, dueño derrotado y registro ausente. La validación inicial rechazaba el signo > del ID de puerta. Se reemplazó únicamente para viajes por comparación exacta con el grafo.

[Contrato y consumo](../contracts/GODOT-102B.md). Pendiente de integración y validación acumulativa de A.
