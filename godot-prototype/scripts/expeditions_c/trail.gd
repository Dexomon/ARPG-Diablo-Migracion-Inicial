extends RefCounted
## Breadth-first trail over the real walkable floor. No world coordinates
## are added to the exploration map and no enemy navigation field is evicted.
const Directory = preload("res://scripts/expeditions_c/hub_directory.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")
const View = preload("res://scripts/world/region_v2_view.gd")
const Population = preload("res://scripts/integration/world_v2_population.gd")
const STEPS := [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
var directory := Directory.new()
var _view: View
var _gates := {}
var _home := ""
var _field := ""
var _cell := Vector2i(-1,-1)
var _route := {}
var _refresh := 0.0
var returning := false

func bind(view: View, enabled: Array = []) -> void:
	directory = Directory.new()
	_route.clear()
	_view = view
	_gates.clear()
	_home = ""
	_field = ""
	_refresh = 0.0
	returning = false
	var context := view.context()
	var hub := World.get_hub(context.zoneId)
	if not hub.is_empty():
		_field = hub.entryZone
		directory.configure(view, _field, enabled)
	else:
		var region := World.get_region(context.zoneId)
		if region.is_empty():
			return
		var path := World.route(context.zoneId, region.hubId, context.seed, region.actIndex)
		if path.size() > 1:
			_home = path[1]
	for gate in view.projection_snapshot().layout.gates:
		_gates[gate.toZone] = Vector2i(gate.x, gate.y)

func select_post(id: String) -> void:
	if directory.choose(id):
		_refresh = 0.0

func flip() -> void:
	if not directory.current.is_empty():
		directory.cycle()
		_refresh = 0.0
		return
	if not _gates.has(_home):
		return
	returning = not returning
	_refresh = 0.0

func guidance(origin: Vector3, population: Population, elapsed: float) -> String:
	if not is_instance_valid(_view) or not is_instance_valid(population):
		return ""
	var here := _view.cell_at(origin)
	_refresh -= elapsed
	if here != _cell or _refresh <= 0.0:
		_refresh = 0.65
		_cell = here
		var goal := _field if not _field.is_empty() else (_home if returning else "")
		var targets := {}
		if goal.is_empty():
			targets = population.trail_cells()
			if targets.is_empty():
				goal = _home
		var post: Dictionary = directory.destinations.get(directory.current,{})
		if not post.is_empty():
			targets[post.cell] = true
		elif _gates.has(goal):
			targets[_gates[goal]] = true
		_route = _search(here, targets)
		if not _route.is_empty() and not post.is_empty():
			_route.label = post.label
		elif not _route.is_empty():
			_route.label = "Rastro" if goal.is_empty() else ("Salida" if goal == _field else "Al refugio")
	if _route.is_empty():
		return "Sin rastro cercano"
	var diff: Vector3 = _view.tile_center(_route.next) - origin
	var distance := maxf(0.0, (_route.steps - 1) * _view.tile_size) + diff.length()
	if distance < 2.0 and _route.label == "Rastro":
		return "Contacto"
	var index := posmod(roundi(atan2(diff.z,diff.x) / (PI / 4.0)),8)
	return "%s   %s   ~%d m" % [["→","↘","↓","↙","←","↖","↑","↗"][index], _route.label, roundi(distance)]

func _search(here: Vector2i, goals: Dictionary) -> Dictionary:
	if goals.is_empty() or not _view.walkable(here):
		return {}
	var queue: Array[Vector2i] = [here]
	var parent := {}
	parent[here] = here
	var head := 0
	var inside: String = directory.reserved.get(here,"")
	while head < queue.size():
		var current := queue[head]
		head += 1
		if goals.has(current):
			var steps := 0 if current == here else 1
			while parent[current] != here:
				current = parent[current]
				steps += 1
			return {"steps":steps,"next":current}
		for step in STEPS:
			var neighbor: Vector2i = current + step
			if directory.reserved.has(neighbor) and directory.reserved[neighbor] != inside:
				continue
			if not parent.has(neighbor) and _view.walkable(neighbor):
				parent[neighbor] = current
				queue.append(neighbor)
	return {}
