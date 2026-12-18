# GODOT-100B · Doce expediciones con puertas, salida y mutadores

Base de B `a3bb99c1f0c867bcc980e47c2c13b31559ab48f9`. Ensayo en `4a8202efd5b3eb2b876369cba10d4c4f274a9db8` con Godot 4.7.2 en Linux.
Copiar `scripts/world_v2/endgame_region_adapter/` y `tests/world_v2/endgame_region_adapter/` a la raíz Godot de una copia aislada del montaje. Usar el HEAD de esta entrega sobre la base indicada.
Desde esa raíz, tras importar los recursos, ejecutar

    godot --headless --path . --script tests/world_v2/endgame_region_adapter/smoke.gd

Los 12 planes de 056B pasaron con nivel 70, dificultad 3 y semilla 42. Se rechazaron permisos sin hub y cotizaciones alteradas. La primera prueba confundía las revisitas de Escarcha con permisos duplicados. Se corrigió el montaje conservando íntegra la ruta.

[Contrato y consumo](../contracts/GODOT-100B.md). Pendiente de integración y validación acumulativa de A.
