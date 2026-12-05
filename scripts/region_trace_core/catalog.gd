extends RefCounted
## Huella narrativa original, propuesta sin acción de gameplay.
const Q := preload("res://scripts/slice_quest_core/catalog.gd")
const Sites := preload("res://scripts/open_world_content/catalog.gd")
const Services := preload("res://scripts/interior_core/service_catalog.gd")
const World := preload("res://scripts/world_core/world_catalog.gd")
const ID := "trace/forest/ruin-record"
const VERSION := "edran-region-trace-1"

static func _effect(zone: String, site: String, service: String, gate: String, visual: String, text: String) -> Dictionary:
	return {"zoneId":zone,"siteId":site,"serviceId":service,"gateId":gate,"visualKey":visual,"description":text}
static func get_trace(id: String) -> Dictionary:
	if id != ID: return {}
	return {"id":ID,"name":"Lo que dejan las piedras","questId":Q.TRACE_QUEST,"stepId":Q.TRACE_STEP,
		"source":"proposal/GODOT-037B","zoneIds":["f0","r0","i3"],
		"choices":[
			{"id":"preserve","resolutionStepId":"archive","effects":[
				_effect("f0","site/f0/shelter","","","archive-wrap","Una copia bajo cubierta conserva las observaciones de paso."),
				_effect("r0","site/r0/ruin","","","reference-slate","Una señal discreta distingue lo observado de lo supuesto."),
				_effect("i3","","mapa-routes","","private-record","La Guía ofrece consultar la copia del registro, sin alterar el servicio de rutas.")
			]},
			{"id":"share","resolutionStepId":"board","effects":[
				_effect("f0","site/f0/shelter","","gate/f0/r0","public-route-board","Una indicación pública recuerda el acceso existente hacia las ruinas."),
				_effect("r0","site/r0/ruin","","gate/r0/f0","return-notch","Una marca de retorno indica el mismo paso hacia los campos."),
				_effect("i3","","mapa-routes","","public-route-note","La Guía comparte indicaciones verificadas, sin habilitar viajes adicionales.")
			]}
		]}
static func list_for_zone(zone_id: String) -> Array[Dictionary]:
	var out: Array[Dictionary]=[]
	var trace := get_trace(ID)
	if zone_id in trace.zoneIds: out.append(trace)
	return out
static func get_choice(trace_id: String, choice_id: String) -> Dictionary:
	var trace:=get_trace(trace_id)
	if trace.is_empty(): return {}
	for c in trace.choices:
		if c.id==choice_id: return c.duplicate(true)
	return {}
static func validate_catalog() -> bool:
	var trace:=get_trace(ID)
	var quest:=Q.get_quest(trace.questId)
	if quest.is_empty() or quest.choices.size()!=trace.choices.size(): return false
	var keys:Dictionary={}
	for c in trace.choices:
		var matched:=false
		for q in quest.choices:
			if q.id==c.id and q.resolutionStepId==c.resolutionStepId: matched=true
		if not matched: return false
		var zones:Dictionary={}
		for e in c.effects:
			if e.zoneId not in trace.zoneIds or zones.has(e.zoneId) or e.visualKey.is_empty() or keys.has(e.visualKey) or e.description.is_empty(): return false
			keys[e.visualKey]=true
			zones[e.zoneId]=true
			if e.siteId.is_empty()==e.serviceId.is_empty(): return false
			if not e.siteId.is_empty() and Sites.get_site(e.siteId).get("zoneId","")!=e.zoneId: return false
			if not e.serviceId.is_empty() and (Services.get_service(e.serviceId).get("npcId","")!="mapa" or e.zoneId!="i3"): return false
			if not e.gateId.is_empty():
				var exists:=false
				for dest in World.list_neighbors(e.zoneId):
					if World.get_gate(e.zoneId,dest).id==e.gateId: exists=true
				if not exists: return false
		if zones.size()!=trace.zoneIds.size(): return false
	return true
