# Auditoría de integración y regresión de Edran — GODOT-029A
Base de gameplay #81; versión jugable 028A, ensamblado de prueba 029A con GLB. 05/12/2026 ART.

## Método
Se verificaron 614 hashes del release anterior desde checkout; se importaron modelos con editor headless y se copiaron sólo fixtures de oráculo a directorio QA aislado. No se modificaron pruebas existentes para aprobar. 161 scripts gameplay/core parsean individualmente; búsqueda literal de rutas res:// y relativas no encontró rutas inexistentes. Grafo literal de escenas/scripts/shader/núcleos 165 nodos, 113 alcanzables desde start_menu.tscn, 40 scripts no alcanzados literalmente (cargas dinámicas, tests y módulos no activos; no prueba de inutilidad). No afirmar ejecución por existencia de script.

Primera corrida genérica: 49/68. Los fallos surgieron por assets sin importar, modos demo/training requeridos, --no-save incorrecto en test de perfiles y oráculos que requieren un único argumento. Reimportación y reejecución con flags por suite: 69/69 en ensamblado final de entorno, + guardian 11/11. No se cambió código para ocultar fallos. Los conjuntos de pruebas existentes de Atlas documentan 4 fronteras JS/Godot discrepantes: null-jewels, null-revision, non-string-removal, trailing-comma; el test de frontera reporta esas diferencias con exit 0. C 032C debe investigar si afectan los adaptadores de perfil reales; no alterar serialización ahora.

## Inventario de pruebas ejecutadas
| Suite | Resultado (última línea) |
|---|---|
| tests/abilities_smoke.gd | OK · ABILITIES_SMOKE: 24/24 |
| tests/activities/activity_smoke.gd | OK · ACTIVITY_SMOKE: 27985/27985, 0 fallos; 1554 catálogos de cinco ofertas; 876 comprobaciones core. |
| tests/asset_core/asset_smoke.gd | OK · ASSET_CORE: 2636 checks; 0 failures; 21/79 mapped |
| tests/balance/parity.gd | OK · Casos por operación { "reference_power": 70, "xp_unit": 70, "level_xp": 69, "budget": 130, "difficulty": 24, "enemy": 168, "reward": 168, "attack": 168, "ttk": 168, "defense": 168, "paragon_xp": 7, "bonus": … |
| tests/boss_core/boss_smoke.gd | OK · BOSS_CORE: 1542 checks; 0 failures |
| tests/boss_view/telegraph_smoke.gd | OK · BOSS_VIEW: 12684/12684 |
| tests/build_core/test.gd | OK · BUILD_PRESETS 63/63 |
| tests/calibrated_combat_smoke.gd | OK · CALIBRATED_COMBAT: 28/28 |
| tests/campaign_core/campaign_smoke.gd | OK · CAMPAIGN_CORE: 663 checks; 0 failures |
| tests/campaign_view/journal_smoke.gd | OK · CAMPAIGN_VIEW: 45/45 |
| tests/character_profile_smoke.gd | OK · CHARACTER_PROFILE: 24/24 |
| tests/class_selection_smoke.gd | OK · CLASS_SELECTION: 140/140 |
| tests/class_switch_smoke.gd | OK · CLASS_SWITCH: 8/8 |
| tests/collection_core/collection_smoke.gd | OK · COLLECTION_CORE: 653 checks; 0 failures; 153 entries |
| tests/collection_view/collection_smoke.gd | OK · COLLECTION_VIEW: 443/443 |
| tests/combat_ui_smoke.gd | OK · COMBAT_UI: 24/24 |
| tests/dungeon_disposable_smoke.gd | OK · DUNGEON_DISPOSABLE: 5/5 |
| tests/dungeon_gameplay_smoke.gd | OK · DUNGEON_GAMEPLAY: 46/46 |
| tests/dungeons/dungeon_smoke.gd | OK · GODOT-006A: 6910 comprobaciones aprobadas, 0 fallidas; 1236 layouts válidos ensayados. |
| tests/effect_core/test.gd | OK · effect failures=0 |
| tests/encounter_core/encounter_smoke.gd | OK · ENCOUNTER_CONTENT: 72424/72424, 0 fallos; 79 criaturas, 7 patrones, 420 layouts, 284 semillas, 11220 spawns, 79 variantes observadas. |
| tests/encounter_gameplay_smoke.gd | OK · ENCOUNTER_GAMEPLAY: 36/36 |
| tests/endgame_core/endgame_smoke.gd | OK · ENDGAME_CORE: 372 checks; 0 failures |
| tests/equipment_guard_smoke.gd | OK · EQUIPMENT_GUARD: 9/9 |
| tests/exploration_core/exploration_smoke.gd | OK · GODOT-023B: 13642/13642 checks |
| tests/gem_bridge_smoke.gd | OK · GEM_BRIDGE_SMOKE: 15/15 |
| tests/interior_core/interior_smoke.gd | OK · INTERIOR_CORE: 2131 checks; 0 failures |
| tests/inventory_smoke.gd | OK · INVENTORY_SMOKE: 30/30 |
| tests/loot/economy_parity.gd | OK · { "income_quote": 168, "economy_transact": 377, "create_economy": 2, "history_for": 3, "materialize": 12, "contribution_patch": 3, "composed": 3, "forget": 3, "verify_economy": 6, "economy_quote": 3, "salvag… |
| tests/loot/gems_parity.gd | OK · { "gem_effect": 240, "socketed_item": 7, "socket_quote": 110, "transact": 35, "workshop": 7, "verify_socketed": 5, "contributions": 197, "gem_healing": 4 } rechazos esperados 101 fallos 0 |
| tests/loot/parity.gd | OK · Objetos 1377, calidades ["ordinaria", "ancestral", "primordial"], fallos 0 |
| tests/loot/resonance_parity.gd | OK · { "unique_for": 249, "verify_unique": 43, "resolve_powers": 45, "set_for": 228, "verify_set": 121, "resolve_gear_powers": 72, "create_cube": 1, "cube_catalog": 2, "cube_quote": 22, "cube_transact": 79, "veri… |
| tests/loot_integration_smoke.gd | OK · LOOT_INTEGRATION: 38/38 |
| tests/loot_odds_smoke.gd | OK · LOOT_ODDS_PARITY: 497/497 |
| tests/paragon_allocation_smoke.gd | OK · PARAGON_ALLOCATION: 15/15 |
| tests/passive_design_core/test.gd | OK · PASSIVE_DESIGN 429/429 |
| tests/passive_qa/audit.gd | OK · nodos=127 alteraciones=635 fallos=0 |
| tests/passive_qa/boundaries.gd | OK · divergencias=["null-jewels", "null-revision", "non-string-removal", "trailing-comma"] |
| tests/passive_qa/scale.gd | OK · fallos=0 |
| tests/passive_qa/sequences.gd | OK · secuencias=2100 operaciones=25200 rechazos=18413 fallos=0 |
| tests/passives/parity.gd | OK · { "snapshot": 1, "empty": 18, "quote": 853, "allocate": 30, "mastery": 3, "refund": 3, "socket": 3, "plan": 3, "balance": 2, "serialize": 2, "deserialize": 16, "reset": 2, "sync_points": 2, "weighted": 1, "s… |
| tests/progression_smoke.gd | OK · PROGRESSION_SMOKE: 36/36 |
| tests/quest_core/quest_core_smoke.gd | OK · QUEST_CORE_SMOKE: 43245/43245, 0 fallos; 8 pilotos; 200 recorridos, 6488 eventos simulados. |
| tests/quest_smoke.gd | OK · QUEST_SMOKE: 14/14 |
| tests/rebirth_core/test.gd | OK · rebirth cases=189 failures=0 |
| tests/refuge_equipment_smoke.gd | OK · REFUGE_EQUIPMENT: 28/28 |
| tests/region_core/region_smoke.gd | OK · REGION_SMOKE: 131324/131324, 0 fallos; 700 layouts, 564 semillas distintas, 1460 puertas, 18700 spawns (12..44), 22104 props. |
| tests/region_gameplay_smoke.gd | OK · REGION_GAMEPLAY: 45/45 |
| tests/region_world_tour_smoke.gd | OK · REGION_WORLD_TOUR: 159/159 |
| tests/resonance_gameplay_smoke.gd | OK · RESONANCE_GAMEPLAY: 46/46 |
| tests/skill_core/test.gd | OK · skill_core failures=0 |
| tests/skill_execution_core/advanced_gameplay.gd | OK · ADVANCED_GAMEPLAY 77/77 |
| tests/skill_execution_core/effects_gameplay.gd | OK · EFFECTS_GAMEPLAY 13/13 |
| tests/skill_execution_core/gameplay.gd | OK · EXECUTION_GAMEPLAY 5187/5187; casts=140; runes=700; rejected=0 |
| tests/skill_execution_core/test.gd | OK · EXECUTION_SPECS 3642/3642; base=140 runes=700 |
| tests/smoke.gd | OK · GODOT_SMOKE: 34/34 |
| tests/stash_core/filter_ui.gd | OK · FILTER_UI 6/6 |
| tests/stash_core/test.gd | OK · STASH_FILTER 761/761 |
| tests/stat_inspection_core/test.gd | OK · stat inspection failures=0 |
| tests/ui/passive_gameplay_smoke.gd | OK · PASSIVE_GAMEPLAY: 44/44 |
| tests/ui/secondary_menus_smoke.gd | OK · SECONDARY_MENUS_SMOKE: 157/157 |
| tests/ui/skill_gameplay_smoke.gd | OK · SKILL_GAMEPLAY: 94/94; supported base=140; supported runes=700 |
| tests/ui/start_menu_save_smoke.gd | OK · START_MENU_SAVE: 9/9 |
| tests/ui/start_menu_smoke.gd | OK · START_MENU: 26/26 |
| tests/workshop_smoke.gd | OK · WORKSHOP_SMOKE: 40/40 |
| tests/world_core/world_smoke.gd | OK · WORLD_SMOKE: 39044/39044, 0 fallos; 86 puertas dirigidas; 100 recorridos / 8000 pasos. |
| tests/world_detail/detail_smoke.gd | OK · WORLD_DETAIL: 45419/45419; meshes=11; triangles=22082; layouts=70; road cells=4215; placements=26190 |
| tests/world_presentation_core/presentation_smoke.gd | OK · WORLD_PRESENTATION: 1385 checks; 0 failures; 151 POI |
| tests/world_presentation_view/view_smoke.gd | OK · WORLD_PRESENTATION_VIEW: 85446/85446 |
| tests/world_detail/guardian_smoke.gd | OK · GUARDIAN_DETAIL 11/11 |

## Estado que exige integración
- Campaña: campaign_core/campaign_view, quest_core y servicios interiores no están conectados a circuito narrativo real; entrenamiento sí. A toma primera cadena de Acto I, conexiones físicas, diario, NPC y recompensas idempotentes.
- 028B B ya entregó 300 sitios; sus ramas siguientes preparan eventos, vista y puertas. No integrado aún. Mapas grandes actuales, faltan interacción, eventos, variedad y exploración persistente.
- Bestiario/vista de colección y boss scheduler/telegraph existen y tienen QA independiente pero no conexión real. A conserva daño y receipts; no activar vistas como autoridad.
- Actividades/rifts/contratos y endgame: módulos puros; tres mazmorras normales activas. C 031C construye vista; A integra run y rewards.
- Alijo/presets: reglas puras, C 029C–030C hace UI y adaptador de intención. A transacción y migración de perfil.
- Atlas: 120 nodos piloto asignables, magnitudes propuestas no activas, maestrías y joyas parcial. 4 discrepancias fronterizas anotadas.
- Renacer, monturas, pesca, navegación, servicios: core/propuesta; no ejecutar reset/desbloquear sin autorización y flujo probado.
- 140/700 skills/runas: adaptación inicial ejecutada en suites; falta equilibrio, VFX, animación, comportamiento exacto y procs. A sin cambios de fórmulas en 029A.
- Arte: 21/79 asociaciones de B, 58 fallback (no confundir modelo e ID de criatura). Nuevo modelo sólo un golem; modelos detallados de todas las clases/monstruos pendientes. Antigravity/Blender revisión de anatomía, topología, PBR, texturas y clips cuando Dexo tenga PC.
- Rendimiento y calidad: 35 regiones de gran escala; no streaming, colisiones rectangulares existentes, shader GPU y FPS sin medir. Prueba Windows prioritaria; balance de densidad XP/loot pendiente.

## Reproducción
Godot con release importado, rutas y flags según suite/documento original; fixtures externos generados con oráculos Node de tests/passives/, tests/passive_qa/, Loot/Balance, no se distribuyen como dependencias de ejecución. --demo para tests antiguos de arena, --training para loot/taller no calibrado, --calibrated para juego real, --no-save salvo pruebas de persistencia con XDG_DATA_HOME temporal. Para start_menu_save_smoke directorio temporal prefijo edran-menu-save-test- y --isolated-menu-test. Ver las suites específicas en docs históricos.
