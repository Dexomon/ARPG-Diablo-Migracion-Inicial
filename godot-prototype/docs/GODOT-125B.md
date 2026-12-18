# GODOT-125B · Mil sesiones simuladas con derrota y retorno

Base de B `52060438562b7623d8a8a138f89dfb1983a9d4ee`. Ensayo en `965ccd1c28c3691225d1dbe4ab4fd968f1161ca0` con Godot 4.7.2 en Linux.
Copiar `scripts/world_v2/region_revisit_stress_fixtures/` y `tests/world_v2/region_revisit_stress_fixtures/` a la raíz Godot de una copia aislada del montaje. Usar el HEAD de B de esta entrega, con las dependencias acumuladas sobre la referencia. Usar en QA antes de sustituir el estado en memoria. A conserva la autenticación de recibos, los validadores de actor y el control del guardado.
Desde esa raíz, tras importar los recursos, ejecutar

    godot --headless --path . --script tests/world_v2/region_revisit_stress_fixtures/smoke.gd

1.000 secuencias, 200 por acto, con serialización y reapertura en memoria. Rechazadas 1.000 alteraciones de semilla, ID, recibo, salud o baja sin modificar el resultado anterior. No se usaron archivos de usuario.

[Contrato y consumo](../contracts/GODOT-125B.md). Pendiente de integración y validación acumulativa de A.
