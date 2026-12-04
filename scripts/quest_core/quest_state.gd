extends RefCounted
## Journal piloto por perfil. A autoriza los eventos y realiza los premios.
const Catalog := preload("quest_catalog.gd")
const VERSION := "edran-quest-state-1"
const MAX_ACTIVE := 10
const MAX_EVENTS := 4096
const STATE_KEYS := ["version", "characterId", "active", "claimed", "eventIds"]
const ACTIVE_KEYS := ["id", "progress"]
const EVENT_KEYS := ["id", "kind", "target", "zoneId", "level"]

var _character_id := ""
# Dictionary mantiene orden de inserción: activo por aceptación, claimed por confirmación.
var _active: Dictionary = {}
var _claimed: Dictionary = {}
var _events: Dictionary = {}


func configure(character_id: String) -> bool:
	if not _character_id.is_empty() or not Catalog._ascii_id(character_id, 80):
		return false
	_character_id = character_id
	return true


func get_available(level: int) -> Array[String]:
	var available: Array[String] = []
	if _character_id.is_empty() or not Catalog._integer(level, 1, 70) or _active.size() >= MAX_ACTIVE:
		return available
	for q in Catalog.list_quests():
		if _eligible(q, level):
			available.append(q.id)
	return available


func accept(id: String, level: int) -> bool:
	if _character_id.is_empty() or not Catalog._integer(level, 1, 70) or _active.size() >= MAX_ACTIVE:
		return false
	var quest := Catalog.get_quest(id)
	if quest.is_empty() or not _eligible(quest, level):
		return false
	var progress: Dictionary = {}
	for o in quest.objectives:
		progress[o.id] = 0
	_active[id] = progress
	return true


func _eligible(q: Dictionary, level: int) -> bool:
	return not _active.has(q.id) and not _claimed.has(q.id) and level >= q.minLevel and _prerequisites(q, _claimed)


static func _prerequisites(q: Dictionary, claimed: Dictionary) -> bool:
	for id in q.prerequisites:
		if not claimed.has(id):
			return false
	return true


func record_event(event: Dictionary) -> bool:
	if _character_id.is_empty() or _events.size() >= MAX_EVENTS or not Catalog._shape(event, EVENT_KEYS):
		return false
	if not Catalog._ascii_id(event.id, 128) or not Catalog._integer(event.level, 1, 70):
		return false
	if not Catalog._valid_target(event.kind, event.target) or not Catalog._zone_id(event.zoneId):
		return false
	if event.kind == "visit" and event.target != event.zoneId:
		return false
	if _events.has(event.id):
		return false
	_events[event.id] = true
	for id in _active:
		var quest := Catalog.get_quest(id)
		var progress: Dictionary = _active[id]
		# Sólo el primer objetivo pendiente de cada misión, igual que el journal de arena.
		# Un evento puede servir a distintas misiones, no a pasos futuros ni dos veces.
		for o in quest.objectives:
			if progress[o.id] >= o.required:
				continue
			if o.kind == event.kind and o.target == event.target and (o.zoneId == "" or o.zoneId == event.zoneId):
				progress[o.id] = mini(o.required, int(progress[o.id]) + 1)
			break
	return true


func quote_claim(id: String) -> Dictionary:
	if _character_id.is_empty() or id.length() > 64 or not _active.has(id):
		return {}
	var quest := Catalog.get_quest(id)
	for o in quest.objectives:
		if _active[id][o.id] != o.required:
			return {}
	return {"receiptId": "quest-result/" + _character_id + "/" + id, "questId": id,
		"source": "" if quest.rewardKind == "none" else "contrato", "rewardKind": quest.rewardKind}


func mark_claimed(id: String, receipt_id: String) -> bool:
	var expected := quote_claim(id)
	if expected.is_empty() or receipt_id != expected.receiptId:
		return false
	_active.erase(id)
	_claimed[id] = true
	return true


func snapshot() -> Dictionary:
	if _character_id.is_empty():
		return {}
	var active: Array[Dictionary] = []
	for id in _active:
		active.append({"id": id, "progress": _active[id].duplicate()})
	var claimed: Array[String] = []
	var events: Array[String] = []
	claimed.assign(_claimed.keys())
	events.assign(_events.keys())
	return {"version": VERSION, "characterId": _character_id, "active": active, "claimed": claimed, "eventIds": events}


func restore_state(input: Dictionary, expected_character_id: String) -> bool:
	if not _character_id.is_empty() or not Catalog._ascii_id(expected_character_id, 80) or not Catalog._shape(input, STATE_KEYS):
		return false
	if typeof(input.version) != TYPE_STRING or input.version != VERSION:
		return false
	if not Catalog._ascii_id(input.characterId, 80) or input.characterId != expected_character_id:
		return false
	var catalog_size := Catalog.list_quests().size()
	if typeof(input.active) != TYPE_ARRAY or input.active.size() > MAX_ACTIVE:
		return false
	if typeof(input.claimed) != TYPE_ARRAY or input.claimed.size() > catalog_size or input.active.size() + input.claimed.size() > catalog_size:
		return false
	if typeof(input.eventIds) != TYPE_ARRAY or input.eventIds.size() > MAX_EVENTS:
		return false

	var events: Dictionary = {}
	for event_id in input.eventIds:
		if not Catalog._ascii_id(event_id, 128) or events.has(event_id):
			return false
		events[event_id] = true
	var claimed: Dictionary = {}
	for id in input.claimed:
		if not Catalog._ascii_id(id, 64) or claimed.has(id):
			return false
		var quest := Catalog.get_quest(id)
		if quest.is_empty() or not _prerequisites(quest, claimed):
			return false
		var required_events := 0
		for o in quest.objectives:
			required_events += int(o.required)
		if required_events > events.size():
			return false
		claimed[id] = true

	var active: Dictionary = {}
	for row in input.active:
		if not Catalog._shape(row, ACTIVE_KEYS) or not Catalog._ascii_id(row.id, 64) or claimed.has(row.id) or active.has(row.id):
			return false
		var quest := Catalog.get_quest(row.id)
		if quest.is_empty() or not _prerequisites(quest, claimed) or typeof(row.progress) != TYPE_DICTIONARY:
			return false
		if row.progress.size() != quest.objectives.size():
			return false
		var progress: Dictionary = {}
		var pending := false
		var total := 0
		# Recorremos las claves canónicas, no árboles arbitrarios/no acotados.
		for key in row.progress:
			if typeof(key) != TYPE_STRING or key.length() > 64:
				return false
		for o in quest.objectives:
			if not row.progress.has(o.id) or not Catalog._integer(row.progress[o.id], 0, o.required, true):
				return false
			var count := int(row.progress[o.id])
			if pending and count != 0:
				return false
			pending = pending or count < o.required
			total += count
			progress[o.id] = count
		if total > events.size():
			return false
		active[row.id] = progress

	_character_id = expected_character_id
	_active = active
	_claimed = claimed
	_events = events
	return true
