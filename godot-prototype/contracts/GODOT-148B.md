# 148B · Galerías de ceniza

C sobre 147B. Punto de entrada `res://scripts/world_v2/dungeon_layout_act2/ash.gd`. El índice de acto de los identificadores empieza en cero. El contrato común para las variantes posteriores es el siguiente.

- `generate(id: String, seed: int, level: int, difficulty: int) -> Dictionary`. En II admite `dungeon-variant/1/{crypt,ruins,caverns}`, semilla uint32, mínimo de la variante hasta nivel 70, dificultad 0–3. Devuelve {} al fallar. No existe estado compartido.
- La respuesta tiene version (aquí `edran-ash-galleries-1`), variantId, base (090B íntegro), layout (mapa versionado independiente), floorCount (suelo total), runtimeEnabled falso y branches con roomId, name, mouths y cells. Las coordenadas x,y son enteros. En cada plantilla las filas se alejan de la pared y # marca las celdas nuevas. La primera fila define los únicos contactos permitidos con el mapa. Los accesos se prueban rotados y reflejados.
- guardian entrega roomId, spawnId y cell. visitPath va desde entrance hasta el guardián y después hasta exit. Es un itinerario posible, no una autorización de salida. Puede pasar antes por la celda de salida. returnPath es su inverso exacto. returnZone viene de 090B. Nunca se bloquea físicamente la vuelta ni se concede progreso.
- `validate(candidate: Dictionary) -> bool` regenera para comprobar la geometría. No valida la identidad del jugador.
- `preview_or_fallback(candidate: Dictionary, id: String, seed: int, level: int, difficulty: int) -> Dictionary` regenera con parámetros externos. Si coincide entrega layout para previsualizar. Si no, genera V1 canónico del mismo contexto. Un contexto inválido da {}.

091B y 092B reciben exclusivamente base. Usar V1 para DungeonRun. No sustituir el manifiesto de una partida, ni montar estas galerías hasta la revisión de A. Sin cambios a bloqueos, acceso, combate, enemigos ni economía.
