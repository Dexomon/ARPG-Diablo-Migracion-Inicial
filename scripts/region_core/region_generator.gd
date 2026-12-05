extends RefCounted
## Layout canónico v1. Sólo datos; el consumidor decide escala y escena.
const Catalog = preload("res://scripts/region_core/region_catalog.gd")
const World = preload("res://scripts/world_core/world_catalog.gd")
const Director = preload("res://scripts/region_core/encounter_director.gd")
const VERSION := "edran-region-1"
const DIMENSIONS := {"open": 17, "cavern": 13, "rooms": 10, "ruins": 14}
# Aristas entre los centros de los nueve sectores (orden fila/columna).
const NETWORKS := [
	[[0,1],[1,2],[2,5],[5,4],[4,3],[3,6],[6,7],[7,8]],
	[[0,1],[1,2],[3,4],[4,5],[6,7],[7,8],[1,4],[4,7]],
	[[0,3],[3,6],[1,4],[4,7],[2,5],[5,8],[3,4],[4,5]],
	[[0,1],[1,2],[3,4],[4,5],[6,7],[7,8],[0,3],[3,6],[1,4],[4,7],[2,5],[5,8]],
	[[0,1],[1,2],[2,5],[5,8],[8,7],[7,6],[6,3],[3,0],[1,4]]
]
const OPTIONAL := [
	[[0,3],[1,4],[4,7],[5,8]], [[0,3],[2,5],[3,6],[5,8]],
	[[0,1],[1,2],[6,7],[7,8]], [], [[3,4],[4,5],[4,7]]
]


static func _seed(zone_id: String, seed: int) -> int:
	# El ID se mezcla por códigos ASCII, independiente de String.hash().
	return (seed ^ ((zone_id.unicode_at(0) * 131 + zone_id.unicode_at(1)) * 2654435761)) & 4294967295


static func _point(p: Vector2i) -> Dictionary:
	return {"x": p.x, "y": p.y}


static func _vec(p: Dictionary) -> Vector2i:
	return Vector2i(p.x, p.y)


static func _brush(tiles: Array, p: Vector2i, radius: int) -> void:
	var h := tiles.size()
	var w: int = tiles[0].size()
	for y in range(maxi(1, p.y - radius), mini(h - 1, p.y + radius + 1)):
		for x in range(maxi(1, p.x - radius), mini(w - 1, p.x + radius + 1)):
			tiles[y][x] = 0


static func _corridor(tiles: Array, a: Vector2i, b: Vector2i, radius: int, x_first: bool) -> void:
	var p := a
	_brush(tiles, p, radius)
	while p != b:
		if p.x != b.x and (x_first or p.y == b.y):
			p.x += signi(b.x - p.x)
		else:
			p.y += signi(b.y - p.y)
		_brush(tiles, p, radius)


static func _chamber(tiles: Array, p: Vector2i, rx: int, ry: int, region: Dictionary) -> void:
	# Cada fila incluye el eje central; cualquier forma tallada es conexa.
	for dy in range(-ry, ry + 1):
		var half := rx
		match region.layoutKind:
			"cavern":
				# Silueta escalonada, no un círculo flotante desconectado.
				half = maxi(2, rx - (absi(dy) * rx) / (ry + 2))
			"ruins":
				if absi(dy) > ry / 2:
					half = maxi(2, rx / 2)
			"open":
				if absi(dy) == ry and region.actIndex in [0, 4]:
					half = maxi(2, rx - 2)
		for dx in range(-half, half + 1):
			tiles[p.y + dy][p.x + dx] = 0


static func _gate_slot(region: Dictionary, target: String, i: int, centers: Array[Vector2i], w: int, h: int) -> Array[Vector2i]:
	# Referencias de orientación del prototipo: Refugio al sur, guarida al norte,
	# actos anterior/siguiente al oeste/este, destinos secundarios separados.
	if region.kind == "field":
		if target == "town":
			return [Vector2i(centers[7].x, h - 2), centers[7]]
		match target.substr(0, 1):
			"f":
				if int(target.substr(1)) < region.actIndex:
					return [Vector2i(1, centers[3].y), centers[3]]
				return [Vector2i(w - 2, centers[5].y), centers[5]]
			"c": return [Vector2i(centers[0].x, 1), centers[0]]
			"l": return [Vector2i(centers[1].x, 1), centers[1]]
			"r": return [Vector2i(centers[2].x, 1), centers[2]]
			"h": return [Vector2i(centers[6].x, h - 2), centers[6]]
	if i == 0:
		return [Vector2i(centers[7].x, h - 2), centers[7]]
	return [Vector2i(centers[1].x, 1), centers[1]]


static func _props(region: Dictionary, seed: int, tiles: Array, floors: Array, reserved: Array, spawns: Array) -> Array[Dictionary]:
	var rng := Director.LocalRng.new(seed)
	var ordered := floors.duplicate()
	rng.shuffle(ordered)
	var kinds := Catalog._prop_kinds(region)
	var used := {}
	var clear: Array[Vector2i] = []
	for point in reserved:
		var p := _vec(point)
		used[p] = true
		clear.append(p)
	for spawn in spawns:
		used[_vec(spawn)] = true
	var target := clampi(floors.size() / 28 + region.actIndex * 2, 8, 96)
	var result: Array[Dictionary] = []
	for point in ordered:
		if result.size() >= target:
			break
		var p := _vec(point)
		if used.has(p) or Director._clearance(p, clear) < 3:
			continue
		# Decoración en suelo ancho, no en pasos de una celda. Siempre sin
		# colisión según v1; si A decide colliders debe revalidar su escena.
		var degree := 0
		for delta in Director.OFFSETS:
			if tiles[p.y + delta.y][p.x + delta.x] == 0:
				degree += 1
		if degree < 3:
			continue
		used[p] = true
		result.append({"id": "prop/%s/%02d" % [region.zoneId, result.size()],
			"kind": kinds[rng.pick(kinds.size())], "x": p.x, "y": p.y})
	return result


static func generate(zone_id: String, seed: int, level: int, difficulty_index: int) -> Dictionary:
	var region := Catalog.get_region(zone_id)
	if not Catalog._eligible(region, seed, level, difficulty_index):
		return {}
	var mixed := _seed(zone_id, seed)
	var rng := Director.LocalRng.new(mixed)
	var base_size: int = DIMENSIONS[region.layoutKind]
	# Ash: sectores anchos; frost: altos. Los otros usan variación simétrica.
	var cell_w := base_size + rng.pick(3) + int(region.actIndex == 1)
	var cell_h := base_size + rng.pick(3) + int(region.actIndex == 2)
	var width := 3 * cell_w + 2
	var height := 3 * cell_h + 2
	var tiles: Array = []
	for y in range(height):
		var row: Array = []
		row.resize(width)
		row.fill(1)
		tiles.append(row)
	var centers: Array[Vector2i] = []
	for sy in range(3):
		for sx in range(3):
			var center := Vector2i(1 + sx * cell_w + cell_w / 2, 1 + sy * cell_h + cell_h / 2)
			centers.append(center)
			var pad := 1 if region.layoutKind == "open" else 2
			var rx := maxi(2, (cell_w - 1) / 2 - pad - rng.pick(2))
			var ry := maxi(2, (cell_h - 1) / 2 - pad - rng.pick(2))
			_chamber(tiles, center, rx, ry, region)
	var radius := 1 if region.layoutKind == "open" or region.actIndex == 3 else 0
	for edge in NETWORKS[region.actIndex]:
		_corridor(tiles, centers[edge[0]], centers[edge[1]], radius, true)
	var options: Array = OPTIONAL[region.actIndex]
	if not options.is_empty():
		var edge: Array = options[rng.pick(options.size())]
		_corridor(tiles, centers[edge[0]], centers[edge[1]], radius, true)
	var entrance := _point(centers[4])
	var gates: Array[Dictionary] = []
	var reserved: Array[Dictionary] = [entrance.duplicate()]
	var neighbors := World.list_neighbors(zone_id)
	for i in range(neighbors.size()):
		var target := neighbors[i]
		var gate := World.get_gate(zone_id, target)
		var slot := _gate_slot(region, target, i, centers, width, height)
		_corridor(tiles, slot[0], slot[1], radius, true)
		gates.append({"gateId": gate.id, "toZone": target, "x": slot[0].x, "y": slot[0].y})
		reserved.append(_point(slot[0]))
	var floors: Array[Dictionary] = []
	for y in range(1, height - 1):
		for x in range(1, width - 1):
			if tiles[y][x] == 0:
				floors.append({"x": x, "y": y})
	var context := {"zoneId": zone_id, "level": level, "difficultyIndex": difficulty_index}
	var spawns := Director.generate(context, mixed ^ 0x6D2B79F5, floors, reserved)
	var props := _props(region, mixed ^ 0xA5A5A5A5, tiles, floors, reserved, spawns)
	return {"version": VERSION, "zoneId": zone_id, "seed": seed, "level": level,
		"difficultyIndex": difficulty_index, "width": width, "height": height,
		"tiles": tiles, "entrance": entrance, "gates": gates, "spawns": spawns,
		"props": props, "paletteId": region.paletteId}
