extends SceneTree
const Bridge = preload("res://scripts/integration/region_scene_bridge.gd")
var checks := 0
var failures := 0
var visited := {}
var scene
func verify(ok: bool, caption: String) -> void:
	checks += 1
	if ok: print("PASS: "+caption)
	else:
		failures += 1
		push_error("FAIL: "+caption)
func _initialize() -> void: call_deferred("_run")
func _run() -> void:
	scene = load("res://scenes/refuge_start.tscn").instantiate()
	scene.checkpoints_enabled = false
	root.add_child(scene)
	current_scene = scene
	await physics_frame
	var prog = scene.player.progression
	var xp := 0.0
	for level in range(1,70): xp += prog._required(level,0)
	prog.grant("world-tour-fixture",xp)
	verify(scene.inventory.level == 70,"level 70 isolated test fixture")
	scene.player.global_position = scene.RefugeView.LOCATIONS.world+Vector3(0,.1,0)
	verify(scene._start_region("f0",713),"world tour starts at Act I")
	if scene.region_journey == null: quit(1); return
	await _walk("f0")
	verify(visited.size() == 35,"all 35 physical danger zones traversed through gates")
	verify(scene.region_journey.travel.snapshot().discovered.size() == 36,"all discovery receipts complete")
	verify(await _gate("town") and scene.in_refuge,"world tour ends at refuge")
	for act in range(5):
		scene.player.global_position = scene.RefugeView.LOCATIONS.world+Vector3(0,.1,0)
		var started: bool = scene._start_region("f%d" % act,713)
		verify(started,"direct act access %d" % (act+1))
		if not started: break
		verify(await _gate("town"),"direct act return %d" % (act+1))
	print("REGION_WORLD_TOUR: ",checks-failures,"/",checks)
	quit(1 if failures else 0)

func _walk(id: String) -> void:
	if scene.region_layout.zoneId != id: return
	visited[id] = true
	for mob in get_nodes_in_group("enemies"): mob.set_physics_process(false)
	var current: Dictionary = scene.region_layout
	verify(scene.region_view.wall_bodies > 0 and scene.region_view.is_inside_tree() and scene.remaining == Bridge.Population.compose(current).size(),"actual scene actors/walls "+id)
	verify(scene.region_view._gate_labels.size() == current.gates.size(),"physical gate markers "+id)
	var next: Array = current.gates.map(func(g):return g.toZone)
	for target in next:
		if target == "town" or visited.has(target): continue
		if not await _gate(target): continue
		await _walk(target)
		if not await _gate(id): return

func _gate(target: String) -> bool:
	for mob in get_nodes_in_group("enemies"): mob.set_physics_process(false)
	var points: Array = scene.region_layout.gates.filter(func(g):return g.toZone==target)
	if points.is_empty():
		verify(false,"missing gate "+target)
		return false
	scene.player.global_position = scene.region_view.position_for(points[0])
	await physics_frame
	var ok: bool = scene._travel_region(target)
	verify(ok,"gate to "+target)
	return ok
