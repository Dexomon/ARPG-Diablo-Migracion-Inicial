extends RefCounted
## Breadth-first trail over the real walkable floor. No world coordinates
## are added to the exploration map and no enemy navigation field is evicted.
const Tracker = preload("res://scripts/expeditions_c/contract_tracker.gd")
const Directory = preload("res://scripts/expeditions_c/hub_directory.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")
const View = preload("res://scripts/world/region_v2_view.gd")
const Population = preload("res://scripts/integration/world_v2_population.gd")
const STEPS := [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]
var directory := Directory.new()
var tracker := Tracker.new()
var _request: Callable
var _warning := ""
var _manual_post := false
var _view: View
var _gates := {}
var _home := ""
var _field := ""
var _cell := Vector2i(-1,-1)
var _route := {}
var _refresh := 0.0
var returning := false

func bind(view: View, enabled: Array = [], request: Callable = Callable()) -> void:
	_request = request
	_warning = ""
	directory = Directory.new()
	_route.clear()
	_view = view
	_gates.clear()
	_home = ""
	_field = ""
	_refresh = 0.0
	_manual_post = false
	var context := view.context()
	var hub := World.get_hub(context.zoneId)
	if not hub.is_empty():
		_field = hub.entryZone
		directory.configure(view, _field, enabled)
		aim_contract()
	else:
		var region := World.get_region(context.zoneId)
		if region.is_empty():
			return
		var path := World.route(context.zoneId, region.hubId, context.seed, region.actIndex)
		if path.size() > 1:
			_home = path[1]
	for gate in view.projection_snapshot().layout.gates:
		_gates[gate.toZone] = Vector2i(gate.x, gate.y)

func aim_contract() -> void:
	_manual_post = false
	_refresh = 0.0
	returning = false
	var active := tracker.current()
	if active.is_empty():
		return
	directory.choose("tablon-quests" if active.ready else "exit")

func select_post(id: String) -> void:
	if directory.choose(id):
		_manual_post = true
		_refresh = 0.0

func flip() -> void:
	if not directory.current.is_empty():
		directory.cycle()
		_manual_post = true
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
		_warning = ""
		var tracking := not tracker.selected.is_empty() and not returning and _request.is_valid()
		if tracking and not _manual_post and directory.current in ["","exit"]:
			_route = _contract_route(here,population)
		else:
			_route = _default_route(here,population)
	if not _warning.is_empty():
		return _warning
	if _route.is_empty():
		return "Sin rastro cercano"
	var diff: Vector3 = _view.tile_center(_route.next) - origin
	var distance := maxf(0.0, (_route.steps - 1) * _view.tile_size) + diff.length()
	if distance < 2.0 and _route.label == "Rastro":
		return "Contacto"
	var index := posmod(roundi(atan2(diff.z,diff.x) / (PI / 4.0)),8)
	return "%s   %s   ~%d m" % [["→","↘","↓","↙","←","↖","↑","↗"][index], _route.label, roundi(distance)]

func _default_route(here: Vector2i, population: Population) -> Dictionary:
	var post: Dictionary = directory.destinations.get(directory.current,{})
	if not post.is_empty():
		return _towards(here,post.cell,post.label)
	if not returning:
		var local := _search(here,population.trail_cells())
		if not local.is_empty():
			local.label = "Rastro"
			return local
	if _gates.has(_home):
		return _towards(here,_gates[_home],"Al refugio")
	return {}

func _contract_route(here: Vector2i, population: Population) -> Dictionary:
	var row := tracker.current()
	var zone: String = _view.context().zoneId
	if not row.ready and not World.get_region(zone).is_empty() and row.type != "activity":
		var local := population.trail_cells(row.target)
		if not local.is_empty():
			var match_route := _search(here,local)
			if not match_route.is_empty():
				match_route.label = row.label
			return match_route
		tracker.note_empty(zone,row.target)
	var data: Dictionary = _request.call(row)
	var leg := tracker.next_leg(zone,data.access)
	if not leg.is_empty() and leg.destination == zone:
		if row.ready:
			# At a hub H and the selector still allow a manual departure.
			return _default_route(here,population)
		if row.type == "activity":
			if data.entrance.is_empty():
				tracker.note_empty(zone,row.target)
				leg = tracker.next_leg(zone,data.access)
			elif not data.seen:
				_warning = "Explorá las ruinas · Tab"
				return {}
			else:
				return _towards(here,Vector2i(data.entrance.x,data.entrance.y),"Umbral")
	if not leg.is_empty() and _gates.has(leg.gate):
		return _towards(here,_gates[leg.gate],leg.label)
	_warning = "Sin ruta regional · Esc para cambiar"
	return {}

func _towards(here: Vector2i, cell: Vector2i, caption: String) -> Dictionary:
	var goals := {}
	goals[cell] = true
	var path := _search(here,goals)
	if not path.is_empty():
		path.label = caption
	return path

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
