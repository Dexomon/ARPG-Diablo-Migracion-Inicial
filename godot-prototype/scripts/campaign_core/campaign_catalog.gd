extends RefCounted
## Cinco actos técnicos, no equivalencia de actos narrativos.
const World = preload("res://scripts/world_core/world_catalog.gd")
const Creatures = preload("res://scripts/encounter_core/creature_catalog.gd")
const BOSSES := ["forest-rey-esqueleto", "ash-matriarca-arana", "frost-coloso-magma",
	"citadel-senor-vacio", "abyss-dragon-ancestral"]
const NPCS := {
	"herrero": ["Herrero", "i0"], "armero": ["Armero", "i0"],
	"mercader": ["Mercader", "i1"], "joyero": ["Joyero", "i1"],
	"tablon": ["Capitán en el Tablón", "i2"], "cocinero": ["Cocinero", "i2"], "posadero": ["Posadero", "i2"],
	"mapa": ["Guía de Caminos", "i3"], "sacerdote": ["Sacerdote", "i3"]}
const NARRATIVE := {
	"NPC-001": "Elira Vann", "NPC-002": "Tarek Mol", "NPC-003": "Naelia Sair",
	"NPC-004": "Irden Val", "NPC-005": "Brena Tal", "NPC-006": "Ceyr Aven",
	"NPC-007": "Mael Hord", "NPC-008": "Neris Damar", "NPC-020": "Ardan Piedra Clara",
	"NPC-021": "Vhor de la Corona de Hierro", "NPC-022": "Mera la de los Caminos", "NPC-023": "Kaldor del Paso Roto"}
const BRIEFINGS := [
	"Nos faltan informes de los caminos del bosque. Visitá los campos y sus cuevas.",
	"Las rutas de ceniza necesitan una inspección. Volvé con noticias verificadas.",
	"En las cumbres, los informes son incompletos. Revisá los pasos y la guarida.",
	"No sabemos qué queda de las defensas de la Ciudadela. Confirmá los accesos.",
	"Necesitamos reconocer los caminos del Abismo. Informá de lo que encuentres."]
const REPORTS := [
	"Registraré tu informe del bosque; no demos por resueltos todos sus peligros.",
	"Anotaré el estado de las rutas y la guarida del desierto.",
	"Gracias por confirmar lo ocurrido en las cumbres.",
	"Tu informe ayudará a preparar los próximos recorridos por la Ciudadela.",
	"Con esto cerramos el registro de expediciones de esta etapa."]

static func npc(id: String) -> Dictionary:
	if NPCS.has(id):
		return {"id": id, "name": NPCS[id][0], "zoneId": NPCS[id][1],
			"status": "legacy", "source": "js/main.js:INT,NPCM,CAMP"}
	if NARRATIVE.has(id):
		return {"id": id, "name": NARRATIVE[id], "zoneId": "", "status": "candidate",
			"source": "docs/world/catalogos/02-personajes.md"}
	return {}

static func dialogue(id: String) -> Dictionary:
	for a in range(5):
		var prefix := "camp-" + str(a) + "-"
		if id == prefix + "brief" or id == prefix + "report":
			return {"id": id, "npcId": "tablon", "lines": [{"speaker": "Capitán",
				"text": BRIEFINGS[a] if id.ends_with("-brief") else REPORTS[a]}], "nextId": ""}
	return {}

static func _append(rows: Array[Dictionary], a: int, step: String, kind: String, target: String,
		count: int, title: String, description: String, previous: String, source: String) -> String:
	var id := "camp-" + str(a) + "-" + step
	var reqs: Array[String] = []
	if not previous.is_empty(): reqs.append(previous)
	rows.append({"id": id, "act": a, "kind": kind, "targetId": target, "count": count,
		"prerequisites": reqs, "title": title, "description": description, "source": source})
	return id

static func objectives(a: int) -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	if a < 0 or a > 4: return rows
	var prefix := str(a)
	var previous := "" if a == 0 else "camp-" + str(a - 1) + "-report"
	var src := "js/main.js:CAMP,cpN; secuencia piloto"
	if a == 0:
		previous = _append(rows, a, "arrival", "discover", "town", 1, "Llegada al Refugio",
			"Reconocer el asentamiento antes de salir.", previous, "WORLD_API; 01H-campana; piloto")
		for i in range(4):
			previous = _append(rows, a, "interior-" + str(i), "discover", "i" + str(i), 1,
				World.get_zone("i" + str(i)).name, "Visitar el interior de servicio.", previous, "js/main.js:INT,TUT; piloto")
		previous = _append(rows, a, "orient", "interact", "mapa", 1, "Orientación",
			"Consultar a la Guía de Caminos.", previous, "js/main.js:INT; piloto")
	previous = _append(rows, a, "brief", "talk", "tablon", 1, "Encargo del Capitán",
		BRIEFINGS[a], previous, src)
	previous = _append(rows, a, "field", "discover", "f" + prefix, 1, "Reconocer los campos",
		"Llegar a los campos del acto.", previous, src)
	previous = _append(rows, a, "field-defeats", "defeat", "f" + prefix, 40 + a * 10, "Despejar los caminos",
		"Confirmar bajas hostiles en los campos.", previous, src)
	previous = _append(rows, a, "cave-defeats", "defeat", "c" + prefix, 15, "Inspeccionar la cueva",
		"Confirmar bajas hostiles en la cueva.", previous, src)
	previous = _append(rows, a, "elites", "defeat", "élite", 3, "Encuentros de élite",
		"Confirmar tres élites del acto actual.", previous, src)
	previous = _append(rows, a, "boss", "defeat", BOSSES[a], 1, "Encuentro de guarida",
		"Confirmar la derrota del jefe técnico de la guarida.", previous, src)
	_append(rows, a, "report", "talk", "tablon", 1, "Informe al Capitán",
		REPORTS[a], previous, src)
	return rows

static func act(id: int) -> Dictionary:
	if id < 0 or id > 4: return {}
	var ids: Array[String] = []
	for obj in objectives(id): ids.append(obj.id)
	return {"id": id, "name": World.ACTS[id], "entryZone": "f" + str(id), "objectives": ids}

static func list_acts() -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for a in range(5): rows.append(act(a))
	return rows

static func all_objectives() -> Array[Dictionary]:
	var rows: Array[Dictionary] = []
	for a in range(5): rows.append_array(objectives(a))
	return rows
