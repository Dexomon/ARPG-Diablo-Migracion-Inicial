# REGIONAL_EVENT_API — GODOT-029B
RefCounted estáticos en scripts/regional_event_core. Propuestas, no
implementación de actores, premios, guardado ni scheduler. Depende de
OPEN_WORLD_CONTENT_API y REGION_API, no cambia sus contratos.

event_catalog.gd: list_for_zone(zone_id:String)->Array[Dictionary],
get_event(id:String)->Dictionary, []/{} inválido. 25 EventSpec (5 biomas ×
5 familias). {id:String,siteKind:String,zoneIds:Array[String],minLevel:int,
phases:Array[Dictionary],rewardKind:String,source:"proposal"}.
id event/{biome}/{defend|clear|rescue|relic|roaming}; siteKind respectivamente
enclave, camp, shelter, shrine, watchtower; zoneIds existentes con ese kind,
nivel mínimo técnico de región. Fase {id:String,kind:String,targetCount:int,
timeoutSeconds:int}. kind interact/inspect/defeat/rescue. Conteos y límites
de tiempo son pilotos candidatos, no fórmulas de daño. rewardKind etiqueta
descriptiva de actividad (protection/combat/rescue/research/encounter),
no tipo de objeto, monto ni autorización.

event_state.gd:
- empty(event_id:String,visit_id:String,site_id:String)->Dictionary:
  exige catálogo compatible por kind/zona, visit ID ASCII [A-Za-z0-9:_/-]
  1..80, devuelve State inicial o {}.
- apply(state:Dictionary,event:Dictionary,authority:Dictionary)->Dictionary:
  replay de evidencia y transición, copia nueva o {} rechazo; recibo
  idéntico acreditado retorna estado inalterado. validate(state,authority)
  ->bool comprueba consistencia de replay, no autoridad criptográfica.
- State exacto: {version:"edran-regional-event-1",eventId:String,visitId:String,
  siteId:String,status:String,phaseIndex:int,progress:int,lastMs:int,
  deadlineMs:int,revision:int,receipts:Array[Event]}.
  locked inicial, índice/progreso 0, reloj/plazo -1, revision 0. Última fase
  mantiene progreso completo al success; plazo -1 para terminal. Cap 128
  recibos (revision=size). No poda, ni reactivación terminal.
- Event exacto {id:String,kind:String,phaseId:String,targetId:String,count:int,
  nowMs:int}. id ASCII 1..128; kind/phaseId 1..24, targetId 1..64.
  targetId exactamente siteId; cada evento se vincula al sitio, A verifica
  los actores/objetos físicos concretos que acreditan esa ocurrencia.
  count 0..16, nowMs 0..9007199254620991. A genera recibos únicos por visita.
- Authority exacta {eventId:String,visitId:String,siteId:String,level:int,
  nowMs:int,occurrences:Dictionary}. IDs iguales al State; level 1..70
  congelado al comenzar visita/evento (no usar nivel mutable para replay).
  nowMs reloj monotónico externo 0..9007199254620991, se exige igualdad
  en eventos nuevos y >= para históricos. occurrences mapa event.id ->
  {event:Event,eventId:String,visitId:String,siteId:String,occurrenceId:String}.
  occurrenceId ASCII 1..128 único por evento/visita, <=129 entradas externas
  para replay previo y nuevo. Verificar perfil/visita activa, sitio realmente
  colocado, contacto, objetivos y unicidad de ocurrencia/batch en A antes de
  emitir proof. No aceptar evidencia desde UI ni serializar como premio.

## Transiciones exactas
locked: accept count 0, primera phaseId y nivel suficiente → active,
deadline=now+timeoutSeconds*1000. abandon count 0 → failure.
active: phaseId exacta actual, kind de fase, count positivo <= restante,
nowMs < deadline. Al completar fase: siguiente fase con progreso 0 y nuevo
plazo desde now; última → success. No saltar ni repetir ninguna acción.
timeout count 0 sólo si now>=deadline → failure. abandon count 0 en cualquier
instante monotónico → failure (incluida salida/muerte por A).
success/failure no aceptan nuevos eventos. Repetición idéntica acreditada
devuelve copia del estado actual, no segundo resultado/claim.
No se incrementa reloj internamente; pausa = no acciones de juego ni avance
del reloj simulado por A. Mismo now válido para ocurrencias distintas reales.
A debe emitir timeout acreditado al vencer, o abandon al salir; estado no
progresa sólo por consulta y reloj no detona scheduler interno. Último
instante de progreso permitido es deadline-1. Todos campos numéricos
estrictamente int; estructuras acotadas antes de copiar/comparar.
No recompensa ni recibo de premio. A decide economía, escenas y persistencia.
