extends RefCounted
## Valida forma acotada antes de BFS o comparación profunda.
const Catalog = preload("res://scripts/region_core/region_catalog.gd")
const World = preload("res://scripts/world_core/world_catalog.gd")
const Generator = preload("res://scripts/region_core/region_generator.gd")
const Director = preload("res://scripts/region_core/encounter_director.gd")
const KEYS := ["version", "zoneId", "seed", "level", "difficultyIndex", "width", "height",
	"tiles", "entrance", "gates", "spawns", "props", "paletteId"]


static func _keys(value: Variant, keys: Array) -> bool:
	if typeof(value) != TYPE_DICTIONARY or value.size() != keys.size():
		return false
	for key in value:
		if typeof(key) != TYPE_STRING or not keys.has(key):
			return false
	return true


static func _number(value: Variant, low: int, high: int) -> bool:
	return typeof(value) == TYPE_INT and value >= low and value <= high


static func _text(value: Variant, max_length: int) -> bool:
	return typeof(value) == TYPE_STRING and not value.is_empty() and value.length() <= max_length


static func _cell(data: Dictionary, tiles: Array, w: int, h: int) -> int:
	if not _number(data.get("x"), 1, w - 2) or not _number(data.get("y"), 1, h - 2):
		return -1
	if tiles[data.y][data.x] != 0:
		return -1
	return data.y * w + data.x


static func _take(cell: int, occupied: Dictionary) -> bool:
	if cell < 0 or occupied.has(cell):
		return false
	occupied[cell] = true
	return true


static func _connected(tiles: Array, w: int, h: int, entrance: int, floor_count: int) -> bool:
	var seen := PackedByteArray()
	seen.resize(w * h)
	var queue: Array[int] = []
	queue.append(entrance)
	seen[entrance] = 1
	var head := 0
	while head < queue.size():
		var cell := queue[head]
		head += 1
		# La frontera sólida ya fue validada: todos los vecinos están en rango.
		for next in [cell - w, cell - 1, cell + 1, cell + w]:
			if seen[next] == 0 and tiles[next / w][next % w] == 0:
				seen[next] = 1
				queue.append(next)
	return queue.size() == floor_count


static func validate(layout: Dictionary) -> bool:
	if not _keys(layout, KEYS):
		return false
	if not _text(layout.version, 32) or layout.version != Generator.VERSION or not _text(layout.zoneId, 2):
		return false
	if not _number(layout.seed, 0, 4294967295) or not _number(layout.level, 1, 70) or not _number(layout.difficultyIndex, 0, 3):
		return false
	var region := Catalog.get_region(layout.zoneId)
	if not Catalog._eligible(region, layout.seed, layout.level, layout.difficultyIndex):
		return false
	if not _text(layout.paletteId, 16) or layout.paletteId != region.paletteId:
		return false
	if not _number(layout.width, 24, 64) or not _number(layout.height, 24, 64):
		return false
	var w: int = layout.width
	var h: int = layout.height
	if w * h > 4096:
		return false
	if typeof(layout.tiles) != TYPE_ARRAY or layout.tiles.size() != h:
		return false
	if typeof(layout.gates) != TYPE_ARRAY or layout.gates.size() > 7:
		return false
	if typeof(layout.spawns) != TYPE_ARRAY or layout.spawns.is_empty() or layout.spawns.size() > Director.MAX_SPAWNS:
		return false
	if typeof(layout.props) != TYPE_ARRAY or layout.props.size() > 96:
		return false
	var neighbors := World.list_neighbors(layout.zoneId)
	if layout.gates.size() != neighbors.size():
		return false
	var tiles: Array = layout.tiles
	var floor_count := 0
	for y in range(h):
		var row = tiles[y]
		if typeof(row) != TYPE_ARRAY or row.size() != w:
			return false
		for x in range(w):
			var tile = row[x]
			if not _number(tile, 0, 1):
				return false
			if x == 0 or y == 0 or x == w - 1 or y == h - 1:
				if tile != 1:
					return false
			if tile == 0:
				floor_count += 1
	if not _keys(layout.entrance, ["x", "y"]):
		return false
	var entrance := _cell(layout.entrance, tiles, w, h)
	var occupied := {}
	if not _take(entrance, occupied):
		return false
	var reserved: Array[Vector2i] = [Vector2i(layout.entrance.x, layout.entrance.y)]
	var ids := {}
	for i in range(neighbors.size()):
		var gate = layout.gates[i]
		if not _keys(gate, ["gateId", "toZone", "x", "y"]):
			return false
		if not _text(gate.gateId, 32) or not _text(gate.toZone, 4) or gate.toZone != neighbors[i]:
			return false
		if gate.gateId != World.get_gate(layout.zoneId, neighbors[i]).id or ids.has(gate.gateId):
			return false
		if not _take(_cell(gate, tiles, w, h), occupied):
			return false
		ids[gate.gateId] = true
		reserved.append(Vector2i(gate.x, gate.y))
	var bosses := 0
	for i in range(layout.spawns.size()):
		var spawn = layout.spawns[i]
		if not _keys(spawn, ["id", "x", "y", "archetype", "level"]):
			return false
		if not _text(spawn.id, 32) or spawn.id != "spawn/%s/%02d" % [layout.zoneId, i] or ids.has(spawn.id):
			return false
		if not _text(spawn.archetype, 24) or not region.enemyArchetypes.has(spawn.archetype) or not _number(spawn.level, layout.level, layout.level):
			return false
		if not _take(_cell(spawn, tiles, w, h), occupied):
			return false
		if Director._clearance(Vector2i(spawn.x, spawn.y), reserved) < Director.EXCLUSION_RADIUS:
			return false
		if spawn.archetype == "jefe":
			bosses += 1
		ids[spawn.id] = true
	if bosses != int(region.kind == "lair"):
		return false
	var kinds := Catalog._prop_kinds(region)
	for i in range(layout.props.size()):
		var prop = layout.props[i]
		if not _keys(prop, ["id", "kind", "x", "y"]):
			return false
		if not _text(prop.id, 32) or prop.id != "prop/%s/%02d" % [layout.zoneId, i] or ids.has(prop.id):
			return false
		if not _text(prop.kind, 32) or not kinds.has(prop.kind) or not _take(_cell(prop, tiles, w, h), occupied):
			return false
		ids[prop.id] = true
	if not _connected(tiles, w, h, entrance, floor_count):
		return false
	# Estructura superficial, tipos y tamaño acotados: comparar sólo ahora.
	# Rechaza también coordenadas/semillas alteradas pero estructuralmente válidas.
	return layout == Generator.generate(layout.zoneId, layout.seed, layout.level, layout.difficultyIndex)
