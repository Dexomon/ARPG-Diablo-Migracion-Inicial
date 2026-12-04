# GODOT — Contratos de trabajo paralelo v1
Base de coordinación: PR #30 e702b0c; PR #31 Balance (f6ef3c8), PR #32 inventario (05d283e). No se declaran integrados. Cada PR debe usar una rama separada y documentar su base. El código JS y sus pruebas siguen siendo el oráculo. No editar el proyecto local de Dexo.

## Propiedad
- Codex: godot-prototype/balance/, loot/ y tests/balance/, tests/loot/. Implementaciones puras, sin nodos de escena. Puede añadir sus propios documentos en godot-prototype/docs/codex/. No editar scripts/items/, scripts/abilities/, scripts/player.gd, enemy.gd, arena.gd, hud.gd, project.godot, INSTALL_ORDER.md, contratos compartidos o arte. Si requiere un cambio, proponerlo en su documento.
- ChatGPT: scripts/ (excepto futuras rutas asignadas explícitamente), contracts/, tests de gameplay, escenas, UI, integración final. No modificar balance/ ni loot/.
- Antigravity: arte Blender/GLB y auditorías independientes; revisión primero, correcciones posteriores en rama propia.
- No se harán merges de PR apilados sin verificar base, diff y regresiones. No borrar ramas base hasta retarget de los dependientes.

## Vocabulario
Clase: guerrero, cazador, arcanista, paladín, asesino, nigromante, monje. Ranura: arma, casco, pecho, guantes, botas, anillo, amuleto. Identificadores ASCII de bases y habilidades; valores porcentuales en fracciones; duración segundos; distancia metros. No usar nombre localizado como ID de objeto salvo clases históricas de JS. Dinero y contadores enteros seguros JS; valores de combate finitos. JSON importado requiere normalización explícita de números integrales sin truncar fracciones.

## Frontera de Loot (encargo Codex)
Crear `loot/api.gd` como RefCounted con métodos estáticos:
- `generate(context: Dictionary, seed: int, ordinal: int = 0) -> Dictionary`: pieza canónica o {} si inválido. Esquema de JS 007D.1 (campos originales camelCase, sin renombrarlos), incluidos id, baseId, slot, ilvl, rarity, quality, requiredLevel, allocation, rolls, naturalSockets, sockets, origin, rulesVersion, schemaVersion. Mantener RNG y serialización JS exactos, incluyendo UTF-16 y aritmética uint32; probar IDs Unicode y semillas de frontera.
- `verify_generated(item: Dictionary) -> bool`: verifica regeneración canónica completa; no tratar objetos artesanales como piezas nuevas.
- `can_equip(item: Dictionary, character_class: String, level: int) -> bool`: sólo piezas generadas verificadas, nivel y compatibilidad de base. Rechazar valores incoherentes.
- `base_catalog() -> Array[Dictionary]`: copias defensivas, mismos IDs y campos JS.
- `rarity_probabilities(context: Dictionary) -> Dictionary`: mismas categorías y resultados que JS; {} inválido.
- Contexto campos JS: encounterId/rewardId/source/encounterLevel/difficultyIndex/cls/playerLevel/unlockedTorment/highestRift, último par por defecto 0. No combinar con godot-demo-1.
- No conectar al inventario, arena o guardados. No escribir función falsa que devuelva datos provisionales como Loot 2.0. Si el ámbito completo no es viable, implementar el subconjunto probado y documentar los métodos faltantes. Economía/taller serán fase separada.
- Pruebas de paridad de objetos, IDs, afijos, límites, sockets, gating, probabilidades, falsificación, las siete clases y 24 dificultades. Comparación exacta de discreto y tolerancia estricta de flotantes.

## Frontera de habilidades (ChatGPT)
`scripts/abilities/catalog.gd`: prototipo explícito, no estadísticas canónicas. IDs, clase, coste, cooldown, magnitud, forma, alcance, status. `controller.gd`: instancias por actor, recursos y disponibilidad; ejecuta sólo con Callable inyectado del mundo. `status_effects.gd`: efectos locales sin modificar Balance.
Solicitud futura para integrar daño: evento lógico {skill_id, source_id, target_id, cast_id, effect_index, hit_index, coefficient, kind}. ID único por ejecución/objetivo; daño real calculado una sola vez por adaptador de Balance (no por animación). Para la demo se usa daño entero provisional y no requiere loot/api.gd. Gear, efectos, habilidades y pasivas aportan datos, no llaman directamente a la vida por separado en rama de producción. La precisión/conversión de daño real queda reservada a una decisión de integración. El inventario no aplica atributos aún.

## Gates
Por cada PR: ejecutar pruebas locales de su módulo, regresiones headless existentes y preservar JS. No depender de módulos aún no publicados; para integración futura usar Callable/fixture inyectado, no preloads de archivos inexistentes. Verificar contratos antes de conectar. Luego auditoría Antigravity (Orchestrator Opus 5.5/Neon 4 si disponible), revisión independiente ChatGPT y prueba manual en Windows con GPU. No afirmar aceptación visual o FPS sin medir. Reportar diferencias, no ocultar errores. Revisar ruta, base, commit, pruebas, archivos y riesgo de cada PR.

## Frontera de misiones
ChatGPT posee scripts/quests/. El diario recibe `record(event_id: String, kind: String, target: String) -> int`, con event_id único en la sesión y target ID estable. El evento de derrota se emite desde la autoridad de la arena después del recibo de recompensa; una animación no puede emitirlo nuevamente. Los NPC sólo producen intenciones de diálogo; no conceden economía. Al incorporar guardados debe persistirse progreso y recibos conjuntamente. Los no jugables y los IDs de misiones reales deben proceder del canon, no de la arena de ejercicio.
