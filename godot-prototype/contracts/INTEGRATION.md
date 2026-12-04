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

## Frontera de progresión (GODOT-004A)
Propiedad ChatGPT: `scripts/progression/`, pruebas de gameplay y enlace con arena/HUD. La entrada `grant(event_id: String, amount: Variant) -> Dictionary` acepta sólo XP finita positiva y un ID de recompensa único; conserva fracciones, nivel 1–70, excedente y rango Paragon. No consulta animaciones ni genera oro u objetos. La autoridad de la arena registra primero su recibo de derrota y entrega una única concesión de XP. En producción, el contexto del encuentro y la recompensa deberán validarse antes de emitirla y su registro persistirse junto a los otros recibos; esta demo no guarda nada. El máximo de 4.096 ascensos por llamada es una protección, no un tope de rango.

`balance_bridge.gd` permite configurar explícitamente un proveedor de umbral (`required(phase,index)`) y el evaluador (`evaluate(cls,level,modifiers,paragon,base_aps)`) de #31 sin modificar ni precargar sus archivos en la rama aislada. `reference_data.gd` es una tabla generada por JS 007A/007C2, no una segunda implementación de Balance. Incluye 69 umbrales de nivel, 65 umbrales Paragon (rango actual 0–64) y 14 estadísticas base sin equipo para las siete clases y 70 niveles. Si no existe umbral siguiente, la concesión se rechaza íntegramente. Para rango mayor se requiere el proveedor real, probado en copia combinada. En referencia no se aceptan modificadores, APS personalizados ni asignaciones Paragon.

`stats.gd` recibe contribuciones verificadas por sus propios módulos, conserva proveniencia de entrada y delega los topes al evaluador #31. No transforma objetos provisionales en atributos reales. La restricción de vista previa de un punto asignable por rango Paragon es propuesta de seguridad (no se activa UI ni economía de puntos); no define todavía reglas de reseteo o asignación canónicas. Atlas, gemas, poderes, sets, equipo y efectos deberán emitir fuentes identificadas y validadas antes de entrar a Balance. Vida y daño de la arena continúan provisionales hasta decidir la conversión numérica y el contrato de combate.

## Frontera integrada GODOT-002B-INTEGRATION
El detalle normativo de claves, tipos, rutas y próxima interfaz de gemas está en [PARALLEL_API.md](PARALLEL_API.md). Mantener la API pública de #35 y validar el equipo antes de agregar contribuciones de #31. El adaptador de ChatGPT utiliza carga dinámica: modo demo predeterminado de la rama aislada; modo loot2 explícito en montaje combinado; si faltan dependencias, modo unavailable sin botín ficticio. Los objetos canónicos no se convierten a godot-demo-1. Gemas/engarces #37 confirmados y puente aislado probado; no se activa taller en escena ni se llama a un módulo ausente.
