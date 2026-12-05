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
func _intent(discovery, kind: String) -> Dictionary:
	var s: Dictionary = discovery.snapshot()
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
	verify(scene._start_region("f0",713),"physical entry")
	if scene.region_journey == null:
		quit(1)
		return
	for mob in get_nodes_in_group("enemies"): mob.set_physics_process(false)
	var view = scene.region_view
	var journey = scene.region_journey
	var d = scene.discovery
	verify(view.site_placements.size()==12,"12 field sites")
	verify(view.site_view.inspection().sites.size()==12,"actual mounted renderer")
	verify(view.entrance_views.size()==scene.region_layout.gates.size(),"all real gate visuals")
	for site in view.site_placements:
		var cell := Vector2i(site.x,site.y)
		verify(not view.detail_report.positions.any(func(p): return p.cell==cell),"reserved detail cell "+site.siteId)
		verify(view.road_plan.has(cell) and scene.region_map._roads.has(cell),"road to site in world and map "+site.siteId)
	verify(journey.discovered_sites().is_empty(),"undiscovered initially")
	var camps: Array = view.site_placements.filter(func(p): return Sites.get_site(p.siteId).kind=="camp")
	var shrine: Array = view.site_placements.filter(func(p): return Sites.get_site(p.siteId).kind=="shrine")
	verify(shrine.size()==2,"two shrines")
	verify(d.interact().is_empty(),"no remote interaction")
	player.global_position = view.position_for(camps[0])
	await physics_frame
	verify(scene._interact() and journey.discovered_sites().has(camps[0].siteId),"site physical contact discovery")
	verify(scene.region_map._found.has(camps[0].siteId),"map receives discoveries")
	player.global_position = view.position_for(shrine[0])
	await physics_frame
	verify(scene._interact() and d.snapshot().status=="locked","open relic offer physical contact")
	var accept := _intent(d,"accept")
	player.global_position = view.position_for(camps[0])
	await physics_frame
	verify(not d.action(accept),"remote acceptance forbidden")
	player.global_position = view.position_for(shrine[0])
	await physics_frame
	var xp: float = player.progression.snapshot().totalXp
	var gold: int = scene.workshop.wallet_gold()
	verify(d.action(accept),"accept valid")
	verify(not d.action(accept),"stale duplicate rejected")
	verify(d._targets.size()==2,"two real nodes first phase")
	var clock: int = int(d._clock)
	scene._toggle_menu(scene.inventory_panel)
	d.advance(5)
	verify(paused and int(d._clock)==clock and not d.action(_intent_safe(d)),"pause freezes timer")
	scene._close_panels()
	for i in range(6):
		verify(d._targets.size()>0,"physical target available")
		var target: Node3D = d._targets.values()[0]
		player.global_position = target.global_position
		await physics_frame
		verify(scene._interact(),"physical target interaction")
		verify(d._state.revision==i+2,"exact one receipt")
	verify(d._state.status=="success" and journey.site_result(shrine[0].siteId)=="success","terminal recorded")
	verify(d._targets.is_empty(),"no remaining objectives")
	verify(player.progression.snapshot().totalXp==xp and scene.workshop.wallet_gold()==gold,"pilot no extra economy")
	player.global_position = view.position_for(shrine[0])
	await physics_frame
	verify(scene._interact() and d._state.status=="success","cannot replay completed")
	player.global_position = view.position_for(shrine[1])
	await physics_frame
	verify(scene._interact() and d.action(_intent(d,"accept")),"second unique site")
	d.advance(51)
	verify(d._state.status=="failure" and journey.site_result(shrine[1].siteId)=="failure","timeout exact authority")
	var gate: Dictionary = scene.region_layout.gates.filter(func(g): return g.toZone=="c0")[0]
	player.global_position = view.position_for(gate)
	await physics_frame
	verify(scene._travel_region("c0"),"travel to cave")
	for mob in get_nodes_in_group("enemies"): mob.set_physics_process(false)
	verify(scene.region_view.site_placements.size()==8,"secondary sites")
	verify(scene._travel_region("f0"),"physical return")
	verify(journey.site_result(shrine[0].siteId)=="success" and journey.discovered_sites().has(camps[0].siteId),"discovery retained in expedition")
	verify(scene.discovery._state.is_empty(),"no stale event across visit")
	root.remove_child(scene)
	scene.free()
	await process_frame
	print("REGIONAL_DISCOVERY_GAMEPLAY %d/%d" % [checks-failures,checks])
	quit(0 if failures==0 else 1)
func _intent_safe(d) -> Dictionary:
	return {"kind":"abandon","eventId":d._state.eventId,"visitId":d._state.visitId,"siteId":d._state.siteId,"revision":d._state.revision}
