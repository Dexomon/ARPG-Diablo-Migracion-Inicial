extends RefCounted
## Contenido declarativo; la visibilidad y los eventos pertenecen a A.
const World := preload("res://scripts/world_core/world_catalog.gd")
const Campaign := preload("res://scripts/campaign_core/campaign_catalog.gd")
const Sites := preload("res://scripts/open_world_content/catalog.gd")
const Services := preload("res://scripts/interior_core/service_catalog.gd")
const VERSION := "edran-slice-quest-1"
const TRACE_QUEST := "slice-ruin-record"
const TRACE_STEP := "resolve"
const TRACE_CHOICES := ["preserve", "share"]
const TYPES := [
	["principal", true, "Introducción, recorrido y retorno; referencia a campaña existente."],
	["secundaria", true, "Encargo opcional con NPC y evidencia concreta."],
	["investigacion", true, "Comparar observaciones, no atribuir causas sin pruebas."],
	["exploracion", true, "Reconocer pasos y lugares existentes."],
	["regional", false, "Efectos persistentes de región; autoridad y activación futuras."],
	["companero", false, "Vínculo con compañero real; no hay actor autorizado aún."],
	["oculta", true, "Sólo visible tras descubrimiento verificado."],
	["caceria", false, "Rastreo y baja acreditada; no inventar criatura ni encuentro."],
	["encadenada", true, "Dependencias explícitas entre encargos opcionales."]
]
static func list_types() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for r in TYPES:
		out.append({"id":r[0],"implemented":r[1],"description":r[2]})
	return out

static func _step(id: String, zone: String, kind: String, ref: String, journal: String, dialogue: String = "", speaker: String = "", choice: String = "") -> Dictionary:
	return {"id":id,"zoneId":zone,"evidenceKind":kind,"referenceId":ref,"journal":journal,"dialogue":dialogue,"npcId":speaker,"requiresChoice":choice}

static func _quest(id: String, name: String, kinds: Array, zones: Array, requires: Array, campaign: Array, secret: String, steps: Array, choices: Array, reward: String) -> Dictionary:
	return {"id":id,"title":name,"types":kinds,"zoneIds":zones,"prerequisites":requires,"campaignPrerequisites":campaign,"discoverySiteId":secret,"steps":steps,"choices":choices,"rewardKind":reward}

static func _all() -> Array[Dictionary]:
	# El Acto I técnico no equivale a toda la historia del archivo.
	var main: Array = []
	var lines := {
		"camp-0-arrival":"Llegar al Refugio y reconocer sus salidas.",
		"camp-0-orient":"Consultar la Guía de Caminos antes de emprender viaje.",
		"camp-0-brief":"Escuchar el encargo: no confundir rumor y testimonio.",
		"camp-0-field":"Tomar el camino de los campos del bosque.",
		"camp-0-report":"Entregar un informe de lo ocurrido, sin proclamar seguro todo el bosque."
	}
	for obj in Campaign.objectives(0):
		var zone: String = obj.targetId
		var npc := ""
		var dialogue := ""
		if obj.kind in ["talk","interact"]:
			npc = obj.targetId
			zone = Campaign.npc(npc).zoneId
			if obj.id == "camp-0-brief": dialogue = "El barro borra las huellas. Traé hechos, no certezas prestadas."
			if obj.id == "camp-0-report": dialogue = "Lo que anotaste puede ayudar al próximo viajero. El bosque todavía tiene preguntas."
		elif obj.id == "camp-0-elites": zone = "f0" # ubicación de diario, no restricción de bajas.
		elif obj.id == "camp-0-boss": zone = "l0"
		main.append(_step(obj.id,zone,"campaign",obj.id,lines.get(obj.id,obj.title),dialogue,npc))
	return [
		_quest("slice-first-return","Un camino que no conocemos",["principal"],["town","i0","i1","i2","i3","f0","c0","l0"],[],[],"",main,[],"informe de campaña (descriptivo)"),
		_quest("slice-route-signs","El techo entre raíces",["secundaria","exploracion"],["i3","town","f0"],[],["camp-0-brief"],"",[
			_step("brief","i3","npc","mapa","Preguntar por los restos del camino.","Buscá el techo y una señal alta; no todos los arcos llevan a otra tierra.","mapa"),
			_step("cross","town","gate","gate/town/f0","Salir por el paso establecido hacia los campos."),
			_step("shelter","f0","site","site/f0/shelter","Examinar las reparaciones del refugio de camino."),
			_step("trail","f0","site","site/f0/trail","Comparar el puesto de ruta con el refugio.")
		],[],"nota de orientación"),
		_quest(TRACE_QUEST,"Las piedras que guardan registro",["secundaria","investigacion","encadenada"],["f0","r0","i3"],["slice-route-signs"],[],"",[
			_step("cross","f0","gate","gate/f0/r0","Entrar a las ruinas por el acceso conocido."),
			_step("vestibule","r0","site","site/r0/ruin","Examinar las uniones del vestíbulo y distinguir piedra antigua de reparación."),
			_step("camp","r0","site","site/r0/camp","Contrastar los restos del puesto de restauración; no deducir quién lo abandonó."),
			_step("return","r0","gate","gate/r0/f0","Regresar por el mismo camino."),
			_step(TRACE_STEP,"i3","choice","mapa","Entregar las observaciones y elegir cómo conservarlas.","Podemos guardarlas como copia de consulta o preparar indicaciones públicas. Ninguna vuelve seguro el bosque.","mapa"),
			_step("archive","i3","npc","mapa","Consultar el registro conservado.","Separaremos lo comprobado de lo probable.","mapa","preserve"),
			_step("board","i3","npc","mapa","Consultar las indicaciones públicas.","Señalaremos los pasos existentes y lo que aún no conocemos.","mapa","share")
		],[
			{"id":"preserve","label":"Conservar una copia de consulta","resolutionStepId":"archive","description":"Referencias cuidadas para quien las solicite."},
			{"id":"share","label":"Compartir indicaciones de ruta","resolutionStepId":"board","description":"Avisos públicos con los mismos pasos conocidos."}
		],"huella de región candidata, sin premio automático"),
		_quest("slice-return-notes","A la próxima jornada",["secundaria","encadenada"],["i2"],[TRACE_QUEST],[],"",[
			_step("report","i2","npc","tablon","Compartir la nota de regreso con el Tablón.","No alcanza con abrir un camino. También hay que dejar constancia de cómo se vuelve.","tablon")
		],[],"agradecimiento narrativo"),
		_quest("slice-hidden-mark","Una marca bajo el musgo",["oculta","exploracion"],["f0","i3"],[],["camp-0-field"],"site/f0/secret",[
			_step("inspect","f0","site","site/f0/secret","Registrar el detalle descubierto sin arrancar la piedra."),
			_step("interpret","i3","npc","mapa","Mostrar el dibujo a la Guía de Caminos.","Es una marca, no una firma. Dejala como pregunta abierta.","mapa")
		],[],"entrada opcional de diario")
	]

static func get_quest(id: String) -> Dictionary:
	for q in _all():
		if q.id == id: return q.duplicate(true)
	return {}

static func list_for_zone(zone_id: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for q in _all():
		if zone_id in q.zoneIds: out.append(q.duplicate(true))
	return out

static func _campaign(id: String) -> Dictionary:
	for objective in Campaign.objectives(0):
		if objective.id == id: return objective
	return {}

static func _reference(s: Dictionary) -> bool:
	if World.get_zone(s.zoneId).is_empty() or s.journal.is_empty(): return false
	if not s.npcId.is_empty() and Campaign.npc(s.npcId).get("zoneId","") != s.zoneId: return false
	match s.evidenceKind:
		"campaign": return not _campaign(s.referenceId).is_empty()
		"npc","choice": return Campaign.npc(s.referenceId).get("zoneId","") == s.zoneId
		"site": return Sites.get_site(s.referenceId).get("zoneId","") == s.zoneId
		"gate":
			for dest in World.list_neighbors(s.zoneId):
				if World.get_gate(s.zoneId,dest).id == s.referenceId: return true
	return false

static func validate_chain() -> bool:
	var known := {}
	for q in _all():
		if known.has(q.id) or q.steps.is_empty() or q.rewardKind.is_empty(): return false
		for t in q.types:
			var found := false
			for row in TYPES:
				if row[0] == t and row[1]: found = true
			if not found: return false
		for pre in q.prerequisites:
			if not known.has(pre): return false
		for pre in q.campaignPrerequisites:
			if _campaign(pre).is_empty(): return false
		if not q.discoverySiteId.is_empty() and (Sites.get_site(q.discoverySiteId).get("kind","") != "secret" or "oculta" not in q.types): return false
		var steps := {}
		var branches := {}
		var choice_steps := 0
		for s in q.steps:
			if steps.has(s.id) or s.zoneId not in q.zoneIds or not _reference(s): return false
			if s.evidenceKind == "choice": choice_steps += 1
			if not s.requiresChoice.is_empty():
				if choice_steps != 1 or branches.has(s.requiresChoice): return false
				branches[s.requiresChoice] = s.id
			steps[s.id] = true
		if q.choices.size() != branches.size() or choice_steps != (0 if q.choices.is_empty() else 1): return false
		var choices := {}
		for c in q.choices:
			if choices.has(c.id) or branches.get(c.id,"") != c.resolutionStepId: return false
			choices[c.id] = true
		known[q.id] = true
	return true

static func _ids(value: Variant, max_count: int) -> bool:
	if typeof(value) != TYPE_ARRAY or value.size() > max_count: return false
	var seen := {}
	for id in value:
		if typeof(id) != TYPE_STRING or id.is_empty() or id.length() > 96 or seen.has(id): return false
		seen[id] = true
	return true

## Sólo proyección: A autentica y deriva los IDs visibles, nunca desde la UI.
static func describe_step(quest_id: String, step_id: String, authority: Dictionary = {}) -> Dictionary:
	var q := get_quest(quest_id)
	if q.is_empty() or authority.size() != 7: return {}
	var character: Variant = authority.get("characterId")
	if typeof(character) != TYPE_STRING or character.is_empty() or character.length() > 96 or authority.get("activeCharacterId") != character: return {}
	for k in ["visibleStepIds","completedQuestIds","completedCampaignIds","discoveredSiteIds"]:
		if not _ids(authority.get(k),128): return {}
	var selections: Variant = authority.get("choices")
	if typeof(selections) != TYPE_DICTIONARY or selections.size() > 1: return {}
	for id in selections:
		if id != TRACE_QUEST or typeof(selections[id]) != TYPE_STRING or selections[id] not in TRACE_CHOICES: return {}
	for pre in q.prerequisites:
		if pre not in authority.completedQuestIds: return {}
	for pre in q.campaignPrerequisites:
		if pre not in authority.completedCampaignIds: return {}
	if not q.discoverySiteId.is_empty() and q.discoverySiteId not in authority.discoveredSiteIds: return {}
	if quest_id + "/" + step_id not in authority.visibleStepIds: return {}
	for s in q.steps:
		if s.id != step_id: continue
		if not s.requiresChoice.is_empty() and selections.get(quest_id,"") != s.requiresChoice: return {}
		var out: Dictionary = s.duplicate(true)
		out["questId"] = quest_id
		out["title"] = q.title
		if s.evidenceKind == "choice" and not selections.has(quest_id): out["choices"] = q.choices.duplicate(true)
		return out
	return {}
