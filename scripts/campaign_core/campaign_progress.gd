extends RefCounted
## Reductor puro: la autoridad aporta recibos verificados, incluido contexto.
const Catalog = preload("res://scripts/campaign_core/campaign_catalog.gd")
const World = preload("res://scripts/world_core/world_catalog.gd")
const VERSION := "edran-campaign-1"
const MAX_RECEIPTS := 512

static func _id(value: Variant) -> bool:
	if typeof(value) != TYPE_STRING or value.length() < 1 or value.length() > 128: return false
	for c in value:
		if c not in "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789:_/-": return false
	return true

static func empty(character_id: String) -> Dictionary:
	if not _id(character_id): return {}
	return {"version": VERSION, "characterId": character_id, "revision": 0,
		"completed": [], "progress": {}, "receipts": []}

static func _event(event: Variant) -> bool:
	return event is Dictionary and event.size() == 4 and _id(event.get("id")) and typeof(event.get("kind")) == TYPE_STRING and event.kind in ["discover", "talk", "defeat", "interact"] and typeof(event.get("targetId")) == TYPE_STRING and event.targetId.length() <= 64 and typeof(event.get("count")) == TYPE_INT and event.count >= 1 and event.count <= 100

static func _next(state: Dictionary, objs: Array[Dictionary]) -> Dictionary:
	if state.completed.size() >= objs.size(): return {}
	return objs[state.completed.size()]

static func _matching(event: Dictionary, obj: Dictionary, state: Dictionary) -> bool:
	return not obj.is_empty() and event.kind == obj.kind and event.targetId == obj.targetId and event.count <= obj.count - state.progress.get(obj.id, 0)

static func _apply_one(state: Dictionary, event: Dictionary, obj: Dictionary) -> void:
	var n: int = state.progress.get(obj.id, 0) + event.count
	state.progress[obj.id] = n
	if n == obj.count: state.completed.append(obj.id)
	state.receipts.append(event.duplicate(true))
	state.revision += 1

static func _authority(authority: Dictionary, character: String) -> bool:
	return authority.size() == 3 and typeof(authority.get("characterId")) == TYPE_STRING and authority.characterId == character and typeof(authority.get("activeCharacterId")) == TYPE_STRING and authority.activeCharacterId == character and authority.get("events") is Dictionary and authority.events.size() <= MAX_RECEIPTS + 1

static func _proof(authority: Dictionary, event: Dictionary, obj: Dictionary) -> bool:
	var receipt: Variant = authority.events.get(event.id)
	if not receipt is Dictionary or receipt.size() != 3 or not _event(receipt.get("event")) or receipt.event != event or typeof(receipt.get("objectiveId")) != TYPE_STRING or receipt.objectiveId != obj.id or typeof(receipt.get("zoneId")) != TYPE_STRING: return false
	var zone := World.get_zone(receipt.zoneId)
	if zone.is_empty(): return false
	match obj.kind:
		"discover": return receipt.zoneId == obj.targetId
		"talk", "interact": return receipt.zoneId == Catalog.npc(obj.targetId).get("zoneId", "")
		"defeat":
			if zone.actIndex != obj.act or zone.safe: return false
			if obj.targetId == "élite": return true
			if obj.id.ends_with("-boss"): return zone.id == "l" + str(obj.act)
			return zone.id == obj.targetId
	return false

## Replay acotado para verificar estados restaurados y evitar progreso fabricado.
static func _replay(state: Dictionary, authority: Dictionary, require_authority: bool) -> Dictionary:
	if state.size() != 6 or typeof(state.get("version")) != TYPE_STRING or state.version != VERSION or not _id(state.get("characterId")) or typeof(state.get("revision")) != TYPE_INT or not state.get("completed") is Array or not state.get("progress") is Dictionary or not state.get("receipts") is Array: return {}
	if state.receipts.size() > MAX_RECEIPTS or state.revision != state.receipts.size() or state.completed.size() > 41 or state.progress.size() > 41: return {}
	if require_authority and not _authority(authority, state.characterId): return {}
	for id in state.completed:
		if typeof(id) != TYPE_STRING or id.length() > 40: return {}
	for id in state.progress:
		if typeof(id) != TYPE_STRING or id.length() > 40 or typeof(state.progress[id]) != TYPE_INT: return {}
	var replay := empty(state.characterId)
	var seen := {}
	var objs := Catalog.all_objectives()
	for event in state.receipts:
		if not _event(event) or seen.has(event.id): return {}
		var obj := _next(replay, objs)
		if not _matching(event, obj, replay) or (require_authority and not _proof(authority, event, obj)): return {}
		seen[event.id] = true
		_apply_one(replay, event, obj)
	if replay != state: return {}
	return replay

static func validate(state: Dictionary, authority: Dictionary) -> bool:
	return not _replay(state, authority, true).is_empty()

static func available(state: Dictionary) -> Array[String]:
	var out: Array[String] = []
	var replay := _replay(state, {}, false)
	if replay.is_empty(): return out
	var obj := _next(replay, Catalog.all_objectives())
	if not obj.is_empty(): out.append(obj.id)
	return out

static func apply(state: Dictionary, event: Dictionary, authority: Dictionary) -> Dictionary:
	var replay := _replay(state, authority, true)
	if replay.is_empty() or not _event(event): return {}
	for old in replay.receipts:
		if old.id == event.id:
			return replay if old == event else {}
	if replay.receipts.size() >= MAX_RECEIPTS: return {}
	var obj := _next(replay, Catalog.all_objectives())
	if not _matching(event, obj, replay) or not _proof(authority, event, obj): return {}
	_apply_one(replay, event, obj)
	return replay
