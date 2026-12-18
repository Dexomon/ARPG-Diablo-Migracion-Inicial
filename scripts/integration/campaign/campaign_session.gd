extends RefCounted
## Local campaign authority. Only Arena calls record after a committed contact/kill.
## Durable ledger is replay-validated; it does not authenticate against local save editing.
const SAVE_VERSION := "edran-campaign-checkpoint-1"
const Catalog = preload("res://scripts/campaign_core/campaign_catalog.gd")
const Regions = preload("res://scripts/region_core/region_catalog.gd")
const Progress = preload("res://scripts/campaign_core/campaign_progress.gd")
var _state: Dictionary = {}
var _ledger: Dictionary = {}
var tracked := ""
# Immutable catalog per session; public current() returns a defensive copy.
var _objectives: Array[Dictionary] = Catalog.all_objectives()
var _hint_key := ""
var _hint_text := ""
var _guidance_key := ""
var _guidance_text := ""
const Elite = preload("res://scripts/integration/campaign/elite_session.gd")
var elites = Elite.new()

func configure(character_id: String, checkpoint: Dictionary = {}) -> bool:
	if not _state.is_empty(): return false
	if checkpoint.is_empty():
		_state = Progress.empty(character_id)
		return not _state.is_empty()
	return _restore(character_id, checkpoint)

static func _integer(value: Variant, low: int, high: int) -> bool:
	return (value is int or value is float) and is_finite(value) and value >= low and value <= high and floor(value) == value

# JSON has no integer distinction. Normalize ONLY the fields whose contract
# requires an integer; never silently coerce booleans, strings or fractions.
static func _event_from_wire(value: Variant) -> Dictionary:
	if not value is Dictionary or value.size() != 4 or not _integer(value.get("count"),1,1): return {}
	var result: Dictionary = value.duplicate(true)
	result.count = int(result.count)
	return result

func _restore(character_id: String, checkpoint: Dictionary) -> bool:
	if checkpoint.size() not in [4,5] or (checkpoint.size()==5 and not checkpoint.has("eliteBindings")) or checkpoint.get("version") != SAVE_VERSION or not checkpoint.get("state") is Dictionary or not checkpoint.get("ledger") is Dictionary or not checkpoint.get("tracked") is String: return false
	var state: Dictionary = checkpoint.state
	var ledger: Dictionary = checkpoint.ledger
	if state.size() != 6 or state.get("characterId") != character_id or not _integer(state.get("revision"),0,Progress.MAX_RECEIPTS) or not state.get("receipts") is Array or not state.get("progress") is Dictionary or not state.get("completed") is Array: return false
	if state.receipts.size() != int(state.revision) or ledger.size() != state.receipts.size() or state.progress.size() > 41 or state.completed.size() > 41: return false
	var candidate: Dictionary = state.duplicate(true)
	candidate.revision = int(candidate.revision)
	for key in candidate.progress:
		if not key is String or not _integer(candidate.progress[key],1,100): return false
		candidate.progress[key] = int(candidate.progress[key])
	var evidence := {}
	for i in candidate.receipts.size():
		var event := _event_from_wire(candidate.receipts[i])
		if event.is_empty() or not event.get("id") is String or evidence.has(event.id): return false
		candidate.receipts[i] = event
		var proof: Variant = ledger.get(event.id)
		if not proof is Dictionary or proof.size() != 3: return false
		var signed_event := _event_from_wire(proof.get("event"))
		if signed_event.is_empty() or signed_event != event or not proof.get("zoneId") is String or not proof.get("objectiveId") is String: return false
		evidence[event.id] = {"event":signed_event,"objectiveId":proof.objectiveId,"zoneId":proof.zoneId}
	var authority := {"characterId":character_id,"activeCharacterId":character_id,"events":evidence}
	if not Progress.validate(candidate,authority): return false
	var available := Progress.available(candidate)
	if not checkpoint.tracked.is_empty() and not available.has(checkpoint.tracked): return false
	_state = candidate
	_ledger = evidence
	tracked = checkpoint.tracked
	return elites.restore(self,checkpoint.get("eliteBindings",[]))

func export_checkpoint() -> Dictionary:
	if _state.is_empty(): return {}
	var result := {"version":SAVE_VERSION,"state":_state.duplicate(true),"ledger":_ledger.duplicate(true),"tracked":tracked}
	if not elites.bindings.is_empty(): result.eliteBindings = elites.bindings.duplicate(true)
	return result

func current() -> Dictionary:
	if _state.is_empty(): return {}
	if _state.completed.size() >= _objectives.size(): return {}
	return _objectives[_state.completed.size()].duplicate(true)

func snapshot(dialogue: Dictionary = {}, services: Array = []) -> Dictionary:
	if _state.is_empty(): return {}
	var obj := current()
	var active: String = obj.get("id","")
	var rows: Array = []
	for row in _objectives:
		var status := "completed" if _state.completed.has(row.id) else ("active" if row.id == active else "locked")
		rows.append({"id":row.id,"status":status,"progress":_state.progress.get(row.id,0),"revision":_state.revision})
	return {"chapterId":obj.get("act",4),"quests":rows,"dialogue":dialogue.duplicate(true),"services":services.duplicate(true)}

func record(kind: String, target: String, zone: String, event_id: String) -> bool:
	var obj := current()
	if obj.is_empty() or obj.kind != kind or obj.targetId != target or _ledger.has(event_id): return false
	var event := {"id":event_id,"kind":kind,"targetId":target,"count":1}
	var candidate := _ledger.duplicate(true)
	candidate[event_id] = {"event":event,"objectiveId":obj.id,"zoneId":zone}
	var authority := {"characterId":_state.characterId,"activeCharacterId":_state.characterId,"events":candidate}
	var result := Progress.apply(_state,event,authority)
	if result.is_empty(): return false
	_state = result
	_ledger = candidate
	if current().get("id","") != obj.id: tracked = ""
	return true

func track(id: String, revision: int) -> bool:
	if _state.is_empty() or revision != _state.revision or current().get("id","") != id or tracked == id: return false
	tracked = id
	return true

func hint() -> String:
	var obj := current()
	if obj.is_empty(): return "Campaña técnica completada"
	var key := "%s/%s/%d" % [obj.id,tracked,_state.revision]
	if key == _hint_key: return _hint_text
	_hint_key = key
	if obj.id == "camp-0-elites" and not Regions.list_regions().any(func(r): return r.actIndex == 0 and r.enemyArchetypes.has("élite")):
		_hint_text = "Buscá los vigías de campaña (%d/%d) · J diario" % [_state.progress.get(obj.id,0),obj.count]
	else:
		_hint_text = "%s%s (%d/%d) · J diario" % ["Siguiendo: " if tracked == obj.id else "",obj.title,_state.progress.get(obj.id,0),obj.count]
	return _hint_text

# Read-only guidance: no visits, rewards, unlocks or travel actions.
# The pilot catalog is the source of truth, including NPC locations.
func destination_zone() -> String:
	var obj := current()
	if obj.is_empty(): return ""
	var target: String = obj.targetId
	match obj.kind:
		"discover":
			return target
		"interact", "talk":
			return str(Catalog.npc(target).get("zoneId",""))
		"defeat":
			if target == "élite": return "f" + str(obj.act)
			if target in Catalog.BOSSES: return "l" + str(obj.act)
			if not Catalog.World.get_zone(target).is_empty(): return target
	return ""

func refuge_marker() -> String:
	var destination := destination_zone()
	if destination.begins_with("i"): return destination
	if destination.is_empty() or destination == "town": return ""
	return "world"

func guidance(zone: String) -> String:
	var obj := current()
	if obj.is_empty(): return ""
	var key := "%s/%s" % [obj.id,zone]
	if key != _guidance_key:
		_guidance_key = key
		_guidance_text = _build_guidance(zone,obj)
	return _guidance_text

func _next_gate(origin: String, destination: String) -> String:
	if origin == destination or Catalog.World.get_zone(origin).is_empty() or Catalog.World.get_zone(destination).is_empty(): return ""
	var queue: Array[String] = [origin]
	var first := {}
	first[origin] = ""
	var head := 0
	while head < queue.size():
		var at := queue[head]
		head += 1
		for neighbor in Catalog.World.list_neighbors(at):
			if first.has(neighbor): continue
			first[neighbor] = neighbor if at == origin else first[at]
			if neighbor == destination: return first[neighbor]
			queue.append(neighbor)
	return ""

func _build_guidance(zone: String, obj: Dictionary) -> String:
	var destination := destination_zone()
	if destination.is_empty(): return ""
	if zone == "town":
		if destination == "town": return "Explorá el Refugio."
		if destination.begins_with("i"):
			return "E en %s." % Catalog.World.get_zone(destination).name
		return "E en Camino al mundo (puerta sur) → %s." % Catalog.World.display_name("f"+str(obj.act))
	if zone == destination:
		match obj.kind:
			"interact", "talk":
				return "E junto a %s." % Catalog.npc(obj.targetId).name
			"defeat":
				return ("Buscá vigías de campaña; si faltan, explorá otra región." if obj.act == 0 else "Buscá enemigos de élite en este acto.") if obj.targetId == "élite" else "Seguí el objetivo; E recoge el botín."
		return "J abre el diario."
	# Act I elites can be present in other regions of the same act.
	if obj.targetId == "élite" and Catalog.World.get_zone(zone).get("actIndex",-1) == obj.act:
		return "Buscá vigías de campaña; si faltan, explorá otra región." if obj.act == 0 else "Buscá enemigos de élite en este acto."
	if zone.begins_with("i"):
		return "E en la salida hacia el Refugio."
	# Route through the actual graph. This is a suggestion, not a travel permit.
	var next := _next_gate(zone,destination)
	if not next.is_empty():
		return "Tab: buscá la puerta a %s." % Catalog.World.display_name(next)
	return "J: consultá el objetivo actual."
