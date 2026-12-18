# GODOT-121B · Dependencias de contratos y fisuras frente a 092A

Base de B `7cfbe2eec3d4e451528d87e6366613e463ea788b`. Ensayo en `965ccd1c28c3691225d1dbe4ab4fd968f1161ca0` con Godot 4.7.2 en Linux.
Copiar `scripts/world_v2/endgame_activity_dependencies/` y `tests/world_v2/endgame_activity_dependencies/` a la raíz Godot de una copia aislada del montaje. Usar el HEAD de B de esta entrega, con las dependencias acumuladas sobre la referencia. Con el historial de 092A disponible ejecutar `python3 tests/world_v2/endgame_activity_dependencies/inventory.py`. Requiere el analizador de 104B. Inventario de referencias estáticas de las entradas declaradas. No incluye las escenas completas ni habilita actividades.
Desde esa raíz, tras importar los recursos, ejecutar

    godot --headless --path . --script tests/world_v2/endgame_activity_dependencies/smoke.gd

Referencia 09a6ec6f9b755464ba14a3e9149f19b6b78e37ee. De 78 archivos, 57 idénticos y 21 ausentes en 092A, sin divergencias de contenido. Verificados 73 archivos de contrato y 65 de cada tipo de fisura en B.

[Contrato y consumo](../contracts/GODOT-121B.md). Pendiente de integración y validación acumulativa de A.
