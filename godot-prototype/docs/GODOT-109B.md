# GODOT-109B · Conservación de vivos, derrotados y pendientes

Base de B `fc7e2651adc5ac3a21398d754d1d27e16aa2001a`. Ensayo en `965ccd1c28c3691225d1dbe4ab4fd968f1161ca0` con Godot 4.7.2 en Linux.
Copiar `scripts/world_v2/region_population_preservation/` y `tests/world_v2/region_population_preservation/` a la raíz Godot de una copia aislada del montaje. Usar tras fijar el contexto de 108B en QA de población. Nunca confiar en las bajas del propio objeto para el argumento `confirmed_dead`.
Desde esa raíz, tras importar los recursos, ejecutar

    godot --headless --path . --script tests/world_v2/region_population_preservation/smoke.gd

500 secuencias en cinco campos con miembros reales de la proyección y estado de actor sintético. Se rechazaron 1.500 alteraciones de salud, resurrección o ID ajeno. El validador de prueba no acredita la integridad de perfiles reales.

[Contrato y consumo](../contracts/GODOT-109B.md). Pendiente de integración y validación acumulativa de A.
