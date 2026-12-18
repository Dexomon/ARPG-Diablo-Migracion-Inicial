# GODOT-127B · Seis grupos de importación y conflictos con 135A.1

Base de B `4334a0f5051224ebe4f0b911607ef23a33227cb0`. Ensayo en `965ccd1c28c3691225d1dbe4ab4fd968f1161ca0` con Godot 4.7.2 en Linux.
Copiar `scripts/world_v2/regional_content_import_manifest/` y `tests/world_v2/regional_content_import_manifest/` a la raíz Godot de una copia aislada del montaje. Usar el HEAD de B de esta entrega, con las dependencias acumuladas sobre la referencia. Ejecutar `python3 tests/world_v2/regional_content_import_manifest/groups.py` con el historial del montaje. Requiere los analizadores 104B y 121B. Las entradas estáticas se agrupan en `travel`, `orders`, `events`, `secrets`, `rifts` y `qa`.
Desde esa raíz, tras importar los recursos, ejecutar

    godot --headless --path . --script tests/world_v2/regional_content_import_manifest/smoke.gd

107 archivos frente al commit 8c7e17dc982abeb20efc4661fcfd436f69680ede. 67 coincidencias, 36 ausentes y cuatro divergencias. Conservar soporte regional y densidad de A, evaluar 171B y revisar la precarga de EventChains ausente en la versión de rutas de A.

[Contrato y consumo](../contracts/GODOT-127B.md). Pendiente de integración y validación acumulativa de A.
