# GODOT-117B · Veinticinco contratos con encargos de exploración

Base de B `14094d2cea4d3c4fcac80f361fff7a7b2d5c3622`. Ensayo en `965ccd1c28c3691225d1dbe4ab4fd968f1161ca0` con Godot 4.7.2 en Linux.
Copiar `scripts/world_v2/adventure_contract_pool/` y `tests/world_v2/adventure_contract_pool/` a la raíz Godot de una copia aislada del montaje. Usar el HEAD de B de esta entrega, con las dependencias acumuladas sobre la referencia. A puede consultar tras validar las cinco ofertas de `scripts/activities/contract_board.gd`. Mantener la asociación con el acto del tablero autorizado.
Desde esa raíz, tras importar los recursos, ejecutar

    godot --headless --path . --script tests/world_v2/adventure_contract_pool/smoke.gd

Cinco tableros de prueba con 25 ofertas distintas, objetivos accesibles, exclusión de una oferta por tablero y rechazo de objetivos alterados.

[Contrato y consumo](../contracts/GODOT-117B.md). Pendiente de integración y validación acumulativa de A.
