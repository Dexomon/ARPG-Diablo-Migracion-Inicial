extends SceneTree
const C=preload("res://scripts/integration/settlement/transit_catalog.gd")
var a
var checks:=0
var fails:=0
func check(ok:bool,msg:String)->void:
	checks+=1
	if not ok:fails+=1;push_error("FAIL: "+msg)
func _initialize()->void:_run.call_deferred()
func _open()->bool:
	if a.in_refuge:
		a.player.global_position=a.waypoint_node.global_position+Vector3.UP*.1
		return a._interact()
	if is_instance_valid(a._village):
		a.player.global_position=a._village.to_global(a.Village.TRANSIT+Vector3.UP*.1)
		return a._interact_village_stone()
	return false
func _go(id:String)->bool:
	if not _open():return false
	var m:Dictionary=a.waypoint_panel.network._model
	return a._network_request({"id":id,"revision":m.revision}).ok
func _toggle_access(enabled:bool)->void:
	a._toggle_menu(a.pause_menu)
	a.pause_menu._open_admin()
	var menu=a.pause_menu._admin
	menu.unlock.button_pressed=false
	menu.all_stops.button_pressed=enabled
	menu._apply_button.pressed.emit()
	check(a._admin_all_stops==enabled and not a._admin_unlock,"independent network setting "+str(enabled))
	a._close_panels()

func _test_access()->void:
	var net=a.waypoint_panel.network
	_toggle_access(true)
	check(_open(),"open from refuge at level one")
	var entries:Dictionary={}
	for row in net._model.stops:
		entries[row.id]=row
	check(entries.size()==65 and entries.values().all(func(row):return row.unlocked and (row.allowed or row.here)),"all villages, refuges and regions accessible")
	check(not a._network_request({"revision":net._model.revision,"id":"i0"}).ok,"reject unknown network targets")
	net.act.select(4)
	net.act.item_selected.emit(4)
	net._regions.button_pressed=true
	check(net._rows.item_count==7 and net._atlas.rows.all(func(row):return row.act==4 and row.kind in ["region","field"]),"seven regions in act five")
	for i in net._rows.item_count:
		if net._rows.get_item_metadata(i)=="s4":
			net._rows.item_selected.emit(i)
			break
	check(net._selected=="s4" and not net._go.disabled,"select fifth-act basement in transit panel")
	net._go.pressed.emit()
	check(a._network_current()=="s4" and a.inventory.level==1,"travel through real Admin-only region button")
	if a._network_current()!="s4":return
	check(not a.region_journey.can_enter("c4",1),"network access does not open ordinary gates")
	a._toggle_menu(a.pause_menu)
	a.pause_menu._open_admin()
	check(a._admin_request({"kind":"travel","zone":"town","seed":a.region_journey.seed,"reset":false}).ok,"return to hub with same seed")
	check(_go("village/c4") and is_instance_valid(a._village),"independent unlock reaches a high-level village")
	check(_go("town"),"village returns via stone")
	_toggle_access(false)
	check(_open(),"reopen normal network")
	check(not net._regions.visible and net._model.stops.size()==35 and a.settlement_transit.is_empty() and a.waypoint_zones.is_empty(),"disable restores original discoveries")
	for id in ["s4","village/c4"]:
		check(not a._network_request({"revision":net._model.revision,"id":id}).ok,"cannot reuse disabled access "+id)
	a._close_panels()

func _run()->void:
	a=load("res://scenes/refuge_start.tscn").instantiate()
	a.checkpoints_enabled=false
	root.add_child(a)
	current_scene=a
	await physics_frame
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	var actor=a.player
	var inv=a.inventory
	_test_access()
	if fails:quit(1);return
	a._toggle_menu(a.pause_menu)
	a.pause_menu._open_admin()
	check(a._admin_request({"kind":"settings","level":1,"difficulty":0,"unlock":true}).ok,"all acts test mode")
	a._close_panels()
	for dims in [Vector2i(960,540),Vector2i(1280,720),Vector2i(1920,1080)]:
		root.size=dims
		await process_frame
		check(_open(),"open "+str(dims))
		for i in 4:await process_frame
		var atlas:Control=a.waypoint_panel.network._atlas
		var area:=Rect2(Vector2.ZERO,root.get_visible_rect().size)
		check(area.encloses(a.waypoint_panel.panel.get_global_rect()),"map fits "+str(dims))
		var graph:=atlas.get_global_rect()
		check(atlas.nodes.all(func(n):return graph.grow(1).encloses(n.get_global_rect())),"seven graph nodes inside "+str(dims))
		check(area.encloses(a.waypoint_panel.network._go.get_global_rect()),"travel button visible "+str(dims))
		a._close_panels()
	for act in range(5):
		if act!=0:
			check(_go(C.hub(act)) and a.in_refuge and a.refuge_view._act==act,"regional refuge "+str(act))
		for prefix in C.PREFIXES:
			var zone:String=prefix+str(act)
			check(_go("village/"+zone),"visit "+zone)
			if not is_instance_valid(a._village):quit(1);return
			await physics_frame
			check(a.region_journey.zone()==zone and a.player==actor and a.inventory==inv and actor.progression.snapshot().level==1 and not a._save_allowed,"same normal arena "+zone)
			var from:Vector3=a._village.to_global(a.Village.EXIT+Vector3.UP*.9)
			var to:Vector3=a._village.to_global(a.Village.TRANSIT+Vector3.UP*.9)
			var query:=PhysicsRayQueryParameters3D.create(from,to,1,[actor.get_rid()])
			check(a._village.get_world_3d().direct_space_state.intersect_ray(query).is_empty(),"side road clear "+zone)
		# Return to this act's own safe hub from its final settlement.
		check(_go(C.hub(act)) and a.in_refuge and a.refuge_view._act==act,"return regional refuge "+str(act))
	print("SETTLEMENT_TOUR ",checks-fails,"/",checks)
	a._close_panels()
	a.queue_free()
	await process_frame
	await process_frame
	quit(1 if fails else 0)
