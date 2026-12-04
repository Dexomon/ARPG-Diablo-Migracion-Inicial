# DUNGEON_API — edran-dungeon-1 (GODOT-006A)

Contrato público del núcleo procedural. Fecha: 2026-12-04 (Argentina).
Base exacta de gameplay: PR #42, `58c498efac0bbc6415beb33951df0c30c028db3b`.
Dueño del núcleo: Programador B. Consumidores de escena, recompensas,
instalador y perfiles: Programador A, sin dependencias en sentido inverso.
Complementa, no modifica, [PARALLEL_API.md](PARALLEL_API.md).

## 1. Carga y firmas públicas

Todos son scripts `RefCounted`, sin `class_name`, autoloads, escenas, nodos,
recursos de arte, señales, archivos ni RNG compartido. Los tres primeros
exponen métodos estáticos; el cuarto representa una instancia de expedición.

```gdscript
const DungeonCatalog = preload("res://scripts/dungeons/dungeon_catalog.gd")
const DungeonGenerator = preload("res://scripts/dungeons/dungeon_generator.gd")
const DungeonValidator = preload("res://scripts/dungeons/dungeon_validator.gd")
const DungeonRun = preload("res://scripts/dungeons/dungeon_run.gd")

# DungeonCatalog
# static get_activity(activity_id: String) -> Dictionary
# static list_activities() -> Array

# DungeonGenerator
# static generate(activity_id: String, seed: int, level: int, difficulty_index: int) -> Dictionary

# DungeonValidator
# static validate(layout: Dictionary) -> bool

# DungeonRun (instancia)
# configure(layout: Dictionary, run_id: String) -> bool
# snapshot() -> Dictionary
# record_defeat(spawn_id: String) -> bool
# can_exit() -> bool
# complete() -> bool
```

Orden de copia conservando rutas: catálogo → generador → validador → sesión →
pruebas. No hace falta registrar scripts en Project Settings. Las firmas
aceptan los tipos GDScript declarados, no datos arbitrarios de UI o JSON.
Los consumidores deben comprobar tipos antes de llamar métodos tipados,
pues GDScript puede convertir argumentos automáticamente. Las comprobaciones
de los campos internos del validador son estrictas (`typeof`, sin coerción
de floats, bools, StringName ni enteros fuera de rango).

Todas las consultas devuelven estructuras nuevas, independientes; la sesión
sólo conserva una copia profunda tras validar. No hay mutación de entradas.
Ante ID/descripción o dominio inválido, `{ }` (diccionario vacío) o `false`,
según la firma. Los métodos prefijados por guion bajo y clases auxiliares son
internos y no constituyen API.

## 2. Activity (catálogo)

| Campo exacto | Tipo | Contrato |
|---|---|---|
| id | String | `crypt`, `ruins`, `caverns` (exactos, sin traducción) |
| name | String | Nombre visible provisional original |
| minLevel | int | Nivel mínimo inclusivo de acceso |
| roomCount | int | Cantidad total, incluidas entrada y jefe |
| minRoomSize, maxRoomSize | int | Anchura y altura mínimas/máximas inclusivas en celdas |
| enemyArchetypes | Array[String] | Tipos no jefe, compatibles con Balance |
| bossArchetype | String | `jefe` |

| id | name | minLevel | roomCount | tamaño | enemyArchetypes |
|---|---|---:|---:|---|---|
| crypt | Cripta del Velo Cenizo | 1 | 5 | 5–8 | frágil, normal |
| ruins | Ruinas de la Aguja Partida | 10 | 7 | 6–9 | normal, resistente, élite |
| caverns | Cavernas de la Raíz Umbría | 20 | 9 | 7–10 | frágil, resistente, élite |

`get_activity` devuelve una entrada nueva o {} si no existe.
`list_activities` devuelve un Array nuevo en el orden de la tabla, con las
entradas y arrays internos independientes. No se desbloquea nada en el
personaje; minLevel sólo comprueba elegibilidad local.

Los arquetipos son claves exactas de `balance/encounter.gd.enemy(level,
index, archetype)` (núcleo #39, `7818be89b3db411dcccfb47e3ef5a78963009bed`).
Definen perfil matemático, no especie, modelo, animación ni IA.

## 3. Layout (salida canónica de generate)

`generate(activity_id, seed, level, difficulty_index)` no modifica el RNG
global. Si actividad desconocida, semilla fuera de uint32, nivel fuera de
[minLevel, 70] o dificultad fuera de [0,3], devuelve {} sin generar mapa.

| Campo exacto | Tipo | Dominio / significado |
|---|---|---|
| version | String | Literal `edran-dungeon-1` |
| activityId | String | ID del catálogo |
| seed | int | 0–4294967295 inclusive |
| level | int | 1–70 inclusive y >= minLevel |
| difficultyIndex | int | 0–3 inclusive |
| width, height | int | Celdas, máximo 64 por eje |
| tiles | Array[Array[int]] (arrays GDScript ordinarios) | `tiles[y][x]`, exactamente height filas y width columnas. 0 suelo transitable, 1 muro. |
| rooms | Array[Dictionary] | Room, orden desde entrada hasta jefe |
| entrance | Dictionary | Point en la primera sala |
| exit | Dictionary | Point en la última sala, distinto a entrance |
| spawns | Array[Dictionary] | Spawn, primero enemigos comunes/grupos y último el jefe |

### Point

`{x:int, y:int}`. Coordenadas base cero: 0 <= x < width; 0 <= y < height.
Para todo Point de entrada/salida/spawn se exige además interior del mapa,
tile 0 y pertenencia a la sala indicada. Los bordes del mapa son muros.

### Room

`{id:String, x:int, y:int, width:int, height:int}`. Identidad única
`room-NN` con dos dígitos, desde 00. Rectángulo semiabierto
[x, x+width) × [y, y+height), todo de piso, no solapado con otros. Tamaños
del catálogo. Los corredores son pisos fuera de estos rectángulos, sin una
colección adicional ni diagonal transitable. Entrada y salida en el centro
entero (`x + width/2` truncado, análogo y).

### Spawn

`{id:String, x:int, y:int, archetype:String, level:int, boss:bool}`.

- `id`: estable dentro del layout; `spawn-NN-MM` (índice de habitación,
  índice de enemigo), `boss-NN` para el jefe. Único también frente a IDs Room.
  No global entre expediciones; el emisor de recompensas usará su contexto
  de sesión y un ID de evento estable derivado de este spawn.
- x/y: celda interior de una habitación (no en su perímetro), piso
  alcanzable y distinta de entrada, salida y los demás spawns.
- archetype: miembro de enemyArchetypes de la actividad si boss=false;
  bossArchetype si boss=true.
- level: layout.level para no jefe; min(70, layout.level+1) para jefe.
  No es el nivel del personaje tras recibir premios.
- boss: booleano estricto. Exactamente uno en toda la mazmorra, en la última
  habitación; la primera no tiene enemigos.

Cada habitación intermedia tiene exactamente 2 + difficultyIndex spawns.
Conteo total: (roomCount - 2) × (2 + difficultyIndex) + 1.
Cripta 7–16, ruinas 11–26, cavernas 15–36. Límite global 36 spawns, 9 salas,
4096 celdas (límite conservador; actual máximo 44×44). Los mapas actuales
miden 38×26, 41×41 y 44×44 respectivamente. Todas las celdas transitables
forman un único componente de cuatro vecinos.

La misma tupla (version, activityId, seed, level, difficultyIndex) reproduce
el mismo Layout, incluyendo orden, IDs y spawns, aun si cambia el RNG global.
El algoritmo fijo v1 usa LCG uint32 (1664525 × state + 1013904223 módulo
2^32) y elección por producto desplazado 32 bits. Dibujado de salas en
celdas de una cuadrícula de tres columnas, recorrido serpenteante y
corredores ortogonales en L. No se depende de implementación del RNG de Godot.
Los cambios futuros del canon (catálogo, distribución, PRNG u orden) requieren
una **versión nueva**, no reinterpretar semillas v1.

## 4. Validate

`validate(layout)` devuelve true únicamente para Layout canónico v1; no
normaliza ni corrige. Rechaza campos ausentes o extras (en todo el árbol),
tipos no exactos, rangos inválidos, dimensiones y arrays excesivos antes
de iterar, tiles irregulares, solapamientos, bordes abiertos, puertas/spawns
incorrectos, IDs/posiciones duplicados, jefe ausente o múltiple, arquetipos
o niveles incompatibles y cambios de semilla o contenido.

BFS iterativa de cuatro vecinos desde entrance con cola de índice frontal:
comprueba salida, todos los spawns y cada celda de piso, incluidos
corredores. Coste BFS O(width × height), espacio O(width × height), visita
cada piso a lo sumo una vez. Después de validar la estructura entera,
reproduce la semilla y compara por valor. Esto también rechaza diseños
bien formados pero no generados por esta versión. No se recurre sobre
entrada arbitraria, no se duplica ni compara profundamente antes de acotar
el árbol. No es firma criptográfica ni anti-cheat: otro layout generado
válido es indistinguible de uno autorizado por la escena.

La API es en memoria. JSON.parse puede devolver floats aun para números
integrales: no pasar el resultado crudo. Para futura persistencia aprobada,
recrear desde la tupla validada y convertir enteros sólo después de verificar
los tipos/rangos (sin truncar), no persistir esta sesión por ahora.

## 5. DungeonRun — estado de objetivo

Una nueva instancia representa UN run; no puede reconfigurarse después de
la primera configuración válida ni después de completarse. Un intento
inválido no cambia el estado, y permite reintentar.

| Método | Éxito | Rechazo |
|---|---|---|
| configure(layout, run_id) | true: valida y copia layout, todos los spawns pendientes | false si ya configurado, layout inválido, ID vacío/solo espacios o más de 128 unidades UTF-16 |
| snapshot() | Snapshot nuevo, ver abajo | {} antes de configuración |
| record_defeat(spawn_id) | true para ID pendiente: lo consume una única vez | false si no configurado, ID desconocido/repetido o run completado; sin mutación |
| can_exit() | true si configurado, todos derrotados y aún no completado | false en cualquier otro caso |
| complete() | true si can_exit(), marca finalización y consume permiso de salida | false si pendiente, no configurado o finalización repetida |

`run_id` es provisto por autoridad externa, identidad exacta no vacía; no
se genera ni se garantiza unicidad entre instancias aquí. No se trunca ni
normaliza.

Snapshot (campos exactos):

| Campo | Tipo | Significado |
|---|---|---|
| runId | String | ID de la expedición, exacto |
| layout | Dictionary | Copia profunda del Layout canónico congelado |
| pendingSpawnIds | Array[String] | Pendientes en orden original de spawns |
| defeatedSpawnIds | Array[String] | Derrotados en orden de recepción |
| exitUnlocked | bool | Igual a can_exit() |
| completed | bool | Finalización confirmada |

Derrotar al jefe primero no basta: se exige derrotar **todos** los spawns.
No importa el orden real de bajas. Después de complete(), completed=true,
exitUnlocked=false (permiso consumido). Ambas listas forman una partición
de los IDs del mapa; nunca contienen duplicados. Una mutación de snapshot
o de layout pasado no altera el run.

## 6. Integración futura de la escena (no implementada en 006A)

```gdscript
var layout := DungeonGenerator.generate(activity_id, seed, character_level, difficulty)
var dungeon := DungeonRun.new()
if not dungeon.configure(layout, authoritative_run_id):
    return # no entrar; preservar estado anterior
# La escena consume una copia de layout, crea geometría y actores.
# Congela perfiles con CombatBridge.encounter(spawn.level,
# layout.difficultyIndex, spawn.archetype). Guarda spawn.id en el actor.

# Al recibir la muerte real y autorizada del actor:
if dungeon.record_defeat(spawn_id):
    # La escena actualiza sus objetivos; el emisor de recompensas existente
    # procesa el evento estable UNA vez con su propia lógica de recibos.
    pass

# Al interactuar realmente con la salida:
if dungeon.complete():
    # La escena decide transición y, si procede, eventos de actividad.
    pass
```

Es pseudocódigo de integración, no un cambio automático a escena/installer.
Los eventos de baja y salida han de ser confirmados por la escena; nunca se
debe exponer record_defeat/complete a comandos de UI arbitrarios ni usar
can_exit() por sí solo como demostración de muerte o contacto con salida.
El núcleo no emite XP, botín, oro, materiales, recompensas por actividad,
recibos de economía ni mutaciones de inventario, ni escribe perfiles.
La escena y las autoridades publicadas de combate/loot/progresión/economía
conservan esa responsabilidad. Mantener el registro de recompensas separado
del objetivo; si una emisión falla, la autoridad de premios decidirá el
reintento con su recibo original, no falsear otra muerte.
