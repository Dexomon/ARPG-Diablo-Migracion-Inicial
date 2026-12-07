extends SceneTree
const Arena=preload("res://scenes/refuge_start.tscn")
const Arsenal=preload("res://scripts/ui/arsenal_panel.gd")
const Socket=preload("res://scripts/ui/socket_panel.gd")
const Bridge=preload("res://scripts/integration/loot_bridge.gd")
var checks:=0
var fail:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if ok:print("PASS "+label)
	else:fail+=1;push_error("FAIL "+label)
func _initialize()->void:call_deferred("run")
func settle()->void:
	for i in 4:await process_frame
func run()->void:
	var arena=Arena.instantiate()
	root.add_child(arena);current_scene=arena
	await settle()
	check(arena.inventory_panel is Arsenal and arena.workshop_panel is Socket and arena.in_refuge,"new default live menus")
	arena._toggle_menu(arena.inventory_panel)
	check(arena.inventory_panel.panel.visible and paused and arena.inventory_panel.view.revision>0,"inventory captures real authority")
	arena._toggle_menu(arena.legacy_inventory_panel)
	check(arena.legacy_inventory_panel.panel.visible and not arena.inventory_panel.panel.visible,"preserved legacy")
	arena._close_panels()
	var bridge=arena.loot_bridge
	var rows:Array=JSON.parse_string(FileAccess.get_file_as_string("res://tests/fixtures/equipment-reference.json"))
	var req:Dictionary=rows[0].requests[0]
	var item:Dictionary={}
	for seed in 512:
		item=bridge.generate(req.context,seed,0)
		if not item.is_empty() and item.maxSockets>0 and bridge.can_equip(item,arena.selected_class,1):break
	check(arena.inventory.add(item),"add live item")
	arena._toggle_menu(arena.inventory_panel)
	var ip=arena.inventory_panel
	ip._request({"revision":ip.revision,"action":"equip","instanceId":item.id})
	check(arena.inventory.equipment().values().any(func(r):return r.id==item.id),"equip via new inventory")
	if item.naturalSockets==0:arena.workshop.execute("add",{"itemId":item.id,"method":"materials"})
	arena._toggle_menu(arena.workshop_panel)
	var socket=arena.workshop_panel
	var model=socket.preview.capture(arena.workshop,arena.inventory,socket.revision)
	var gem:String=model.gems[0].id
	var choices:Array=model.targets.call(gem)
	check(not choices.is_empty(),"gem-first real quote")
	if not choices.is_empty():
		var row:Dictionary=choices[0]
		socket._request({"revision":socket.revision,"type":"insert","gemId":gem,"itemId":row.itemId,"index":row.index,"cost":row.cost})
		check(arena.workshop.snapshot().shop.items.any(func(w):return w.original.id==row.itemId and w.sockets[row.index]!=null and w.sockets[row.index].id==gem),"live insertion")
	arena._close_panels()
	arena.player.global_position=Vector3(0,.1,-9)
	check(arena._start_region("f0",456),"enter field from gate")
	if arena.region_journey==null:quit(1);return
	check(is_instance_valid(arena.waypoint_node),"field physical stone")
	if not is_instance_valid(arena.waypoint_node):quit(1);return
	for enemy in get_nodes_in_group("enemies"):
		if enemy.get_parent()==arena._zone:enemy.free()
	arena.player.global_position=arena.waypoint_node.global_position+Vector3(0,.1,0)
	check(arena._interact() and arena.waypoint_zones.has("f0") and arena.waypoint_panel.panel.visible,"activate transit stone and open map")
	arena._close_panels()
	check(arena._begin_field_return(),"begin 3s return")
	arena.player.global_position+=Vector3(1,0,0)
	arena._tick_field_return(.1)
	check(arena._return_time==0 and arena.region_journey!=null,"cancel on movement")
	check(arena._begin_field_return(),"restart channel")
	arena._tick_field_return(3.1)
	check(arena.in_refuge and arena.region_journey==null,"return to refuge")
	arena.player.global_position=Vector3(0,.1,0)
	arena._toggle_menu(arena.waypoint_panel)
	var snapshot:Dictionary=arena.waypoint_panel.view._model
	check(snapshot.destinations.any(func(r):return r.waypoint.zoneId=="f0" and r.allowed),"unlocked field available from town")
	arena._waypoint_intent({"revision":arena.waypoint_revision,"characterId":snapshot.characterId,"kind":"travel","zoneId":"f0","waypointId":"waypoint/f0"})
	check(arena.region_journey!=null and arena._near_waypoint(),"travel to activated stone")
	print("PLAYTEST_INTEGRATION: ",checks-fail,"/",checks)
	quit(int(fail>0))
