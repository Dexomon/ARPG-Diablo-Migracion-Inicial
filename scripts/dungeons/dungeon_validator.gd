extends RefCounted
## Valida sin modificar la entrada. Primero acota estructura y tipos; después
## verifica semántica, BFS y reproducción canónica del layout v1.

const Catalog := preload("dungeon_catalog.gd")
const Generator := preload("dungeon_generator.gd")
const LAYOUT_KEYS := ["version", "activityId", "seed", "level", "difficultyIndex",
	"width", "height", "tiles", "rooms", "entrance", "exit", "spawns"]
const ROOM_KEYS := ["id", "x", "y", "width", "height"]
const POINT_KEYS := ["x", "y"]
const SPAWN_KEYS := ["id", "x", "y", "archetype", "level", "boss"]
const DIRECTIONS := [Vector2i.RIGHT, Vector2i.LEFT, Vector2i.UP, Vector2i.DOWN]


static func validate(layout: Dictionary) -> bool:
	if not _shape(layout, LAYOUT_KEYS):
		return false
	if not _string(layout.version, 32) or layout.version != Generator.VERSION:
		return false
	if not _string(layout.activityId, 32):
		return false
	var activity := Catalog.get_activity(layout.activityId)
	if activity.is_empty():
		return false
	if not _integer(layout.seed, 0, Generator.MAX_SEED) or not _integer(layout.level, activity.minLevel, 70):
		return false
	if not _integer(layout.difficultyIndex, 0, 3):
		return false
	if not _integer(layout.width, 3, Generator.MAX_DIMENSION) or not _integer(layout.height, 3, Generator.MAX_DIMENSION):
		return false
	var size := Vector2i(layout.width, layout.height)
	# Tamaños de arrays se comprueban antes de recorrer; no se duplican datos ajenos.
	if not _array_size(layout.tiles, size.y, size.y):
		return false
	var tiles: Array = layout.tiles
	var floor_count := 0
	for y in range(size.y):
		if not _array_size(tiles[y], size.x, size.x):
			return false
		for x in range(size.x):
			var tile: Variant = tiles[y][x]
			if not _integer(tile, 0, 1):
				return false
			if tile == 0:
				if x == 0 or y == 0 or x == size.x - 1 or y == size.y - 1:
					return false
				floor_count += 1

	if not _array_size(layout.rooms, 2, Generator.MAX_ROOMS) or layout.rooms.size() != activity.roomCount:
		return false
	var rooms: Array = layout.rooms
	var room_ids: Dictionary = {}
	var rects: Array[Rect2i] = []
	var room_floor_count := 0
	for room in rooms:
		if not _shape(room, ROOM_KEYS) or not _string(room.id, 64):
			return false
		if room_ids.has(room.id):
			return false
		room_ids[room.id] = true
		if not _coordinate(room, size):
			return false
		if not _integer(room.width, activity.minRoomSize, activity.maxRoomSize):
			return false
		if not _integer(room.height, activity.minRoomSize, activity.maxRoomSize):
			return false
		var rect := Rect2i(room.x, room.y, room.width, room.height)
		if rect.end.x >= size.x or rect.end.y >= size.y:
			return false
		for previous in rects:
			if rect.intersects(previous):
				return false
		for y in range(rect.position.y, rect.end.y):
			for x in range(rect.position.x, rect.end.x):
				if tiles[y][x] != 0:
					return false
		rects.append(rect)
		room_floor_count += rect.get_area()
	if floor_count <= room_floor_count:
		return false # Debe haber corredores fuera de las habitaciones.

	if not _shape(layout.entrance, POINT_KEYS) or not _shape(layout.exit, POINT_KEYS):
		return false
	if not _coordinate(layout.entrance, size) or not _coordinate(layout.exit, size):
		return false
	var entrance := Vector2i(layout.entrance.x, layout.entrance.y)
	var exit := Vector2i(layout.exit.x, layout.exit.y)
	if entrance == exit or not rects[0].has_point(entrance) or not rects[-1].has_point(exit):
		return false

	var expected: int = (rooms.size() - 2) * (2 + int(layout.difficultyIndex)) + 1
	if not _array_size(layout.spawns, 1, Generator.MAX_SPAWNS) or layout.spawns.size() != expected:
		return false
	var positions: Dictionary = {entrance: true, exit: true}
	var ids := room_ids.duplicate()
	var room_counts: Dictionary = {}
	var bosses := 0
	for spawn in layout.spawns:
		if not _shape(spawn, SPAWN_KEYS) or not _string(spawn.id, 64):
			return false
		if ids.has(spawn.id) or not _coordinate(spawn, size):
			return false
		if not _string(spawn.archetype, 32) or typeof(spawn.boss) != TYPE_BOOL:
			return false
		if not _integer(spawn.level, 1, 70):
			return false
		var cell := Vector2i(spawn.x, spawn.y)
		if positions.has(cell) or tiles[cell.y][cell.x] != 0:
			return false
		positions[cell] = true
		ids[spawn.id] = true
		var room_index := -1
		for i in range(rects.size()):
			if rects[i].grow(-1).has_point(cell):
				room_index = i
				break
		if spawn.boss:
			if room_index != rects.size() - 1 or spawn.archetype != activity.bossArchetype:
				return false
			if spawn.level != mini(70, int(layout.level) + 1):
				return false
			bosses += 1
		else:
			if room_index <= 0 or room_index >= rects.size() - 1:
				return false
			if not activity.enemyArchetypes.has(spawn.archetype) or spawn.level != layout.level:
				return false
			room_counts[room_index] = int(room_counts.get(room_index, 0)) + 1
	if bosses != 1:
		return false
	for i in range(1, rects.size() - 1):
		if room_counts.get(i, 0) != 2 + int(layout.difficultyIndex):
			return false

	# BFS de cuatro vecinos. Cola con índice frontal, nunca pop_front O(n).
	var visited := _reachable(tiles, size, entrance)
	if visited.size() != floor_count or not visited.has(exit):
		return false
	for cell in positions:
		if not visited.has(cell):
			return false

	# El esquema v1 representa exclusivamente resultados de generate().
	# Detecta también cambios semánticamente válidos (p. ej. otra seed o ID).
	# A esta altura todo árbol tiene profundidad, tipos y tamaño acotados.
	var regenerated := Generator.generate(layout.activityId, layout.seed,
		layout.level, layout.difficultyIndex)
	return not regenerated.is_empty() and layout == regenerated


static func _shape(value: Variant, keys: Array) -> bool:
	if typeof(value) != TYPE_DICTIONARY or value.size() != keys.size():
		return false
	for key in value:
		if typeof(key) != TYPE_STRING or not keys.has(key):
			return false
	return true


static func _integer(value: Variant, low: int, high: int) -> bool:
	return typeof(value) == TYPE_INT and value >= low and value <= high


static func _string(value: Variant, limit: int) -> bool:
	return typeof(value) == TYPE_STRING and value.length() > 0 and value.length() <= limit


static func _array_size(value: Variant, low: int, high: int) -> bool:
	return typeof(value) == TYPE_ARRAY and value.size() >= low and value.size() <= high


static func _coordinate(value: Dictionary, size: Vector2i) -> bool:
	return _integer(value.x, 1, size.x - 2) and _integer(value.y, 1, size.y - 2)


static func _reachable(tiles: Array, size: Vector2i, start: Vector2i) -> Dictionary:
	var queue: Array[Vector2i] = [start]
	var visited: Dictionary = {start: true}
	var head := 0
	while head < queue.size():
		var cell := queue[head]
		head += 1
		for direction in DIRECTIONS:
			var neighbor: Vector2i = cell + direction
			if neighbor.x < 0 or neighbor.y < 0 or neighbor.x >= size.x or neighbor.y >= size.y:
				continue
			if tiles[neighbor.y][neighbor.x] == 0 and not visited.has(neighbor):
				visited[neighbor] = true
				queue.append(neighbor)
	return visited
