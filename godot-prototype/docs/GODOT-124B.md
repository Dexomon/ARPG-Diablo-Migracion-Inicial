# GODOT-124B · Cobertura de dificultades de mapa y de combate

Base de B `6a1d94833660bd7577e83bd26fcbc10ffe1b18d0`. Ensayo en `965ccd1c28c3691225d1dbe4ab4fd968f1161ca0` con Godot 4.7.2 en Linux.
Copiar `scripts/world_v2/world_difficulty_coverage/` y `tests/world_v2/world_difficulty_coverage/` a la raíz Godot de una copia aislada del montaje. Usar el HEAD de B de esta entrega, con las dependencias acumuladas sobre la referencia. Ejecutar `node tests/world_v2/world_difficulty_coverage/browser.mjs`. A confirma nivel y desbloqueos antes de consultar. Las fórmulas y el acceso permanecen intactos.
Desde esa raíz, tras importar los recursos, ejecutar

    godot --headless --path . --script tests/world_v2/world_difficulty_coverage/smoke.gd

En f4 se aceptaron cuatro índices de geometría y se rechazaron los otros veinte. Con mapa 3 fijo se validaron 24 contextos sintéticos y se rechazaron desbloqueos insuficientes. En `js/main.js` DIFS inicialmente tiene 24 entradas y después se amplía a 104. Las 80 adicionales quedan fuera del contrato de Godot.

[Contrato y consumo](../contracts/GODOT-124B.md). Pendiente de integración y validación acumulativa de A.
