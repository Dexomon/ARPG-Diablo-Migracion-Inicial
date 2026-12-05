extends RefCounted
## Cotización pura. WorldTravel conserva las transiciones; A confirma autoridad física.
const World := preload("res://scripts/world_core/world_catalog.gd")
const Travel := preload("res://scripts/world_core/world_travel.gd")
const AUTH_KEYS := ["characterId","activeCharacterId","currentZone","revision","level",
	"actorAlive","paused","mounted","atGateId","waypoints"]

static func quote(state: Dictionary, request: Dictionary, authority: Dictionary) -> Dictionary:
	if not _shape(request, ["kind","to"]) or not _shape(authority, AUTH_KEYS):
		return _result(false, "invalid_schema")
	if not _string(request.kind, 16) or not _string(request.to, 4):
		return _result(false, "invalid_request")
	for key in ["characterId","activeCharacterId","currentZone","atGateId"]:
		if not _string(authority[key], 80):
			return _result(false, "invalid_authority")
	for key in ["actorAlive","paused","mounted"]:
		if typeof(authority[key]) != TYPE_BOOL:
			return _result(false, "invalid_authority")
	if not _integer(authority.level, 1, 70) or not _integer(authority.revision, 0, Travel.MAX_RECEIPTS):
		return _result(false, "invalid_authority")
	if authority.characterId != authority.activeCharacterId:
		return _result(false, "inactive_character")
	if not _integer(state.get("revision"), 0, Travel.MAX_RECEIPTS):
		return _result(false, "invalid_state")
	var travel := Travel.new()
	if not travel.restore_state(state, authority.characterId):
		return _result(false, "invalid_state")
	if state.currentZone != authority.currentZone or state.revision != authority.revision:
		return _result(false, "stale_authority")
	var from: String = state.currentZone
	var to: String = request.to
	if not _valid_waypoints(authority.waypoints, state.discovered) or not _valid_gate(authority.atGateId, from):
		return _result(false, "invalid_authority", from, to)
	if not authority.actorAlive or authority.paused:
		return _result(false, "actor_unavailable", from, to)
	match request.kind:
		"gate":
			var gate := World.get_gate(from, to)
			var req := {"gateId":gate.get("id", "")}
			if not travel.can_travel(to, "gate"):
				return _result(false,"world_denied",from,to,req)
			if authority.atGateId != gate.id:
				return _result(false,"gate_contact_required",from,to,req)
			return _result(true,"ok",from,to,req)
		"waypoint":
			var req := {"discoveredDestination":true,"activatedWaypoint":true}
			if not travel.can_travel(to, "waypoint"):
				return _result(false,"world_denied",from,to,req)
			if to != "town" and not authority.waypoints.has(to):
				return _result(false,"waypoint_not_activated",from,to,req)
			return _result(true,"ok",from,to,req)
		"mount", "dismount":
			var req := {"minLevel":20} if request.kind == "mount" else {}
			if from != to:
				return _result(false,"same_zone_required",from,to,req)
			if request.kind == "mount":
				if authority.level < 20:
					return _result(false,"level_required",from,to,req)
				if authority.mounted:
					return _result(false,"already_mounted",from,to,req)
			elif not authority.mounted:
				return _result(false,"not_mounted",from,to,req)
			return _result(true,"ok",from,to,req)
		"boat", "archipelago":
			return _result(false,"descriptive_only",from,to,{"descriptive_only":true})
		_:
			return _result(false,"invalid_request",from,to)

static func _valid_gate(id: String, from: String) -> bool:
	if id.is_empty():
		return true
	for to in World.list_neighbors(from):
		if World.get_gate(from,to).id == id:
			return true
	return false

static func _valid_waypoints(value: Variant, discovered: Array) -> bool:
	if typeof(value) != TYPE_ARRAY or value.size() > 40:
		return false
	var seen := {}
	for id in value:
		if not _string(id,4) or seen.has(id) or not discovered.has(id):
			return false
		if World.get_zone(id).get("kind") != "field":
			return false
		seen[id] = true
	return true

static func _shape(value: Dictionary, keys: Array) -> bool:
	if value.size() != keys.size():
		return false
	for key in value:
		if typeof(key) != TYPE_STRING or not keys.has(key):
			return false
	return true

static func _integer(value: Variant, low: int, high: int) -> bool:
	return typeof(value) == TYPE_INT and value >= low and value <= high

static func _string(value: Variant, limit: int) -> bool:
	return typeof(value) == TYPE_STRING and value.length() <= limit

static func _result(allowed: bool, reason: String, from := "", to := "", requirements := {}) -> Dictionary:
	return {"allowed":allowed,"reason":reason,"from":from,"to":to,"requirements":requirements.duplicate(true)}
