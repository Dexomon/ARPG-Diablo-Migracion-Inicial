extends SceneTree
const Sites = preload("res://scripts/open_world_content/catalog.gd")
var checks := 0
var failures := 0
func verify(ok: bool, caption: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("FAIL: "+caption)
func _initialize() -> void: call_deferred("_run")
func _intent(d, kind: String) -> Dictionary:
	var s: Dictionary = d.snapshot()
	return {"kind":kind,"eventId":s.eventId,"visitId":s.visitId,"siteId":s.siteId,"revision":s.revision}
func _run() -> void:
	var scene = load("res://scenes/refuge_start.tscn").instantiate()
	scene.checkpoints_enabled = false
	root.add_child(scene)
	current_scene = scene
	await physics_frame
	var player = scene.player
	player.global_position = scene.RefugeView.LOCATIONS.world+Vector3(0,.1,0)
	await physics_frame
	verify(scene._start_region("f0",713),"world entry")
	for mob in get_nodes_in_group("enemies"): mob.set_physics_process(false)
	var d = scene.discovery
	var view = scene.region_view
	var candidates: Array = view.site_placements.filter(func(p): return Sites.get_site(p.siteId).kind=="camp" and d._eligible_enemies(p.siteId).size()==8)
	verify(not candidates.is_empty(),"camp has eight genuine reachable targets")
	if candidates.is_empty():
		quit(1)
		return
	var camp: Dictionary = candidates[0]
	player.global_position = view.position_for(camp)
	await physics_frame
	verify(scene._interact() and d.snapshot().canAccept,"local camp offer")
	verify(d.action(_intent(d,"accept")),"accept combat offer")
	var scout: Node3D = d._targets.values()[0]
	player.global_position = scout.global_position
	await physics_frame
	verify(scene._interact() and d._state.phaseIndex==1,"actual scout advances")
	verify(d._combat_targets.size()==8,"eight distinct enemies marked")
	var wrong = get_nodes_in_group("enemies").filter(func(n):return not d._combat_targets.has(n.get_meta("region_spawn_id","")) and not n.boss)[0]
	wrong.receive_hit(wrong.health.current)
	verify(d._state.progress==0,"unrelated kill not counted")
	var targets: Array = d._combat_targets.values()
	verify(not d.record_defeat(targets[0]),"alive target rejected")
	for i in range(8):
		var mob = targets[i]
		mob.receive_hit(mob.health.current)
		verify(d._state.progress==i+1,"real defeat recorded")
		verify(not d.record_defeat(mob),"duplicate rejected")
	verify(d._state.status=="success" and scene.region_journey.site_result(camp.siteId)=="success","terminal success")
	verify(d._combat_targets.is_empty(),"targets cleaned")
	var shrine: Dictionary = view.site_placements.filter(func(p): return Sites.get_site(p.siteId).kind=="shrine")[0]
	player.global_position = view.position_for(shrine)
	await physics_frame
	verify(scene._interact() and d.action(_intent(d,"accept")),"start relic for departure")
	var gate: Dictionary = scene.region_layout.gates.filter(func(g):return g.toZone=="c0")[0]
	player.global_position = view.position_for(gate)
	await physics_frame
	if not scene._travel_region("c0"):
		verify(scene._pending_region_gate=="c0","loot departure confirmation")
		verify(scene._travel_region("c0"),"confirmed travel")
	verify(scene.region_layout.zoneId=="c0" and scene.region_journey.site_result(shrine.siteId)=="failure","departure cancels active event")
	root.remove_child(scene)
	scene.free()
	await process_frame
	print("REGIONAL_CAMP_GAMEPLAY %d/%d" % [checks-failures,checks])
	quit(0 if failures==0 else 1)
