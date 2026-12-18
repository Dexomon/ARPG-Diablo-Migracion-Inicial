# GODOT-106B · Guía reproducible y resultados de exploración por acto

Base de B `8e43ebd3e8f10e27ec4d5accc7c5d6a771ecf463`. Ensayo en `965ccd1c28c3691225d1dbe4ab4fd968f1161ca0` con Godot 4.7.2 en Linux.
Copiar `scripts/world_v2/content_playtest_report/` y `tests/world_v2/content_playtest_report/` a la raíz Godot de una copia aislada del montaje. Montar 103B y recoger las salidas del comando en `casos.log` y de 105B en 135A.1 en `revision.log`. Ejecutar `node tests/world_v2/content_playtest_report/summarize.mjs casos.log revision.log`.

En una copia de prueba registrar versión, dispositivo, acto y semilla 42 con dificultad 0. En cada pueblo entrar al campo f0–f4 al nivel inicial del acto. Caminar hacia la piedra y volver por la puerta recíproca. Registrar segundos hasta primer contacto y activos, dormidos y pendientes de `region_population_snapshot` al entrar, en la piedra y al volver. Reportar huecos y cualquier ID duplicado o perdido. Comprobar que un secreto se oculta hasta confirmar el descubrimiento, que el evento completado no se repite al regresar y que el guardián derrotado en l0–l4 sigue ausente en la misma visita. Dejar pendiente lo que no habilite el montaje.
Desde esa raíz, tras importar los recursos, ejecutar

    godot --headless --path . --script tests/world_v2/content_playtest_report/smoke.gd

Se procesaron 35 fichas de la semilla 42 y 5 referencias de guardián. `observed.csv` cruza cinco proyecciones de 135A.1 con B. En f0 se obtuvieron 903 miembros lógicos de B y 1.373 en el montaje de A. Las observaciones físicas y visuales quedan pendientes.

[Contrato y consumo](../contracts/GODOT-106B.md). Pendiente de integración y validación acumulativa de A.
