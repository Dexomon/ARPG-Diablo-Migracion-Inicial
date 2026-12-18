# GODOT-129B · Verificador de contratos e interfaces de cuarenta bloques

Base de B `998cf1c9c2a05fa9e0a32aa0daaa5ddbac1a0a42`. Ensayo en `965ccd1c28c3691225d1dbe4ab4fd968f1161ca0` con Godot 4.7.2 en Linux.
Copiar `scripts/world_v2/world_v2_contract_consolidation/` y `tests/world_v2/world_v2_contract_consolidation/` a la raíz Godot de una copia aislada del montaje. Usar el HEAD de B de esta entrega, con las dependencias acumuladas sobre la referencia. En una copia completa de la rama de B con sus docs y contratos ejecutar `python3 tests/world_v2/world_v2_contract_consolidation/matrix.py` y luego el smoke. Se requiere historial de los bloques. No usar una distribución exportada sin fuentes.
Desde esa raíz, tras importar los recursos, ejecutar

    godot --headless --path . --script tests/world_v2/world_v2_contract_consolidation/smoke.gd

40 contratos y 125 archivos verificados. Se detectaron el cambio de hash de un módulo y una versión futura de la matriz. También se regeneró el índice en Python y se cotejó con Git.

[Contrato y consumo](../contracts/GODOT-129B.md). Pendiente de integración y validación acumulativa de A.
