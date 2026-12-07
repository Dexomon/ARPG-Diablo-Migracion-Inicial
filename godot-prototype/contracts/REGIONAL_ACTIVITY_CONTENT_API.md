# REGIONAL_ACTIVITY_CONTENT_API — v1 (043B)
Proyección de contenido de actividades regionales; no implementa un segundo
Board, RiftRun, QuestState, EventState ni CampaignProgress. No nodos, guardado,
premios, reloj, actores, gates o cambios del layout. #117 congelado.
## Catálogo
`scripts/regional_activity_content/catalog.gd`, RefCounted, métodos estáticos:
- `get_template(id:String)->Dictionary`, `list_templates()->Array[Dictionary]`
  (12, orden fijo).
- `list_for_zone(zone_id:String,seed_value:int,level:int,difficulty_index:int)->Array[Dictionary]`.
- `get_candidate(zone_id:String,seed_value:int,level:int,difficulty_index:int,id:String)->Dictionary`.
Devuelven nuevas copias profundas; []/{} inválido. IDs de plantilla <=40,
candidato <=128. Sólo regiones v1 de RegionCatalog (nivel técnico dentro de
banda, seed uint32, dificultad básica 0..3); no town/interiores/mazmorras ni
Tormentos. Level es nivel congelado de región, A comprueba nivel de personaje,
acceso y misión; métodos tipados requieren validar tipo original externo.
Template exacto:
`{id:String,family:String,title:String,siteKind:String,eventSuffix:String,minDifficultyIndex:int,archetype:String,steps:Array[TemplateStep]}`.
TemplateStep = {id:String,kind:String,count:int,timeoutSeconds:int,text:String}.
family hunt/rescue/defense/research/elite/timed. eventSuffix vacío para
propuestas; si no, steps vacío y se usan fases literales del evento de bioma.
archetype vacío significa sin filtro específico (no jefe); otro valor
debe existir en el perfil y catálogo de criaturas de la región.

Candidate exacto:
```
{version:"edran-regional-activity-content-1",id:String,templateId:String,
 family:String,title:String,zoneId:String,siteId:String,siteName:String,
 seed:int,level:int,difficultyIndex:int,minLevel:int,minDifficultyIndex:int,
 eventId:String,capability:String,source:String,steps:Array[Step],
 primaryObjectiveId:String}
Step = {id:String,kind:String,count:int,timeoutSeconds:int,text:String,
        targetId:String,archetype:String}
```
kind inspect/interact/defeat/rescue, targetId = siteId canónico de 028B;
count 1..8, plazo **propuesto o heredado por fase**, segundos de simulación,
no deadlines absolutos. Steps 1..3, IDs locales distintos, orden de ejecución.
primaryObjectiveId es la primera fase, no se afirma progreso. Texto + count
para UI; no mostrar el destino como activo sin confirmación A. id =
regional/<templateId>/<siteId>, identidad de contenido estable, **no** recibo,
runId ni id de instancia. Semilla sólo orden (FNV1a uint32 y LCG, desempate
ID), no cambia reglas, posición ni autoridad. Máximo 24 candidatos por zona.
source existing-event cuando eventId real coincide con exactas fases;
capability event/<suffix>. source proposal, eventId vacío y capability
proposal/<templateId> para variantes sin ejecutor: A debe implementar
requisitos y reconocer capacidad; nunca enviarlas a EventState v1 con una
regla distinta. El rescate aunque tiene EventSpec real sigue deshabilitado
en runtime actual. Defensa existente es combate de adaptación, no defensa
de caravanas. No tomar élites Acto I de campaña ni convertir enemigos.
Todo sitio es candidato, no prueba de colocación; consultar planner/autoridad
de visita antes de ofrecer. No se incluyen rewardKind, montos ni recibos.
## Límites y handoff
A selecciona y reconfirma oferta, contacto, capacidad, sitio realmente
colocado, actor existente vivo y no reservado, objetivos y reloj de
simulación, controla éxito/fracaso/abandono y determina cualquier premio.
Exact event puede enviarse a EventState sólo si coincide y la autoridad
permite; otras variantes no tienen ejecutor. Contratos y fisuras conservan
sus entradas/recibos exclusivamente en ACTIVITY_API. El selector 044B
añadirá filtro de disponibilidad, exclusiones, rotación y vista de objetivos
sin mutar este esquema. Esta API no reemplaza validaciones de guardado
ni concede autoridad a UI/JSON.

## Selección de ofertas y cadena (044B, extensión aditiva)
`scripts/regional_activity_content/offers.gd` RefCounted estático:
- `select(layout:Dictionary,authority:Dictionary,limit:int=6)->Dictionary`
- `validate_selection(layout:Dictionary,authority:Dictionary,selection:Dictionary,limit:int=6)->bool`
- `objective_view(zone_id:String,seed_value:int,level:int,difficulty_index:int,candidate_id:String,phase_id:String,progress:int)->Dictionary`

Layout **v1** validado, no enviar v2 (si se integra, conservar su autoridad
v1 y A proyecta disponibilidad real en coordenadas visibles). Authority
exacta, no transportarla desde UI ni guardar como prueba:
| Campo | Tipo y dominio |
|---|---|
| visitId | String ASCII [A-Za-z0-9:_/-], 1..80, único por visita por A |
| revision | int 0..9007199254740991, vigente por A |
| characterLevel | int 1..70, real |
| siteAvailability | Dictionary siteId canónico de zona -> Array[String] de baseSpawnId de v1 vivos, no jefe ni jefe de acto, no duplicados por sitio, hasta 48; <=16 sitios |
| capabilities | Array[String] <=12 únicas, IDs exactos del catálogo (event/<suffix> o proposal/<templateId>) |
| blockedSiteIds | Array[String] <=16 sitios conocidos únicos, activos/reservados/no elegibles |
| excludedCandidateIds | Array[String] <=24 IDs de candidato de esa zona y nivel (incluye dificultad 3), únicos |
| recentTemplateIds | Array[String] <=12 IDs de plantilla únicos; historial reciente administrado por A |

Ausencia de clave siteId = sitio no confirmado. Array vacío = sitio colocado
sin bajas disponibles. A verifica ubicación/actor real, alcance, distintos
objetos e identidades, reserva campaña/otros objetivos, disponibilidad de
interacciones/rescate, controles y reloj. Puede asignar el mismo baseId a
varios sitios para ofrecer opciones alternativas, pero sólo A reserva al
aceptar, recompone la proyección con nueva revisión y evita dobles usos.
El módulo rechaza IDs de jefe, recibe **bases**, no wings ni élites de overlay;
es deliberadamente conservador y no promete suficientes actores físicos.
Capacidades existentes activables según integración real: event/roaming,
event/clear, event/defend, event/relic. event/rescue y proposal/* requieren
otro ejecutor validado; por defecto no habilitar. Sin capacidades = 0 ofertas.

Filtro: nivel personaje >= minLevel, candidatos de dificultad/level v1,
capacidad, sitio colocado y no bloqueado, candidato no excluido, plantilla
no reciente, suficientes bases distintas para sumar todas las fases defeat
y suficientes de arquetipo explícito. Orden FNV-1a uint32 + LCG sobre
seed|visitId|candidateId, empate id; revisión no altera orden. Greedy hasta
limit 1..6, máximo una por familia y sitio. No promete maximizar cantidad:
si no hay disponibles devuelve modelo válido vacío, sin relajar exclusiones.
No consume historial ni hace RNG global. Snapshot exacto:
```
{version:"edran-regional-offers-1",visitId:String,revision:int,zoneId:String,
 seed:int,offers:Array[{offerId:String,candidate:Candidate}]}
```
offerId="regional-offer/"+SHA256 de "longitud:visitId|candidateId" (ASCII),
estable por visita/candidato, no recibo ni prueba. {} si inválido.
validate_selection compara formas/tipos y regeneración canónica completa;
si cambia revisión, disponibilidad u orden esperado, revalidar; no autentica.
A verifica revisión actual y contacto antes de aceptar; no usar selección
antigua y no interpretar el hash como seguridad.

objective_view recibe fase/progreso **real de autoridad**, no incrementa
nada: {} si candidata/fase desconocida o progreso fuera de 0..count, o
`{candidateId:String,chain:Array[{id:String,text:String,count:int,after:String}],primary:Step,progress:int,nextObjectiveId:String}`.
after vacío primera; otro ID inmediatamente anterior. nextObjectiveId
vacío al final, no permiso de avance ni estado de éxito. A debe comprobar
el estado antes de mostrar/avanzar (EventState o futuro ejecutor);
no mostrar secreto ni premio ni marcar completado por contar el índice.
No estado propio, no scheduler, no reloj. Comparación estricta int, no
floats de parseo JSON: fixtures se regeneran con los datos originales
tipados, no son ofertas autenticadas. Todas las salidas son copias nuevas.
