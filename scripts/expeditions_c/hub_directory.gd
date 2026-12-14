extends RefCounted
## Visit-local index. Positions are not permission to execute a service.
const Placement = preload("res://scripts/world_v2/hub_service_placements/hub_services.gd")
const Layout = preload("res://scripts/world_v2/layout/hub_links/hub_layout.gd")
const Reservations = preload("res://scripts/world_v2/reservation_index/reservation_index.gd")
const Routes = preload("res://scripts/world_v2/secret_candidates/secret_routes.gd")
const View = preload("res://scripts/world/region_v2_view.gd")
const LABELS := {
	"herrero-equipment":"Herrero", "joyero-gems":"Joyero", "mercader-shop":"Mercader",
	"tablon-quests":"Contratos", "mapa-routes":"Cartografía", "cube":"Cubo", "stash":"Alijo"
}
const STATIONS := {"cube":Vector2i(-4, 5), "stash":Vector2i(4, 5)}
const CONTACT_DISTANCE := 2.6
var destinations := {}
var posts := {}
var reserved := {}
var current := ""

func configure(view: View, field: String, enabled: Array) -> void:
	var projection := view.projection_snapshot()
	if not projection.get("safeHub", false):
		return
	var layout: Dictionary = projection.layout
	for gate in layout.gates:
		if gate.toZone == field:
			_add("exit", "Salida al campo", Vector2i(gate.x,gate.y))
	var stone: Dictionary = projection.waypoint
	_add("stone", "Piedra de tránsito", Vector2i(stone.x,stone.y))
	var plan := _plan(layout.zoneId, layout.seed, enabled)
	for row in plan.get("mounts", []):
		var id: String = row.serviceId
		var cell := Vector2i(row.interactionCell.x, row.interactionCell.y)
		_add(id, LABELS[id], cell)
		posts[id] = row
	reserved = plan.get("reserved", {})

static func _plan(zone: String, seed: int, enabled: Array) -> Dictionary:
	var layout := Layout.generate_hub(zone, seed)
	if layout.is_empty():
		return {}
	var approved := []
	var extra := []
	var stations := []
	var entry := Vector2i(layout.entrance.x,layout.entrance.y)
	var index := Reservations.build(layout)
	if index.is_empty():
		return {}
	for id in enabled:
		if not LABELS.has(id):
			return {}
		if not STATIONS.has(id):
			approved.append(id)
			continue
		# Local fixtures, never disguised as a campaign NPC.
		var base: Vector2i = entry + STATIONS[id]
		var rect := Rect2i(base,Vector2i.ONE)
		if not Reservations.reserve_candidate(index,"station/"+id,rect,"service"):
			return {}
		extra.append({"id":"station/"+id, "rect":rect, "kind":"service"})
		stations.append({"serviceId":id, "footprint":rect, "artId":"", "npcId":"",
			"interactionCell":{"x":base.x, "y":base.y-1}})
	var plan := Placement.project(zone,seed,approved,extra)
	if plan.is_empty():
		return {}
	plan.mounts.append_array(stations)
	var blocked := {}
	for row in plan.mounts:
		var rect: Rect2i = row.footprint
		for x in range(rect.position.x,rect.end.x):
			for y in range(rect.position.y,rect.end.y):
				blocked[Vector2i(x,y)] = row.serviceId
	for row in stations:
		var p: Dictionary = row.interactionCell
		if Routes._path(layout,entry,Vector2i(p.x,p.y),blocked).is_empty():
			return {}
	return {"mounts":plan.mounts,"reserved":blocked}

func _add(id: String, caption: String, cell: Vector2i) -> void:
	destinations[id] = {"label":caption, "cell":cell}
	if current.is_empty():
		current = id

func choose(id: String) -> bool:
	if not destinations.has(id):
		return false
	current = id
	return true

func cycle() -> void:
	var ids := destinations.keys()
	if not ids.is_empty():
		current = ids[(ids.find(current)+1) % ids.size()]

func contact(view: View, origin: Vector3) -> String:
	if not origin.is_finite() or posts.is_empty() or not view.gate_near(origin).is_empty():
		return ""
	for id in posts:
		var offset := origin - view.tile_center(destinations[id].cell)
		if absf(offset.y) <= 2.0 and Vector2(offset.x,offset.z).length() <= CONTACT_DISTANCE:
			return id
	return ""
