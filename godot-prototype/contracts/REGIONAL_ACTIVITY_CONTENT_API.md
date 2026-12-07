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
