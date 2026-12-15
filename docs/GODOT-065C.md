# GODOT-065C · Orientación en los cinco refugios

Rama de C sobre #394. Reutiliza íntegros los dos archivos de 094B en `hub_service_placements/` de `8318c3d`. El alcance se limita a Expediciones. La reserva geométrica de B nunca concede un servicio, un viaje o un premio.

- El directorio por visita pide las posiciones de los puestos activos. La herrería, joyería y Cubo dependen de las pantallas disponibles. El tablón abre contratos y cartografía alterna el mapa. La piedra sólo sirve de referencia. Los módulos siguientes incorporan presentación y comercio.
- H recorre destinos en el refugio. En pausa se puede elegir uno directamente. El rastro sigue suelo transitable, evita los puestos y admite salir de una reserva decorativa. Fuera del refugio se mantiene la alternancia de rastro y regreso.
- E requiere estar a 2,6 m o menos del punto, con diferencia vertical máxima de 2 m, personaje disponible y visita actual. Las puertas conservan prioridad. El menú sigue utilizable si falla una reserva.
- No modifica campaña, inventario, colisiones, permisos de viaje ni partidas. No cierra las tareas de B.

## Evidencia y reproducción

Desde la raíz del proyecto, `python3 tests/integration_qa_v2/hub_paths.py` comprobó 540 combinaciones y 4590 destinos alcanzables. Es un modelo independiente de la geometría, con los 27 desplazamientos posibles de salas por acto y cuatro combinaciones de servicios, incluidas las reservas futuras. No ejecuta GDScript. La comparación de los dos archivos contra 8318c3d y `git diff --cached --check` no presentaron diferencias ni errores.

Godot queda a cargo de A y Dexo. En la distribución completa, después de importar los recursos, ejecutar `godot --headless --path . --script res://tests/integration_qa_v2/hub_directory.gd`. En cada acto, comprobar H, el selector de pausa, las distancias, E en puertas y puestos, volver al campo, regresar al refugio y recargar personaje. Confirmar que no se conservan referencias de la visita previa.
