extends RefCounted
## Generación pura: tile[y][x], sin escenas ni estado compartido.

const Catalog := preload("dungeon_catalog.gd")
const VERSION := "edran-dungeon-1"
const MAX_SEED := 4294967295
const MAX_DIMENSION := 64
const MAX_ROOMS := 9
const MAX_SPAWNS := 36
const COLUMNS := 3


# PRNG LCG uint32 con producto de 64 bits seguro. La selección usa los bits altos
# (escalado entero), no los bits bajos del LCG. No depende del RNG de Godot.
class LocalRng:
	var state: int

	func _init(seed: int) -> void:
		state = seed

	func between(low: int, high: int) -> int:
		state = (1664525 * state + 1013904223) & 0xffffffff
		return low + ((state * (high - low + 1)) >> 32)


static func generate(activity_id: String, seed: int, level: int, difficulty_index: int) -> Dictionary:
	if activity_id.length() > 32 or seed < 0 or seed > MAX_SEED:
		return {}
	if level < 1 or level > 70 or difficulty_index < 0 or difficulty_index > 3:
		return {}
	var activity := Catalog.get_activity(activity_id)
	if activity.is_empty() or level < int(activity.minLevel):
		return {}

	var rng := LocalRng.new(seed)
	var count: int = activity.roomCount
	var min_size: int = activity.minRoomSize
	var max_size: int = activity.maxRoomSize
	var stride := max_size + 4
	var rows := ceili(float(count) / COLUMNS)
	var width := COLUMNS * stride + 2
	var height := rows * stride + 2
	var tiles: Array = []
	for y in range(height):
		var row: Array = []
		row.resize(width)
		row.fill(1)
		tiles.append(row)

	# Un cuarto por celda grande. El camino serpentea entre celdas adyacentes;
	# sus corredores nunca necesitan buscar rutas ni reintentar colocaciones.
	var rooms: Array = []
	for i in range(count):
		@warning_ignore("integer_division")
		var grid_y: int = i / COLUMNS
		var grid_x := i % COLUMNS
		if grid_y % 2 == 1:
			grid_x = COLUMNS - 1 - grid_x
		var room_w := rng.between(min_size, max_size)
		var room_h := rng.between(min_size, max_size)
		var x := 1 + grid_x * stride + rng.between(1, stride - room_w - 1)
		var y := 1 + grid_y * stride + rng.between(1, stride - room_h - 1)
		var room := {"id": "room-%02d" % i, "x": x, "y": y,
			"width": room_w, "height": room_h}
		rooms.append(room)
		for tile_y in range(y, y + room_h):
			for tile_x in range(x, x + room_w):
				tiles[tile_y][tile_x] = 0

	for i in range(1, count):
		var a := _center(rooms[i - 1])
		var b := _center(rooms[i])
		var bend := Vector2i(b.x, a.y) if rng.between(0, 1) == 0 else Vector2i(a.x, b.y)
		_carve_line(tiles, a, bend)
		_carve_line(tiles, bend, b)

	var entrance := _center(rooms[0])
	var final_room: Dictionary = rooms[count - 1]
	var exit := _center(final_room)
	var spawns: Array = []
	var archetypes: Array = activity.enemyArchetypes

	# Entrada libre. Cada habitación intermedia recibe un grupo. La última
	# queda reservada al jefe, con la salida en otra celda.
	for i in range(1, count - 1):
		var cells := _interior_cells(rooms[i])
		for j in range(2 + difficulty_index):
			var cell: Vector2i = cells.pop_at(rng.between(0, cells.size() - 1))
			var archetype: String = archetypes[rng.between(0, archetypes.size() - 1)]
			spawns.append(_spawn("spawn-%02d-%02d" % [i, j], cell, archetype, level, false))

	var boss_cells := _interior_cells(final_room)
	boss_cells.erase(exit)
	var boss_cell: Vector2i = boss_cells[rng.between(0, boss_cells.size() - 1)]
	spawns.append(_spawn("boss-%02d" % (count - 1), boss_cell,
		activity.bossArchetype, mini(70, level + 1), true))
	return {"version": VERSION, "activityId": activity_id, "seed": seed, "level": level,
		"difficultyIndex": difficulty_index, "width": width, "height": height,
		"tiles": tiles, "rooms": rooms, "entrance": _point(entrance),
		"exit": _point(exit), "spawns": spawns}


static func _center(room: Dictionary) -> Vector2i:
	return Vector2i(int(room.x) + (int(room.width) >> 1), int(room.y) + (int(room.height) >> 1))


static func _point(cell: Vector2i) -> Dictionary:
	return {"x": cell.x, "y": cell.y}


static func _carve_line(tiles: Array, a: Vector2i, b: Vector2i) -> void:
	# Los dos extremos siempre comparten x o y.
	if a.y == b.y:
		for x in range(mini(a.x, b.x), maxi(a.x, b.x) + 1):
			tiles[a.y][x] = 0
	else:
		for y in range(mini(a.y, b.y), maxi(a.y, b.y) + 1):
			tiles[y][a.x] = 0


static func _interior_cells(room: Dictionary) -> Array[Vector2i]:
	var cells: Array[Vector2i] = []
	for y in range(int(room.y) + 1, int(room.y) + int(room.height) - 1):
		for x in range(int(room.x) + 1, int(room.x) + int(room.width) - 1):
			cells.append(Vector2i(x, y))
	return cells


static func _spawn(id: String, cell: Vector2i, archetype: String, level: int, boss: bool) -> Dictionary:
	return {"id": id, "x": cell.x, "y": cell.y, "archetype": archetype,
		"level": level, "boss": boss}
