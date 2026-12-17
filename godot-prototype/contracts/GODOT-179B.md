# GODOT-179B · Cobertura caminable por puerta y alternativas

En scripts/integration/world_v2_density.gd, evaluar la salida de expand desde QA antes de aprobar una nueva distribución. coverage.gd ofrece analyze(m, reserved_cells=[]) sobre un layout canónico de Fixture.layout. Pasar como Vector2i las reservas adicionales de eventos y actores. Devuelve {} ante auditoría fallida. No consume nodos.

Cada puerta tiene ruta mínima desde la entrada y desvío por cierre del punto medio, vacío si no existe. BFS cardinal multiorigen, proximidad de cuatro pasos según route_pacing. contacts distingue el grupo más cercano y metros recorridos desde el contacto anterior. No mide visibilidad ni probabilidad de combate. Excluye márgenes cuadrados de entradas, puertas, guardián, sitios y piedra. Una ventana de ocho celdas elegibles sin contacto marca un hueco, umbral diagnóstico propuesto.

Cada propuesta ocupa seis celdas conexas libres en 5×5 fuera de rutas y reservas, con tope acumulado de 4095 miembros ordinarios. Se asignan por orden de recorrido. Sin espacio, candidate queda vacío. Sólo para evaluar nuevas expediciones, sin tocar IDs, eventos ni partidas existentes. A debe validar perfiles, sector y persistencia antes de asignar un grupo.
