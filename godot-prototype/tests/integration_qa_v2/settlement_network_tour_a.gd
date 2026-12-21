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
func _run()->void:
	a=load("res://scenes/refuge_start.tscn").instantiate()
	a.checkpoints_enabled=false
	root.add_child(a)
	current_scene=a
	await physics_frame
	root.content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	var actor=a.player
	var inv=a.inventory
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
