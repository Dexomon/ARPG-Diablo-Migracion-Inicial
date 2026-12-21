extends SceneTree
const Sites=preload("res://scripts/open_world_content/catalog.gd")
const Events=preload("res://scripts/regional_event_core/event_catalog.gd")
const Regions=preload("res://scripts/region_core/region_catalog.gd")
const Plan=preload("res://scripts/open_world_content/planner.gd")
const Generator=preload("res://scripts/region_core/region_generator.gd")
const Discovery=preload("res://scripts/integration/regional/discovery_session.gd")
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:failures+=1;push_error("FAIL: "+msg)
func _initialize()->void:_run.call_deferred()
func _run()->void:
	var counts:Dictionary={}
	var total:=0
	var placed:=0
	for region in Regions.list_regions():
		for site in Sites.list_for_zone(region.zoneId):
			total+=1
			counts[site.kind]=counts.get(site.kind,0)+1
			check(Discovery.PILOT.has(site.kind),"live family "+site.id)
			var spec:=Events.get_event("event/%s/%s"%[site.tags[0],Discovery.PILOT[site.kind]])
			check(not spec.is_empty() and spec.siteKind==site.kind and region.zoneId in spec.zoneIds,"catalog linkage "+site.id)
		for seed_value in [42,713]:
			var layout:=Generator.generate(region.zoneId,seed_value,region.minLevel,0)
			var report:=Plan.plan_report(layout,Sites.list_for_zone(region.zoneId))
			placed+=report.placements.size()
			check(report.omitted.is_empty(),"all sites placed "+region.zoneId+"/"+str(seed_value))
	print("SITE_AUDIT ",total," ",counts," placements ",placed)
	var game=load("res://scenes/refuge_start.tscn").instantiate()
	game.checkpoints_enabled=false
	root.add_child(game)
	current_scene=game
	await physics_frame
	game.player.global_position=game.RefugeView.LOCATIONS.world+Vector3.UP*.1
	check(game._start_region("f0",713),"normal area")
	for mob in get_nodes_in_group("enemies"):mob.set_physics_process(false)
	for id in game.blessings.inspection():
		var blessing:Dictionary=game.blessings.inspection()[id]
		game.player.global_position=blessing.position+Vector3(.35,.1,0)
		game.player.health.current=maxi(1,game.player.health.maximum-10)
		game.blessings.advance(.2)
		check(game.region_journey.blessing_claimed(id) and game.region_journey.site_result(id)=="","blessing independent "+id)
	for kind in ["shelter","ruin","secret","entrance"]:
		var d=game.discovery
		var candidates:Array=game.region_view.site_placements.filter(func(p):return Sites.get_site(p.siteId).kind==kind)
		check(not candidates.is_empty(),"placed "+kind)
		if candidates.is_empty():continue
		var site:Dictionary=candidates[0]
		for candidate in candidates:
			if game.region_journey.blessing_claimed(candidate.siteId):site=candidate;break
		game.player.global_position=game.region_view.position_for(site)
		await physics_frame
		check(game._interact(),"contact "+kind)
		var s:Dictionary=d.snapshot()
		if s.is_empty():check(false,"snapshot "+kind);continue
		check(d.action({"kind":"accept","eventId":s.eventId,"visitId":s.visitId,"siteId":s.siteId,"revision":s.revision}),"accept "+kind)
		for step in range(12):
			if d._state.status!="active":break
			check(not d._targets.is_empty(),"physical objective "+kind)
			if d._targets.is_empty():break
			var target:Node3D=d._targets.values()[0]
			game.player.global_position=target.global_position
			await physics_frame
			check(game._interact(),"physical action "+kind)
		check(d._state.status=="success" and game.region_journey.site_result(site.siteId)=="success","complete "+kind)
		if kind=="shelter":check(d._rescued.size()==3,"three present rescued explorers")
		game.player.global_position=game.region_view.position_for(site)
		check(d.interact().contains("Completado"),"no replay "+kind)
	print("SETTLEMENT_EVENTS ",checks-failures,"/",checks)
	game.queue_free()
	await process_frame
	await process_frame
	quit(1 if failures else 0)
