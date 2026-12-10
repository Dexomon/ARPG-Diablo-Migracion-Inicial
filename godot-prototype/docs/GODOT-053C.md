# GODOT-053C · QA independiente de la fuente 049A

Fuente #157 `6ef0c35a4c9162f7c82ea8c8f9d13186e7028c98`. Linux, Godot 4.7.2 headless. Cada proceso de la matriz usó XDG temporal. La distribución `04fdd198a815e1cca261edefd8cbf5c29fbaeef7` aportó balance/, loot/ y los assets faltantes. El primer recorrido conservó project.godot de la fuente. En otra copia repetimos los casos de integración con project.godot de la distribución, que activa edran/calibrated_combat y edran/loot2_enabled. Los scripts de juego pertenecen a #157.

## Reproducción

Desde la raíz del repositorio, con ambos commits disponibles y el ejecutable godot en PATH:

```bash
project=$(godot-prototype/tools/integration_qa_v2/prepare.sh)
logs=$(mktemp -d)
python godot-prototype/tools/integration_qa_v2/suite.py "$project" "$logs" > "$logs/source.tsv"
```

El ejecutor imprime ruta, exit code, número de diagnósticos ERROR/SCRIPT ERROR y argumentos. Conserva stdout/stderr en un archivo por suite. El código 124 indica tiempo agotado (80 s por proceso en la matriz inicial); un proceso con diagnósticos requiere inspección incluso con salida cero. El modo de distribución se reproduce copiando el proyecto desechable y extrayendo allí `git show 04fdd198a815e1cca261edefd8cbf5c29fbaeef7:project.godot` a project.godot. Usar --only y --timeout para repeticiones selectivas.

Las pruebas de paridad del Atlas requieren sus JSONL generados con los comandos de GODOT-007B.md; atlas_boundary_core/test.gd consume boundaries.mjs. Las cuatro pruebas test_missing_* requieren otra copia sin sus recursos específicos. Sus primeros rechazos con el catálogo completo o sin argumentos se conservan como tales en la matriz inicial. Para las sondas nuevas, copiar tests/integration_qa_v2/ del PR a la copia e invocar el ejecutor con --only tests/integration_qa_v2/scene_resources.gd tests/integration_qa_v2/enemy_models.gd.

## Resultados de integración

- Importación limpia con cachés XDG escribibles. El primer intento había registrado errores al guardar configuración/caché del editor y escuchar en el sandbox. Se repitió la importación con directorios aislados y acceso de red para el editor.
- 24 escenas cargaron como PackedScene. Se instanciaron 114 enemigos con las rutas de recurso esperadas para modelo original o LOD de roaming de 049A. Presentación D 2316/2316 y legibilidad 3607/3607. Falta playtest visual en GPU/Windows, con sombras, selección y tiempos de cuadro bajo carga.
- Densidad y especies: 210 combinaciones región/semilla/dificultad, cero fallos. Tránsito por el mundo 159/159 con configuración distribuida. Las pruebas de campaña normal y de élites que rechazaban el arranque en Refugio pasaron al activar la configuración de distribución.
- Mundo v2 de B 7437/7437. Comercio 42/42 y artesanos 42/42 sobre los módulos ensamblados. Suite web desde la raíz: `node --test --test-isolation=none tests/*/*.test.mjs`, 163/163.
- Enemigos: tests/encounter_gameplay_smoke.gd:45 aún exige que el arquero muestre el fallback. La prueba de actores nuevos verifica el modelo real. La aserción de la línea 141 también agrupa contenido, matemáticas y cantidad; su fallo no identifica por sí solo una desviación de balance.
- HUD: tests/calibrated_combat_smoke.gd:141 y tests/inventory_smoke.gd:72 buscan texto/estado del HUD. Tests/loot_integration_smoke.gd:154 lee el índice 0 de una lista vacía. Tests/refuge_equipment_smoke.gd:82 falla en la interacción física del taller. Revisar primero el flujo actual antes de cambiar las expectativas históricas. Archivos de A/B/D fuera del alcance de este bloque.

La matriz adjunta incluye éxitos y fallos de la fuente y los reintentos indicados. Los resultados headless no acreditan rendimiento de GPU, control físico ni playtest del usuario. CORE-001 continúa sujeto a revisión de A.

## Candidato #159 solicitado en A-20261210-002

En una copia del segundo montaje anterior se superpusieron exclusivamente las nueve rutas de `git diff --name-only 6ef0c35a 65642e54 -- godot-prototype` desde el objeto `65642e54af3779bdd4c53b2643ae027a5a6898cb`. Dormancia 14/14, región 50/50, autoridad de comercio 16/16; respectivamente tests/region_dormancy_smoke.gd, tests/region_gameplay_smoke.gd y tests/merchant_authority_smoke.gd con godot --headless --script. La última cubre recibos, precio, equipo protegido, recompra y exportación/restauración del estado. La sonda adicional tests/integration_qa_v2/merchant_159.gd usa posicionamiento controlado en i1 y la interacción de la arena con el mercader. Verificó contacto, cambio de diálogo a panel, pausa, cobro exacto, mochila llena y reanudación. Cero fallos. Se repitió con checkpoint y reapertura desde disco en un XDG vacío con prefijo edran-npc159-: se conservaron oro y propiedad. Se dejó transcurrir el frame de cierre del árbol antes de instanciar la sesión siguiente. Estos resultados pertenecen al overlay de QA de #159.

## Matriz inicial completa del commit fuente

105 de 153 scripts terminaron con salida cero y sin diagnósticos ERROR/SCRIPT ERROR. El recuento corresponde a la ejecución inicial con configuración de fuente, antes de aplicar condiciones especiales. Los reintentos son observaciones adicionales.

| Script relativo a tests/ | Exit / errores | Reintento config. distribuida | Evidencia inicial (último resumen o primer diagnóstico) |
|---|---:|---:|---|
| `abilities_smoke.gd` | 0 / 0 | — | ABILITIES_SMOKE: 24/24 |
| `activities/activity_smoke.gd` | 0 / 0 | — | ACTIVITY_SMOKE: 27985/27985, 0 fallos; 1554 catálogos de cinco ofertas; 876 comprobaciones core. |
| `activity_board_view/board_test.gd` | 0 / 0 | — | tablero 11/11 |
| `activity_board_view/result_test.gd` | 0 / 0 | — | resultado 15/15 |
| `activity_view/confirmation.gd` | 0 / 0 | — | confirmation failures=0 |
| `activity_view/test.gd` | 0 / 0 | — | activity errors=0 |
| `ambient_audio/test_ambient.gd` | 0 / 0 | — | AMBIENT 77/77 |
| `artisan_view_v2/smoke.gd` | 0 / 0 | — | ARTISANS 42/42 [] |
| `asset_core/asset_smoke.gd` | 0 / 0 | — | ASSET_CORE: 2636 checks; 0 failures; 21/79 mapped |
| `atlas_boundary_core/test.gd` | 2 / 0 | — |  |
| `atlas_tooltips/tooltip.gd` | 0 / 0 | — | Atlas: 127 nodos; errores [] |
| `audio_feedback/test_audio.gd` | 0 / 0 | — | AUDIO 43/43 |
| `audiovisual_gameplay/session_smoke.gd` | 0 / 0 | — | AUDIOVISUAL_GAMEPLAY: 48/48 |
| `boss_core/boss_smoke.gd` | 0 / 0 | — | BOSS_CORE: 1542 checks; 0 failures |
| `boss_view/telegraph_smoke.gd` | 0 / 0 | — | BOSS_VIEW: 12684/12684 |
| `build_core/test.gd` | 0 / 0 | — | BUILD_PRESETS 63/63 |
| `build_inspector_view/test.gd` | 0 / 0 | — | inspector errors=0 |
| `build_view/test.gd` | 0 / 0 | — | build errors=0 |
| `calibrated_combat_smoke.gd` | 1 / 1 | 1 / 1 | ERROR: FAIL: truthful calibrated HUD @ tests/calibrated_combat_smoke.gd:13 |
| `campaign_core/campaign_smoke.gd` | 0 / 0 | — | CAMPAIGN_CORE: 663 checks; 0 failures |
| `campaign_core/guidance_smoke.gd` | 0 / 0 | — | CAMPAIGN_GUIDANCE: 1888/1888 |
| `campaign_encounter_core/demo.gd` | 0 / 0 | — | SIMULATED receipt 3/3, remaining 0 |
| `campaign_encounter_core/overlay_smoke.gd` | 0 / 0 | — | CAMPAIGN_OVERLAY: 3936/3936 / 112 maps / 336 replacements |
| `campaign_gameplay/elite_smoke.gd` | 1 / 1 | 0 / 0 | ERROR: FAIL: refugio real y diario @ tests/campaign_gameplay/elite_smoke.gd:14 |
| `campaign_gameplay/save_smoke.gd` | 124 / 4 | 0 / 0 | ERROR: FAIL: perfil nuevo en modo guardado real @ tests/campaign_gameplay/save_smoke.gd:12 |
| `campaign_gameplay/test.gd` | 1 / 1 | 0 / 0 | ERROR: FAIL: refugio real y diario @ tests/campaign_gameplay/test.gd:14 |
| `campaign_view/journal_smoke.gd` | 0 / 0 | — | CAMPAIGN_VIEW: 45/45 |
| `character_lobby/test_creation.gd` | 0 / 0 | — | CHARACTER_CREATION 438/438 |
| `character_lobby/test_escape_provider_exit.gd` | 0 / 0 | — | LOBBY_ESCAPE_041A 21/21 |
| `character_lobby/test_lobby.gd` | 0 / 0 | — | CHARACTER_LOBBY 453/453 |
| `character_lobby/test_missing_model.gd` | 1 / 0 | — | LOBBY_MISSING_MODEL 8/13 |
| `character_lobby/test_roster12.gd` | 0 / 0 | — | ROSTER12 195/195 |
| `character_profile_smoke.gd` | 0 / 0 | — | CHARACTER_PROFILE: 24/24 |
| `class_presentation/test_class_presentation.gd` | 0 / 0 | — | CLASS_PRESENTATION 240/240 |
| `class_selection_smoke.gd` | 1 / 7 | 1 / 7 | ERROR: FAIL: HUD shows class and skills guerrero @ tests/class_selection_smoke.gd:16 |
| `class_switch_smoke.gd` | 0 / 0 | — | CLASS_SWITCH: 8/8 |
| `collection_core/collection_smoke.gd` | 0 / 0 | — | COLLECTION_CORE: 653 checks; 0 failures; 153 entries |
| `collection_view/collection_smoke.gd` | 0 / 0 | — | COLLECTION_VIEW: 443/443 |
| `combat_feedback_view/test_feedback.gd` | 0 / 0 | — | FEEDBACK 2409/2409 |
| `combat_ui_smoke.gd` | 0 / 0 | — | COMBAT_UI: 23/23 |
| `discovery_view/discovery_smoke.gd` | 0 / 0 | — | DISCOVERY_VIEW: 10321/10321 |
| `dungeon_disposable_smoke.gd` | 0 / 0 | — | DUNGEON_DISPOSABLE: 5/5 |
| `dungeon_gameplay_smoke.gd` | 0 / 0 | — | DUNGEON_GAMEPLAY: 46/46 |
| `dungeons/dungeon_smoke.gd` | 0 / 0 | — | GODOT-006A: 6910 comprobaciones aprobadas, 0 fallidas; 1236 layouts válidos ensayados. |
| `effect_core/test.gd` | 0 / 0 | — | effect failures=0 |
| `encounter_core/encounter_smoke.gd` | 0 / 0 | — | ENCOUNTER_CONTENT: 72424/72424, 0 fallos; 79 criaturas, 7 patrones, 420 layouts, 284 semillas, 11220 spawns, 79 variantes observadas. |
| `encounter_ecology_v2/ecology_smoke.gd` | 124 / 0 | 124 / 0 |  |
| `encounter_gameplay_smoke.gd` | 124 / 4 | 1 / 2 | ERROR: FAIL: real regional actor name, model fallback and pattern @ tests/encounter_gameplay_smoke.gd:20 |
| `endgame_core/endgame_smoke.gd` | 0 / 0 | — | ENDGAME_CORE: 372 checks; 0 failures |
| `equipment_guard_smoke.gd` | 0 / 0 | — | EQUIPMENT_GUARD: 9/9 |
| `equipment_presentation/test_equipment_preview.gd` | 0 / 0 | — | EQUIPMENT_PREVIEW 722/722 |
| `equipment_presentation/test_missing_preview.gd` | 1 / 0 | — | EQUIPMENT_PREVIEW_MISSING 7/18 |
| `equipment_presentation/test_missing_weapon.gd` | 1 / 0 | — | WEAPON_MISSING 2/7 |
| `equipment_presentation/test_weapons.gd` | 0 / 0 | — | EQUIPMENT_WEAPONS 331/331 |
| `exploration_core/exploration_smoke.gd` | 0 / 0 | — | GODOT-023B: 13642/13642 checks |
| `feedback_qa/test_metrics.gd` | 0 / 0 | — | METRICS 660/660 |
| `front_menu/cover_test.gd` | 0 / 0 | — | portada 41/41 |
| `front_menu/options_test.gd` | 0 / 0 | — | opciones 25/25 |
| `gem_bridge_smoke.gd` | 0 / 0 | — | GEM_BRIDGE_SMOKE: 15/15 |
| `interior_core/interior_smoke.gd` | 0 / 0 | — | INTERIOR_CORE: 2131 checks; 0 failures |
| `interior_entrance_view/entrance_smoke.gd` | 0 / 0 | — | INTERIOR_ENTRANCE_VIEW: 14792/14792; 86 gates; 15 variants; 35 regions |
| `interior_kit/kit_smoke.gd` | 0 / 0 | — | INTERIOR_KIT: 54986/54986 / 67 templates / 10 kinds |
| `inventory_organization/build_plan.gd` | 0 / 0 | — | presets 56/56 |
| `inventory_organization/favorites.gd` | 0 / 0 | — | favoritos 25/25 |
| `inventory_redesign/smoke.gd` | 0 / 0 | — | Inventario: [] |
| `inventory_smoke.gd` | 1 / 1 | 1 / 2 | ERROR: FAIL: inventory HUD synced @ tests/inventory_smoke.gd:16 |
| `landmark_core/landmark_smoke.gd` | 0 / 0 | — | LANDMARK: 94248/94248 / 80 landmarks / 140 maps / 318 placed / 2 omitted |
| `loot_integration_smoke.gd` | 1 / 2 | 1 / 4 | ERROR: Index p_idx = 0 is out of bounds (items.size() = 0). @ tests/loot_integration_smoke.gd:154 |
| `loot_odds_smoke.gd` | 0 / 0 | — | LOOT_ODDS_PARITY: 497/497 |
| `map_expansion_plan/expansion_plan_smoke.gd` | 0 / 0 | — | EXPANSION_PLAN 2346/2346 / 33 regions / 132 v1 samples / 0 failures |
| `merchant_view_v2/smoke.gd` | 0 / 0 | — | MERCHANT 42/42 [] |
| `migration_qa/adversarial.gd` | 0 / 0 | — | integration adversarial failures=0 |
| `migration_qa/clock_probe.gd` | 0 / 0 | — | Clock-only change: callbacks=1 message=Solicitud aceptada. |
| `open_world_content/content_smoke.gd` | 0 / 0 | — | OPEN_WORLD_CONTENT: 258833/258833 / 300 sites / 420 maps / 3600 placed / 0 omitted |
| `paragon_allocation_smoke.gd` | 0 / 0 | — | PARAGON_ALLOCATION: 15/15 |
| `passive_design_core/test.gd` | 0 / 0 | — | PASSIVE_DESIGN 429/429 |
| `passive_qa/audit.gd` | 0 / 0 | — | nodos=127 alteraciones=635 fallos=0 |
| `passive_qa/boundaries.gd` | 2 / 0 | — |  |
| `passive_qa/scale.gd` | 2 / 0 | — |  |
| `passive_qa/sequences.gd` | 2 / 0 | — |  |
| `passives/parity.gd` | 2 / 0 | — |  |
| `presentation_v2/creatures/creature_smoke.gd` | 0 / 0 | — | CREATURE_PRESENTATION 2316/2316 |
| `presentation_v2/target_readability/outline_smoke.gd` | 0 / 0 | — | TARGET_READABILITY 3607/3607 |
| `progression_smoke.gd` | 0 / 0 | — | PROGRESSION_SMOKE: 36/36 |
| `progression_view/test.gd` | 0 / 0 | — | progression view errors=0 |
| `quest_core/quest_core_smoke.gd` | 0 / 0 | — | QUEST_CORE_SMOKE: 43245/43245, 0 fallos; 8 pilotos; 200 recorridos, 6488 eventos simulados. |
| `quest_smoke.gd` | 0 / 0 | — | QUEST_SMOKE: 14/14 |
| `rebirth_core/test.gd` | 0 / 0 | — | rebirth cases=189 failures=0 |
| `refuge_equipment_smoke.gd` | 1 / 1 | 1 / 1 | ERROR: FAIL: calibrated core available @ tests/refuge_equipment_smoke.gd:9 |
| `region_core/region_smoke.gd` | 0 / 0 | — | REGION_SMOKE: 131324/131324, 0 fallos; 700 layouts, 564 semillas distintas, 1460 puertas, 18700 spawns (12..44), 22104 props. |
| `region_gameplay_smoke.gd` | 124 / 2 | 0 / 0 | ERROR: FAIL: actual refuge with world map @ tests/region_gameplay_smoke.gd:12 |
| `region_population_density_smoke.gd` | 0 / 0 | — | GODOT-048A population and species cases: 210 failures: 0 |
| `region_trace_core/smoke.gd` | 0 / 0 | — | REGION_TRACE: 109/109 |
| `region_world_tour_smoke.gd` | 1 / 1 | 0 / 0 | ERROR: FAIL: world tour starts at Act I @ tests/region_world_tour_smoke.gd:12 |
| `regional_activity_content/catalog_smoke.gd` | 0 / 0 | — | REGIONAL_ACTIVITY_CATALOG 99638/99638 / 560 projections / 6080 candidates / 0 failures |
| `regional_activity_content/offers_smoke.gd` | 124 / 0 | 124 / 0 |  |
| `regional_event_core/events_smoke.gd` | 0 / 0 | — | REGIONAL_EVENTS: 12673/12673 / 25 events |
| `regional_gameplay/camp_smoke.gd` | 124 / 2 | 0 / 0 | ERROR: FAIL: world entry @ tests/regional_gameplay/camp_smoke.gd:9 |
| `regional_gameplay/discovery_smoke.gd` | 1 / 1 | 0 / 0 | ERROR: FAIL: physical entry @ tests/regional_gameplay/discovery_smoke.gd:10 |
| `regional_gameplay/families_smoke.gd` | 124 / 2 | 0 / 0 | ERROR: FAIL: entry enclave @ tests/regional_gameplay/families_smoke.gd:10 |
| `regional_gameplay/site_world_smoke.gd` | 0 / 0 | — | REGIONAL_SITE_WORLD 740/740 / 35 regions / 300 sites / 73 gates |
| `resonance_gameplay_smoke.gd` | 1 / 1 | 1 / 1 | ERROR: FAIL: canonical fixture coverage @ tests/resonance_gameplay_smoke.gd:14 |
| `sector_core/sector_smoke.gd` | 0 / 0 | — | SECTOR_BENCH: median=8.656 ms p95=56.217 ms (canonical validation included) |
| `skill_core/test.gd` | 0 / 0 | — | skill_core failures=0 |
| `skill_execution_core/advanced_gameplay.gd` | 124 / 2 | 0 / 0 | SCRIPT ERROR: Invalid call. Nonexistent function 'reset' in base 'Nil'. @ tests/skill_execution_core/advanced_gameplay.gd:46 |
| `skill_execution_core/effects_gameplay.gd` | 124 / 1 | 0 / 0 | SCRIPT ERROR: Invalid call. Nonexistent function 'snapshot' in base 'Nil'. @ tests/skill_execution_core/effects_gameplay.gd:35 |
| `skill_execution_core/gameplay.gd` | 1 / 1 | 0 / 0 | ERROR: no calibrated runtime @ tests/skill_execution_core/gameplay.gd:26 |
| `skill_execution_core/test.gd` | 0 / 0 | — | EXECUTION_SPECS 3642/3642; base=140 runes=700 |
| `slice_landmark_view/smoke.gd` | 0 / 0 | — | SLICE_LANDMARK: 27472/27472 / 32 layouts / 288 pieces / 9 ids |
| `slice_quest_core/smoke.gd` | 0 / 0 | — | SLICE_QUEST: 131/131 |
| `smoke.gd` | 0 / 0 | — | GODOT_SMOKE: 34/34 |
| `stash_core/filter_ui.gd` | 1 / 2 | 0 / 0 | ERROR: real paused filter menu @ tests/stash_core/filter_ui.gd:8 |
| `stash_core/test.gd` | 0 / 0 | — | STASH_FILTER 761/761 |
| `stash_view/test.gd` | 0 / 0 | — | stash errors=0 |
| `stat_inspection_core/test.gd` | 0 / 0 | — | stat inspection failures=0 |
| `transaction_integration_qa/transactions.gd` | 0 / 0 | — | mock transaction failures=0 |
| `ui/character_views_gameplay.gd` | 1 / 1 | 124 / 1 | ERROR: FAIL: integrated views available @ tests/ui/character_views_gameplay.gd:10 |
| `ui/combat_preferences_smoke.gd` | 124 / 2 | 0 / 0 | ERROR: FAIL 3 visible combat options @ tests/ui/combat_preferences_smoke.gd:9 |
| `ui/cursor_aim_smoke.gd` | 0 / 0 | — | CURSOR_AIM: 9/9 |
| `ui/hybrid_inventory_smoke.gd` | 124 / 1 | 0 / 0 | SCRIPT ERROR: Invalid access to property or key 'text' on a base object of type 'Nil'. @ tests/ui/hybrid_inventory_smoke.gd:42 |
| `ui/item_art_smoke.gd` | 1 / 1 | 124 / 1 | ERROR: FAIL: actual generated bag item @ tests/ui/item_art_smoke.gd:19 |
| `ui/outline_smoke.gd` | 0 / 0 | — | OUTLINE: OK |
| `ui/passive_gameplay_smoke.gd` | 1 / 1 | 0 / 0 | ERROR: FAIL: actual calibrated refuge @ tests/ui/passive_gameplay_smoke.gd:14 |
| `ui/playtest_hotfix_smoke.gd` | 124 / 3 | 0 / 0 | ERROR: FAIL: creation entered @ tests/ui/playtest_hotfix_smoke.gd:9 |
| `ui/playtest_integration_smoke.gd` | 124 / 2 | 1 / 1 | ERROR: FAIL new default live menus @ tests/ui/playtest_integration_smoke.gd:11 |
| `ui/profile_factory_smoke.gd` | 0 / 0 | — | PROFILE_FACTORY: 46/46 |
| `ui/region_names_smoke.gd` | 0 / 0 | — | REGION_NAMES: 83/83 |
| `ui/roster_runtime_smoke.gd` | 1 / 4 | 0 / 0 | ERROR: FAIL actual delete confirmation @ tests/ui/roster_runtime_smoke.gd:9 |
| `ui/secondary_menus_smoke.gd` | 1 / 4 | 1 / 4 | ERROR: FAIL: Taller abre @ tests/ui/secondary_menus_smoke.gd:19 |
| `ui/skill_gameplay_smoke.gd` | 1 / 1 | 0 / 0 | ERROR: FAIL: calibrated guerrero @ tests/ui/skill_gameplay_smoke.gd:13 |
| `ui/start_menu_save_smoke.gd` | 124 / 1 | — | SCRIPT ERROR: Invalid access to property or key 'pressed' on a base object of type 'Nil'. @ tests/ui/start_menu_save_smoke.gd:28 |
| `ui/start_menu_smoke.gd` | 124 / 7 | — | ERROR: FAIL: fixture is actual calibrated refuge @ tests/ui/start_menu_smoke.gd:15 |
| `ui/title_disposable_smoke.gd` | 124 / 5 | — | ERROR: disposable creation open @ tests/ui/title_disposable_smoke.gd:7 |
| `ui/title_flow_smoke.gd` | 124 / 5 | — | ERROR: FAIL: empty real lobby @ tests/ui/title_flow_smoke.gd:14 |
| `ui/ux_admin_smoke.gd` | 124 / 3 | — | SCRIPT ERROR: Invalid access to property or key 'disabled' on a base object of type 'Nil'. @ scripts/ui/start_menu.gd:285 |
| `ui/ux_identity_prompt_smoke.gd` | 124 / 1 | — | SCRIPT ERROR: Invalid access to property or key 'guerrero' on a base object of type 'Dictionary'. @ tests/ui/ux_identity_prompt_smoke.gd:51 |
| `ui/ux_navigation_smoke.gd` | 1 / 1 | — | ERROR: FAIL: real eligible weapon fixture @ tests/ui/ux_navigation_smoke.gd:11 |
| `ui_feedback_view/test_ui_feedback.gd` | 0 / 0 | — | UI_FEEDBACK 1248/1248 |
| `waypoint_core/navigation_smoke.gd` | 0 / 0 | — | WAYPOINT_NAVIGATION: 3440/3440; 100 generated field layouts |
| `waypoint_core/waypoint_smoke.gd` | 0 / 0 | — | WAYPOINT_CORE 57211/57211 / 700 layouts / 0 omitted / 3 compact / 698 near POI / 35 landmark-reserved / maxRoad=4 / 0 failures |
| `waypoint_view/view_smoke.gd` | 1 / 0 | — | WAYPOINT_VIEW 429/432 / 3 viewports / 3 failures |
| `workshop_redesign/authority.gd` | 0 / 0 | — | Paridad previsión y operación de autoridad: true |
| `workshop_redesign/layout.gd` | 0 / 0 | — | Taller: [] |
| `workshop_smoke.gd` | 0 / 0 | — | WORKSHOP_SMOKE: 40/40 |
| `world_core/world_smoke.gd` | 0 / 0 | — | WORLD_SMOKE: 39044/39044, 0 fallos; 86 puertas dirigidas; 100 recorridos / 8000 pasos. |
| `world_detail/detail_smoke.gd` | 0 / 0 | — | WORLD_DETAIL: 45419/45419; meshes=11; triangles=22082; layouts=70; road cells=4215; placements=26190 |
| `world_detail/guardian_smoke.gd` | 0 / 0 | — | GUARDIAN_DETAIL: 11/11 |
| `world_npc_core/npc_smoke.gd` | 0 / 0 | — | WORLD_NPC: 10321/10321 / 21 characters, 20 factions, 16 service IDs / 114 proposals / 26 omissions |
| `world_presentation_core/presentation_smoke.gd` | 0 / 0 | — | WORLD_PRESENTATION: 1385 checks; 0 failures; 151 POI |
| `world_presentation_view/view_smoke.gd` | 0 / 0 | — | WORLD_PRESENTATION_VIEW: 85446/85446 |
| `world_texture_presentation/test_missing_texture.gd` | 1 / 0 | — | WORLD_TEXTURE_MISSING 5/11 |
| `world_texture_presentation/test_world_materials.gd` | 0 / 0 | — | WORLD_MATERIALS 8253/8253 |
| `world_v2/world_catalog_smoke.gd` | 0 / 0 | — | WORLD_V2_SMOKE 7437/7437 |
