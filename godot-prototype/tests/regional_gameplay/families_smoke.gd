extends SceneTree
const Sites = preload("res://scripts/open_world_content/catalog.gd")
const Events = preload("res://scripts/regional_event_core/event_catalog.gd")
var checks := 0
var failures := 0
func verify(ok: bool, caption: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error("FAIL: "+caption)
func _initialize() -> void: call_deferred("_run")
func _run() -> void:
	for kind in ["enclave","watchtower"]:
		var scene = load("res://scenes/refuge_start.tscn").instantiate()
		scene.checkpoints_enabled = false
		root.add_child(scene)
		current_scene = scene
		await physics_frame
		var player = scene.player
		player.global_position = scene.RefugeView.LOCATIONS.world+Vector3(0,.1,0)
		await physics_frame
		verify(scene._start_region("f0",717 if kind=="enclave" else 713),"entry "+kind)
		for mob in get_nodes_in_group("enemies"): mob.set_physics_process(false)
		var d = scene.discovery
		var view = scene.region_view
		var count := 5 if kind=="enclave" else 4
		var candidates: Array = view.site_placements.filter(func(p): return Sites.get_site(p.siteId).kind==kind and d._eligible_enemies(p.siteId,count).size()==count)
		verify(not candidates.is_empty(),"eligible "+kind)
		if candidates.is_empty():
			root.remove_child(scene)
			scene.free()
			continue
		var site: Dictionary = candidates[0]
		player.global_position = view.position_for(site)
		await physics_frame
		verify(scene._interact(),"local offer "+kind)
		var s: Dictionary = d.snapshot()
		if s.is_empty():
			verify(false,"missing event after physical interaction "+kind)
			root.remove_child(scene)
			scene.free()
			await process_frame
			continue
		verify(d.action({"kind":"accept","eventId":s.eventId,"visitId":s.visitId,"siteId":s.siteId,"revision":s.revision}),"accept "+kind)
		for step in range(16):
			if d._state.status!="active": break
			var phase: Dictionary = Events.get_event(s.eventId).phases[d._state.phaseIndex]
			if phase.kind=="defeat":
				verify(d._combat_targets.size()==count,"marked actor count")
				for mob in d._combat_targets.values(): mob.receive_hit(mob.health.current)
				verify(d._state.phaseIndex==2 and d._targets.size()==1,"return to physical report")
			else:
				verify(d._targets.size()>0,"physical signal")
				var target: Node3D = d._targets.values()[0]
				player.global_position = target.global_position
				await physics_frame
				verify(scene._interact(),"signal accepted")
		verify(d._state.status=="success" and scene.region_journey.site_result(site.siteId)=="success","full family "+kind)
		root.remove_child(scene)
		scene.free()
		await process_frame
	print("REGIONAL_FAMILIES_GAMEPLAY %d/%d" % [checks-failures,checks])
	quit(0 if failures==0 else 1)
