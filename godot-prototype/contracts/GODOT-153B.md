# 153B · Objetivos de mazmorra

Módulo `res://scripts/world_v2/dungeon_objective_pool/objectives.gd`. Requiere #532 y DungeonRun. Métodos estáticos, sin modificar la visita.

- `describe(id)` acepta un variantId del manifiesto y devuelve título, consigna, resolución, tipo y capacidades. Una búsqueda de reliquia tiene supported falso. Todos tienen runtimeEnabled falso.
- `preview(id, seed, level, difficulty)` calcula un itinerario interno por las apariciones pertinentes o por una celda nueva en una galería. Incluye el recorrido inverso y la región de vuelta. Las coordenadas son para revisión técnica. No usarlas en el diario.
- `progress(id, seed, level, difficulty, run_id, snapshot)` reconstruye una visita V1 con DungeonRun, repite las bajas y contrasta la instantánea completa. Requiere que A aporte el contexto confiable, incluida la variante seleccionada. La visita V1 no distingue actos por sí sola. Devuelve title, kind, current, total, text, objectiveMet, exitUnlocked y completed. Un objetivo de guardián puede cumplirse antes de despejar la sala. Solo DungeonRun decide sobre la salida. Un resultado vacío indica datos inválidos o una mecánica sin soporte.

No hay efectos, premios, escritura en partidas ni avance automático. La comprobación estructural no autentica eventos.
