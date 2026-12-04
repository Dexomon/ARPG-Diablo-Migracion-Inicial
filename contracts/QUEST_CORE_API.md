# QUEST_CORE_API — GODOT-008C-QUEST-CORE

Piloto técnico de misiones secuenciales, no campaña aprobada. Independiente
de `scripts/quests/` (entrenamiento), de los contratos dinámicos 006C y de
balance/loot instalados. Dependencia de lectura: WORLD_API (008B). Los
dos scripts son RefCounted, sin nodos, reloj, RNG, archivos, economía ni señales.

## 1. Convenciones

Los IDs distinguen mayúsculas. `character_id`: ASCII seguro 1..80;
`event.id`: ASCII seguro 1..128. Alfabeto `[A-Za-z0-9:_/-]`.
A provee identidad estable y eventos únicos por perfil, incluidos los
no coincidentes. Los IDs de misión, objetivo, zona y etiquetas vienen del
catálogo, no son aportes libres de UI. Todos los resultados son copias
defensivas. Un rechazo no muta el estado. Los diccionarios admitidos tienen
exactamente las claves indicadas; los números dentro de eventos son int
estrictos; restore acepta los int de JSON representados como float finito
e integral, sin truncar.

`QuestCatalog` y `QuestState` son alias de preload, no clases globales.
Versiones `edran-quest-catalog-1` (constante, catálogo fijo) y
`edran-quest-state-1` (constante y campo version del snapshot).

## 2. quest_catalog.gd

| Método estático | Retorno |
|---|---|
| `get_quest(id: String) -> Dictionary` | Quest o {} si inválido |
| `list_quests() -> Array[Dictionary]` | Ocho pilotos en orden fijo |
| `validate_catalog() -> bool` | Comprueba dominio, campos, objetivos/targets, zonas, unicidad y DAG por DFS |

### Quest (7 claves)

| Clave | Tipo | Dominio |
|---|---|---|
| id | String | pilot-* en la tabla |
| name | String | Nombre de la misión |
| description | String | Descripción marcada "Piloto:" |
| prerequisites | Array[String] | IDs conocidos, únicos, sin dependencia circular |
| minLevel | int | 1..70; gate de aceptación, no regla narrativa |
| objectives | Array[Dictionary] | 1..10 Objective, secuencia ordenada |
| rewardKind | String | xp, gold, materials, item, none |

### Objective (5 claves)

| Clave | Tipo | Dominio |
|---|---|---|
| id | String | ID local único dentro de esa Quest |
| kind | String | visit, kill, interact, collect |
| target | String | Según el kind; ver abajo |
| zoneId | String | Zona WORLD_API exacta, o "" (cualquiera) |
| required | int | 1..100; eventos confirmados, no cantidades externas |

El dominio de visit es toda zona de WORLD_API; en el catálogo actual el
target es igual a zoneId. Kill usa exactamente los siete arquetipos
Balance 002E: frágil, normal, resistente, élite, minijefe, jefe, jefe de acto.
Interact sólo `pilot-board` (tablón piloto), `pilot-route-marker`
(marcador de ruta piloto); collect sólo `pilot-evidence` y `pilot-supply`
(etiquetas de recogida de prueba). A debe mapear estos cuatro tokens a
interacciones/recogidas confirmadas de la escena, no son IDs de recursos,
NPC, ítems de Loot, archivos ni hechos de lore. No crear botín con esos IDs.

### Tabla de pilotos (orden del array y aceptación disponible)

Los objetivos se listan como `id: kind(target @ zoneId) × required`.

| ID / nombre | Prerequisitos | Nivel | Objetivos en orden | Premio |
|---|---|---:|---|---|
| pilot-refugio / Orientación en el Refugio | — | 1 | arrival: visit(town @ town) ×1; board: interact(pilot-board @ i2) ×1 | none |
| pilot-campos / Recorrido de los campos | pilot-refugio | 1 | arrival: visit(f0 @ f0) ×1; defeats: kill(normal @ f0) ×3; return: visit(town @ town) ×1 | xp |
| pilot-cueva / Inspección de cueva | pilot-campos | 3 | arrival: visit(c0 @ c0) ×1; defeats: kill(resistente @ c0) ×2; evidence: collect(pilot-evidence @ c0) ×1; report: interact(pilot-board @ i2) ×1 | materials |
| pilot-casa / Inspección de casa | pilot-campos | 3 | arrival: visit(h0 @ h0) ×1; supplies: collect(pilot-supply @ h0) ×2; return: visit(town @ town) ×1 | gold |
| pilot-enlace / Verificación de ruta | pilot-cueva, pilot-casa | 5 | arrival: visit(f1 @ f1) ×1; marker: interact(pilot-route-marker @ f1) ×1 | none |
| pilot-ruinas / Inspección de ruinas | pilot-enlace | 7 | arrival: visit(r1 @ r1) ×1; defeats: kill(élite @ r1) ×1; evidence: collect(pilot-evidence @ r1) ×1 | item |
| pilot-guarida / Verificación de guarida | pilot-enlace | 7 | arrival: visit(l0 @ l0) ×1; boss: kill(jefe de acto @ l0) ×1; return: visit(town @ town) ×1 | xp |
| pilot-cierre / Cierre del recorrido | pilot-ruinas, pilot-guarida | 10 | supplies: collect(pilot-supply @ cualquiera) ×1; report: interact(pilot-board @ i2) ×1 | none |

No se asigna un jefe narrativo por tipo técnico, no se genera lengua Veyr,
restituciones, canon ni gating de rutas. Se pueden completar todas las
misiones sin clase específica. Niveles y conteos son provisionales para
ejercitar desbloqueo, no valores de balance de la campaña.

## 3. quest_state.gd — estado por personaje

| Método de instancia | Retorno / semántica |
|---|---|
| `configure(character_id: String) -> bool` | Inicializa perfil vacío, una vez |
| `get_available(level: int) -> Array[String]` | IDs no activos ni reclamados, nivel 1..70 suficiente y todos los prerrequisitos reclamados; orden del catálogo |
| `accept(id: String, level: int) -> bool` | Acepta sólo disponible, objetivos con conteo 0 |
| `record_event(event: Dictionary) -> bool` | Consume evento válido nuevo, avanza objetivos coincidentes |
| `quote_claim(id: String) -> Dictionary` | ClaimQuote si todos los pasos completos y aún activo, vacío si no |
| `mark_claimed(id: String, receipt_id: String) -> bool` | Mueve activo completo a claimed con recibo exacto (A confirma transacción externa primero) |
| `snapshot() -> Dictionary` | QuestStateSnapshot; {} antes de inicializar |
| `restore_state(input: Dictionary, expected_character_id: String) -> bool` | Valida completamente e instala en instancia vacía |

No se acepta automáticamente ni se reacepta lo reclamado. Hasta diez
activos (ocho definiciones en v1). Misiones completadas no reclamadas
permanecen activas y no desbloquean dependientes. `configure` y
`restore_state` son mutuamente excluyentes tras el primer éxito.

### QuestEvent (5 claves)

| Clave | Tipo | Restricción |
|---|---|---|
| id | String | Único en el perfil, 1..128 ASCII |
| kind | String | visit, kill, interact, collect |
| target | String | Dominio del tipo del §2 |
| zoneId | String | Zona WORLD_API verdadera en todos los eventos, nunca "" |
| level | int | 1..70, nivel provisto por A, sin recalcular XP |

Para visit target debe ser exactamente zoneId. Para kill/interact/collect
zona conocida y target conocido constituyen evento válido aun si no hay
objetivo activo coincidente. Se conserva su ID y true significa **evento
consumido**, no necesariamente progreso. Un mismo id no se acepta otra vez
aunque el resto del event cambie. Sólo el primer objetivo pendiente de cada
misión activa puede avanzar una unidad si kind/target y zona coinciden
(o si la zona del objetivo es ""). Un evento puede avanzar objetivos de
misiones distintas, pero nunca salta pasos posteriores ni cuenta dos veces
en una misión. No hay progreso retroactivo por visit previa, ni por kills
previas, ni por recoger objetos antes de aceptar/llegar al paso. No se
consulta inventario, cantidad de objetos o nivel nuevamente: minLevel sólo
filtra aceptación, event.level se valida en dominio. Para supply ×2 A debe
notificar dos recogidas confirmadas, cada una con recibo distinto; no un
intento repetido ni dos eventos sintéticos de una misma recogida.

El registro conserva hasta 4096 eventos por perfil, incluso los que no
hicieron progreso. Al llenarse, record_event falla cerrado, sin purga
ni reutilización. Las misiones completas pueden reclamarse aun al cap.
A/B deberán aprobar rotación/migración con protección persistente contra
replay; no borrar el diario para continuar.

### ClaimQuote (4 claves)

| Clave | Tipo | Valor |
|---|---|---|
| receiptId | String | quest-result/{characterId}/{questId} |
| questId | String | ID de la misión lista |
| source | String | "contrato" si rewardKind != "none", "" si none |
| rewardKind | String | Etiqueta de Quest, sin cantidad |

Quote pura, estable y repetible hasta confirmar. No concede nada.
Para premio, A calcula contexto elegible y usa el recibo como clave
idempotente en la autoridad de economía/progresión; source es etiqueta
conforme a la tarea, no se fusiona con los contratos 006C. Para none,
A confirma el cierre sin transacción monetaria. `mark_claimed` sólo
verifica el recibo esperado y estado completo, no acredita que A otorgó
el premio. No llamarlo antes de éxito de la autoridad. Si el proceso
externo falla, mantener activo para reintentar con la misma identidad.
No recrear recibos para intentar doble cobro.

### QuestStateSnapshot (5 claves)

| Clave | Tipo | Restricción |
|---|---|---|
| version | String | edran-quest-state-1 |
| characterId | String | Identidad esperada exacta |
| active | Array[Dictionary] | {id:String, progress:Dictionary} en orden de aceptación |
| claimed | Array[String] | IDs reclamados en orden de confirmación |
| eventIds | Array[String] | IDs únicos, orden de consumo, 0..4096 |

Cada progress contiene exactamente las claves id de objetivos de esa
misión y valores int entre 0 y required. Los pasos después del primero
incompleto deben tener cero. Active y claimed son disjuntos, no duplicados,
todos IDs del catálogo v1; su suma no excede catálogo. Claimed exige
prerrequisitos anteriores en esa lista; active exige todos reclamados.
El total de progreso de cada misión (o la suma required de una claimed)
no puede superar la cantidad de eventos almacenados. No se reconstruye
historia exacta porque eventIds no contienen payload; no se exige que la
suma de todas las misiones <= eventos (algunos eventos pueden servir a
varias). Se normaliza cada numérico integral de JSON a int, se rechazan
fracciones, NaN/Inf, bool, tipos erróneos, ciclos/nidos y claves extra.
Se construyen diccionarios temporales acotados antes de la instalación.

No es anti-cheat: un snapshot estructuralmente válido puede mentir acerca
de su historia. No aprobar premios por datos arbitrarios enviados por el
cliente, ni confiar en IDs de perfil provenientes del propio save sin
validación. A limita tamaño del archivo antes de parsear, atómicamente
persiste snapshot y recibos de premio, y verifica autoridad física.
No hay migración de otros journals automatizada.

## 4. Integración A (pseudocódigo, no motor)

```gdscript
const QuestState := preload("res://scripts/quest_core/quest_state.gd")
var journal := QuestState.new()
journal.configure("hero-01")
journal.accept("pilot-refugio", 1)
# A verifica llegada/presencia REAL en town DESPUÉS de aceptar.
journal.record_event({"id": "session-01:visit-1", "kind": "visit",
    "target": "town", "zoneId": "town", "level": 1})
# A valida interacción real en i2, no click sin contacto:
journal.record_event({"id": "session-01:interaction-1", "kind": "interact",
    "target": "pilot-board", "zoneId": "i2", "level": 1})
var quote := journal.quote_claim("pilot-refugio")
if not quote.is_empty():
    # none: confirmar sin alterar wallet. Para premios: primero A debe
    # acreditar una única vez con quote.receiptId, persistir/reconciliar.
    if quote.rewardKind == "none":
        journal.mark_claimed(quote.questId, quote.receiptId)
# A guarda snapshot en el perfil. Para cargar, crear instancia nueva
# y usar restore_state(snapshot, id_del_perfil_verificado).
```

A debe: validar puerta/contacto real, actor y defeat único, recogida
efectiva (no mera intención ni equipamiento), nivel, episodio y origen.
Un commit de WorldTravel puede producir un visit nuevo tras completar
swap; no reenviar todos los discovered ni equiparar discovered a quest.
Para el primer objetivo en town, A emite una presencia verificada nueva
tras aceptar, no sintetizar visitas antiguas. No usar el núcleo piloto
para avances narrativos como LNG-* o pasivas, ni dar XP/drops desde B.
