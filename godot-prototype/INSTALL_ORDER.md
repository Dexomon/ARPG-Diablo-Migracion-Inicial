## GODOT-031A — campaña piloto
J abre diario. E en Herrería, Tienda, Gremio o Templo (Refugio); E en NPC/salida. Seguí los objetivos en orden. Avance técnico hasta élites Acto I (bloqueo de catálogo; no campaña completa). Diario sólo sesión; perfil v3 intacto. QA y oráculo de Resonancia: [GODOT-031A](docs/GODOT-031A.md).

# GODOT-025A — las 140 habilidades y 700 variantes de runas

Grimorio K pausado, seis ranuras 1–6; dos cargas secuenciales (1–2), canalización manteniendo la tecla, orbitales, marcas detonantes, búmeran, baliza de retorno, contagio, embestida y siete definitivas de nivel 70. Todas las habilidades y runas del catálogo tienen adaptador inicial. Guardados v3 intactos, no nueva matemática permanente. 7 runas sin campo base en legacy se adaptan explícitamente; ajuste visual/balance y juego natural pendientes. Consultar [informe GODOT-025A](docs/GODOT-025A.md) y [contrato](contracts/SKILL_EXECUTION_API.md). Actualizar desde play/godot con Fetch/Pull, sin copiar scripts individualmente.

---

# GODOT-024A — habilidades avanzadas y filtro de mochila

108 habilidades y 534 runas con ejecución piloto; 140/700 especificadas. K Grimorio, 1–6, I filtros visuales de rareza/ranura. No se venden ni destruyen objetos por filtrar. Guardados v3 intactos. Nuevos núcleos: propuesta Atlas, alijo, presets, ambientación/bestiario/jefes/exploración B. Núcleo no equivale a sistema jugable. Ver [entrega y pruebas](docs/GODOT-024A.md) y contratos. Actualizá desde play/godot; no pegar archivos a mano.

---

# GODOT-013D — Grimorio de Edran

K abre el grimorio pausado, 1–6 usan las seis ranuras, F ataque y Q poción. 140 habilidades y 700 runas del legacy catalogadas, piloto ejecuta 23 habilidades y 18 variantes; el resto se marca pendiente. Perfil v3 conserva guardados v1/v2 y añade las builds. Modelos v2 originales asociados a siete clases y 21 criaturas; Guerrero conserva v3. Campaña, interiores, endgame y efectos avanzados son núcleos todavía no conectados. [Informe](docs/GODOT-013D.md) · [Auditoría](docs/ARPG_DESIGN_AUDIT.md). Instalar con play/godot, no pegar scripts individualmente. Nuevos scripts integration/skill_authority.gd, integration/skill_runtime.gd, ui/skill_panel.gd, scripts/skill_core/ y pruebas tests/ui/skill_gameplay_smoke.gd.

---

# GODOT-012C — criaturas y estadísticas

E desde Refugio al mundo: 79 variantes regionales, ataques con aviso coherente (cercano/arco/línea/círculo), nombres/vida del enemigo próximo en pantalla, F1 ficha modal de 21 estadísticas, recursos por clase y barra de habilidades con costo/recarga real. Dos modelos existentes y fallback tintado para otros. Sin cambiar stats matemáticos, guardados o efectos de pasivas. Consultar [informe](docs/GODOT-012C.md) y [matriz de migración](docs/LEGACY_MIGRATION_MATRIX.md). Usá el proyecto ensamblado/actualización play/godot; no copiar por partes. Nuevas rutas scripts/integration/encounter_attack.gd, scripts/encounter_core/, scripts/passive_qa/, scripts/ui/character_sheet.gd, tests respectivos y UIDs, más arena/enemy/hud/controller/start_menu actualizados.

---

# GODOT-007D — Atlas de Disciplinas

L abre el Atlas gráfico (120 nodos, 7 raíces, 9 disciplinas), seleccioná nodo para cotizar ruta/asignar/reembolsar; puntos por nivel actual, planificación y maestrías. Sin efectos de combate ni joyas pasivas aún. Guardados v1 migran a v2 al próximo checkpoint, conservando slot anterior. No retroceder a versiones antiguas. [Informe](docs/GODOT-007D.md). Nuevas dependencias: scripts/passives/ de C, scripts/integration/passive_authority.gd, scripts/ui/passive_{graph_view,panel}.gd y UID. Actualizar con Pull en play/godot.

---

# GODOT-011C — Mundo de Edran

Refugio: E junto al arco Camino al mundo (W del minimapa), elegí acto y confirmá. G mapa gráfico. Cinco actos con 35 zonas procedurales; niveles mínimos técnicos 1/15/29/43/57. Las entradas físicas conectan zonas, conservan personaje y derrotas dentro de una expedición. Regresar a Refugio finaliza expedición; R tras derrota. Los nuevos mapas tienen geometría y enemigos provisionales, no historia de campaña ni interiores aún. [GODOT-011C](docs/GODOT-011C.md). Se incluyen region_core de B, adapter region_scene_bridge.gd y scripts/world/region_{view,minimap,panel,atlas_map}.gd más UID. Actualizar play/godot con Pull.

---

# GODOT-013A — Menú principal y pausa

F5 ahora abre el menú de personajes; elegir clase y Comenzar/Continuar aventura. Perfil validado por clase, opciones de volumen y pantalla, guía de controles. Dentro del juego Esc abre pausa (o cierra el menú actual); regreso al menú principal con confirmación y guardado cuando habilitado. No cambia archivos de personaje. `--direct` salta el menú inicial; `--demo` y `--training` conservan acceso directo de pruebas. Nuevos archivos `scenes/start_menu.tscn`, `scripts/ui/{start_menu,pause_menu,profile_summary,menu_settings}.gd` y .uid. Ver [GODOT-013A](docs/GODOT-013A.md).

---

# GODOT-011A — Refugio inicial y comparación de equipo

Inicio en refugio seguro con minimapa, puertas físicas y servicios; E interactúa, H vuelve desde el entrenamiento. I compara DPS básico, vida, resistencia y armadura (antes/después, +++/---/=); T/C/P/N/M mejorados por B. Todos los menús modales pausan. Cripta Nv. 1, Ruinas Nv. 10, Cavernas Nv. 20. Los cinco actos del catálogo siguen pendientes de integración física. [Informe](docs/GODOT-011A.md).

Instalar por ensamblador o actualizar play/godot con Fetch/Pull. Nuevas rutas: `scenes/refuge_start.tscn`, `scripts/world/refuge_view.gd`, `refuge_map.gd`, `scripts/ui/item_symbols.gd`, `secondary_menu_style.gd`, y sus .uid; conservar arena y dependencias del orden acumulado.

---

# Actualización GODOT-010A — interfaz y combate

En esta entrega **I/T/P/C/N/M** pausan la simulación real mientras el menú está abierto; Escape cierra. F1 muestra detalles del personaje y controles de guardado. Los ataques ya no se cancelan al recibir daño no letal; los números sobre actores indican HP aplicado (Fallo si no hay impacto). Inventario de casillas y equipo separados. [Informe de cambios y pruebas](docs/GODOT-010A.md). Los menús secundarios serán actualizados por B; los párrafos previos sobre ausencia de pausa quedan históricos.

---

# Instalación de Edran en una sola carpeta — PREALFA COMPLETA DE PRUEBAS (#47 + #49)

**Recomendado para Dexo:** no pegues GDScript archivo por archivo en el editor. Descargá la rama completa y usá el ensamblador nuevo: copia gameplay + Balance + Loot reales + Gemas + Economía + modelos originales a una carpeta NUEVA, con todas las rutas `res://` intactas. No modifica tu proyecto personal, ni fusiona ramas de GitHub.

1. En GitHub Desktop: Fetch origin; seleccioná `test/godot-prealpha-completa`; Pull origin.
2. Desde la raíz de ese repositorio abrí PowerShell o terminal. Node.js debe estar disponible; el script detecta también Git de GitHub Desktop.
3. Ejecutá (elegí otro nombre si ya existe la carpeta):
   ```powershell
   node godot-prototype/tools/assemble-project.mjs --output "../Edran-Godot"
   ```
4. Abrí Godot → Importar → seleccioná `Edran-Godot/project.godot` → F5. Los archivos y las escenas ya están conectados. No hay que asignar scripts a mano. Si preferís probar con cápsulas, agregar `--without-assets`.
5. El montaje fija Codex 002E fe413008 (incluye #39 Economía, #37 Gemas, #35 Loot y #31 Balance) y habilita Loot 2.0 de forma explícita. Presioná C para abrir Cubo y consultar poderes/sets (recetas al nivel 70 y Maestro; dos clics para confirmar). Presioná T para abrir el taller de entrenamiento: huecos, gemas, estrellas, encantamiento, reforja, fabricación y reciclaje. I abre el inventario, E recoge el botín. Activa combate calibrado: daño, defensa, APS, XP e ingresos por enemigo con las fórmulas publicadas. F6 guarda personaje, F9 carga último checkpoint válido, P abre Paragon, F7/F8 eligen la próxima dificultad y R inicia otra expedición guardando personaje. Se conservan equipo, mochila, gemas, mejoras, wallet, nivel, XP y puntos Paragon; posiciones, enemigos, quests, vida y pociones se reinician. Usá --training para Loot real con combate anterior, --demo para demo completo o --no-save para calibrado descartable. N abre el selector de siete personajes en modo calibrado. Elegí una clase y confirmá dos veces; se guarda el personaje actual y se inicia una expedición de la clase elegida, cargando su propio archivo si existe. 1 y 2 lanzan sus dos habilidades de entrenamiento. M abre expediciones: Cripta Nv. 1, Ruinas Nv. 10, Cavernas Nv. 20. Elegí y confirmá dos veces; el mapa 3D procedural conserva personaje/equipo/oro. F7/F8 fijan la próxima dificultad. Derrotá a todos los enemigos y al jefe, recogé el botín y acercate a la salida verde (E). El minimapa muestra el terreno, jugador y portal. R dentro de mazmorra abre confirmación de abandono (si derrotado R regresa); M permite abandonar. N y F9 requieren volver a arena; F6 guarda sólo personaje. El progreso en la mazmorra y el botín sin recoger son transitorios. Recursos iniciales del taller y coeficientes de habilidades experimentales; sin tormentos ni fisuras todavía. El manifiesto `INSTALL_MANIFEST.json` contiene SHA de gameplay, core y hashes de archivos.

En esta rama de pruebas se incluyen también los 30 archivos originales de B de #46/#48/#49 (activities, world_core, quest_core y tests/contratos). NO tienen integración física nueva: se pueden probar sus núcleos de forma automatizada, no jugar las 40 zonas, fisuras ni los 8 pilotos todavía. M sólo abre las tres mazmorras de #47.

## Orden de dependencias de la entrega acumulada (alternativa manual)

| Orden | Rutas a copiar preservando directorios |
|---|---|
| 1 | `project.godot`, `assets/models/` (opcional), los .uid junto a sus .gd |
| 2 | Codex #31: `balance/curves.gd`, `combat.gd`, `character.gd`, `power.gd`, `encounter.gd`, `rotation.gd` |
| 3 | Codex #35: `loot/catalog.gd`, `random.gd`, `rules.gd`, `api.gd` |
| 3b | Codex #37: `loot/gem_rules.gd`, `gem_sockets.gd`, `gem_workshop.gd`, `gems_api.gd` |
| 3c | Codex #39: `loot/economy_history.gd`, `loot/economy_api.gd` |
| 3d | Codex 002E: `loot/resonance_catalog.gd`, `powers_api.gd`, `sets_api.gd`, `cube_state.gd`, `cube_api.gd` |
| 4 | `scripts/input_actions.gd`, `health.gd`, `combat.gd`, `visual.gd`, `session.gd` |
| 4b | `scripts/character/class_catalog.gd` (IDs de clase, definición y ruta de perfil) |
| 5 | `scripts/progression/reference_data.gd`, `reference.gd`, `progression.gd`, `stats.gd`, `balance_bridge.gd` |
| 5b | `scripts/progression/paragon_allocation.gd`, `paragon_panel.gd` |
| 6 | `scripts/integration/loot_bridge.gd`, `reward_issuer.gd`, `equipment_stats.gd`, `item_inspection.gd`, `gem_bridge.gd`, `combat_bridge.gd`, `resonance_bridge.gd` |
| 7 | `scripts/items/catalog.gd`, `item.gd`, `loot_odds.gd`, `inventory.gd`, `rewards.gd`, `pickup.gd`, `chest.gd`, `inventory_panel.gd` |
| 7b | `scripts/workshop/workshop_authority.gd`, `scripts/workshop/workshop_panel.gd`, `cube_panel.gd` |
| 8 | `scripts/abilities/catalog.gd`, `status_effects.gd`, `controller.gd`, `targeting.gd`, `feedback.gd`; `scripts/quests/catalog.gd`, `journal.gd`, `dialogue.gd`, `npc.gd` |
| 8b | `scripts/character/character_profile.gd`, `profile_store.gd`, `class_panel.gd` |
| 8c | Núcleo B #44 (fea99bd): `scripts/dungeons/dungeon_catalog.gd`, `dungeon_generator.gd`, `dungeon_validator.gd`, `dungeon_run.gd` |
| 8d | `scripts/integration/dungeon_scene_bridge.gd`, `scripts/world/dungeon_view.gd`, `dungeon_portal.gd`, `dungeon_panel.gd`, `dungeon_minimap.gd` |
| 8e | `scripts/activities/`, `scripts/world_core/`, `scripts/quest_core/` (núcleos B puros y pruebas, no integrados en escenas) |
| 9 | `scripts/player.gd`, `enemy.gd`, `hud.gd`, `arena.gd`, escena `scenes/arena.tscn` |
| 10 | `tests/`, `tools/`, `contracts/`, `docs/` (pruebas y mantenimiento) |

Copiá todos juntos a una carpeta nueva antes de abrir Godot. Para activar modo real sin ensamblador, añadir `[edran]` con `loot2_enabled=true` y `calibrated_combat=true` en project.godot una sola vez, sólo después de reunir #31/#35/#37/#39/002E y esta rama. Para volver a demo puede ejecutarse `godot --path Edran-Godot -- --demo`. No copiar la caché .godot. El ensamblador fija la revisión 002E fe413008 ya comprobada; no incluir cabezas de ramas nuevas sin probarlas.

---

**Guardados:** Godot escribe en `user://edran-character/profile_0.json` y `profile_1.json`. En Windows normalmente dentro de la carpeta de datos de la aplicación Godot; usá Proyecto → Abrir carpeta de datos del usuario. El montaje no copia, borra ni modifica esos archivos. Si ambos checkpoints son incompatibles/dañados, el juego preserva los archivos y bloquea guardado. La recuperación alterna dos slots con checksum, no es un sistema anti-cheat ni un guardado de toda la expedición.

Cada clase nueva conserva sus dos slots en `user://edran-character/class-<id>/` (paladín usa `class-paladin` en disco); el Guerrero conserva exactamente su carpeta previa. El selector elige Guerrero al iniciar el proceso, permite volver a cualquier clase durante la sesión y no comparte equipo, oro o progreso entre clases. Con --no-save el selector advierte que se descarta la sesión. Demo y entrenamiento conservan únicamente Guerrero. Solo Guerrero usa el modelo publicado: otras clases tienen cápsulas de color diferenciadas. Las habilidades son de entrenamiento, no la migración del SK original.

Los perfiles de #42 se migran de forma compatible a Cubo vacío, sin alterar el resto del personaje. Un perfil con Cubo no se carga con el núcleo antiguo: preservar archivos, no degradar el schema. Powers/sets son identidades derivadas de los originales y no se serializan como fuentes duplicadas.

## Mazmorras jugables (006B)
Los doce archivos del PR #44 se incluyen intactos en esta rama; no descargar ni fusionar #44 por separado. Las tres actividades se generan con uint32 y cuatro dificultades básicas. Al entrar/salir se reinician HP, pociones y combate, no equipo ni progreso. Con --no-save el personaje sigue en memoria entre arena/mazmorra; cerrar el juego descarta la partida. No hay aún fisuras/contratos jugables, navegación de multitudes avanzada ni modelos de mazmorra finales. [Informe y pruebas](docs/GODOT-006B.md).

## Historial de instalación de lotes previos
# Orden de instalación — GODOT-001 + 002B-pre
La ruta recomendada es abrir el proyecto completo: no copiar scripts sueltos ni reemplazar tu proyecto personal.
1. En GitHub Desktop: Fetch origin, seleccionar `feat/godot-002b-inventory-loot`, Pull origin.
2. Abrir `godot-prototype` desde el Explorador. En PowerShell de esa carpeta ejecutar `powershell -NoProfile -File .\prepare-assets.ps1`. Si no tenés modelos, el prototipo usa cápsulas.
3. En Godot (Steam), Importar `godot-prototype/project.godot`; F5.
4. Probar WASD, Shift, Space, F/clic, Q, E (recoger/abrir cofre), I (inventario), R. El equipo todavía no modifica atributos.
5. No copiar el directorio .godot (caché). No modificar el repositorio web. Si querés preservar tu proyecto personal, importá esta copia por separado.

## Alternativa: copiar manualmente a una carpeta NUEVA
Copiar manteniendo las rutas `res://`, no asignar cada script a un nodo manualmente.
Orden de dependencias:
1. `project.godot` y carpetas `scripts/`, `scripts/items/`, `scenes/`, `tests/`, `tests/fixtures/`, `assets/models/`.
2. `scripts/input_actions.gd`, `health.gd`, `combat.gd`, `visual.gd`, `session.gd`.
3. `scripts/items/catalog.gd`, `item.gd`, `loot_odds.gd`.
4. `scripts/items/inventory.gd`, `rewards.gd`.
5. `scripts/items/pickup.gd`, `chest.gd`, `inventory_panel.gd`.
6. `scripts/player.gd`, `enemy.gd`, `hud.gd`.
7. `scripts/arena.gd` y `scenes/arena.tscn`: la escena instancia los módulos.
8. `prepare-assets.ps1` (requiere el repo completo), modelos GLB/GLTF o respaldo automático.
9. `tests/smoke.gd`, `tests/inventory_smoke.gd`, `tests/loot_odds_smoke.gd`, `tests/fixtures/loot-odds.json`, `tools/loot-odds-fixtures.mjs`. Copiar también los .uid asociados cuando existan.
10. Abrir Godot y esperar el análisis de scripts; F5.

## Pruebas del PR
Godot 4.7.2 headless: 21/21 regresiones con cápsulas, 30/30 inventario (incluye 7 clases, cofre y recogida), 497/497 contextos de probabilidad contra los módulos JavaScript de la base. El modelo real se verificó en el PR #30, no se volvió a importar en este PR. Verificación visual y GPU física pendiente.
```sh
godot --headless --path godot-prototype --fixed-fps 60 --script tests/smoke.gd
godot --headless --path godot-prototype --fixed-fps 60 --script tests/inventory_smoke.gd
godot --headless --path godot-prototype --script tests/loot_odds_smoke.gd
node godot-prototype/tools/loot-odds-fixtures.mjs
```

## Contratos y límites
- `godot-demo-1` es un esquema de objetos provisional. No se puede importar como Loot 2.0 real.
- Inventario de 24 espacios, compatibilidad por clase y nivel, intercambio atómico, copia defensiva, no regalos duplicados y cofre de un solo uso por sesión.
- La lista de 17 bases y 7 clases proviene de 007D. Las probabilidades de rareza (incluida elegibilidad de primordial) y ancestral son una migración parcial con fixtures JS. No genera afijos, calidad, sockets o presupuestos. El drop de la arena es demostrativo y no consume estas probabilidades.
- Inventario y cofre no persisten entre sesiones. El inventario no pausa el combate. No existen estadísticas reales de equipamiento aún. No se modifica el saldo/origen de recompensas de GODOT-001.
- PR apilado sobre #30, independiente de la migración de Balance de Codex. Tras aprobar la paridad de 002A: portar presupuestos, RNG versionado y generación/validación completas; luego conectar equipo y daño, con regresiones de ambos PR.

## Extensión GODOT-003A (habilidades)
Después de los módulos base y antes de `player.gd`, copiar `scripts/abilities/catalog.gd`, `status_effects.gd`, `controller.gd`, `targeting.gd`, `feedback.gd`. Usar las versiones nuevas de `player.gd`, `input_actions.gd` y `hud.gd`. Copiar también `contracts/INTEGRATION.md` y `tests/abilities_smoke.gd`. La escena sigue siendo arena.tscn. Abrir el proyecto desde la rama feat/godot-003a-active-skills para obtener las entregas #30 y #32 y esta ampliación; Balance de #31 se integrará después, no es una dependencia en ejecución.

Teclas: 1 Barrido, 2 Guardia. Los valores son provisionales, sólo el guerrero está conectado a la arena. Otras seis clases tienen fichas de prueba, no se afirma que sus habilidades canónicas estén migradas. El barrido aplica un impacto inmediato lógico; su anillo sólo es feedback y la forma efectiva es un arco con línea de visión. Guardia reduce daño demo 50% por dos segundos sin apilar. No hay animación exclusiva de habilidad ni daño real Balance. Recursos y enfriamientos por actor.

Pruebas Godot 4.7.2 headless, sin recursos opcionales: 24/24 nuevas de habilidades, 21/21 arena, 30/30 inventario, 497/497 probabilidades. Se requiere aceptación gráfica y pruebas con todos los activos en PC.
```sh
godot --headless --path godot-prototype --fixed-fps 60 --script tests/abilities_smoke.gd
```

## Extensión GODOT-008A (misiones)
Copiar `scripts/quests/catalog.gd`, `journal.gd`, `dialogue.gd`, `npc.gd` antes del nuevo `arena.gd` y `hud.gd`. Copiar la versión nueva de `tests/inventory_smoke.gd` y `tests/quest_smoke.gd`. La rama feat/godot-008a-quest-training incluye los lotes anteriores de ChatGPT y es la recomendada para probar el gameplay. E interactúa con el instructor; vencer a tres esqueletos, al jefe y regresar completa la misión de entrenamiento. Misión no canónica y sin premio adicional. Sin guardado persistente. Pruebas headless: 14/14 misiones, 30/30 inventario, 24/24 habilidades, 21/21 arena; 497/497 rarezas del lote anterior (módulo sin cambios).

## Extensión GODOT-004A (progresión del personaje)
Rama `feat/godot-004a-character-progression`, apilada sobre #34. Es la rama de gameplay de esta entrega, independiente de #31/#35 (no incluye esos PR).
- Copiar primero `scripts/progression/reference_data.gd`, `reference.gd`, `progression.gd`, `stats.gd` y `balance_bridge.gd` con sus .uid.
- Usar las versiones de `scripts/player.gd`, `scripts/arena.gd` y `scripts/hud.gd` de esta rama; copiar `tests/progression_smoke.gd` y su .uid y `tools/progression-reference.mjs`.
- F5 en Godot. El personaje comienza en nivel 1. Cada esqueleto da 600 XP de ejercicio y el jefe da 1.200; al matar tres esqueletos se llega a nivel 2. El HUD presenta XP y estadísticas de referencia sin equipo. El inventario usa el nivel real de la sesión. R reinicia también la progresión; no hay guardado.
- Las tasas de recompensa son exclusivamente provisionales. No se altera vida/daño de combate por equipo ni por atributos todavía. La referencia incluye todos los niveles 1–70 y un intervalo Paragon acotado; para rangos arbitrarios se necesita el proveedor de Balance de #31. Sólo el guerrero es jugable; las siete clases cuentan con estadísticas de referencia.
- Godot 4.7.2 headless:
```sh
godot --headless --path godot-prototype --fixed-fps 60 --script tests/progression_smoke.gd
node godot-prototype/tools/progression-reference.mjs
git diff --exit-code -- godot-prototype/scripts/progression/reference_data.gd
```
- En copia de integración que contenga también `balance/` de #31, añadir `-- --require-balance` al comando Godot. No copiar `balance/` a esta rama ni sustituir los módulos de Codex. Ver detalles en `docs/GODOT-004A.md`.

## GODOT-028A
Usar distribución play/godot completa. Si se ensambla manualmente: copiar world_presentation_view, world_presentation_core y sus contratos; integration/region_population.gd y region_scene_bridge.gd; world/region_view.gd, region_minimap.gd, local_region_panel.gd; versiones de enemy.gd, input_actions.gd, arena.gd y todos .uid. Las vistas campaign_view, collection_view, boss_view también se incluyen sin modificar (conexión posterior). Ejecutar region_gameplay_smoke, region_world_tour_smoke y encounter_gameplay_smoke con --calibrated --no-save. No alterar layout canónico. Ver contracts/REGION_EXPANSION_API.md.

## GODOT-029A (arte y verificación)
Distribución completa play/godot: copiar assets/edran_world_detail/ (12 GLB y manifiestos), scripts/world_detail/ (detail.gd, terrain.gdshader y UIDs) antes de scripts/world/{refuge_view,region_view,region_minimap}.gd y enemy.gd. Tests/world_detail, tools/world_detail, docs/ y contrato WORLD_DETAIL_API. Godot importa los GLB al abrir. Blender sólo para regenerar; no dependencia del jugador. Ver docs/GODOT-029A.md. Requiere QA de GPU Windows.

## GODOT-030A
Usar play/godot completo. Para montaje manual desde fuente, copiar primero scripts/{open_world_content,regional_event_core,discovery_view,interior_entrance_view}/ con contratos y UIDs B, luego scripts/integration/regional/, region_scene_bridge.gd, world_detail/detail.gd, world/{region_view,region_minimap,local_region_panel}.gd y arena.gd. Añadir tests/regional_gameplay/ y tests B correspondientes. Mantener GLB 029A y Balance/Loot existentes. Pruebas con --calibrated --no-save; ver docs/GODOT-030A.md.
