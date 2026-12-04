# GODOT-012B — Criaturas y contenido de encuentros

Programador B · 04/12/2026 (Argentina). Base obligatoria #55
`6e23a2e1196bfd8fb7a020481f3ffdde31a3d204`, rama
`feat/godot-012b-encounter-content`; PR sobre feat/godot-011b-region-layout,
sin merge. Activación A-20261204-014/015. 011B ya validada e integrada por
A en #57; no se modifica su Region Layout ni se cambia de base.
Core 002E `fe413008f29d69f64fd4de74dca5d09ed27146ec` únicamente en copia
de verificación.

## Entrega y límites

- Tres RefCounted: creature_catalog.gd, encounter_content.gd y
  attack_patterns.gd bajo scripts/encounter_core/. UID correspondientes.
- tests/encounter_core/encounter_smoke.gd y UID, source_oracle.mjs y
  legacy_rosters.json (fixture de fuentes observable, no datos de balance).
- [Contrato ENCOUNTER_CONTENT_API](../contracts/ENCOUNTER_CONTENT_API.md) y
  este documento. Únicamente archivos nuevos en rutas autorizadas.
- 79 registros: 74 variantes por acto de 22 familias/variantes de fauna,
  adversarios, vestigios y constructos + 5 jefes históricos. Identidades
  por bioma estables, no especie biológica definitiva. 117 combinaciones
  zona/arquetipo elegibles, cada regular con >=2 candidatos, cada jefe
  exactamente 1, sólo en guarida.
- Composición 1:1 por Spawn.id; preserva nivel/arquetipo y geometría
  exactamente. FNV-1a + LCG determinista sin RNG global.
- Siete patrones con señales >=400 ms, role melee/ranged/support.
  Datos exclusivamente; ningún efecto de combate, estadísticas,
  interacción, loot/XP, progresión, transacción, perfil o guardado.
  Roles support/ranged y patrones nuevos son futuros; A conserva IA
  existentes hasta una integración y prueba reales.
- No se agregan modelos, animaciones ni recursos gráficos; dos aliases
  semánticos verificados en montaje, el resto fallback explícito. No
  editar scripts/region_core, world_core, enemy, arena, visual, montaje,
  assets, UI, web, Balance/Loot ni play/godot.

## Fuentes y alcance de paridad

Leídos AGENTS, docs/HANDOFF/TASKS/TESTING, ROADMAP, WORLD_API, REGION_API,
docs/world/catalogos/08-enemigos-y-bestiario.md, 05-amenazas-y-hondura.md
(enfoque de familias y amenazas, no convertir linajes enteros en enemigo)
y 06-bosses-y-revelaciones.md (BOSSES/BO editoriales candidatos).
En js/main.js: BIO (inicio ~406 y asignación especies ~520), ZR/ZK y
loadZone (~519–542), VAR (~571), NEWV y ampliaciones BIO/ZR (~1364–1368),
bossTick (~651–657), SEC (~1305), wrappers de fases/summon posteriores.
Los índices de línea son referencias de esa revisión, no identificadores.

| Acto | BIO.ros final (claves exactas de código) |
| --- | --- |
| forest | goblin, wolf, spider, archer, treant, wolfdark, cultist |
| ash | skeleton, bat, mage, ogre, scorp, ghoul, archerS |
| frost | ghost, golem, archer, wolf, frostwolf, wraith, archerS |
| citadel | skeleton, golem, mage, ghost, knight, cultist, ghoul |
| abyss | imp, ogre, bat, mage, lavaImp, knight, wraith |

Field/ruins/lair usan BIO.ros también para acompañantes del jefe,
cave/mine usan ZR.c = spider, bat, slime, skeleton, scorp, ghoul;
house/basement usan ZR.h = ghost, skeleton, imp, goblin, wraith, cultist.
No añadir familias no observadas ni falsear paridad de sus estadísticas.
source_oracle.mjs extrae los literales de fuentes por lectura, no ejecuta
main.js; coteja el JSON de 35 entradas BIO + 12 ZR + 5 nombres BOSSES +
15 IDs de CREATURE_MODELS. Prueba Godot comprueba la unión exacta de
familias elegibles para cada una de 35 zonas con esta referencia,
incluyendo orden del catálogo, perfiles, IDs y cobertura. No es un oráculo
de las curvas de vida/daño del navegador.

| Familias legacy | Roles de esta entrega | Elegibilidad matemática candidata |
| --- | --- | --- |
| wolf, spider, bat, frostwolf | melee / close-strike | light |
| goblin, skeleton, scorp, ghost, slime | melee / close-strike | flex |
| wolfdark, ghoul | melee / close-strike | stout |
| treant, ogre, golem, knight | melee / wide-sweep | stout |
| archer, archerS, wraith, imp | ranged / aimed-line | light |
| mage, lavaImp | ranged / ground-ring | light |
| cultist | support / support-signal | light |

light = frágil/normal/élite, stout = normal/resistente/élite,
flex = los cuatro anteriores, siempre intersectados con
Region.enemyArchetypes. No parámetros de daño, vida o velocidad. Los
rótulos de familia proceden de claves VAR/NEWV y se presentan en español;
adjetivos hostil marcan un adversario concreto (no moral de toda clase
o especie). Roles de ataque melee/ranged se inspiran en rg de VAR/NEWV;
support de cultist es propuesta, no comportamiento legacy confirmado.
Los patrones, colores y atribución de perfiles son propuestas técnicas
de 012B, no port exacto de tyMod, arq, SEC, afijos, multiplicadores de
biomas, fases, e.rg, buffs o economía. No minijefes SEC, jefes extra ni
Veyr narrativo: 011B sólo admite jefe y no jefe. Tampoco define loot,
minLevel propio fuera de bandas de Region, desbloqueos, familias
biológicas o geografía canónica REG.

| Jefe (BOSSES legacy) | Sugerencia de patrón y rol | Diferencia con legacy |
| --- | --- | --- |
| Rey Esqueleto | support-signal, support | Señal candidata de apoyo; no crea auxiliares |
| Matriarca Araña | guardian-wave, ranged | Abanico propuesto, no proyectiles |
| Coloso de Magma | guardian-ring, ranged | Círculo propuesto, no áreas persistentes |
| Señor del Vacío | guardian-ring, ranged | Círculo propuesto, sin teletransporte |
| Dragón Ancestral | guardian-wave, ranged | Abanico propuesto, sin aliento efectivo |

Los nombres son los observados en el repositorio propio, sujetos a
decisión narrativa posterior de Dexo. Un único candidato para jefe
por acto, nunca elegido como normal/élite. No recrea ataques de otro
juego ni trata modelos antiguos como arte final.

## Inventario de recursos comprobado

Fuente js/models-v2/creatures.mjs define 15 IDs (5 BOSS_MODELS,
8 ENEMY_MODELS, 2 THARUN_MODELS). El archivo original
assets/models-v2/creatures.gltf y collection.gltf están versionados;
el primero es colección, no las rutas importadas por Godot. El
ensamblador en #55 exporta **sólo** dos modelos de criaturas
por tools/models-v2/export.mjs y copia warrior_reference.glb. La
verificación montada real, con assets, importó escenas y contó nodos
con Mesh y clips de AnimationPlayer, no se infiere calidad visual.

| Fuente ID | modelKey | Ruta efectiva en montaje | Mallas / clips |
| --- | --- | --- | --- |
| skeleton-crypt | skeleton | assets/models/esqueleto.gltf | 33 / 5 |
| rey-esqueleto | skeleton_king | assets/models/rey_esqueleto.gltf | 49 / 5 |
| warrior_reference.glb | fuera de catálogo | assets/models/warrior_reference.glb | personaje, no enemigo |

SHA256 de los dos archivos glTF de manifest:
- esqueleto.gltf: 8f5da6bcdf9dc08b9e23e68cf6afa3d370a8fdc66b965e69bcb4017056578f6a
- rey_esqueleto.gltf: b317bc2f5a4e7849891ef73b811689e18652df2e1d3bfa30f1623989f4b4c972

Los 13 IDs fuente restantes NO se exportan por el montaje actual:
matriarca-arana, coloso-magma, senor-vacio, dragon-ancestral,
skeleton-citadel, goblin-forest, goblin-ash, spider-cave, spider-ash,
golem-frost, golem-abyss, tharun-civil, tharun-corona. El hecho de que
sean definiciones exportables no acredita importación individual ni
animación compatible en Godot; no activarlos aquí, ni asignar Tharun
como especie enemiga universal. No se exportaron estos 13 en este PR.
Los demás seres de VAR/NEWV tampoco tienen una ruta GLTF montada
verificada. Las 5 variantes skeleton reutilizan alias skeleton;
forest-rey-esqueleto usa skeleton_king. Las otras 73 entradas
(79−6) usan placeholder. La prueba ejecuta también Visual.setup("", tint,
radius, height) real y comprueba malla CapsuleMesh visible, model==null.
A debe usar ruta vacía explícita para placeholder; fallback por
ausencia/no importación también para aliases de montaje sin assets.
No se carga un modelo de otro monstruo como si fuese el verdadero ni
se crean assets externos.

## Pruebas realizadas

Godot 4.7.2.stable.official.ed1daf0bf Linux headless, Node disponible.
Se usaron copias temporales XDG aisladas: standalone e import editor,
montaje #55 con 002E y los assets originales mediante ensamblador
sin --without-assets; overlay únicamente scripts/tests nuevos en el
montaje preliminar. Sin editar scripts ajenos ni instalar dependencias.

```sh
# Desde repo fuente; lectura y comprobación de fixture:
node godot-prototype/tests/encounter_core/source_oracle.mjs
# Regenerar sólo si revisión de fuentes autoriza cambiar la fixture:
# node godot-prototype/tests/encounter_core/source_oracle.mjs --write

# Copia de godot-prototype en P (standalone):
godot --headless --path "$P" --editor --import
godot --headless --path "$P" --script tests/encounter_core/encounter_smoke.gd
godot --headless --path "$P" --script tests/region_core/region_smoke.gd
godot --headless --path "$P" --script tests/world_core/world_smoke.gd

# En P nuevo, ensamblar desde fuente publicada (HEAD) con 002E y assets:
node godot-prototype/tools/assemble-project.mjs --output "$P"
godot --headless --path "$P" --editor --import
godot --headless --path "$P" --script tests/encounter_core/encounter_smoke.gd -- --require-core --require-assets
godot --headless --path "$P" --script tests/region_core/region_smoke.gd -- --require-core
godot --headless --path "$P" --script tests/world_core/world_smoke.gd
```

| Suite | Standalone | Con 002E y assets |
| --- | ---: | ---: |
| Encounter | 71245/71245 | 72424/72424 |
| Region | 130147/130147 | 131324/131324 |
| World | 39044/39044 | 39044/39044 |
| Total | 240436/240436 | 242792/242792 |

Oracle Node exit 0: 35 BIO, 6 ZR.c, 6 ZR.h, 5 BOSSES, 15 modelos fuente.
Importación headless exit 0 en ambas; tests finales exit 0 y sin
errores/warnings. 420 layouts (12 por zona), 284 semillas únicas,
11220 spawns; todas las 79 variantes observadas. Cobertura 117
combinaciones zona/arquetipo, patrones 5 formas, 3 roles, niveles de cada
acto y las 4 dificultades. Comparación por valor/orden/ID con resolve
en cada spawn, copia defensiva e inmutabilidad anidada, determinismo,
variedad, RNG global intacto, campos malformados (float/bool/StringName,
ASCII, límites, tupla alterada, ciclo, arrays excesivos), ausencia o
duplicación de jefe. 1176 perfiles matemáticos distintos consultados y
cotejados antes/después en CombatBridge real. Asset import/instanciar y
fallback real verificados en test; no afirmación visual.
Huella JSON ordenada de composición f0/713/7/2:
`31d0a32f857b485869a470e516ecdb62924f5f4f102ae2d6f7712d5aed29b1c7`.
Primera corrida (71132/71133) sólo falló por placeholder deliberado de
huella; se fijó huella observada y pasó la repetición independiente y
montada. Se añadieron 112 cotejos de orden filtrado con el roster histórico y se repitió ambas suites, con los recuentos finales de la tabla. No se cambiaron los scripts ni tests previos.

## Integración y tareas posteriores

Para A, llamar EncounterContent.compose(layout) una sola vez por
composición congelada; adjuntar metadata por spawn.id y usar
CombatBridge.encounter(spawn.level,layout.difficultyIndex,spawn.archetype).
Fallar cerrado antes de crear actores/confirmar viaje si falta composición
o perfil. Los ataques actuales de enemy.gd siguen siendo autoridad hasta
nueva integración: no mostrar telegráfico con hitbox diferente, no
prometer IA ranged/support funcional, no aplicar modificadores legacy.
A resuelve recursos, animación, escala, navegación, máquina de estados
y recompensas. No declaración de QA visual Windows, FPS, juego físico
ni integración real de 012B en #57. No modificar esquema de guardado.

014B-REGION-ART y 015B-CAMPAIGN-CONTENT en cola; conservar paletas/IDs,
separar presentación de colisión y evitar establecer BO/REG definitivo
sin aprobación narrativa. 009B continúa pendiente. Esperar activación
por A con base exacta; no se inicia ninguna otra tarea aquí.
