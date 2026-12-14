extends RefCounted
## Read-only selection for this expedition. ContractBoard is the only authority
## on acceptance, progress and claims. Do not retain the board's event ledger.
const World = preload("res://scripts/world_v2/world_catalog.gd")
const Regions = preload("res://scripts/region_core/region_catalog.gd")
const Dungeon = preload("res://scripts/integration/world_v2_dungeon_pilot.gd")
const Catalog = preload("res://scripts/dungeons/dungeon_catalog.gd")
const LABELS := {"élite":"Élites","frágil":"Frágiles","resistente":"Resistentes","normal":"Normales"}
var selected := ""
var rows := {}
var _skip := {}
var _manual_off := false

func sync(snapshot: Dictionary) -> void:
	var progress := {}
	for entry in snapshot.get("active",[]):
		progress[entry.id] = entry.progress
	rows.clear()
	var position := 0
	for offer in snapshot.get("offers",[]):
		position += 1
		if not progress.has(offer.id) or offer.id in snapshot.get("claimed",[]):
			continue
		var label: String = LABELS.get(offer.target,offer.target)
		if offer.kind == "activity":
			label = Catalog.get_activity(offer.target).get("name",offer.target)
		rows[offer.id] = {"id":offer.id, "number":position, "label":label, "type":offer.kind,
			"target":offer.target, "count":progress[offer.id], "goal":offer.goal,
			"ready":progress[offer.id] == offer.goal}
	if not rows.has(selected):
		selected = ""
	if selected.is_empty() and not _manual_off and not rows.is_empty():
		selected = rows.keys()[0]

func pin(id: String) -> bool:
	if not id.is_empty() and not rows.has(id):
		return false
	_manual_off = id.is_empty()
	selected = id
	return true

func current() -> Dictionary:
	return rows.get(selected,{}).duplicate()

func note_empty(zone: String, target: String) -> void:
	# No respawns during this expedition. An empty visited region is not a
	# destination just because its profile would usually permit the target.
	if not _skip.has(target):
		_skip[target] = {}
	_skip[target][zone] = true

func next_leg(zone: String, access: Dictionary) -> Dictionary:
	var row := current()
	if row.is_empty() or not access.has_all(["accessible","regions"]):
		return {}
	var allowed: Array = access.accessible
	if not allowed.has(zone):
		return {}
	var queue: Array[String] = [zone]
	var first := {}
	first[zone] = ""
	var head := 0
	while head < queue.size():
		var step := queue[head]
		head += 1
		if _candidate(step,row,access.regions):
			var gate: String = first[step]
			var name_text: String = World.get_region(gate).get("name","")
			if name_text.is_empty():
				name_text = World.get_hub(gate).get("name","Refugio")
			return {"gate":gate, "destination":step, "label":name_text}
		for other in World.neighbors(step):
			if other in allowed and not first.has(other):
				first[other] = other if step == zone else first[step]
				queue.append(other)
	return {}

func _candidate(zone: String, row: Dictionary, regions: Dictionary) -> bool:
	if row.ready:
		return not World.get_hub(zone).is_empty()
	if not regions.has(zone) or _skip.get(row.target,{}).has(zone):
		return false
	return _matches_region(zone,row.type,row.target,regions)

# Catalog-level possibility, not a promise of remaining enemies or rewards.
# Shared with next_leg so that the board and its guide agree.
static func _matches_region(zone: String, kind: String, target: String, regions: Dictionary) -> bool:
	if not regions.has(zone):
		return false
	if kind == "activity":
		# Only the r* ruins threshold is enabled by the current pilot.
		return zone.begins_with("r") and Dungeon.activity_for_level(regions[zone].level) == target
	if kind not in ["elite","archetype"]:
		return false
	return target in Regions.get_region(zone).get("enemyArchetypes",[])

static func regional_hints(offers: Array, access: Dictionary) -> Dictionary:
	var hints := {}
	if not access.has_all(["accessible","regions"]):
		return hints
	for offer in offers:
		var found := false
		for zone in access.accessible:
			if _matches_region(zone,offer.kind,offer.target,access.regions):
				found = true
				break
		if not found:
			hints[offer.id] = "Sin destino regional compatible por ahora. La guía puede cambiar al subir de nivel."
	return hints

