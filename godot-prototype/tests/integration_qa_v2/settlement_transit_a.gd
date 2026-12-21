extends SceneTree
const C=preload("res://scripts/integration/settlement/transit_catalog.gd")
const Store=preload("res://scripts/character/profile_store.gd")
const Profile=preload("res://scripts/character/character_profile.gd")
const Travel=preload("res://scripts/world_core/world_travel.gd")
var a
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if ok:print("PASS: "+msg)
	else:failures+=1;push_error("FAIL: "+msg)
func _initialize()->void:_run.call_deferred()
func _model()->Dictionary:
	return a.waypoint_panel.network._model
func _request(id:String)->Dictionary:
	var m:=_model()
	return a._network_request({"id":id,"revision":m.revision})
func _open_refuge()->void:
	a.player.global_position=a.waypoint_node.global_position+Vector3.UP*.1
	a._interact()
func _clear_near()->void:
	for mob in get_nodes_in_group("enemies"):
		if mob.get_parent()!=a._zone:continue
		mob.set_physics_process(false)
		if mob.global_position.distance_to(a.player.global_position)<14.0:mob.global_position+=Vector3(150,0,150)
	# QA positions distant pending enemies; real code still checks them.
	for row in a._region_spawn_pending:
		if row.pos.distance_to(a.player.global_position)<14.0:row.pos+=Vector3(150,0,150)
func _run()->void:
	var store=Store.new()
	if DirAccess.dir_exists_absolute(store.directory):push_error("Requires isolated profile");quit(2);return
	a=load("res://scenes/refuge_start.tscn").instantiate()
	root.add_child(a)
	current_scene=a
	await physics_frame
	var actor=a.player
	var inventory=a.inventory
	var travel=Travel.new()
	travel.configure("settlement-test")
	check(travel.quote_travel("c0","settlement","x").is_empty(),"unpermitted route rejected")
	var seen:Dictionary={}
	for act in range(5):
		for stop in C.stops(act):seen[stop.id]=true
	check(seen.size()==35,"25 villages, five fields and five refuges")
	_open_refuge()
	check(_model().stops.size()==35 and not _request("village/c0").ok,"unvisited village locked")
	a._close_panels()
	a.player.global_position=a.RefugeView.LOCATIONS.world+Vector3.UP*.1
	check(a._start_region("f0",713),"normal field via gate")
	await physics_frame
	a.player.global_position=a._village_sign.global_position+Vector3.UP*.1
	_clear_near()
	check(a._enter_village(),"walk into village")
	if not is_instance_valid(a._village):quit(1);return
	var journey=a.region_journey
	var layout:Dictionary=a.region_layout.duplicate(true)
	var xp:float=a.player.progression.snapshot().totalXp
	a.player.global_position=a._village.to_global(a.Village.TRANSIT+Vector3.UP*.1)
	check(a._interact_village_stone() and "village/f0" in a.settlement_transit,"physically activate village")
	check(a.profile_store.candidates()[0].profile.settlementTransit==["village/f0"],"village discovery persisted")
	var vmodel:=_model()
	check(not a._network_request({"id":"town","revision":vmodel.revision-1}).ok,"reject stale request")
	check(_request("town").ok and a.in_refuge and a._refuge_act==0,"village to first refuge")
	_open_refuge()
	check(_request("village/f0").ok and is_instance_valid(a._village),"refuge to discovered village")
	check(a.region_journey==journey and a.region_layout==layout and a.player==actor and a.inventory==inventory and actor.progression.snapshot().totalXp==xp,"same normal character, map, reward state")
	check(a.player.global_position.distance_to(a._village.to_global(a.Village.TRANSIT))<.2,"arrival next to village stone")
	a._leave_village()
	check(a.player.global_position.distance_to(a._village_sign.global_position)<.2,"leave at region access")
	a._close_panels()
	a._toggle_menu(a.pause_menu)
	a.pause_menu._open_admin()
	check(a._admin_request({"kind":"settings","level":1,"difficulty":0,"unlock":true}).ok,"admin opens all acts without persistence")
	a.pause_menu.back_to_pause()
	a._close_panels()
	a.player.global_position=a.waypoint_node.global_position+Vector3.UP*.1
	_clear_near()
	check(a._interact(),"use field stone")
	check(_request("village/c4").ok and is_instance_valid(a._village) and a.region_journey.zone()=="c4","normal admin direct act V village")
	if not is_instance_valid(a._village):quit(1);return
	a.player.global_position=a._village.to_global(a.Village.TRANSIT+Vector3.UP*.1)
	check(a._interact_village_stone(),"act V village stone usable")
	check(_request("refuge/4").ok and a.in_refuge and a._refuge_act==4 and a.refuge_view._act==4,"act V refuge real safe zone")
	_open_refuge()
	check(_request("village/h2").ok and is_instance_valid(a._village) and a.region_journey.zone()=="h2","inter-act visit")
	if is_instance_valid(a._village):
		a.player.global_position=a._village.to_global(a.Village.TRANSIT+Vector3.UP*.1)
		check(a._interact_village_stone(),"act III stone")
		check(_request("refuge/2").ok and a.in_refuge and a._refuge_act==2,"act III refuge")
	check(a.profile_store.candidates()[0].profile.settlementTransit==["village/f0"],"temporary admin does not save new villages")
	check(not C.valid_discoveries(["village/f0","village/f0"]) and not C.valid_discoveries(["village/l0"]) and not C.valid_discoveries(["f0"]),"invalid settlement tokens rejected")
	a._close_panels()
	a.queue_free()
	await process_frame
	await process_frame
	a=load("res://scenes/refuge_start.tscn").instantiate()
	root.add_child(a)
	current_scene=a
	await physics_frame
	check(a.settlement_transit==["village/f0"] and a._world_session==null,"reload persisted villages with fresh world")
	_open_refuge()
	check(_request("village/f0").ok and is_instance_valid(a._village) and a.region_journey.zone()=="f0","persisted village reachable after reload")
	print("SETTLEMENT_TRANSIT ",checks-failures,"/",checks)
	a._close_panels()
	a.queue_free()
	await process_frame
	await process_frame
	quit(1 if failures else 0)
