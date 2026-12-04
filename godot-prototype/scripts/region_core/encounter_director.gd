extends RefCounted
## Planea posiciones y perfiles de Balance; no crea actores ni premios.
const Catalog = preload("res://scripts/region_core/region_catalog.gd")
const UINT32 := 4294967295
const MAX_CELLS := 4096
const MAX_SPAWNS := 48
const EXCLUSION_RADIUS := 4
const TARGETS := {"open": 24, "cavern": 18, "rooms": 12, "ruins": 16}
const OFFSETS := [Vector2i(0, -1), Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, 1)]


class LocalRng:
	var state: int

	func _init(seed_value: int) -> void:
		state = seed_value & 4294967295

	func pick(count: int) -> int:
		state = (1664525 * state + 1013904223) & 4294967295
		return (state * count) >> 32

	func shuffle(values: Array) -> void:
		for i in range(values.size() - 1, 0, -1):
			var j := pick(i + 1)
			var tmp = values[i]
			values[i] = values[j]
			values[j] = tmp


static func _distance(a: Vector2i, b: Vector2i) -> int:
	return absi(a.x - b.x) + absi(a.y - b.y)


static func _from_point(data: Variant) -> Vector2i:
	if typeof(data) != TYPE_DICTIONARY or data.size() != 2:
		return Vector2i(-1, -1)
	for key in data:
		if typeof(key) != TYPE_STRING or key not in ["x", "y"]:
			return Vector2i(-1, -1)
	if typeof(data.get("x")) != TYPE_INT or typeof(data.get("y")) != TYPE_INT:
		return Vector2i(-1, -1)
	if data.x < 1 or data.x > 62 or data.y < 1 or data.y > 62:
		return Vector2i(-1, -1)
	return Vector2i(data.x, data.y)


static func _clearance(point: Vector2i, reserved: Array[Vector2i]) -> int:
	var nearest := 128
	for p in reserved:
		nearest = mini(nearest, _distance(point, p))
	return nearest


static func _available(point: Vector2i, candidates: Dictionary, occupied: Dictionary) -> bool:
	if not candidates.has(point) or occupied.has(point):
		return false
	for offset in OFFSETS:
		if occupied.has(point + offset):
			return false
	return true


static func _spawn(zone_id: String, index: int, p: Vector2i, archetype: String, level: int) -> Dictionary:
	return {"id": "spawn/%s/%02d" % [zone_id, index], "x": p.x, "y": p.y,
		"archetype": archetype, "level": level}


# Contexto reducido {zoneId, level, difficultyIndex}. walkable y exclude:
# arrays de Point (x/y int); exclude = entrance + todas las gates.
# Sólo posiciones candidatas: la autoridad del mapa es RegionValidator.
static func generate(region: Dictionary, seed: int, walkable: Array, exclude: Array) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if region.size() != 3 or walkable.is_empty() or walkable.size() > MAX_CELLS or exclude.is_empty() or exclude.size() > 8:
		return result
	for key in region:
		if typeof(key) != TYPE_STRING or key not in ["zoneId", "level", "difficultyIndex"]:
			return result
	if typeof(region.get("zoneId")) != TYPE_STRING or typeof(region.get("level")) != TYPE_INT or typeof(region.get("difficultyIndex")) != TYPE_INT:
		return result
	var meta := Catalog.get_region(region.zoneId)
	if not Catalog._eligible(meta, seed, region.level, region.difficultyIndex):
		return result
	var occupied := {}
	var floors := {}
	var points: Array[Vector2i] = []
	for data in walkable:
		var p := _from_point(data)
		if p.x < 0 or floors.has(p):
			return result
		floors[p] = true
		points.append(p)
	var reserved: Array[Vector2i] = []
	for data in exclude:
		var p := _from_point(data)
		if not floors.has(p) or occupied.has(p):
			return result
		reserved.append(p)
		occupied[p] = true
	var rng := LocalRng.new(seed)
	rng.shuffle(points)
	var candidates := {}
	var ordered: Array[Vector2i] = []
	var boss := Vector2i(-1, -1)
	var best_clearance := -1
	for p in points:
		var clearance := _clearance(p, reserved)
		if clearance < EXCLUSION_RADIUS:
			continue
		candidates[p] = true
		ordered.append(p)
		if clearance > best_clearance:
			boss = p
			best_clearance = clearance
	if ordered.is_empty():
		return result
	var has_boss: bool = meta.kind == "lair"
	if has_boss:
		# Reservar al jefe primero; se emite al final con ID estable.
		occupied[boss] = true
	var profiles: Array[String] = []
	for value in meta.enemyArchetypes:
		if value != "jefe":
			profiles.append(value)
	var target := mini(MAX_SPAWNS - int(has_boss), int(TARGETS[meta.layoutKind]) + 4 * region.difficultyIndex + 2 * meta.actIndex)
	var anchors: Array[Vector2i] = []
	# Un recorrido acotado; los packs no se fuerzan en corredores estrechos.
	for p in ordered:
		if result.size() >= target:
			break
		if not _available(p, candidates, occupied) or _clearance(p, anchors) < 8 or (has_boss and _distance(p, boss) < 7):
			continue
		anchors.append(p)
		var offsets: Array[Vector2i] = []
		for dy in range(-3, 4):
			for dx in range(-3, 4):
				if absi(dx) + absi(dy) <= 3 and (dx != 0 or dy != 0):
					offsets.append(Vector2i(dx, dy))
		rng.shuffle(offsets)
		offsets.push_front(Vector2i.ZERO)
		var remaining := mini(3 + rng.pick(2), target - result.size())
		for offset in offsets:
			var q := p + offset
			if remaining == 0:
				break
			if not _available(q, candidates, occupied) or (has_boss and _distance(q, boss) < 4):
				continue
			occupied[q] = true
			result.append(_spawn(meta.zoneId, result.size(), q, profiles[rng.pick(profiles.size())], region.level))
			remaining -= 1
	if has_boss:
		result.append(_spawn(meta.zoneId, result.size(), boss, "jefe", region.level))
	return result
