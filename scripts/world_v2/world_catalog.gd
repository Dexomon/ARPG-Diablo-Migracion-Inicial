extends RefCounted
const Data = preload("res://scripts/world_v2/world_data.gd")
const Legacy = preload("res://scripts/world_core/world_catalog.gd")
const VERSION := "edran-world-v2-candidate-1"

static func get_region(id: String) -> Dictionary:
	return Data.DATA.regions.get(id, {}).duplicate(true)

static func list_regions() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for id in Data.DATA.regions:
		result.append(get_region(id))
	return result

static func get_hub(id: String) -> Dictionary:
	return Data.DATA.hubs.get(id, {}).duplicate(true)

static func list_hubs() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for id in Data.DATA.hubs:
		result.append(get_hub(id))
	return result

static func _known(id: String) -> bool:
	return Data.DATA.regions.has(id) or Data.DATA.hubs.has(id) or not Legacy.get_zone(id).is_empty()

static func neighbors(id: String) -> Array[String]:
	var result: Array[String] = []
	if not _known(id):
		return result
	for edge in Data.DATA.edges:
		if edge[0] == id:
			result.append(edge[1])
		elif edge[1] == id:
			result.append(edge[0])
	result.sort()
	return result

static func gate(from_id: String, to_id: String) -> Dictionary:
	if not neighbors(from_id).has(to_id):
		return {}
	return {"id": "gate-v2/" + from_id + ">" + to_id, "from": from_id,
		"to": to_id, "returnGateId": "gate-v2/" + to_id + ">" + from_id,
		"status": "proposal"}

# Seed rota sólo el desempate BFS, no genera geometría ni cambia aristas.
static func route(from_id: String, to_id: String, seed: int = 0, act_only: int = -1) -> Array[String]:
	var empty: Array[String] = []
	if not _known(from_id) or not _known(to_id) or seed < 0 or seed > 4294967295 or act_only < -1 or act_only > 4:
		return empty
	if not _allowed(from_id, act_only) or not _allowed(to_id, act_only):
		return empty
	var queue: Array[String] = [from_id]
	var prev := {from_id: ""}
	var head := 0
	while head < queue.size():
		var current: String = queue[head]
		head += 1
		if current == to_id:
			var result: Array[String] = []
			var cursor: String = current
			while not cursor.is_empty():
				result.push_front(cursor)
				cursor = prev[cursor]
			return result
		var options := neighbors(current)
		for i in range(options.size()):
			var next: String = options[(i + seed % options.size()) % options.size()]
			if _allowed(next, act_only) and not prev.has(next):
				prev[next] = current
				queue.append(next)
	return empty

static func _allowed(id: String, act_only: int) -> bool:
	if act_only == -1:
		return true
	return id == "hub/act-" + str(act_only) or int(get_region(id).get("actIndex", -1)) == act_only

# Referencia, no mutación ni permiso de viaje. No convertir recibos históricos.
static func legacy_gate_reference(from_id: String, to_id: String) -> Dictionary:
	var old := Legacy.get_gate(from_id, to_id)
	if old.is_empty():
		return {}
	var candidate := gate(from_id, to_id)
	return {"legacyGateId": old.id, "candidateGateId": candidate.get("id", ""),
		"status": "retired" if candidate.is_empty() else "retained",
		"fallbackZoneId": from_id, "requiresAuthority": true}
