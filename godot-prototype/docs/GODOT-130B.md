# GODOT-130B · Revisión de entregas y pruebas de 107B a 129B

Base de B `2d42935b9bf8c7967289384ab25157c89f861395`. Ensayo en `965ccd1c28c3691225d1dbe4ab4fd968f1161ca0` con Godot 4.7.2 en Linux.
Copiar `scripts/world_v2/world_content_release_review/` y `tests/world_v2/world_content_release_review/` a la raíz Godot de una copia aislada del montaje. Usar el HEAD de B de esta entrega, con las dependencias acumuladas sobre la referencia. Desde un árbol de fuentes completo, revisar primero `travel` y 171B. Mantener las versiones de A donde existan conflictos hasta revisar el diff. Añadir sólo las dependencias ausentes del grupo elegido en una copia temporal. Repetir las pruebas listadas en `evidence.json` con el mismo lanzador, luego importación, población y viajes de A. Continuar con eventos, diario, secretos y fisuras por separado. Reservar `qa` para las pruebas. Usar 128B para comprobar la transición a actividades y 106B para registrar el recorrido real.
Desde esa raíz, tras importar los recursos, ejecutar

    godot --headless --path . --script tests/world_v2/world_content_release_review/smoke.gd

Se cotejaron 23 pruebas con sus contratos, documentos, resúmenes y seis grupos de dependencias. Un resultado incompleto se rechazó. Sigue pendiente el control acumulativo y el recorrido físico de A.

[Contrato y consumo](../contracts/GODOT-130B.md). Pendiente de integración y validación acumulativa de A.
