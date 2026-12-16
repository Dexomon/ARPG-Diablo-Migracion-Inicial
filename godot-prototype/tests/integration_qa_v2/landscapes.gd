extends SceneTree
## Pending engine QA. Use an assembled project after importing source assets.
const Fixture = preload("res://scripts/world_v2/integration_fixtures/world_fixture.gd")
const Hubs = preload("res://scripts/world_v2/layout/hub_links/hub_layout.gd")
const View = preload("res://scripts/world/region_v2_view.gd")
const Directory = preload("res://scripts/expeditions_c/hub_directory.gd")
const Posts = preload("res://scripts/expeditions_c/hub_presentation.gd")
const Paths = preload("res://scripts/landscapes_c/paths.gd")
const Profiles = preload("res://scripts/landscapes_c/profiles.gd")
const Landscape = preload("res://scripts/landscapes_c/landscape.gd")
const Vistas = preload("res://scripts/landscapes_c/vistas.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")
var failures := 0
var checks := 0

func _initialize() -> void:
	call_deferred("_run")

func _check(success: bool, message: String) -> void:
	checks += 1
	if not success:
		push_error(message)
		failures += 1

func _roads(projection: Dictionary, plan: Dictionary, services: Dictionary, pads: Dictionary) -> bool:
	var layout: Dictionary = projection.layout
	var start := Paths.cell(layout.entrance)
	var queue: Array[Vector2i] = [start]
	var visited := {start:true}
	var at := 0
	while at < queue.size():
		var p := queue[at]
		at += 1
		if not Paths.open(layout,p) or pads.has(p) or not plan.has(p):
			return false
		for i in 4:
			if (int(plan[p]) & (1 << i)) == 0:
				continue
			var next: Vector2i = p+Paths.STEPS[i]
			if (int(plan.get(next,0)) & (1 << ((i+2)%4))) == 0:
				return false
			if not visited.has(next):
				visited[next] = true
				queue.append(next)
	for point in layout.gates+[projection.waypoint]:
		if not visited.has(Paths.cell(point)):
			return false
	for post in services.values():
		if not visited.has(post.cell):
			return false
	return visited.size() == plan.size()

func _shelves(zone: String, layout: Dictionary, report: Dictionary) -> void:
	var chosen: Dictionary = report.shelves
	if not Vistas.MODELS.has(zone):
		_check(chosen.is_empty(),zone+" no extra structures")
		return
	var key: String = Vistas.MODELS[zone]
	_check(chosen.size()>0 and chosen.size()<=Vistas.LIMIT,zone+" regional landmark")
	_check(report.meshes.get(key,0)==chosen.size(),zone+" landmark instances")
	if Vistas.MOTION.has(key):
		_check(report.meshes.get(key+"_moving",0)==chosen.size(),zone+" moving parts")
	for p in chosen:
		_check(not Paths.open(layout,p) and Paths.open(layout,p+chosen[p]),zone+" solid shelf")
		for q in chosen:
			if p!=q:
				_check(p.distance_squared_to(q)>=Vistas.MIN_GAP*Vistas.MIN_GAP,zone+" spacing")
	var occupied := chosen.duplicate()
	var alternate := Vistas.plan(layout,report.roads,occupied)
	_check(alternate==Vistas.plan(layout,report.roads,occupied),zone+" deterministic shelves")
	for p in occupied:
		_check(not alternate.has(p),zone+" reservations")

func _visit(zone: String, raw: Dictionary) -> void:
	var view := View.new()
	var configured := view.configure_v2(raw)
	_check(configured,zone+" configure")
	if not configured:
		view.free()
		return
	var before := view.projection_snapshot()
	root.add_child(view)
	var art := view.get_node_or_null("RegionalLandscape") as Landscape
	var directory := Directory.new()
	if before.get("safeHub",false):
		directory.configure(view,World.get_hub(zone).entryZone,Directory.LABELS.keys())
		_check(directory.posts.size() == Directory.LABELS.size(),zone+" services")
		Posts.new().install(view,directory)
		var frames := view.find_children("RegionalFrame","MeshInstance3D",true,false)
		_check(frames.size() == (0 if zone=="hub/act-0" else directory.posts.size()),zone+" posts")
	if zone == "hub/act-0":
		_check(art == null,"Original hub untouched")
	else:
		_check(art != null,zone+" landscape")
	if art != null:
		var report := art.inspection()
		_shelves(zone,before.layout,report)
		var expected: Array = Profiles.DISTRICTS[zone]
		_check(report.meshes.has(expected[1]) and report.meshes.has(expected[2]),zone+" landmarks")
		_check(art.ground != null and art.walls != null and art.has_node("Air"),zone+" materials")
		_check(art.find_children("*","CollisionObject3D",true,false).is_empty(),zone+" collisions")
		_check(_roads(before,report.roads,directory.destinations,directory.reserved),zone+" connected roads")
		_check(report.roads == Paths.expedition(before,directory.destinations,directory.reserved),zone+" deterministic")
		_check(view.projection_snapshot() == before,zone+" unchanged world")
	view.free()

func _run() -> void:
	for region in World.list_regions():
		_visit(region.id,Fixture.layout(region.id,42,region.actIndex*14+1,0))
		await process_frame
	for hub in World.list_hubs():
		_visit(hub.id,Hubs.generate_hub(hub.id,42))
		await process_frame
	print("LANDSCAPES ",checks-failures,"/",checks)
	quit(1 if failures else 0)
