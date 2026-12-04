# ACTIVITY_API — GODOT-006C-CORE

Contrato público v1 · 2026-12-04 (ART). Programador B. Base PR #44,
`fea99bdcb1dbdbfa32238c4bd0fdd3d7d01f231a`. Referencia de Balance/Loot
002E `fe413008f29d69f64fd4de74dca5d09ed27146ec` y gameplay #45
`1e872ff2cfa96ba124a419074abf1bac48095637`. Complementa
[DUNGEON_API](DUNGEON_API.md) y [PARALLEL_API](PARALLEL_API.md), sin modificarlos.

## 1. Frontera y firmas

Cuatro módulos públicos RefCounted sin class_name ni nodos. No usan reloj
real, archivos, autoload, recursos mutables compartidos, RNG global ni
dependencias de escena. `activity_rules.gd` es privado (dominios, tipos,
ASCII, LCG uint32). Cargar en este orden conservando rutas y UID:

1. `scripts/dungeons/dungeon_catalog.gd` de 006A (sólo lectura).
2. `scripts/activities/activity_rules.gd`.
3. `scripts/activities/activity_catalog.gd` y `contract_catalog.gd`.
4. `scripts/activities/rift_run.gd` y `contract_board.gd`.

```gdscript
const Activity = preload("res://scripts/activities/activity_catalog.gd")
const Rift = preload("res://scripts/activities/rift_run.gd")
const Contracts = preload("res://scripts/activities/contract_catalog.gd")
const Board = preload("res://scripts/activities/contract_board.gd")
# Activity (estático)
# list_types() -> Array[Dictionary]
# get_type(activity_type: String) -> Dictionary
# entry_quote(context: Dictionary) -> Dictionary
# Rift (instancia)
# configure(context: Dictionary, entry_receipt: String, start_ms: int) -> bool
# register_spawn(spawn_id: String, archetype: String, guardian: bool) -> bool
# advance(now_ms: int) -> bool
# record_defeat(spawn_id: String, now_ms: int) -> bool
# abandon(now_ms: int, reason: String) -> bool
# snapshot() -> Dictionary
# result() -> Dictionary
# Contracts (estático)
# generate_offers(seed: int, board_id: String, level: int) -> Array[Dictionary]
# validate_offers(offers: Array, seed: int, board_id: String, level: int) -> bool
# Board (instancia)
# configure(seed: int, board_id: String, level: int) -> bool
# accept(contract_id: String) -> bool
# record_defeat(event: Dictionary) -> bool
# quote_claim(contract_id: String) -> Dictionary
# mark_claimed(contract_id: String, receipt_id: String) -> bool
# snapshot() -> Dictionary
# restore_state(input: Dictionary) -> bool
```

Consultas e inputs retenidos son copias propias. Invalid devuelve {} o
[] para catálogos, false para mutaciones/predicados. Cada instancia admite
una sola configuración exitosa o restauración (sólo Board). Métodos de
guion bajo son privados. Todos los Dictionary públicos de entrada deben
tener campos exactos; extensiones requieren nuevo contrato. Tipos de
campos verificados estrictamente sin coerción; sólo Board.restore_state
acepta floats JSON finitos, integrales y en rango y reconstruye int.
Los argumentos GDScript tipados pueden ser convertidos por el motor:
validar antes de invocar desde entrada UI/JSON (especialmente reloj).
No llamar a métodos de autoridad desde controles UI sin autorización
de la escena. No son API de seguridad.

## 2. ActivityCatalog

`list_types()` devuelve tres entradas en orden fijo, nuevas cada vez;
`get_type()` devuelve la meta o {} para ID desconocido.

| id (String) | name (String) | minLevel (int) | timed (bool) | requiresStone (bool) | source (String) |
|---|---|---:|---|---|---|
| contract | Contrato | 1 | false | false | contrato |
| rift | Fisura | 1 | false | false | fisura |
| extreme_rift | Fisura extrema | 70 | true | true | fisura-extrema |

Context exacto de entrada:

| Campo | Tipo | Dominio |
|---|---|---|
| activityType | String | uno de los tres id anteriores |
| cls | String | guerrero, cazador, arcanista, paladín, asesino, nigromante, monje |
| level | int | 1..70 |
| difficultyIndex | int | 0..23, las 4 básicas y Tormento I..XX |
| unlockedTorment | int | 0..20 |
| highestRift | int | 0..100 (mejor tier superado, no próximo) |
| tier | int | 0..100 |
| stones | int | 0..1000000, saldo observado antes del débito |
| seed | int | 0..4294967295 |
| runId | String | 1..80 ASCII seguro, no vacío |

Por ASCII seguro se entiende exactamente A–Z, a–z, 0–9, dos puntos, barra,
guion bajo y guion; sin espacios, acentos u otros caracteres.
Antes de 70: highestRift/unlockedTorment=0, dificultad <=3. Tormento requiere
70 y difficultyIndex <= unlockedTorment+3 (aunque 70 sin desbloqueo admite
básicas). tier=0 para contract/rift; extrema exige 70, difficultyIndex>=3,
1 piedra o más y 1<=tier<=min(100,highestRift+1). Nada se ajusta por clamp.
El umbral Maestro y el acceso temprano a contratos/fisura normal son
reglas conservadoras provisionales, no afirmación de paridad web total.

`entry_quote` devuelve exactamente:
`{version:"edran-activity-1",context:Dictionary,stoneCost:int,timeLimitMs:int,receiptId:String}`.
stoneCost=1 y timeLimitMs=900000 sólo extrema; en otro caso ambos 0.
receiptId = "activity-entry/"+runId. Context copia profunda de entrada.
No es evidencia de pago ni comprobación de unicidad global. El sistema A
debe validar saldo real, contexto de personaje, ID persistente, registrar
el recibo y consumir piedra atómicamente antes de configurar; nunca llamar
configure con saldo posterior (se congeló el contexto previo). Si falla un
paso, A conserva/reconcilia su transacción; B no reembolsa ni consume.

## 3. RiftRun

`configure` acepta sólo rift/extreme_rift, contexto válido, entry_receipt
exacto de quote y 0 <= start_ms <= 9007199253840991
(MAX_SAFE=9007199254740991 menos 900000). Una instancia nueva por run.
No verifica que el recibo fue realmente emitido: responsabilidad de A.
Tiempo en ms de simulación inyectados, todos int, monotónico no decreciente
(igual permitido), hasta MAX_SAFE; lastMs inicia en startMs.

| Estado | Transición permitida | Resultado |
|---|---|---|
| sin configurar | configure válido | active, sin mobs, progreso 0 |
| active | registro/baja válida sin deadline | actualiza registro/progreso |
| active | baja de guardián registrado con barra llena antes de deadline | won, guardian |
| active | reloj >= deadline extrema | failed, timeout |
| active | abandon válido (antes de deadline) | failed, abandon/player_defeated |
| won/failed | ninguna mutación | resultado estable |

### Registro y tiempo

- spawn_id: 1..64 ASCII seguro, único incluso después de derrota. A debe
  registrar sólo actores vivos realmente creados en escena. Arquetipos
  exactos de Balance: frágil, normal, resistente, élite, minijefe, jefe,
  jefe de acto. No guardian permite cualquier arquetipo anterior excepto
  "jefe" (no sugerimos usar jefe de acto como mob jugable). Sólo guardian
  con "jefe", una vez, después de progressUnits=1000. No generar nuevos
  mobs al llenar barra, ni altas luego del guardián.
- Máximos conservadores: 512 registrados / 64 vivos incluyendo guardián.
  Con la regla de progreso actual, el límite total no puede alcanzarse
  públicamente (hasta 104 registros: 40 bajas, 63 mobs vivos y guardián);
  límite de 512 protege futuras extensiones. No se podan IDs.
- `advance(now_ms)` devuelve true si reloj válido, incluso si causa timeout;
  false si no activo, retrocede o sale del rango. En normal no vence,
  elapsedMs sigue avanzando, remainingMs siempre 0.
- `record_defeat(spawn_id,now_ms)`: comprobar primero reloj, actor
  registrado y no derrotado. Evento inválido no modifica estado ni reloj.
  Si evento válido llega a elapsedMs>=900000 en extrema, pasa a failed
  timeout y devuelve false (baja **no** registrada). Única mutación al
  devolver false es este timeout intencional; A debe consultar snapshot
  o result para actualizar escena. Las bajas antes de tiempo suman
  +80 por "élite", +25 para otros no guardian, saturado a 1000. Se pueden
  derrotar mobs sobrevivientes tras llenar barra sin progreso adicional.
- `guardianReady` significa únicamente umbral de progreso cumplido; no
  implica actor creado. Derrotar guardián real termina aunque queden mobs.
  `abandon` sólo "abandon"/"player_defeated"; si tiempo vencido prevalece
  timeout. Devuelve true en transición terminal aceptada. No reembolso.
- Una vez terminal se rechazan todas las mutaciones, incluido otro reloj,
  otra configuración o muerte. A debe llamar advance periódicamente con
  tiempo autorizado (no depender de que llegue evento de muerte).

### Snapshot exacto

| Campo | Tipo | Significado |
|---|---|---|
| version | String | edran-rift-1 |
| context | Dictionary | Context de entrada congelado |
| entryReceipt | String | recibo de entrada |
| startMs, lastMs, elapsedMs, remainingMs | int | inicio, último, último−inicio, max(0,límite−elapsed) o 0 normal |
| progressUnits | int | 0..1000, unidades de décima porcentual |
| guardianReady | bool | progressUnits==1000 |
| guardianId | String | "" o ID guardián registrado |
| state | String | active/won/failed |
| reason | String | "" activa, guardian victoria, timeout/abandon/player_defeated fracaso |
| registered | Array[Dictionary] | en orden de altas, cada {id:String,archetype:String,guardian:bool,defeated:bool} |
| result | Dictionary | igual a result(), vacío activa |

snapshot()={} antes de configurar. Nunca expone Node ni datos de perfil.
No restore público de fisuras en v1; guardar expediente activo no está
autorizado. El resultado terminal es:

```
{version:"edran-activity-result-1", runId:String,
 receiptId:String, activityType:String, source:String, tier:int,
 inTime:bool, won:bool, reason:String, elapsedMs:int, context:Dictionary}
```

receiptId="activity-result/"+runId; activityType rift/extreme_rift; source
fisura/fisura-extrema. inTime=true **sólo** si extrema ganada; false normal
o fallida. tier=0 normal. result()={} sin configurar/activa. Terminal
consultable repetidamente, siempre misma identidad y contenido por copia;
no es comando de premio ni segundo ledger. A usa `won` como requisito
previo a su transacción autorizada. Toda derrota queda sin premio de
finalización. Recibo idempotente debe vivir en perfil/autoridad de A;
sin ello el resultado no protege contra replay entre instancias.

## 4. ContractCatalog

`generate_offers(seed:int,board_id:String,level:int)`: seed uint32,
board_id 1..48 ASCII seguro, level 1..70. RNG LCG uint32 (1664525*state +
1013904223 mod 2^32; selección por producto >>32), sin semilla de Godot.
Exactamente cinco ofertas (índices 0–4). Cada una:

| Campo | Tipo | Dominio |
|---|---|---|
| id | String | "contract/"+board_id+"/"+índice |
| kind | String | archetype/elite/activity |
| target | String | según plantilla |
| goal | int | múltiplos definidos abajo |
| rewardKind | String | gold/materials/item/xp (intención, no importe) |
| level | int | nivel congelado del tablero |

| Plantilla | Objetivo | Cantidad |
|---|---|---|
| archetype | frágil, normal, resistente, élite | 5..30, paso 5 |
| elite | élite | 2..12, paso 2 |
| activity | crypt, ruins, caverns cuyo minLevel de 006A sea <=level | 10..40, paso 5 |

Elección uniforme de plantillas, targets, cantidades y etiquetas con
PRNG local; puede haber objetivos de igual contenido, pero IDs son
distintos. board_id se usa sólo para identidad, no RNG. `validate_offers`
exige 5, campos exactos y tipos estrictos y regeneración en orden.
Restauración usa el mismo validador interno permitiendo números JSON
integrales validados. Cambiar catálogo/PRNG/draw order requiere versionar
tablero (y no reinterpretar snapshots viejos). No generar ofertas para
especies/actos aún no portados.

## 5. ContractBoard

Una instancia por tablero. configure(seed,board_id,level) genera catálogo
inmutable; restore_state(input) sólo en instancia nueva. A garantiza
boardId único y persistente incluso ante recarga, no reutilizar misma
identidad. No hay refresco automático, no reaceptar IDs activos/cobrados.

`accept(contract_id)`: sólo oferta existente nunca aceptada/cobrada;
hasta cinco activos, inicia progreso 0. `record_defeat(event)` acepta
únicamente este esquema exacto:

| Campo | Tipo | Dominio |
|---|---|---|
| id | String | 1..128 ASCII seguro, único evento (derivado de runId + spawnId) |
| archetype | String | arquetipo Balance (lista en §3) |
| activityId | String | crypt/ruins/caverns/arena/rift/extreme_rift |
| level | int | 1..70; nivel real de enemigo |
| elite | bool | true si y sólo si archetype=="élite" |

A construye identidad sin ambigüedades (no concatenar arbitrariamente
componentes con delimitadores que puedan colisionar; reservar un esquema
con longitudes/ordinal o hash estable, respetar límite 128; no truncar).
Todo evento válido nuevo se guarda incluso si no hay activos/coincidencia.
Retorna true por la aceptación del recibo, no significa premio ni que
haya incrementado algún contrato. Repetición falsa, no progreso retroactivo.
Cada activo coincidente suma 1 hasta goal, un evento puede sumar a varios.
No filtrar level contra nivel de oferta; sólo dominio válido (el nivel de
oferta congela la intención de premio). No confiar en UI para registrar
muertes. Límite **4096** IDs por tablero, incluido no coincidentes; falla
cerrada sin podar historial. A debe gestionar rotación/autorización de
eventos recientes y conservar recibos de recompensas al rotar; un tablero
nuevo por sí solo no puede detectar replays de un tablero anterior.

### Reclamo en dos fases

`quote_claim(contract_id)` retorna {} salvo activo al 100%, caso en que:
`{receiptId:String,contractId:String,source:"contrato",rewardKind:String,level:int}`
con receiptId="contract-result/"+contract_id. Consulta no consume. A debe
validar contexto canónico de premio y aplicar una transacción idempotente,
incluso al reintentar tras caída entre premio y confirmación.
`mark_claimed(contract_id,receipt_id)` comprueba elegibilidad y recibo
exacto, mueve activo a claimed. No verifica el premio real; sólo llamar
después de confirmación de A. Una vez cobrado, quote={}, mark=false,
accept=false. No aceptar inferencias de UI como comprobante. No existe
valor de recompensa, débito o XP en este módulo.

### Snapshot y restauración

```
{version:"edran-contract-board-1", seed:int, boardId:String, level:int,
 offers:Array[Offer], active:Array[{id:String,progress:int}],
 claimed:Array[String], eventIds:Array[String]}
```

snapshot()={} antes de configurar. offers conserva orden y cinco completos
aunque activos/cobrados; active orden de aceptación de los aún activos;
claimed en orden de confirmación; eventIds en orden de registro. Arrays
nuevos cada vez, copia profunda donde hay objetos. `restore_state` valida
todo antes de confirmar; tamaño de arrays antes de recorrer y campos
exactos. Activos y cobrados disjuntos, IDs conocidos y sin duplicados;
progreso integral 0..goal y <=cantidad de eventIds; reclamados requieren
al menos goal eventos totales. Recibos únicos, <=4096. JSON integral se
normaliza (int o float finito, floor exacto, dominio); no se confía en
parseo/truncamiento. Se preserva orden, sin mutar entrada. Fallo deja
instancia vacía y permite reintentar. Restaura catálogo por tupla canónica.
El snapshot no conserva atributos de cada baja ni timestamp de aceptación,
por lo que no prueba el matching histórico ni protege contra edición
intencional de guardado; es validación estructural, no anti-cheat.
A valida perfil, autoridad y política de persistencia/rotación, no premia
datos arbitrarios aun si restore_state los acepta.

## 6. Ejemplos de integración de A (pseudocódigo, no implementado)

```gdscript
var quote := Activity.entry_quote(authoritative_context)
if quote.is_empty():
    return
# A valida perfil/saldo/recibo, consume stoneCost y persiste transacción
# con quote.receiptId. Sólo tras éxito real:
var run := Rift.new()
if not run.configure(quote.context, quote.receiptId, simulation_ms):
    return # A reconcilia/cancela su transacción de entrada
# Crear cada actor real y registrar: run.register_spawn(id, archetype, false).
# Por tick de simulación: run.advance(simulation_ms).
# Al morir actor autorizado:
if run.record_defeat(spawn_id, simulation_ms):
    # A emite únicamente sus eventos autorizados de baja/contrato.
    pass
var state := run.snapshot()
if state.guardianReady and state.guardianId == "" and state.state == "active":
    # Crear guardián real; registrar con arquetipo jefe y guardian=true.
    pass
var outcome := run.result()
if not outcome.is_empty() and outcome.won:
    # A acredita actividad una vez usando outcome.receiptId (ledger persistente),
    # contexto de entrada congelado y fuente/tier/inTime; no repetir premio
    # por matar guardián y finalizar actividad con la misma identidad.
    pass
```

Para contratos crear Board.new(), configure(...), accept(id) y al recibir
**muertes reales** llamar board.record_defeat(event). Al pedir cobrar:
obtener quote_claim, ejecutar transacción autorizada de A con ese receiptId,
y sólo tras éxito (o confirmación idempotente de transacción anterior)
mark_claimed(id,receiptId); persistir juntos según contrato futuro de A.
El tablero captura nivel, no clase/dificultad; la autoridad A decide
contexto de recompensa elegible (incluido nivel del encuentro si Tormento,
que exige 70), cantidades y XP. No usar automáticamente una oferta vieja
de nivel <70 como contexto de Tormento inválido. Pendiente decidir cómo
congelar/guardar contexto adicional sin cambiar este esquema.

Ni 006C ni 006A modifican inventario, wallet, piedra, XP de personaje o
gemas, desbloqueos, dificultad o perfil. El core V2 es autoridad matemática
y A es autoridad de recompensas y eventos. Las dos fases de reclamo son
fronteras, no transacciones completas de economía. No activar premios
de fisura ni contratos hasta integración y revisión de esos recibos.
