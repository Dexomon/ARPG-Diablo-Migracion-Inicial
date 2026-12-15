extends RefCounted
const Catalog = preload("res://scripts/interior_core/interior_catalog.gd")
const VERSION := "edran-interior-1"
const MAX_SEED := 4294967295
static func generate(id: String, seed: int, plan: Dictionary = {}) -> Dictionary:
	var interior := Catalog.get_interior(id)
	if interior.is_empty() or seed < 0 or seed > MAX_SEED: return {}
	if not plan.is_empty(): return _furnished(interior,seed,plan)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var width := rng.randi_range(16, 22)
	var height := rng.randi_range(13, 18)
	var door := Vector2i(int(width / 2), height - 1)
	var entrance := door + Vector2i.UP
	var tiles: Array = []
	var positions: Array[Vector2i] = []
	for y in range(height):
		var row: Array[int] = []
		for x in range(width):
			var p := Vector2i(x, y)
			var wall := x == 0 or x == width - 1 or y == 0 or y == height - 1
			row.append(1 if wall and p != door else 0)
			if not wall and p != entrance:
				positions.append(p)
		tiles.append(row)
	var selected: Array[Vector2i] = []
	for i in range(interior.services.size()+interior.props.size()):
		selected.append(_take(positions,rng))
	return _layout(interior,seed,tiles,selected)

# The fixed town rooms use the same marker contract as generated interiors.
# Resolve all IDs in the catalog; the artist can only specify placement.
static func _furnished(interior: Dictionary, seed: int, plan: Dictionary) -> Dictionary:
	var tiles := []
	for line in plan.rows:
		var row: Array[int] = []
		for symbol in line:
			row.append(1 if symbol=="#" else 0)
		tiles.append(row)
	var positions: Array[Vector2i] = []
	if plan.services.size()!=interior.services.size() or plan.props.size()!=interior.props.size(): return {}
	for i in range(interior.services.size()):
		var point: Array = plan.services[i]
		if point[0]!=interior.services[i].id: return {}
		positions.append(Vector2i(point[1],point[2]))
	for i in range(interior.props.size()):
		var point: Array = plan.props[i]
		if point[0]!=interior.props[i]: return {}
		positions.append(Vector2i(point[1],point[2]))
	return _layout(interior,seed,tiles,positions)

static func _layout(interior: Dictionary, seed: int, tiles: Array, positions: Array[Vector2i]) -> Dictionary:
	var height := tiles.size()
	var width: int = tiles[0].size()
	var door := Vector2i(int(width / 2),height - 1)
	var entrance := door + Vector2i.UP
	var markers: Array[Dictionary] = []
	for marker in interior.services:
		var p := positions[markers.size()]
		var entry: Dictionary = marker.duplicate(true)
		entry.merge({"x": p.x, "y": p.y})
		markers.append(entry)
	var props: Array[Dictionary] = []
	for i in range(interior.props.size()):
		var p := positions[markers.size()+i]
		props.append({"id": "prop-" + str(i), "kind": interior.props[i], "x": p.x, "y": p.y})
	return {"version": VERSION, "id": interior.id, "seed": seed, "width": width, "height": height,
		"tiles": tiles, "entrance": {"x": entrance.x, "y": entrance.y}, "exit": {"x": door.x, "y": door.y},
		"services": markers, "props": props}

static func _take(positions: Array[Vector2i], rng: RandomNumberGenerator) -> Vector2i:
	var index := rng.randi_range(0, positions.size() - 1)
	var p := positions[index]
	positions[index] = positions.back()
	positions.pop_back()
	return p
