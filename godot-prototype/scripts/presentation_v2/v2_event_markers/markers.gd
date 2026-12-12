extends RefCounted
const Catalog=preload("res://scripts/regional_event_core/event_catalog.gd")
const TYPES:={"defend":["Defender enclave","◇","#82c5a3"],"clear":["Despejar amenaza","×","#ed9d85"],"rescue":["Rescatar exploradores","+","#90c5ef"],"relic":["Investigar reliquia","◆","#d5b77a"],"roaming":["Encuentro itinerante","↗","#c4a2e3"]}
## Snapshot must be confirmed by caller's event authority and site discovery.
static func project(dto:Dictionary)->Dictionary:
	if dto.get("confirmed")!=true or dto.get("siteVisible")!=true or not dto.get("cell") is Vector2i:return {}
	var state=dto.get("snapshot")
	if not state is Dictionary or not state.get("eventId") is String or not state.get("siteId") is String or state.siteId.is_empty():return {}
	var spec:=Catalog.get_event(state.eventId)
	var family:String=state.eventId.get_slice("/",2)
	if spec.is_empty() or not TYPES.has(family):return {}
	var phase=state.get("phaseIndex")
	var progress=state.get("progress")
	if not phase is int or phase<0 or phase>=spec.phases.size() or not progress is int or progress<0 or progress>int(spec.phases[phase].targetCount):return {}
	var status:String=str(state.get("status",""))
	var display:=""
	var priority:=0
	match status:
		"locked":display="Disponible";priority=2
		"active":display="En curso";priority=3
		"success":display="Completado";priority=1
		"failure":
			display="Expirado" if dto.get("reasonConfirmed")==true and dto.get("reason")=="timeout" else "Finalizado sin éxito"
			priority=0
		_:return {}
	var row:Array=TYPES[family]
	var phase_text:="Etapa %d/%d · %d/%d"%[phase+1,spec.phases.size(),progress,int(spec.phases[phase].targetCount)]
	return {"id":state.siteId,"eventId":state.eventId,"kind":"event","family":family,"status":status,"caption":display,"title":row[0],"symbol":row[1],"color":Color(row[2]),"priority":priority,"cell":dto.cell,"phase":phase_text,"actionEnabled":false}
static func list_markers(dtos:Array)->Array[Dictionary]:
	var result:Array[Dictionary]=[]
	var seen:Dictionary={}
	for d in dtos:
		if not d is Dictionary:continue
		var r:=project(d)
		if r.is_empty() or seen.has(r.id):continue
		seen[r.id]=true
		result.append(r)
	result.sort_custom(func(a,b):return a.priority>b.priority if a.priority!=b.priority else a.id<b.id)
	return result
