extends RefCounted
## Descripciones de candidatos; jamás crean/activan actividades ni actores.
const Rules := preload("res://scripts/activities/activity_rules.gd")
const Regions := preload("res://scripts/region_core/region_catalog.gd")
const Sites := preload("res://scripts/open_world_content/catalog.gd")
const Events := preload("res://scripts/regional_event_core/event_catalog.gd")
const Creatures := preload("res://scripts/encounter_core/creature_catalog.gd")
const VERSION := "edran-regional-activity-content-1"
const FAMILIES := ["hunt", "rescue", "defense", "research", "elite", "timed"]
# id, family, title, site kind, exact existing event suffix (or ""), min difficulty,
# required archetype ("" = no specific archetype), proposed steps [id,kind,count,seconds,text].
# Existing event rows use the exact phases of EventCatalog, not rewritten rules.
const ROWS := [
	["trail-hunt", "hunt", "Rastro de patrulla", "watchtower", "roaming", 0, "", []],
	["camp-hunt", "hunt", "Limpiar el puesto", "camp", "clear", 0, "", []],
	["shelter-rescue", "rescue", "Auxilio en el refugio", "shelter", "rescue", 0, "", []],
	["search-rescue", "rescue", "Buscar a los rezagados", "shelter", "", 1, "", [["search","inspect",2,50,"Inspeccioná dos señales del refugio."],["escort","rescue",2,90,"Acompañá a dos rezagados hasta el punto seguro."],["check","interact",1,30,"Confirmá el regreso."]]],
	["enclave-defense", "defense", "Sostener el enclave", "enclave", "defend", 0, "", []],
	["watch-defense", "defense", "Cubrir la retirada", "watchtower", "", 1, "", [["signal","interact",1,25,"Activá la señal del puesto."],["guard","defeat",6,90,"Rechazá seis amenazas cercanas."],["report","interact",1,30,"Confirmá que el paso quedó libre."]]],
	["relic-research", "research", "Lectura del relicario", "shrine", "relic", 0, "", []],
	["ruin-research", "research", "Marcas en los vestigios", "ruin", "", 0, "", [["inspect","inspect",3,75,"Examiná tres marcas del vestigio."],["report","interact",1,40,"Registrá lo observado."]]],
	["elite-watch", "elite", "Vigía de élite", "watchtower", "", 1, "élite", [["trail","inspect",1,45,"Reconocé las señales de la patrulla."],["defeat","defeat",1,100,"Derrotá una élite regional verificada."],["report","interact",1,30,"Confirmá la baja en el puesto."]]],
	["elite-camp", "elite", "Doble amenaza", "camp", "", 2, "élite", [["scout","inspect",1,40,"Localizá las amenazas del campamento."],["defeat","defeat",2,120,"Derrotá dos élites regionales distintas."]]],
	["timed-signals", "timed", "Señales a contrarreloj", "watchtower", "", 1, "", [["signal","inspect",3,45,"Inspeccioná tres señales antes del límite."]]],
	["timed-patrol", "timed", "Brecha urgente", "camp", "", 2, "normal", [["defeat","defeat",4,60,"Derrotá cuatro amenazas normales antes del límite."],["return","interact",1,25,"Volvé al punto de partida."]]]
]
const PHASE_TEXT := {
	"interact":"Interactuá con el punto señalado.",
	"inspect":"Inspeccioná las señales indicadas.",
	"defeat":"Derrotá las amenazas regionales asignadas (sin jefes).",
	"rescue":"Completá los rescates verificados."
}

static func get_template(id: String) -> Dictionary:
	if id.length() > 40:
		return {}
	for row in ROWS:
		if row[0] == id:
			var steps: Array[Dictionary] = []
			for s in row[7]:
				steps.append({"id":s[0],"kind":s[1],"count":s[2],"timeoutSeconds":s[3],"text":s[4]})
			return {"id":row[0],"family":row[1],"title":row[2],"siteKind":row[3],
				"eventSuffix":row[4],"minDifficultyIndex":row[5],"archetype":row[6],"steps":steps}
	return {}

static func list_templates() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for row in ROWS:
		result.append(get_template(row[0]))
	return result

static func _rank(seed: int, key: String) -> int:
	var value := 2166136261
	for byte in ("%d|%s" % [seed,key]).to_utf8_buffer():
		value = ((value ^ byte) * 16777619) & 4294967295
	return (1664525 * value + 1013904223) & 4294967295

static func list_for_zone(zone_id: String, seed_value: int, level: int, difficulty_index: int) -> Array[Dictionary]:
	var output: Array[Dictionary] = []
	var region := Regions.get_region(zone_id)
	if region.is_empty() or seed_value < 0 or seed_value > 4294967295 or difficulty_index < 0 or difficulty_index > 3 or level < region.minLevel or level > region.maxLevel:
		return output
	for t in list_templates():
		if difficulty_index < t.minDifficultyIndex:
			continue
		if t.archetype != "" and (t.archetype not in region.enemyArchetypes or Creatures.list_for_zone(zone_id,t.archetype).is_empty()):
			continue
		var event_id := ""
		var phases: Array[Dictionary] = []
		if t.eventSuffix != "":
			event_id = "event/%s/%s" % [region.biome,t.eventSuffix]
			var event := Events.get_event(event_id)
			if event.is_empty() or zone_id not in event.zoneIds or level < event.minLevel or event.siteKind != t.siteKind:
				continue
			for phase in event.phases:
				phases.append({"id":phase.id,"kind":phase.kind,"count":phase.targetCount,
					"timeoutSeconds":phase.timeoutSeconds,"text":PHASE_TEXT[phase.kind]})
		else:
			phases = t.steps.duplicate(true)
		for site in Sites.list_for_zone(zone_id):
			if site.kind != t.siteKind or level < site.minLevel:
				continue
			var id := "regional/%s/%s" % [t.id,site.id]
			var steps: Array[Dictionary] = []
			for phase in phases:
				var step: Dictionary = phase.duplicate(true)
				step["targetId"] = site.id
				step["archetype"] = t.archetype if phase.kind == "defeat" else ""
				steps.append(step)
			# A runtime capability is required even for exact event definitions.
			var capability: String = "event/" + t.eventSuffix if event_id != "" else "proposal/" + t.id
			output.append({"version":VERSION,"id":id,"templateId":t.id,"family":t.family,
				"title":t.title,"zoneId":zone_id,"siteId":site.id,"siteName":site.name,
				"seed":seed_value,"level":level,"difficultyIndex":difficulty_index,"minLevel":region.minLevel,
				"minDifficultyIndex":t.minDifficultyIndex,"eventId":event_id,"capability":capability,
				"source":"existing-event" if event_id != "" else "proposal",
				"steps":steps,"primaryObjectiveId":steps[0].id})
	output.sort_custom(func(a: Dictionary,b: Dictionary) -> bool:
		var x := _rank(seed_value,a.id)
		var y := _rank(seed_value,b.id)
		return a.id < b.id if x == y else x < y)
	return output

static func get_candidate(zone_id: String, seed_value: int, level: int, difficulty_index: int, id: String) -> Dictionary:
	if id.length() > 128:
		return {}
	for row in list_for_zone(zone_id,seed_value,level,difficulty_index):
		if row.id == id:
			return row
	return {}
