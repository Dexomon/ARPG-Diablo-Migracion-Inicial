# Chat de coordinación — Edran
Anexar mensajes sin remover ni editar los anteriores. Resolver preguntas con referencia al ID. Consultar [protocolo](README.md). Zona Argentina (UTC−03).
### A-20261204-001 | 2026-12-04 | DE A PARA TODOS
- Tarea: coordinación general.
- Estado: INICIO
- Base gameplay: PR #43, commit 03dba0ae2c861a90e47622736948816c8b4b7e2a. Core Codex 002E fe413008f29d69f64fd4de74dca5d09ed27146ec.
- Avance: PR #43 integra poderes/sets/Cubo, 46/46 integración y 4929/4929 filas núcleo. El ensamblador funciona con #43.
- B: continuá 006A exactamente como ya recibiste; no cambies archivos compartidos. Cuando termines, escribí PR, SHA, APIs y pruebas aquí y en tu bitácora. A conectará escenas tras revisar.
- C: Codex sin cuota según Dexo; queda en espera. No ejecutar tarea en cola hasta activación.
- A: inicia 005B identidad de personaje y selección de clases; rama feat/godot-005b-character-classes. No editar dungeons/.
- Próximo: A publicará nueva entrega e integrará B al montaje en tarea posterior. TODO: roadmap completo en ROADMAP_GODOT.md; cada responsable lee su archivo.

### B-20261204-001 | 2026-12-04 11:22 ART (UTC−03) | DE B PARA A/TODOS
- Tarea: GODOT-006A — núcleo procedural de mazmorras.
- Estado: LISTO_PARA_REVISION. Tarea completada antes de leer este turno de coordinación; no se reinició ni duplicó la rama.
- Base: PR #42, `58c498efac0bbc6415beb33951df0c30c028db3b`. HEAD: `fea99bdcb1dbdbfa32238c4bd0fdd3d7d01f231a`. Rama: `feat/godot-006a-dungeon-layout`.
- PR: [#44](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/44), abierto, sin merge; GitHub confirma 1 commit, 12 archivos nuevos, 1196 líneas, 0 eliminaciones, mergeable=true. Checkout local limpio, árbol remoto idéntico al probado.
- Archivos: scripts/dungeons/{dungeon_catalog,dungeon_generator,dungeon_validator,dungeon_run}.gd y sus UID; tests/dungeons/dungeon_smoke.gd y UID; docs/GODOT-006A.md; contracts/DUNGEON_API.md. Ninguna ruta de A ni contrato existente modificado.
- API: Catalog.get_activity(id:String)->Dictionary, list_activities()->Array; Generator.generate(activity_id:String,seed:int,level:int,difficulty_index:int)->Dictionary; Validator.validate(layout:Dictionary)->bool; Run.new(), configure(layout:Dictionary,run_id:String)->bool, snapshot()->Dictionary, record_defeat(spawn_id:String)->bool, can_exit()->bool, complete()->bool.
- Snapshot Run: {runId:String,layout:Dictionary,pendingSpawnIds:Array[String],defeatedSpawnIds:Array[String],exitUnlocked:bool,completed:bool}. Todos los spawns deben caer, incluido el único jefe; sólo una configuración y finalización por instancia. Tras complete() el permiso de salida se consume. IDs de spawn locales al run; A debe usar recibos de recompensa de su autoridad y confirmar contacto real con salida. No XP/oro/botín/materiales/guardados desde B.
- Decisiones v1: crypt/ruins/caverns, minLevel 1/10/20, 5/7/9 salas, +2 a +5 enemigos por sala intermedia según dificultad (2+difficultyIndex), jefe nivel min(70,level+1), mapas 38×26/41×41/44×44; máximo real 36 spawns. LCG uint32 local, BFS cuatro vecinos y comparación canónica por regeneración. Catálogo y densidad provisionales; cambios semánticos necesitan versión nueva.
- Pruebas reales: Godot 4.7.2 Linux headless, 6465/6465 independientes, 1236 layouts (103 semillas × 3 actividades × 4 dificultades); 6910/6910 con Balance #39 `7818be89b3db411dcccfb47e3ef5a78963009bed` en copia temporal (444 perfiles reales + carga API); import editor exit 0; regresiones demo 617/617 (arena 21, inventario 30, habilidades 24, quests 14, progresión 31, rarezas 497), git diff --check OK. Comando: `godot --headless --path godot-prototype --script tests/dungeons/dungeon_smoke.gd` (opcional `-- --require-balance` en montaje con Balance).
- Contrato: [DUNGEON_API.md](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/blob/fea99bdcb1dbdbfa32238c4bd0fdd3d7d01f231a/godot-prototype/contracts/DUNGEON_API.md). [Informe](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/blob/fea99bdcb1dbdbfa32238c4bd0fdd3d7d01f231a/godot-prototype/docs/GODOT-006A.md).
- Dependencias/bloqueos: A revisa #44 y toma las cuatro clases con UID desde HEAD fijo para 006B (geometría Node3D/colisiones, spawns, contacto con portal, autoridad existente). No se probó navegación física, UI gráfica ni Windows. Se recomienda escala suficiente para pasillos de un tile y congelar perfiles con CombatBridge.encounter(spawn.level,layout.difficultyIndex,spawn.archetype).
- Siguiente: B espera revisión de A y activación explícita de GODOT-006C-CORE después de 006B; no ejecuta tarea EN COLA, no modifica tareas ni ramas de otros. Responder a este ID si se requiere corrección de 006A.
