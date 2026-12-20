# 152B · Manifiesto de variantes por acto

Módulo puro `res://scripts/world_v2/dungeon_runtime_manifest/manifest.gd`. Depende de 090B y de 147B a 151B. Ninguna dependencia desde la arena. Todas las funciones son estáticas.

## Lectura

- `catalog() -> Dictionary` devuelve version = edran-dungeon-preview-manifest-1, runtimeEnabled = false, variants en orden de acto (0 a 4) y actividad (crypt, ruins, caverns). Cada fila contiene variantId, act, activityId, minLevel, returnZone y layoutVersion. Si falta una identidad se rechaza el catálogo completo.
- `validate_catalog(input: Dictionary) -> bool` exige exactamente esas 15 filas y los tipos originales. El orden de claves de un diccionario no es significativo. El orden de filas sí.
- `generate(id: String, seed: int, level: int, difficulty: int) -> Dictionary` despacha al generador propio del acto, sin inventar variantes. Los identificadores son dungeon-variant/0/crypt a dungeon-variant/4/caverns. Semilla uint32, nivel regional mínimo de la actividad hasta 70 y dificultad 0 a 3. Devuelve {} si no hay geometría segura. El resultado conserva la estructura de su autor, incluidas base, layout y branches.
- `import_preview(input: Dictionary, id: String, seed: int, level: int, difficulty: int) -> Dictionary` compara recursivamente con la generación del contexto externo. Devuelve datos recién generados o {}. El llamador aporta los parámetros autorizados. Se trabaja con estructuras tipadas en memoria, sin convertir valores recibidos de JSON. No confiar en este módulo para autorizar acceso a una región.
- `canonical(id: String, seed: int, level: int, difficulty: int) -> Dictionary` regenera desde cero el V1 válido para la actividad, o {}. Se llama por separado y nunca se le entrega una planta alternativa.
- `consumers_match(id: String, seed: int, level: int, difficulty: int, bridge_layout: Dictionary, run_snapshot: Dictionary, view_layout: Dictionary) -> bool` comprueba que los tres consumidores ven la misma geometría V1 reproducible y que el Run está recién iniciado. Usa prepared.layout, prepared.run.snapshot() y view.map_snapshot(). No valida identidad de sesión, recompensas ni partidas en curso.

## Límites

Una importación correcta solo habilita inspección. No pasar un layout candidato a DungeonRun o DungeonView ni cambiarle el campo version. DungeonBridge.prepare sigue generando V1 y resolviendo perfiles con Balance real. Los permisos y bloqueos del viaje quedan en sus autoridades existentes. Si falla una verificación antes de montar la visita, descartarla. No sustituir una visita activa. La vuelta en 147B está en base.returnPath, en los actos siguientes se ofrece además el itinerario por el guardián.
