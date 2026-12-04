# EXPLORATION_API — GODOT-023B

Núcleo de consultas de exploración y vida cotidiana de Edran. Tres scripts
`RefCounted`, métodos estáticos, sin escena, RNG, IO ni mutaciones externas.
Depende sólo de WORLD_API (catálogo y restauración lógica temporal) y del
propio catálogo. No sustituye WORLD_API, INTERIOR_API ni COLLECTION_API.
Las identidades y el contacto físico provienen exclusivamente de A; las
consultas son valores reproducibles, no comprobantes ni permisos firmados.

## Convenciones

IDs sensibles a mayúsculas, tipos exactos de Godot, no coerción; los registros
tienen exactamente las claves indicadas. Resultados siempre nuevos o copias
defensivas profundas. Las cotizaciones no reservan nada. Los límites de
longitud/stock/revisión son protecciones del adaptador, no balance ni economía.
Estado y autoridad contienen datos ya normalizados por A; un entero de JSON
decodificado a float se debe normalizar antes de llamar. No pasar árboles
arbitrarios de guardado a este núcleo: A limita tamaño antes del parseo.

## exploration_catalog.gd

- `list_features() -> Array[Dictionary]`: siete registros en el orden de la
  tabla, estable.
- `get_feature(id: String) -> Dictionary`: registro o `{}` (ID desconocido o
  mayor a 32 caracteres).

Feature: seis claves `id:String, kind:String, name:String, requirements:Dictionary,
source:String, legacyParams:Dictionary`. `source` refiere a símbolos de
`js/main.js`. Los parámetros son datos históricos, **no** estadísticas activas.
En legacyParams, descriptive_only=true indica ausencia de ejecución del sistema;
false indica que existe una consulta básica de viaje/montura, nunca que se
haya implementado movimiento, ataque o velocidad. Requirements son metadatos
de la actividad y sólo tienen las claves que se indican abajo.

| id | kind | name | requirements |
|---|---|---|---|
| fast-travel | travel | Viaje rápido | worldContract:String, discoveredDestination:bool, activatedWaypoint:bool |
| mount | travel | Montura | minLevel:int, actorAlive:bool, paused:bool |
| boat | travel | Barco | descriptive_only:bool, departureZone:String |
| archipelago | exploration | Archipiélago | descriptive_only:bool |
| fishing | lifestyle | Pesca | zoneId:String, npcId:String, descriptive_only:bool |
| cooking | lifestyle | Cocina | zoneId:String, npcId:String |
| blessings | lifestyle | Bendiciones | zoneId:String, npcId:String, descriptive_only:bool |

Además de descriptive_only:bool, legacyParams contiene:

- fast-travel: activationRadiusLegacy:int (40), legacyHub:String,
  legacyMapIncludesD0:bool, legacyWaypointPrefixes:String.
- mount: movementPct:int (60), blocksAttack:bool, damageDismounts:bool,
  legacyKey:String (G).
- boat: seaZoneLegacy:String (w0), movementPct:int (60), excludesMount:bool,
  dockTargetsLegacy:Array[String] (town, w1..w6; no son nuevas zonas de World).
- archipelago: maxIslands:int (6), maxPlacementAttempts:int (800),
  seaSizeLegacy/islandSizeLegacy:Array[int] (2 dimensiones cada una),
  islandNames:Array[String] (10 nombres candidatos), islandMissions:Array[Dictionary]
  (id:String,count:int), seaMissions:Array[Dictionary] (id:String, count:int
  sólo para monstruos/explorar; seconds:int sólo para contrabando).
- fishing: species:Array[Dictionary] (id:String,weight:int o float), seis filas,
  waitMinMs:int, waitMaxMs:int, biteMs:int. Pesos históricos suman 100, no RNG.
- cooking: maxActiveFishMeals:int (1), paidServices:Array[Dictionary] (id:String,
  seconds:int,effects:Array[Effect]). Los tres servicios no son recetas
  de ingredientes porque el legacy sólo tiene compra por oro.
- blessings: services:Array[Dictionary] (id:String,seconds:int,freeLegacy:bool,
  effects:Array[Effect]; sólo menor incluye fullHealLegacy:bool).

Effect (descriptivo): id:String, v:int, t:String (p porcentual/f plano según
legacy; **no** traducción a stats Godot). Los arrays de datos no necesitan
ser tipados en runtime, pero cada elemento cumple estos dominios.

## travel_rules.gd

`quote(state: Dictionary, request: Dictionary, authority: Dictionary) -> Dictionary`

- state: TravelState de WORLD_API; se valida restaurando en una instancia
  desechable de WorldTravel (revision int estricto); no confirma ni adapta
  un estado inválido.
- request exacto: kind:String (hasta 16), to:String (hasta 4).
- authority exacta, suministrada por controlador de A:

| campo | tipo | restricción |
|---|---|---|
| characterId | String | identidad estable WORLD_API, 1..80 ASCII |
| activeCharacterId | String | debe coincidir con characterId |
| currentZone | String | debe coincidir con state.currentZone |
| revision | int | 0..4096, debe coincidir con state.revision |
| level | int | 1..70 |
| actorAlive | bool | true para cotizar |
| paused | bool | false para cotizar |
| mounted | bool | estado actual confirmado por A |
| atGateId | String | "" o ID de puerta dirigida saliente del origen actual, hasta 80 |
| waypoints | Array[String] | hasta 40; sin duplicados, sólo campos f0..f4 descubiertos y activados según A |

Resultado siempre cinco claves: allowed:bool, reason:String, from:String,
to:String, requirements:Dictionary. from/to vacíos si el contexto no se pudo
validar; después son el origen conocido y el destino solicitado (no afirmar
que un destino rechazado existe). reason es estable:

| kind | allowed exige | requirements |
|---|---|---|
| gate | WorldTravel.can_travel(to,"gate") y contacto con gate exacta | gateId:String (vacío si no existe) |
| waypoint | WorldTravel.can_travel(to,"waypoint") y destino activado (town implícito) | discoveredDestination:bool, activatedWaypoint:bool |
| mount | mismo origen/destino, nivel >=20, no montado | minLevel:int |
| dismount | mismo origen/destino, montado; nivel válido sin mínimo 20 | vacío |
| boat / archipelago | siempre false, no forman parte de WORLD_API | descriptive_only:true |

Un permiso de montura no aplica velocidad, no mueve actor, no desactiva
ataque ni responde a daño. Se permite desmontar aun si el nivel actual es
menor de 20 para no dejar atrapado a un perfil restaurado; decisión provisional
de seguridad del adaptador, no nuevo requisito de gameplay. Un gate o
waypoint válido no cambia estado: A debe volver a validar autoridad y usar
quote_travel/commit_travel con eventId propio y escena preparada. La montura
no se bloquea por clase de zona ni se habilita dentro de barcos inexistentes;
las restricciones físicas adicionales las define A.

Códigos reason (primera causa según orden de validación):
ok, invalid_schema, invalid_request, invalid_authority, inactive_character,
invalid_state, stale_authority, actor_unavailable, world_denied,
gate_contact_required, waypoint_not_activated, same_zone_required,
level_required, already_mounted, not_mounted, descriptive_only.
No hay efectos ni recibos de premios en los resultados.

## recipes.gd

- `list_recipes() -> Array[Dictionary]`: cinco recetas de FOOD, orden legacy.
- `quote(recipe_id: String, authority: Dictionary) -> Dictionary`: consulta
  de ingredientes, nunca consumo ni aplicación de efectos.

Recipe: id:String (sopa/trucha/carpa/luna/sangre), name:String, npcId:String
(cocinero), zoneId:String (i2), ingredients:Array[Ingredient], output:Output.
Ingredient: id:String (nombre exacto de FISH y fst), count:int positivo.
Output: id:String, name:String, kind:String (fish-meal), durationSeconds:int,
legacyEffects:Array[Effect], descriptive_only:bool (siempre true).
No Item, lista de premios, instancia, token ni cantidad de recompensa.

| id | ingrediente | cantidad | duración legacy (s) |
|---|---|---:|---:|
| sopa | Sardina | 3 | 120 |
| trucha | Trucha | 2 | 120 |
| carpa | Carpa dorada | 1 | 180 |
| luna | Pez Luna | 1 | 180 |
| sangre | Pez de Sangre | 1 | 120 |

RecipeAuthority exacta: characterId:String y activeCharacterId:String (ASCII
como WORLD_API, iguales), zoneId:String, npcId:String (IDs ASCII de 1..80,
deben ser i2/cocinero para consultar con éxito), actorAlive:bool, level:int
1..70 (no hay mínimo de receta), stock:Dictionary (0..6 claves, nombres de
FISH exactos, valores int 0..1.000.000; ausente significa 0). El npcId sólo
se suministra cuando A confirmó el contacto; el núcleo no inspecciona escena.
No hay flag de pausa porque el menú de NPC legacy se usa con pausa.

RecipeQuote exacto: allowed:bool, reason:String, ingredients:Array[Ingredient],
output:Dictionary (Output o vacío). Para receta conocida, ingredientes y
output son canónicos incluso si se deniega; para desconocida (incluidos IDs
>32) se devuelven [] y {}. Códigos: ok, unknown_recipe, invalid_authority,
inactive_character, actor_unavailable, npc_contact_required,
insufficient_ingredients. allowed sólo significa que el contexto y stock
alcanzan para la consulta de esa receta. No autoriza ejecutar buffs ni descontar
peces. No se devuelve oro, materiales, XP, loot, ni progreso de colección.

## Integración y compatibilidad

A decide disponibilidad narrativa, contacto, sesión de NPC, stock y política
de reemplazo de comida. Usa su propia fuente autoritativa inmediatamente antes
de cualquier transacción (si en el futuro se aprueba). No convertir una
cotización ni un parámetro histórico en recompensa. No hay API commit, persistencia
ni señal. Las islas, el mar y los puntos de pesca no son zonas/escenas de Godot.
El único uso de WorldTravel es restore_state/can_travel sobre una copia de la
instancia; no cambia mundo, colección ni inventario. Sin dependencia circular.
