# REGION_API — edran-region-1 (GODOT-011B)

Dueño de generación/validación: B. Consumidor de escena, geometría, IA, viaje,
progresión y recompensas: A. Complementa WORLD_API y DUNGEON_API; no cambia
sus firmas, grafo ni objetivos. RefCounted, sin class_name, nodos, recursos
externos, reloj, archivos ni RNG global. Datos nuevos en cada llamada, sin
estado mutable compartido ni mutación de entradas.

## 1. Carga y métodos públicos

```gdscript
const RegionCatalog = preload("res://scripts/region_core/region_catalog.gd")
const RegionGenerator = preload("res://scripts/region_core/region_generator.gd")
const RegionValidator = preload("res://scripts/region_core/region_validator.gd")
const EncounterDirector = preload("res://scripts/region_core/encounter_director.gd")
```

| Script | Método estático | Retorno |
| --- | --- | --- |
| RegionCatalog | get_region(zone_id: String) -> Dictionary | Region o {} |
| RegionCatalog | list_regions() -> Array[Dictionary] | 35 Region nuevas, orden WorldCatalog filtrado |
| RegionGenerator | generate(zone_id: String, seed: int, level: int, difficulty_index: int) -> Dictionary | Layout canónico o {} |
| RegionValidator | validate(layout: Dictionary) -> bool | true sólo para layout v1 canónico |
| EncounterDirector | generate(region: Dictionary, seed: int, walkable: Array, exclude: Array) -> Array[Dictionary] | Spawn candidatos, [] si inválido/sin espacio |

Los nombres anteriores son aliases de preload. Los métodos con prefijo _
y la clase LocalRng son internos, no API estable. Firmas tipadas: el llamador
valida tipos de los argumentos antes de invocarlas; Godot puede coercionar
argumentos, no los datos dentro del Dictionary. Valores String/int estrictos
dentro del layout, no StringName, bool, float o tipos packed. No requiere 002E
para generar; la validez matemática se prueba aparte con 002E.

## 2. Region (9 claves exactas)

| Clave | Tipo | Restricción |
| --- | --- | --- |
| zoneId | String | ID existente WorldCatalog no seguro |
| actIndex | int | 0..4 (técnico, base cero) |
| kind | String | kind de WorldCatalog |
| biome | String | forest, ash, frost, citadel, abyss |
| minLevel, maxLevel | int | banda inclusiva de la tabla |
| layoutKind | String | open, cavern, rooms, ruins |
| enemyArchetypes | Array[String] | perfiles matemáticos exactos Balance, jefe únicamente en lair |
| paletteId | String | igual a biome en v1; selector de paleta, no Resource ni asset |

35 IDs: las siete familias f/c/h/l/r/m/s con sufijo 0..4. Se conservan sus
kinds y actIndex originales; town, i0..i3 y cualquier zona desconocida devuelven
{}. WorldCatalog es la única autoridad del grafo. No se asigna REG, BO ni
nombres definitivos de campaña. Niveles y temas son **pilotos técnicos**;
no desbloquean actos ni representan todo el atlas.

| actIndex | biome/paletteId | niveles | perfiles no jefe |
| --- | --- | --- | --- |
| 0 | forest | 1–14 | frágil, normal, resistente |
| 1 | ash | 15–28 | frágil, normal, élite |
| 2 | frost | 29–42 | normal, resistente, élite |
| 3 | citadel | 43–56 | normal, resistente, élite |
| 4 | abyss | 57–70 | frágil, normal, resistente, élite |

Cada lair añade jefe al final de enemyArchetypes. Las demás zonas no
contienen ese arquetipo. No son especies ni variantes de IA.

| kind | layoutKind | geometría |
| --- | --- | --- |
| field | open | claros amplios y caminos de tres celdas |
| cave, mine | cavern | cámaras escalonadas y galerías |
| house, basement | rooms | estancias rectangulares y pasajes |
| lair, ruins | ruins | cámara cruciforme, sectores y pasadizos |

## 3. Layout (13 claves exactas)

| Clave | Tipo | Dominio |
| --- | --- | --- |
| version | String | edran-region-1 |
| zoneId | String | Region.zoneId |
| seed | int | uint32 0..4294967295 |
| level | int | [minLevel,maxLevel] de Region; también 1..70 |
| difficultyIndex | int | 0..3 (Tormento no soportado aquí) |
| width, height | int | 24..64, producto <=4096; v1 real 32..62 |
| tiles | Array de Array de int | height filas, width columnas; tiles[y][x] == 0 suelo, 1 muro |
| entrance | Dictionary Point | x:int, y:int; celda central de inicio sin origen de viaje |
| gates | Array[Dictionary] | GatePoint, orden lexicográfico del destino WorldCatalog.list_neighbors |
| spawns | Array[Dictionary] | Spawn, 1..48, jefe último si lair |
| props | Array[Dictionary] | Prop, 0..96, sólo decoración |
| paletteId | String | Region.paletteId |

Point, GatePoint, Spawn y Prop tienen coordenadas enteras base cero cada
una en [1,width-2] y [1,height-2], tiles[y][x]==0. Todos los puntos son
distintos entre todas las colecciones (incluida entrance). El conjunto de
piso entero es un único componente de cuatro vecinos, fronteras de muro.
Pasos diagonales no necesarios para conectividad. Conservación de colisiones
y navegación de actores de tamaño real es responsabilidad de A.

### GatePoint (4 claves)

- gateId:String — exacto WorldCatalog.get_gate(zoneId,toZone).id.
- toZone:String — cada vecino exactamente una vez, incluido retorno; no
  puertas nuevas, no gate para destino no vecino.
- x:int, y:int — punto en piso en el lado interior de la frontera, no
  un hueco exterior. Las puertas son áreas de interacción de escena, no
  muros perforados; el controlador define trigger/collider.
- Para campos: town al sur, acto anterior oeste/siguiente este, lair norte
  central; cave/ruins norte izquierda/derecha, house sur izquierda.
  Otros kinds: primera puerta (orden catálogo) al sur, segunda al norte.
  Identificar por gateId, nunca por dirección/número de índice supuesto.

### Spawn (5 claves)

- id:String: spawn/{zoneId}/{ordinal}, ordinal desde 00 con dos dígitos;
  único dentro del layout, no global entre sesiones.
- x:int, y:int: piso, distancia Manhattan >=4 de entrance y **cada gate**;
  los spawns del generador mantienen además distancia mutua >=2.
- archetype:String: miembro de Region.enemyArchetypes. Si lair exactamente
  un jefe, último de la lista; cualquier otra región cero.
- level:int: igual a Layout.level para todos incluido jefe. A congela el
  perfil por actor con CombatBridge.encounter(level,difficultyIndex,archetype).
- Sin especie, asset, IA, modificadores o loot. El director no emite
  eventos de muerte; A registra el actor real y evento por run/visita
  autorizada, conserva idempotencia externa. Un ID spawn no es recibo.

### Prop (4 claves)

- id:String: prop/{zoneId}/{ordinal}, ordinal desde 00.
- kind:String: etiqueta visual técnica, sin autoridad de recursos/botín.
- x:int, y:int: piso no compartido; generado a distancia >=3 de puntos de
  llegada, en celda con >=3 vecinos de suelo. No colocar en paso estrecho.
- Tipos base:
  - forest: root, fallen_branch, moss_stone
  - ash: ash_mound, dry_root, sandstone
  - frost: ice_shard, frost_stone, snow_mound
  - citadel: broken_column, rubble, banner_remnant
  - abyss: basalt, ember_stone, obsidian_shard
  - adicional por layoutKind: cavern → ore_remnant; rooms → broken_furniture;
    ruins → stone_fragment.
- **Sin bloqueo de navegación en v1.** A podrá dar apariencia/colisión
  física sólo tras verificar que no bloquea rutas ni accesos; no se
  garantiza que añadir colliders arbitrarios conserve conectividad.
  No son vetas explotables, cofres, destructibles, recursos ni quest targets.

## 4. Algoritmo y determinismo

- Reproduce (version, zoneId, seed, level, difficultyIndex) por valor y
  orden. Dimensiones/tiles/entrance/gates dependen sólo de zoneId y seed,
  no nivel ni dificultad. Nunca consultar RandomNumberGenerator global.
- Mezcla uint32 de seed con dos caracteres ASCII del ID; LCG
  state=(1664525*state+1013904223)&0xffffffff; índice por producto >>32.
  Flujos separados para terreno, spawns y props mediante XOR fijo;
  Fisher-Yates sobre candidatos de orden fila/columna.
- Cuadrícula 3×3 de sectores, cada cámara incluye centro/conecta por filas.
  En forest red serpenteante; ash tres filas con eje vertical; frost tres
  columnas con eje horizontal; citadel malla completa con caminos más anchos;
  abyss anillo exterior más acceso al centro. Se añade una arista opcional
  por seed donde corresponde. Corredores cardinales a centros y puertas;
  fronteras siempre conservadas. No requiere reintento ni búsqueda infinita.
- Contexto reducido de EncounterDirector: clave exacta
  {zoneId:String,level:int,difficultyIndex:int}. No es el registro Region.
  seed uint32 (generador usa mezclado); walkable:Array de Point únicos
  candidatos interiores 1..62, 1..4096 entradas; exclude:Array de Point
  únicos presentes en walkable, 1..8 (entrance + gates). No modifica inputs.
  Se rechaza contexto/tipos/límites/duplicados incorrectos. Lista vacía
  también significa que no hay candidato seguro: este método **no** valida
  topología ni autoridad del mapa; usar RegionGenerator + RegionValidator
  para consumir layouts.
- Director filtra radio de llegada, ordena por shuffle, coloca grupos de
  3–4 (reducibles si falta espacio; anclas >=8 entre sí, radio 3 del ancla,
  spawns >=2 entre sí). Objetivo no jefe por layoutKind: 24/18/12/16 para
  open/cavern/rooms/ruins, +4 por dificultad, +2 por actIndex, cap 48 menos
  reserva de jefe; el número real puede ser menor si no hay lugar. En lair
  reserva el punto con mayor distancia Manhattan mínima a llegadas, evita
  grupos cercanos y lo emite al final. No se garantiza visibilidad o reto
  óptimo ni se modifican fórmulas de daño.
- Props se eligen luego de spawns, con flujo separado, objetivo acotado
  8..96 según número de pisos y acto; no reutilizar coordenadas.
- Cambiar reglas o catálogo que afecten un layout requiere versión nueva,
  no reinterpretar semillas v1. ID de spawn es local a layout; usar contexto
  de región/visita + ID en el registro de eventos externo.

## 5. Validación y complejidad

validate() examina claves y tipos exactos, dominio de metadatos, dimensiones y
tamaños de arrays **antes** de recorrer, matrices regulares, enteros/muros,
puertas WorldCatalog canónicas y orden, arquetipos, jefe, niveles, props,
identidades y puntos únicos, distancias mínimas de llegada. BFS iterativa
lineal desde entrance (cola con índice frontal, mapa de visitados acotado) debe
visitar todos los pisos. Descartada cualquier estructura arbitraria o
cíclica antes de comparación profunda, se regenera layout con la misma
tupla y compara por valor. Incluso un layout estructuralmente válido pero
distinto del canónico se rechaza; no normalización ni edición in-place.
Todo acotado: BFS O(celdas), memoria O(celdas), director baraja candidatos
acotados y recorre una vez con hasta 48 registros, 24 offsets por grupo;
comprobación más regeneración tiene límite fijo por mapa. No hay bucles de
intentos aleatorios sin cota.

No es autenticación ni anti-cheat; cualquier otra tupla válida produce
otro layout válido, no prueba de entrada, derrota ni recompensa. Tras JSON
parse pueden aparecer floats integrales: para reconstruir usar la tupla
validada y regenerar; no aceptar números no estrictos en validate. A limita
bytes de entrada y valida contexto confiable antes de usarlo.

## 6. Escena y viaje (A, ejemplo no ejecutado aquí)

```gdscript
var meta := RegionCatalog.get_region(destination)
# A elige nivel de encuentro elegible según política de acceso aprobada.
# No pasar nivel de personaje fuera de banda sin decisión explícita.
var layout := RegionGenerator.generate(destination, region_seed, encounter_level, difficulty)
if not RegionValidator.validate(layout):
    return # no cambiar estado ni escena
# tile center en 3D: origin + Vector3((x+0.5)*tile_size, 0, (y+0.5)*tile_size)
# A verifica contacto físico desde from_zone, prepara destino y navegación.
var quote := travel.quote_travel(destination, "gate", event_id)
if quote.is_empty():
    return
var expected_return: String = WorldCatalog.get_gate(from_zone, destination).returnGateId
# Buscar expected_return en layout.gates para llegada de viaje por puerta.
# Si falta, no confirmar. entrance se reserva para llegada sin puerta.
# A verifica además escena preparada, revalida contacto y confirma.
# if travel.commit_travel(quote): swap a escena preparada, persistir por autoridad A.
```

WorldTravel.quote/commit no autoriza por sí solo una visita física, ni niveles.
Town/interiores son seguros externos a este generador; si destino seguro, A
resuelve puerta física usando grafo. Al volver a un acto de nivel inferior,
A necesita política explícita de nivel de encuentro dentro de la banda
(p.ej. nivel de zona congelado, no desbloqueo implícito al capear nivel).
B devuelve {} ante nivel fuera de banda: no aplica clamp silencioso ni
se inventan bloqueos persistentes. Al volver por puerta usar returnGateId;
no generar enemigo ni prop en esa celda. A decide tile_size, altura,
colliders, modelos, animaciones, pathfinding, tamaño de los actores, IA,
recompensas, respawn y persistencia.

## 7. Extensión preparada para GODOT-012B

Interfaz v1 mantiene separados placement y perfiles matemáticos. El futuro
catálogo de contenido recibe Region.zoneId/biome/actIndex/kind + Spawn
(archetype, level, id) y semilla de visita; puede elegir variante/especie,
asset verificado, rol melee/ranged/support y telegráfico sólo compatibles.
No sobrecargar archetype con especie, no llevar multiplicadores legacy a
Balance, no agregar claves a layout v1 sin versionarlo. Resolver una
composición externa estable, no cambiar spawns al renderizar ni duplicar IDs.
El contrato específico de 012B queda sujeto a activación por A.
