extends RefCounted
## Presentation only. Paths describe known gates, never authorize a trip.
const World = preload("res://scripts/world_core/world_catalog.gd")
const Places = preload("res://scripts/integration_c/encargo_settlements.gd")
const Regions = preload("res://scripts/region_core/region_catalog.gd")

static func stone(row: Dictionary, current: String) -> String:
	if row.is_empty(): return "Sin datos"
	if row.waypoint.zoneId==current: return "Estás aquí"
	if row.allowed: return "Disponible"
	if not row.discovered: return "Sin descubrir"
	if not row.waypoint.destinationSupported: return "Visitada"
	return "Activada" if row.unlocked else "Sin activar"

static func stop(row: Dictionary) -> String:
	if row.here: return "Estás aquí"
	if row.allowed: return "Disponible"
	return "Activada" if row.unlocked else "Sin descubrir"

static func describe(row: Dictionary) -> String:
	var title: String = row.name
	if row.kind=="village":
		var place: Dictionary = Places.PLACES.get(row.anchor,{})
		if row.unlocked and not place.is_empty():
			title += " · "+str(place.square)
		title += " · "+World.display_name(row.anchor)
	return "%s · Nv. %d · %s"%[title,row.level,row.reason]

# Never depend on array order to decide which doors exist in Admin's regional graph.
static func regional_links(rows: Array) -> Array[Vector2i]:
	var result: Array[Vector2i] = []
	for a in rows.size():
		for b in range(a+1,rows.size()):
			if not World.get_gate(rows[a].id,rows[b].id).is_empty():
				result.append(Vector2i(a,b))
	return result

static func _known(rows: Dictionary, zone: String) -> bool:
	var row: Dictionary = rows.get("waypoint/"+zone,{})
	return row.get("discovered",false) or row.get("unlocked",false)

static func route(rows: Dictionary, origin: String, destination: String) -> Array[String]:
	var result: Array[String] = []
	if not _known(rows,origin) or not _known(rows,destination): return result
	var previous := {}
	previous[origin] = ""
	var queue: Array[String] = [origin]
	var cursor := 0
	while cursor<queue.size() and not previous.has(destination):
		var zone := queue[cursor]
		cursor += 1
		for neighbor in World.list_neighbors(zone):
			if previous.has(neighbor) or not _known(rows,neighbor): continue
			previous[neighbor] = zone
			queue.append(neighbor)
	if not previous.has(destination): return result
	var step := destination
	while not step.is_empty():
		result.push_front(step)
		step = previous[step]
	return result

static func describe_route(path: Array[String], row: Dictionary) -> String:
	if row.is_empty(): return ""
	var zone: String = row.waypoint.zoneId
	var region := Regions.get_region(zone)
	var title := World.display_name(zone)
	if not region.is_empty():
		title += " · Nv. %d–%d"%[region.minLevel,region.maxLevel]
	title += " · "+("Disponible para viajar." if row.allowed else str(row.reason))
	if path.size()>1:
		var labels := PackedStringArray()
		for i in range(1,path.size()): labels.append(World.display_name(path[i],true))
		title += "\nRuta conocida · "+" → ".join(labels)
	return title
