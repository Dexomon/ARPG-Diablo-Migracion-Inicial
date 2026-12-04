extends RefCounted
## Grafo fijo de 40 zonas técnicas de Edran. Sin coordenadas físicas ni canon nuevo.
const VERSION := "edran-world-1"
const ACTS := ["Bosque Maldito", "Desierto de Ceniza", "Cumbres Heladas",
	"Ciudadela Caída", "Abismo Infernal"]
const PREFIXES := ["f", "c", "h", "l", "r", "m", "s"]
const KIND := {"f": "field", "c": "cave", "h": "house", "l": "lair",
	"r": "ruins", "m": "mine", "s": "basement"}
const LABEL := {"f": "Campos", "c": "Cueva", "h": "Casa abandonada",
	"l": "Guarida", "r": "Ruinas", "m": "Mina", "s": "Sótano"}
const INTERIOR_NAMES := ["Herrería", "Tienda del Mercader", "Gremio de Aventureros", "Templo de la Aurora"]
const INTERIOR_SERVICES := ["blacksmith", "merchant", "guild", "temple"]


static func get_zone(id: String) -> Dictionary:
	if not _valid_id(id):
		return {}
	var name_text := "Refugio"
	var zone_kind := "hub"
	var act_index := -1
	var services: Array[String] = []
	if id != "town":
		var prefix := id.substr(0, 1)
		var index := int(id.substr(1, 1))
		if prefix == "i":
			name_text = INTERIOR_NAMES[index]
			zone_kind = "interior"
			services.append(INTERIOR_SERVICES[index])
		else:
			act_index = index
			name_text = LABEL[prefix] + " · " + ACTS[index]
			zone_kind = KIND[prefix]
	var gates: Array[String] = []
	for neighbor in list_neighbors(id):
		gates.append(_gate_id(id, neighbor))
	return {"id": id, "name": name_text, "kind": zone_kind, "actIndex": act_index,
		"safe": zone_kind in ["hub", "interior"], "services": services, "gateIds": gates}


static func list_zones() -> Array[Dictionary]:
	var result: Array[Dictionary] = [get_zone("town")]
	for prefix in PREFIXES:
		for i in range(5):
			result.append(get_zone(prefix + str(i)))
	for i in range(4):
		result.append(get_zone("i" + str(i)))
	return result


static func list_neighbors(id: String) -> Array[String]:
	var neighbors: Array[String] = []
	if not _valid_id(id):
		return neighbors
	if id == "town":
		for i in range(5):
			neighbors.append("f" + str(i))
		for i in range(4):
			neighbors.append("i" + str(i))
	else:
		var suffix := id.substr(1, 1)
		var n := int(suffix)
		match id.substr(0, 1):
			"f":
				neighbors.append("town")
				if n > 0:
					neighbors.append("f" + str(n - 1))
				if n < 4:
					neighbors.append("f" + str(n + 1))
				for prefix in ["c", "h", "l", "r"]:
					neighbors.append(prefix + suffix)
			"c":
				neighbors.assign(["f" + suffix, "m" + suffix])
			"h":
				neighbors.assign(["f" + suffix, "s" + suffix])
			"l", "r":
				neighbors.append("f" + suffix)
			"m":
				neighbors.append("c" + suffix)
			"s":
				neighbors.append("h" + suffix)
			"i":
				neighbors.append("town")
	neighbors.sort() # orden lexicográfico del destino; independiente de escenas
	return neighbors


static func get_gate(from_id: String, to_id: String) -> Dictionary:
	if not _valid_id(from_id) or not _valid_id(to_id) or not list_neighbors(from_id).has(to_id):
		return {}
	return {"id": _gate_id(from_id, to_id), "from": from_id, "to": to_id,
		"returnGateId": _gate_id(to_id, from_id)}


static func validate_catalog() -> bool:
	var zones := list_zones()
	if zones.size() != 40:
		return false
	var known: Dictionary = {}
	var gates: Dictionary = {}
	var safe_count := 0
	for zone in zones:
		if zone.size() != 7 or not _valid_id(zone.id) or known.has(zone.id):
			return false
		if typeof(zone.name) != TYPE_STRING or zone.name.is_empty() or typeof(zone.kind) != TYPE_STRING:
			return false
		if typeof(zone.actIndex) != TYPE_INT or typeof(zone.safe) != TYPE_BOOL:
			return false
		if typeof(zone.services) != TYPE_ARRAY or typeof(zone.gateIds) != TYPE_ARRAY:
			return false
		if zone.id == "town":
			if zone.kind != "hub" or zone.name != "Refugio" or zone.actIndex != -1 or not zone.safe or not zone.services.is_empty():
				return false
		else:
			var prefix: String = zone.id.substr(0, 1)
			var index: int = int(zone.id.substr(1, 1))
			if prefix == "i":
				if zone.kind != "interior" or zone.name != INTERIOR_NAMES[index] or zone.actIndex != -1 or not zone.safe:
					return false
				if zone.services != [INTERIOR_SERVICES[index]]:
					return false
			elif zone.kind != KIND[prefix] or zone.name != LABEL[prefix] + " · " + ACTS[index] or zone.actIndex != index or zone.safe or not zone.services.is_empty():
				return false
		if zone.safe:
			safe_count += 1
		known[zone.id] = zone
	if safe_count != 5:
		return false
	for zone in zones:
		var neighbors := list_neighbors(zone.id)
		if neighbors.is_empty() or neighbors.size() != zone.gateIds.size():
			return false
		for i in range(neighbors.size()):
			var target := neighbors[i]
			if not known.has(target) or target == zone.id:
				return false
			if i > 0 and target <= neighbors[i - 1]:
				return false
			var gate := get_gate(zone.id, target)
			var back := get_gate(target, zone.id)
			if gate.size() != 4 or back.size() != 4 or gate.id != zone.gateIds[i] or gates.has(gate.id):
				return false
			if gate.from != zone.id or gate.to != target or gate.returnGateId != back.id or back.returnGateId != gate.id:
				return false
			gates[gate.id] = true
	# Todos los nodos son alcanzables; reciprocidad anterior demuestra regreso.
	var reached: Dictionary = {"town": true}
	var queue: Array[String] = ["town"]
	var head := 0
	while head < queue.size():
		var zone_id := queue[head]
		head += 1
		for to_id in list_neighbors(zone_id):
			if not reached.has(to_id):
				reached[to_id] = true
				queue.append(to_id)
	return reached.size() == known.size()


static func _valid_id(id: String) -> bool:
	if id == "town":
		return true
	if id.length() != 2:
		return false
	var prefix := id.substr(0, 1)
	var digit := id.unicode_at(1)
	return (PREFIXES.has(prefix) and digit >= 48 and digit <= 52) or (prefix == "i" and digit >= 48 and digit <= 51)


static func _gate_id(from_id: String, to_id: String) -> String:
	return "gate/" + from_id + "/" + to_id
