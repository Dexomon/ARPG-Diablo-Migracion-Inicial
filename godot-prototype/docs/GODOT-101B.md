# GODOT-101B · Comparación de desvíos y salida de las expediciones

Base de B `cc9d0164442c851284c8adcf73af249904f7957d`. Ensayo en `4a8202efd5b3eb2b876369cba10d4c4f274a9db8` con Godot 4.7.2 en Linux.
Copiar `scripts/world_v2/endgame_route_variants/` y `tests/world_v2/endgame_route_variants/` a la raíz Godot de una copia aislada del montaje. Usar el HEAD de esta entrega.
Desde esa raíz, tras importar los recursos, ejecutar

    godot --headless --path . --script tests/world_v2/endgame_route_variants/smoke.gd

12 variantes con semilla 42 y 336 pasos opcionales adicionales en total. Se verificó continuidad cardinal, mismo inicio y salida, plazo intacto, inspección fuera de la ruta directa y regreso al hub. No mide segundos de juego.

[Contrato y consumo](../contracts/GODOT-101B.md). Pendiente de integración y validación acumulativa de A.
