extends RefCounted
const Catalog = preload("res://scripts/interior_core/interior_catalog.gd")
const VERSION := "edran-interior-1"
const MAX_SEED := 4294967295
static func generate(id: String, seed: int) -> Dictionary:
	var interior := Catalog.get_interior(id)
	if interior.is_empty() or seed < 0 or seed > MAX_SEED: return {}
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
	var markers: Array[Dictionary] = []
	for marker in interior.services:
		var p := _take(positions, rng)
		var entry: Dictionary = marker.duplicate(true)
		entry.merge({"x": p.x, "y": p.y})
		markers.append(entry)
	var props: Array[Dictionary] = []
	for i in range(interior.props.size()):
		var p := _take(positions, rng)
		props.append({"id": "prop-" + str(i), "kind": interior.props[i], "x": p.x, "y": p.y})
	return {"version": VERSION, "id": id, "seed": seed, "width": width, "height": height,
		"tiles": tiles, "entrance": {"x": entrance.x, "y": entrance.y}, "exit": {"x": door.x, "y": door.y},
		"services": markers, "props": props}

static func _take(positions: Array[Vector2i], rng: RandomNumberGenerator) -> Vector2i:
	var index := rng.randi_range(0, positions.size() - 1)
	var p := positions[index]
	positions[index] = positions.back()
	positions.pop_back()
	return p
