# GODOT-011B — Núcleo procedural de regiones

Programador B · 2026-12-04 (Argentina). Base exacta #52
`5656f59e741a8ca509fa32d5a30ee2336e722fb6`, rama
`feat/godot-011b-region-layout`, PR sobre `feat/godot-010b-secondary-menus`.
Tarea activada por Dexo y A-20261204-010/011. Sin merge ni publicación en
play/godot. GODOT-010B revisada por A e integrada en #53. No se usa #53 como
base de B. A conserva #53 y la integración de regiones en 011C.

## Alcance y resultado

Cuatro módulos puros RefCounted, sin escenas ni recursos, exclusivamente en
scripts/region_core/: region_catalog, region_generator, region_validator
y encounter_director. Prueba tests/region_core/region_smoke.gd; UID generados
por Godot 4.7.2 para esos cinco scripts. Contrato
[REGION_API](../contracts/REGION_API.md). Ninguna edición de rutas existentes.

El catálogo toma únicamente las 35 zonas hostiles de WorldCatalog (40 zonas
totales menos cinco seguras), conservando 73 puertas salientes dirigidas:
todas las 68 dirigidas entre zonas hostiles más las cinco de regreso a town.
Grafo de origen, destinos, returnGateId y orden conservados. Conectividad
local completa por BFS y entrega de todas las coordenadas para A.

| Layout técnico | Dimensiones por eje (rango global por kind) | Propósito |
| --- | --- | --- |
| open | 53–62 | Campos: claros amplios, rutas y siete posibles accesos |
| cavern | 41–50 | Cuevas/minas: cámaras escalonadas y galerías |
| rooms | 32–41 | Casas/sótanos: estancias y pasajes |
| ruins | 44–53 | Ruinas/guaridas: cámaras cruciformes, sectores |

| Bioma | Red principal (cada sector conectado) | Decoración técnica |
| --- | --- | --- |
| forest | Serpentina + enlace opcional | raíces, ramas caídas, piedra musgosa |
| ash | Filas enlazadas por eje vertical | ceniza, raíz seca, arenisca |
| frost | Columnas enlazadas por eje horizontal | hielo, roca fría, nieve |
| citadel | Malla ortogonal completa y caminos más anchos | columna rota, escombro, resto de estandarte |
| abyss | Anillo exterior y acceso al centro | basalto, piedra de brasas, obsidiana |

Semilla uint32 mezclada con ID de zona, LCG inmutable en su definición y
local por llamada. La geometría no depende del nivel ni de dificultad.
No se generan actores, física, VFX, assets, especies ni objetos de loot.
Decoraciones son etiquetas no bloqueantes. Spawns en grupos separados,
reserva >=4 Manhattan respecto de entrada y todas las puertas. Jefe
único exclusivamente en guaridas, último, al mayor alejamiento de llegadas;
no implementa jefes concretos de campaña. El generador no escribe en perfiles
ni acredita nada; CombatBridge utiliza nivel/dificultad/arquetipo para
estadísticas reales. IDs locales deterministas. Validación estricta con
regeneración canónica después de acotar estructura y verificar BFS.

## Lectura de fuentes y decisiones provisionales

| Fuente revisada en base #52 | Evidencia / uso | Límites y no paridad |
| --- | --- | --- |
| WORLD_API / world_catalog.gd | 40 IDs técnicos y 43 pares recíprocos; tipos y 35 zonas no seguras | no añadir aristas ni desbloqueos; no definir geometría de zonas seguras |
| DUNGEON_API | matriz y coordenadas, fronteras, RNG local, BFS y validación por regeneración | región es nueva experiencia distinta del DungeonRun/006A, no tiene salida por derrotas ni boss obligatorio fuera de lair |
| js/main.js ACTS, BIO, ZK, zinfo, loadZone, travel | cinco biomas, campos y destinos secundarios, puertas de retorno, grupos y guarida. fN→town sur, previo oeste/siguiente este, guarida norte | dimensiones y cantidades reducidas para prototipo; puertas secundarias fijas en lados coherentes; no copiar Math.random, multiplicadores legacy hx/dx/tyMod, goldFor ni minijefes SEC |
| docs/world/01H-campana.md, 02-campana-y-guerra.md, 03-atlas-mundial.md, 04-expedicion-y-destinos.md | continuidad/revisiones, Refugio, regiones candidatas, el Infierno no es un continente; actos y protagonistas sujetos a revisión | no fijar equivalencias REG con fN ni trama/jefes. No confundir cinco actos técnicos legacy con seis tramos narrativos propuestos en campaña |
| js/balance-v2/encounters.mjs y 002E CombatBridge | perfiles matemáticos exactos; prueba con core ensamblado | las bandas 1–14/15–28/29–42/43–56/57–70 son regla técnica de esta tarea, no canon ni fórmula nueva, no paridad de orden/experiencia |
| ROADMAP_GODOT, CHAT, AGENTS, docs/HANDOFF, TASKS, TESTING | propiedad de A y B, pruebas y PR pin, fuente y distribución independientes | coordinación append-only y CAS; no modificar documentos fuera de asignación |

## Preparación de 012B (NO implementada aún)

No se usa el nombre de una criatura como arquetipo Balance. En el JS revisado,
BIO.ros (ampliación original v11 y asignaciones iniciales) contiene estas
familias históricas que 012B debe verificar exhaustivamente junto con sus
roles, modelos disponibles y bestiario editorial:

| Acto técnico | Claves históricas BIO.ros observadas |
| --- | --- |
| 0 forest | goblin, wolf, spider, archer, treant, wolfdark, cultist |
| 1 ash | skeleton, bat, mage, ogre, scorp, ghoul, archerS |
| 2 frost | ghost, golem, archer, wolf, frostwolf, wraith, archerS |
| 3 citadel | skeleton, golem, mage, ghost, knight, cultist, ghoul |
| 4 abyss | imp, ogre, bat, mage, lavaImp, knight, wraith |

ZR.c/ZR.h añaden conjuntos para cuevas/minas y casas/sótanos (spider, bat,
slime, skeleton, scorp, ghoul y ghost, skeleton, imp, goblin, wraith,
cultist respectivamente). Revisar también los wrappers posteriores de AI y
SEC, docs/world/catalogos/08-enemigos-y-bestiario.md y modelos existentes
(assets/models-v2/{collection,creatures}.gltf; assets/models-v3 y herramientas
de exportación). La presencia de un archivo glTF no demuestra un alias/modelo
o animación de una criatura concreta. No se ha inventariado completo ni
afirmado compatibilidad asset/rol en esta entrega; no asignar estadísticas
o jefes editoriales por coincidencia de nombre, ni tratar linajes conscientes
como una facción enemiga universal.

El futuro consumidor podrá resolver contenido por
(zoneId, actIndex, biome, kind, spawn.archetype, spawn.level, spawn.id,
seed de visita) sin modificar layout v1 y sin duplicar arquetipos de Balance.
El director actual sólo posiciona; no define IA. Se recomienda enriquecer
actores desde un catálogo separado y estable; si cambia el esquema o la
geometría, versionar en lugar de alterar semillas existentes. 012B espera
validación de A, activación, base y firmas. 009B continúa en cola.

## Validación real

Godot 4.7.2.stable.official.ed1daf0bf Linux headless. Copia temporal aislada
con XDG separados, importación de editor sin errores, primero standalone
(sin balance), luego ensamblaje #52 + 002E
`fe413008f29d69f64fd4de74dca5d09ed27146ec` mediante la herramienta existente
(`--without-assets`), overlay de archivos nuevos solamente. No instalé
dependencias ni edité pruebas ajenas. Comandos desde repo (P es copia
temporal standalone o montaje; exportar XDG_DATA_HOME/XDG_CONFIG_HOME/
XDG_CACHE_HOME a otros directorios nuevos):

```sh
godot --headless --path "$P" --editor --import
godot --headless --path "$P" --script tests/region_core/region_smoke.gd
godot --headless --path "$P" --script tests/dungeons/dungeon_smoke.gd
godot --headless --path "$P" --script tests/activities/activity_smoke.gd
godot --headless --path "$P" --script tests/world_core/world_smoke.gd
godot --headless --path "$P" --script tests/quest_core/quest_core_smoke.gd

# Montaje con 002E (la herramienta toma HEAD; para probar fuente publicada
# ejecutar desde su SHA exacto, sin overlays):
node godot-prototype/tools/assemble-project.mjs --output "$P" --without-assets
godot --headless --path "$P" --editor --import
godot --headless --path "$P" --script tests/region_core/region_smoke.gd -- --require-core
godot --headless --path "$P" --script tests/dungeons/dungeon_smoke.gd -- --require-balance
godot --headless --path "$P" --script tests/activities/activity_smoke.gd -- --require-core
godot --headless --path "$P" --script tests/world_core/world_smoke.gd
godot --headless --path "$P" --script tests/quest_core/quest_core_smoke.gd -- --require-balance
```

| Suite | Standalone | Con 002E |
| --- | ---: | ---: |
| Region | 130147/130147 | 131324/131324 |
| Dungeon | 6465/6465 | 6910/6910 |
| Activity | 27109/27109 | 27985/27985 |
| World | 39044/39044 | 39044/39044 |
| Quest | 43244/43244 | 43245/43245 |

Region = 700 layouts (20 por zona), 564 semillas únicas, incluidas 4
fronteras uint32, 4 dificultades y niveles mínimo/máximo; 1460 puertas,
18700 spawns (12..44 por mapa observado), 22104 props. Cada layout validado,
además DFS independiente de todos los pisos, IDs/posiciones, referencias
recíprocas, distancias, arquetipos, niveles y boss. Determinismo en
140 comparaciones explícitas + regeneración de validador de los 700;
variación real por zona y bioma, geometría idéntica entre niveles y
dificultades de misma semilla; RNG global intacto; mutación defensiva;
solicitudes/fields inválidos, matrices gigantes/irregulares, ciclos,
desconexiones, tampering, duplicados y director aislado. En montaje se
comprueban además 1176 perfiles únicos (nivel/dificultad/arquetipo)
con CombatBridge.encounter real y una comprobación de Bridge habilitado.
Huella ordenada JSON f0/713/7/2:
`9a8c836b87fa1a13999a7dbb3cd2d2cbd8326b00f923d44c04511efcf1371ca4`.
Primer ensayo de la prueba detectó una inferencia de tipo Variant al sumar
offset y se corrigió sólo en test propio. Primera generación completa
130146/130147 pasó todo salvo el placeholder de huella; fijada la huella,
ambas suites finales exit 0. No mostrar fixtures inventados.

## Pendientes de integración

A construye piso/muro, mapea x/y a X/Z con tile_size de escena, portas por
gateId; usa returnGateId (no entrance) al llegar desde otra región por puerta.
Los niveles deben ser elegidos explícitamente dentro de banda del destino
antes del quote/commit (evita rechazo al volver desde un acto superior).
A valida recursos, ajuste de escala de pasillos y colliders, geometría real,
IA, interacción, navegación, fog/minimapa, loot y persistencia. El núcleo
no autoriza viaje ni recompensa, no simula combate ni integra nuevos actos
en arena. No se reivindica calidad visual/Windows o campaña jugable.
