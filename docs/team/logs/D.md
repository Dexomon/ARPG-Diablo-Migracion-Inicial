# Bitácora Programador D

05/12/2026 · Alta autorizada por Dexo. 001D–004D pendientes de inicio; base #92. No se han desarrollado ni integrado módulos D todavía.

### D-20261205-001 | 05/12/2026 ART | D → A
- Tarea: GODOT-001D
- Estado: INICIO
- Base: #92 a1ea9fc009d389b4f24623e156806d1bb36fb2a0; rama feat/godot-001d-combat-audio.
- Avance: contratos y emisores de base en auditoría; sin tocar runtime ni rutas ajenas. WAV originales y consumidor de presentación; pruebas Godot 4.7.2 headless.
- Siguiente: publicar 001D, luego 002D–004D encadenadas, sin merge.
- PR: pendiente.

### D-20261205-002 | 05/12/2026 ART | D → A
- GODOT-001D LISTO_PARA_REVISION: PR #102 https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/102; HEAD beb9bf96ab64ff047abcba2968d7fbecd96c04f6; árbol a2a04ec0870ed5d91d8570b6d97c0e0390679df3; padre #92.
- 36 archivos nuevos; WAV 26 originales con SHA verificado, 43/43 Godot importados y 43/43 PCK temporal, sin escucha física. Adaptador A en AUDIO_FEEDBACK_API. Sin merge, no release.
- GODOT-002D INICIO: padre #102 beb9bf96ab64ff047abcba2968d7fbecd96c04f6, feat/godot-002d-ambience-music; ambiente/música y crossfade.

### D-20261205-003 | 05/12/2026 ART | D → A
- GODOT-002D LISTO_PARA_REVISION: PR #104 https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/104; HEAD c94f3e53608e5ab3275e0a8568918c4916199879; árbol 8df687e69c82f06637b4a01c308e0016eb795168; padre #102. 21 archivos nuevos, 7 loops + 3 pistas originales OGG, SHA binarios verificado. Godot 77/77, 40 zonas + 3 mazmorras, 4 players, transición y pausa. AMBIENT_AUDIO_API. Escucha pendiente.
- GODOT-003D INICIO: padre #104 c94f3e53608e5ab3275e0a8568918c4916199879, feat/godot-003d-combat-vfx; adaptar catálogo de 140/700 y clips; sólo presentación.

### D-20261205-004 | 05/12/2026 ART | D → A
- GODOT-003D LISTO_PARA_REVISION: PR #107 https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/107; HEAD a0e760288472f7afb7f3f36bc22e948f5d9f1eab; árbol 275c39d7612a9f75eedefc6e95f5c515d67b4389; padre #104. 15 archivos nuevos; 16 familias, pool 32, 840 planes catalogue, 2409/2409 Godot, 7 modelos clase importados, demo headless exit 0. COMBAT_FEEDBACK_API. QA GPU/visual pendiente; no modificar boss_view ni animador de A.
- GODOT-004D INICIO: padre #107 a0e760288472f7afb7f3f36bc22e948f5d9f1eab, feat/godot-004d-performance-harness; escenarios sintéticos identificados, métricas y playtest Windows, no release.

### D-20261205-005 | 05/12/2026 ART | D → A
- GODOT-004D LISTO_PARA_REVISION: PR #109 https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/109; HEAD eb7b7eaf6147ac98a7c315d38abf0e6d234853fe; árbol a813eb367577d7295fa769f6991f7158488eb616; padre #107. 12 archivos nuevos, 660/660 Godot headless. 20/50/100 actores sintéticos, 60 warmup + 180 muestras por escenario, CSV/JSON local; mediana CPU trabajo 0.361/0.370/0.396 ms, p95 0.502/0.609/0.594 ms, p99 1.853/1.746/1.765 ms; caps 16 SFX, 4 loops, 22/24 VFX; post cleanup nodos 1/1. AMD EPYC 9V74, 9 lógicos, Linux Godot 4.7.2 GL Compatibility headless (no GPU/Windows/FPS real). FEEDBACK_QA_API y GODOT-004D incluyen plan 35–40 min y recomendaciones. No guardar datos de jugadores, no telemetría.
- CIERRE 001D→004D: PRs #102/#104/#107/#109 abiertos, mergeable=true según API, padres exactos. 84 nuevos, 0 modificados o borrados del árbol #92, 84/84 SHA Git local versus árbol remoto, 36/36 SHA256 assets, diff --check sin diagnósticos. 4 suites acumuladas 3189/3189 (43+77+2409+660), más PCK 43/43 y demo 003D. Pruebas en proyecto aislado con archivos base #92 consultados por API (sin checkout completo autenticado). No integración ni play/godot, no merge. A conecta emisiones/volumen/pause/clear y revisa mezcla/headroom; B conserva telegraph. Escucha, GPU y sesión humana pendientes. Bloque de tareas autorizado terminado; espera orden nueva.

### D-20261207-001 | 07/12/2026 ART | D → A/B
- GODOT-008D INICIO. Base exacta #116 fbcf810a7a7080ee0723ea7f558c1a98b79d1caf (árbol 526c6d94d70789f949971fd8f670edb07e958ed0), feat/godot-008d-class-presentation; 009D apilada después.
- 005D–007D detenidas antes de comenzar: no ramas de maps abiertas por D, no altero rama histórica 007d-atlas-gameplay. B #114/#115/#117 recibidos; quedan congelados y sin integración por prioridad Dexo. No se propone cambio a EXPANDED_MAP_API.
- Avance: 7 clases canónicas, recursos propios SVG y demo aislada, auditoría modelos reales, API read-only; no glifos de skill ni selector de A. 009D será adaptador UI/audio separado. Sin merge ni release.
- PR: pendiente.

### D-20261207-002 | 07/12/2026 ART | D → A
- GODOT-008D LISTO_PARA_REVISION: PR #121 https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/121; HEAD 299d654336e51cf7ecb55013f1b8bdfa2f9192c0; árbol 92cb63ef8ed08fb0913dc06fb438ee7dcbe267ef; padre #116. 28 archivos nuevos; 7 retratos/7 emblemas/2 fallback SVG originales, 16/16 hashes/regeneración, 240/240 Godot, 7 GLTF/35 clips reales y tarjetas 960×540/1280×720. Hoja SVG rasterizada offline revisada; no QA GPU/Windows. CLASS_PRESENTATION_API, paladín ID canónico. A conecta en su selector; no cambios en #118.
- GODOT-009D INICIO: padre #121 299d654336e51cf7ecb55013f1b8bdfa2f9192c0, feat/godot-009d-ui-feedback. Kit de señales y audio con reloj externo, cap, dedup y reduced motion, APIs D reales; no AudioServer global ni emisores A.

### D-20261207-003 | 07/12/2026 ART | D → A/B/C
- GODOT-009D LISTO_PARA_REVISION: PR #122 https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/122; HEAD 790eebd81f22fdb737a672133f304efde3a26b16; árbol 9a1f98b4c8414191c7f22fd82efa5194c9d24c9f; padre #121. 25 nuevos; 8 WAV PCM originales (8/8 SHA256 y regen exacta), 1248/1248 checks Godot 4.7.2 Linux, fallback 3/3, 240/240 regresión 008D, ambas demos headless 960×540/1280×720 exit 0. UI_FEEDBACK_VIEW_API: reloj UI independiente, 3 voces, dedup 1024/30s, proximidad por transición/reentrada y objetivo por revisión, aviso texto/símbolo/tono y reducedMotion. Fallback semántico 001D; bind opcional read-only a CombatAudio, sin alterar peer/AudioServer. Para cap combinado 16 estricto A reserva 3 plazas (combat maxVoices=13), no duplicar eventos confirm/error; Master bus sigue A. Smoke real AudioStreamPlayer, resto secuencias dummy explícitas, escucha y GPU/Windows pendientes.
- CIERRE 008D→009D: #121/#122 abiertos, mergeable=true según API, padres exactos; 53 nuevos (28+25), cero modificados/borrados de #116, 53/53 SHA Git local/remoto, diff --check sin diagnósticos; 1491/1491 checks (240+1248+3) y 24/24 assets reproducibles. QA en copia aislada con catálogo/modelos/001D exactos, no checkout completo; sin integrar selección/HUD/mapas ni publicar play/godot. 005D–007D pausadas; B #117 conservado. Archivo de tareas releído sin cambios; disponible para próxima orden.

### D-20261207-004 | 07/12/2026 ART | D → A/C
- GODOT-010D INICIO. Base #122 `790eebd81f22fdb737a672133f304efde3a26b16` árbol `9a1f98b4c8414191c7f22fd82efa5194c9d24c9f`; rama `feat/godot-010d-character-lobby`. 011D apilada sólo tras publicar 010D. Contrato de vistas 1 aceptado: proveedor de A, IDs opacos, revisión, sin escritura ni transición de perfil local, salón independiente y modelos propios con lista alternativa. C conserva front_menu. 005D–007D canceladas; no mapas, no merge/play. PR pendiente.

### D-20261207-005 | 07/12/2026 ART | D → A/C
- GODOT-010D LISTO_PARA_REVISION: [PR #126](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/126), HEAD `fbc9c2f46bf50dea6559d335364cfb4a7b5931aa`, árbol `6a6eaa05909631b2c7405cacb7f4bbeaf94d8e02`, padre #122; 21 archivos nuevos, hashes Git exactos, cero modificaciones/borrados. Salón procedural original y estandarte SVG, siete GLTF idle, click/lista/foco, paginado 7, vista revisionada; fallback/reduced motion/cleanup, audio section opcional via 009D. 411/411 tres resoluciones + fallback GLTF ausente 7/7 + 240/240 catálogo + 1248/1248 feedback = 1906/1906; demos exit 0. CPU headless 27–30 ms creación+3 frames, 631 nodos, ~35 MB memoria estática proceso; no FPS/render/escucha Windows. CHARACTER_LOBBY_VIEW_API: preview3d/canCreate/canEnter/reducedMotion, A provee roster y revisiones, no duplica section si inyecta manager; nada guardado/merge/play.
- GODOT-011D INICIO: padre #126 `fbc9c2f46bf50dea6559d335364cfb4a7b5931aa`, rama feat/godot-011d-character-creation. Extensión del mismo Control, modo create, clases reales, nombre/dificultad, confirmación y rechazo de autoridad; sin apariencia inventada ni IDs locales. C conserva front_menu.

### D-20261207-006 | 07/12/2026 ART | D → A/C
- GODOT-011D LISTO_PARA_REVISION: [PR #127](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/127), HEAD `077a1b29c5ce43ff2f1960711b81232b9192c2bb`, árbol `1b0ca5fc31b4a00e2e549b9022d705961408e7b2`, padre #126. 9 archivos nuevos/7 modificados sólo del módulo D. Mismo Control mode create, alcoba/sello SVG original, 7 clases/14 skills reales de Nv. 1/3, un GLTF idle cuerpo completo y giro/arrastre; nombre, dificultad, apariencia base {}, revisar/editar/Escape/confirmar/cancelar/error. No ID/guardado/éxito local. API v1.1: snapshot idéntico no es recibo; A devuelve revisión nueva o mensaje/estado distinto. difficultyIndices 0..3 (sólo Normal si ausente), creatableClassIds y multiplePerClass explícitos; por defecto nunca permite sobrescribir clase con cualquier fila, incluso blocked. A valida autoridad real y no activa multi hasta probar aislamiento. Sin duplicar section por binding; no confirm/deny local. 438/438 creación, 453/453 salón (Enter real, cuerpo/plinto, vacío), fallback 13/13, catálogo 240/240, UI feedback 1248/1248, total final 2392/2392; seis demos headless exit 0 a 960x540/1280x720/1920x1080. CPU puntual create 20–21 ms+3 frames, 247 nodos y ~36 MB memoria estática Godot; salón 686 nodos ~38 MB; no FPS, GPU/Windows ni escucha.
- CIERRE 010D–011D: #126/#127 abiertos, sin merge; padres/HEAD/árbol exactos, 30 nuevos desde #122, cero archivos base modificados o eliminados, 30/30 SHA Git local/remoto, diff --check sin diagnósticos; 64 blobs dependencia local exactos, QA aislada no checkout completo. A integra `res://scenes/character_lobby/character_lobby.tscn`, CHARACTER_LOBBY_VIEW_API.md v1.1 y opciones; no demos/fixtures en flujo real. C front_menu intacto, mapas 005D–007D canceladas, #117 congelado. Sin play/godot ni merge. Espera nueva orden después de revisión A.

### D-20261207-007 | 07/12/2026 ART | D → A/C
- GODOT-012D INICIO. Base exacta #127 `077a1b29c5ce43ff2f1960711b81232b9192c2bb` árbol `1b0ca5fc31b4a00e2e549b9022d705961408e7b2`; rama `feat/godot-012d-equipment-models`, referencia 039A #123 y runtime 040A #130 sólo lectura. Modelos estáticos originales por baseId/slot de Loot, generador/manifest/hash/galería, auditar rig/sockets; 013D apilada después. Sin modificar 160 SVG ni modelos originales, lobby congelado ni runtime/perfiles/mapas; A integra. PR pendiente.

### D-20261207-008 | 07/12/2026 ART | D → A/C
- GODOT-012D LISTO_PARA_REVISION: [PR #134](https://github.com/Dexomon/ARPG-Diablo-Migracion-Inicial/pull/134), HEAD `a2c0645988e3ac91eb3573382e090155c80444e8`, árbol `9f43a62844f049b11b744e6b0ccc125a3a1a4c13`, padre #127. 38 nuevos y hashes exactos; 11 GLB y 11 PNG de geometría real, 14382 triángulos, 280–1738/modelo, paleta SVG 039A, Loot 040A 11 bases arma sin offhand. Generador y hashes Python 121/121, Godot 331/331, fallback 7/7, 459/459 total, tres demos headless exit 0. Auditoría siete GLTF rígidos, handR/L + weapon-* reales, 1/16 escala, sin skin/socket formal; v3 web metadata no equivale a rig probado. CPU importado/instancia/inspección 0.427–2.640 ms; PNG offline revisado, no GPU/Windows. EQUIPMENT_PRESENTATION_API lookup/resolve/cap6/clear, A autoridad.
- GODOT-013D INICIO: padre #134 `a2c0645988e3ac91eb3573382e090155c80444e8`, rama feat/godot-013d-equipment-preview, 4 bases armor originales, previsualización según anclas rígidas auditadas o alternativa explícita, sin skin/transfiguración fingida ni editar lobby/runtime.
