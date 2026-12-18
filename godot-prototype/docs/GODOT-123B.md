# GODOT-123B · Límites de renacimiento y datos de perfil pendientes

Base de B `6bac748d23067625d7e47e1ab8ec34b94b36bc41`. Ensayo en `965ccd1c28c3691225d1dbe4ab4fd968f1161ca0` con Godot 4.7.2 en Linux.
Copiar `scripts/world_v2/rebirth_reference_compatibility/` y `tests/world_v2/rebirth_reference_compatibility/` a la raíz Godot de una copia aislada del montaje. Usar el HEAD de B de esta entrega, con las dependencias acumuladas sobre la referencia. Ejecutar `node tests/rebirth_core/oracle.mjs` sin `--write` antes del smoke. A conserva validación de perfil, autorización de cambios y persistencia. No usar esta referencia como permiso.
Desde esa raíz, tras importar los recursos, ejecutar

    godot --headless --path . --script tests/world_v2/rebirth_reference_compatibility/smoke.gd

189 fronteras de legacy-v43 contrastadas en Node y Godot con perfiles de prueba. Nivel 70, requisito de 100 + 25 por renacimiento y tope de 20. Se detectaron reglas desconocidas y cambio de personaje.

[Contrato y consumo](../contracts/GODOT-123B.md). Pendiente de integración y validación acumulativa de A.
