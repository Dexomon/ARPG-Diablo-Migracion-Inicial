extends RefCounted
const Catalog = preload("res://scripts/interior_core/interior_catalog.gd")
const Generator = preload("res://scripts/interior_core/interior_generator.gd")
const Services = preload("res://scripts/interior_core/service_catalog.gd")
const LIMIT := 64

static func _pos(entry: Dictionary, width: int, height: int) -> Vector2i:
	if typeof(entry.get("x")) != TYPE_INT or typeof(entry.get("y")) != TYPE_INT: return Vector2i(-1, -1)
	if entry.x < 0 or entry.y < 0 or entry.x >= width or entry.y >= height: return Vector2i(-1, -1)
	return Vector2i(entry.x, entry.y)

static func validate(layout: Dictionary) -> bool:
	if layout.size() != 10 or typeof(layout.get("version")) != TYPE_STRING or layout.version != Generator.VERSION or typeof(layout.get("id")) != TYPE_STRING or typeof(layout.get("seed")) != TYPE_INT or layout.seed < 0 or layout.seed > Generator.MAX_SEED: return false
	if typeof(layout.get("width")) != TYPE_INT or typeof(layout.get("height")) != TYPE_INT: return false
	var w: int = layout.width
	var h: int = layout.height
	if w < 8 or h < 8 or w > LIMIT or h > LIMIT: return false
	var interior := Catalog.get_interior(layout.id)
	if interior.is_empty() or not layout.get("tiles") is Array or layout.tiles.size() != h or not layout.get("entrance") is Dictionary or not layout.get("exit") is Dictionary: return false
	if layout.entrance.size() != 2 or layout.exit.size() != 2: return false
	var start := _pos(layout.entrance, w, h)
	var door := _pos(layout.exit, w, h)
	if door.y != h - 1 or door.x <= 0 or door.x >= w - 1 or start != door + Vector2i.UP: return false
	var floor_count := 0
	for y in range(h):
		var row: Variant = layout.tiles[y]
		if not row is Array or row.size() != w: return false
		for x in range(w):
			if typeof(row[x]) != TYPE_INT or row[x] not in [0, 1]: return false
			var p := Vector2i(x, y)
			if x == 0 or y == 0 or x == w - 1 or y == h - 1:
				if row[x] != (0 if p == door else 1): return false
			if row[x] == 0: floor_count += 1
	if layout.tiles[start.y][start.x] != 0: return false
	if not layout.get("services") is Array or layout.services.size() != interior.services.size() or not layout.get("props") is Array or layout.props.size() != interior.props.size(): return false
	var used := {start: true, door: true}
	var ids := {}
	for i in range(layout.services.size()):
		var marker: Variant = layout.services[i]
		var expected: Dictionary = interior.services[i]
		if not marker is Dictionary or marker.size() != 5 or typeof(marker.get("id")) != TYPE_STRING or typeof(marker.get("kind")) != TYPE_STRING or typeof(marker.get("serviceId")) != TYPE_STRING: return false
		if marker.id != expected.id or marker.kind != expected.kind or marker.serviceId != expected.serviceId or ids.has(marker.id): return false
		if Services.get_service(marker.serviceId).get("npcId") != marker.id: return false
		var p := _pos(marker, w, h)
		if p.x < 0 or used.has(p) or layout.tiles[p.y][p.x] != 0: return false
		used[p] = true
		ids[marker.id] = true
	for i in range(layout.props.size()):
		var prop: Variant = layout.props[i]
		if not prop is Dictionary or prop.size() != 4 or typeof(prop.get("id")) != TYPE_STRING or typeof(prop.get("kind")) != TYPE_STRING: return false
		if prop.id != "prop-" + str(i) or prop.kind != interior.props[i] or ids.has(prop.id): return false
		var p := _pos(prop, w, h)
		if p.x < 0 or used.has(p) or layout.tiles[p.y][p.x] != 0: return false
		used[p] = true
		ids[prop.id] = true
	var seen := {start: true}
	var queue: Array[Vector2i] = [start]
	var head := 0
	while head < queue.size():
		var p := queue[head]
		head += 1
		for delta in [Vector2i.UP, Vector2i.DOWN, Vector2i.LEFT, Vector2i.RIGHT]:
			var next: Vector2i = p + delta
			if next.x >= 0 and next.y >= 0 and next.x < w and next.y < h and not seen.has(next) and layout.tiles[next.y][next.x] == 0:
				queue.append(next)
				seen[next] = true
	return seen.has(door) and seen.size() == floor_count
