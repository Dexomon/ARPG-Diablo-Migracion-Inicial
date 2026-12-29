extends SceneTree
## Real normal Arena with an isolated profile. No V2 scene or real user data.
const Store=preload("res://scripts/character/profile_store.gd")
const Profile=preload("res://scripts/character/character_profile.gd")
const WorldTravel=preload("res://scripts/world_core/world_travel.gd")
const Loadout=preload("res://scripts/skill_core/skill_loadout.gd")
var checks:=0
var failures:=0
var game
var menu
func check(ok:bool,msg:String)->void:
	checks+=1
	if ok: print("PASS: "+msg)
	else: failures+=1; push_error("FAIL: "+msg)
func _initialize()->void: _run.call_deferred()
func _open()->void:
	if not game.pause_menu.panel.visible: game._toggle_menu(game.pause_menu)
	game.pause_menu._open_admin()
	menu=game.pause_menu._admin
func _settings(level:int,diff:int,unlock:bool)->Dictionary:
	return game._admin_request({"kind":"settings","level":level,"difficulty":diff,"unlock":unlock})
func _travel(zone:String,seed:int,reset:bool=false)->Dictionary:
	return game._admin_request({"kind":"travel","zone":zone,"seed":seed,"reset":reset})
func _test_field_grimoire()->void:
	var book=game.skill_panel
	var skills=game.player.skill_authority
	var high_id:=""
	for skill in skills.Catalog.list_for_class(game.selected_class):
		if skill.unlockLevel>1 and skill.id not in skills.snapshot().slots:
			high_id=skill.id
	check(not high_id.is_empty(),"class has a higher-level replacement")
	if high_id.is_empty():return
	for level in [1,70,1,70]:
		_open()
		check(_settings(level,0,true).ok,"apply level %d inside the same region"%level)
		game._close_panels()
		game._toggle_menu(book)
		var initial:Dictionary=skills.snapshot()
		var slot:=1 if initial.slots[0]==high_id else 0
		book.slots[slot].pressed.emit()
		for i in book.list.item_count:
			if book.list.get_item_metadata(i)==high_id:
				book.list.select(i)
				book.list.item_selected.emit(i)
				break
		check(book._id==high_id and book.assign_button.disabled==(level==1),"field equip matches Admin level %d"%level)
		book.assign_button.pressed.emit()
		if level==70:
			check(skills.snapshot().slots[slot]==high_id and skills.snapshot().revision==initial.revision+1,"equip or swap high skill in active Admin outside refuge")
		else:
			check(skills.snapshot()==initial,"under-level selection cannot change the bar")
		game._close_panels()
	_open()
	check(_settings(1,0,true).ok,"restore field test level")
func _run()->void:
	var isolated:=Store.new()
	if OS.get_name()=="Linux" and DirAccess.dir_exists_absolute(isolated.directory):
		push_error("Use a fresh disposable profile directory.");quit(2);return
	game=load("res://scenes/refuge_start.tscn").instantiate()
	root.add_child(game)
	current_scene=game
	await physics_frame
	if not game.calibrated or not game.in_refuge or not game._save_allowed:
		push_error("Normal calibrated profile unavailable");quit(1);return
	game.player.progression.grant("admin-test-before",1000)
	var original_xp:float=game.player.progression.snapshot().totalXp
	var actor=game.player
	var inv=game.inventory
	var workshop=game.workshop
	var campaign=game.campaign
	var class_id:String=game.selected_class
	var appearance:Dictionary=actor.appearance.duplicate(true)
	var class_directory:String=game.profile_store.directory
	check(game.save_character(),"normal profile before Admin")
	var pre:Dictionary=game.profile_store.candidates()[0].profile
	var actual=WorldTravel.new()
	actual.configure("test-admin-route")
	check(actual.quote_travel("s4","admin","bad").is_empty(),"ordinary travel cannot use admin route")
	check(not game._admin_request({"kind":"settings","level":70,"difficulty":3,"unlock":true}).ok and not actor.progression.set_test_level(70),"cannot modify outside panel or ordinary progression authority")
	_open()
	check(menu.visible and paused and current_scene==game and game._save_allowed and not game._admin_active,"opening Admin leaves scene and saves intact")
	var zones:Dictionary={}
	for i in range(menu.act.item_count):
		menu.act.select(i);menu._choose_act(i)
		for j in range(menu.destination.item_count):zones[menu.destination.get_item_metadata(j)]=true
	check(zones.size()==36 and zones.has("town") and zones.has("s4"),"35 normal maps plus refuge")
	check(not _settings(71,0,false).ok and not game._admin_active,"invalid level non-mutating")
	menu.level.value=70
	menu.difficulty.select(3)
	menu.unlock.button_pressed=true
	await process_frame
	menu._apply_button.pressed.emit()
	check(game._admin_active and not game._save_allowed and inventory_level()==70 and actor.progression.snapshot().level==70,"UI applies level 70 without scene change")
	check(game.next_difficulty==3 and game.waypoint_zones.size()==5 and game._admin_unlock,"difficulty and five main stones unlocked")
	check(game.player==actor and game.inventory==inv and game.workshop==workshop and game.campaign==campaign and game.selected_class==class_id and actor.appearance==appearance,"same actors and authorities")
	check(game.passive_authority.snapshot().earned.size()==70 and not actor.stat_preview.is_empty(),"live atlas and calibrated stats at 70")
	var baseline:Array=game.profile_store.candidates()
	check(baseline[0].profile.progression==pre.progression,"checkpoint kept pre-admin XP")
	check(not game.save_character() and game.profile_store.candidates()==baseline,"profile writes blocked after activation")
	check(game.inventory.condition_book._path.is_empty(),"durability ledger detached")
	# Real high level item, rune, allocated Paragon and Atlas points.
	var high:Dictionary={}
	for seed in range(64):
		var piece:Dictionary=game.loot_bridge.generate(game._context("admin-test-gear-"+str(seed),"alijo",70),seed,0)
		if not piece.is_empty() and game.loot_bridge.can_equip(piece,class_id,70) and not game.loot_bridge.can_equip(piece,class_id,1):
			high=piece;break
	check(not high.is_empty() and inv.add(high) and inv.equip(high.id),"high-level gear equipped via normal inventory")
	var rune_selected:=false
	for skill in actor.skill_authority.Catalog.list_for_class(class_id):
		for i in range(5):
			var rune:Dictionary=actor.skill_authority.Catalog.get_rune(skill.id,i)
			if rune.get("unlockLevel",0)>1 and actor.skill_authority.select_rune(skill.id,i,actor.skill_authority.snapshot().revision):
				rune_selected=true;break
		if rune_selected:break
	check(rune_selected,"real high-level rune selected")
	var pstate:Dictionary=actor.progression.snapshot()
	check(not actor.progression.grant("admin-test-paragon",pstate.required).is_empty() and game.paragon.assign("ofensiva"),"real Paragon point allocated")
	var allocated:=false
	for node in game.passive_authority.graph().nodes:
		var quote:Dictionary=game.passive_authority.quote(node.id)
		if quote.get("affordable",false) and not quote.get("path",[]).is_empty() and game.passive_authority.allocate_route(node.id,game.passive_authority.snapshot().revision):
			allocated=true;break
	check(allocated,"real Atlas allocation")
	var before_campaign:Dictionary=campaign.export_checkpoint()
	# Direct normal side-region access and real generated scene
	menu.act.select(5);menu._choose_act(5)
	for i in range(menu.destination.item_count):
		if menu.destination.get_item_metadata(i)=="s4":menu.destination.select(i)
	menu.seed.value=713
	await process_frame
	menu._travel_button.pressed.emit()
	check(game.region_layout.zoneId=="s4" and current_scene==game and game.region_journey!=null,"actual UI travel to fifth-act basement in normal Arena")
	if game.region_journey==null: quit(1);return
	check(game.region_layout.level==70 and game.region_layout.difficultyIndex==3 and game.region_layout.seed==713,"real region uses chosen level, difficulty and seed")
	check(game.region_view!=null and game.hud.shared_combat_bar!=null and not game.admin_training,"normal view and HUD")
	check(campaign.export_checkpoint()==before_campaign,"direct jump does not award campaign discovery")
	var journey=game.region_journey
	var layout:Dictionary=game.region_layout.duplicate(true)
	_open()
	check(not _travel("f0",999).ok and game.region_layout==layout and game.region_journey==journey,"different seed rejected without confirmation")
	check(_settings(1,0,true).ok and inventory_level()==1 and actor.progression.snapshot().paragonRank==0,"lower to one in same field")
	check(game.passive_authority.snapshot().earned.size()==1 and game.passive_authority.snapshot().allocated.is_empty() and Loadout.validate(actor.skill_authority.snapshot(),actor.skill_authority.authority()),"valid lower-level Atlas and skills")
	check(game.paragon.snapshot().values().all(func(n):return n==0) and actor.skill_authority.snapshot().runes.is_empty(),"incompatible rune and Paragon removed")
	check(not high.is_empty() and inv.bag().any(func(item):return item.id==high.id) and not inv.equipment().values().any(func(item):return item.id==high.id),"ineligible gear unequipped without deletion")
	check(game.region_layout==layout and game.region_journey==journey and current_scene==game,"level change does not replace current map")
	_test_field_grimoire()
	check(_travel("town",713).ok and game.in_refuge and game._world_session==journey,"jump back without recreation")
	_open()
	check(_travel("s4",713).ok and game.region_layout==layout and game.region_journey==journey,"revisit same map and same session")
	_open()
	check(_travel("f4",713).ok and game.region_layout.zoneId=="f4" and game.region_layout.level==57 and game.region_layout.difficultyIndex==0,"unlocked map at level one clamps generated enemy level")
	var exits:Array=game.region_layout.gates.filter(func(g):return g.toZone=="c4")
	check(not exits.is_empty(),"normal gate to cave exists")
	if not exits.is_empty():
		actor.global_position=game.region_view.position_for(exits[0])
		check(game._travel_region("c4") and game.region_layout.zoneId=="c4","physical gate honors enabled Admin access")
	_open()
	check(_travel("f4",999,true).ok and game._world_session!=journey and game.region_layout.seed==999,"explicit regenerate current map with new seed")
	check(game.inventory==inv and game.player==actor and game.campaign==campaign and current_scene==game,"new world retains character and normal scene")
	_open()
	check(_settings(1,0,false).ok and game.waypoint_zones.is_empty(),"removing admin unlock reverts synthetic stones")
	check(not _travel("s4",999).ok,"low level still rejected once override off")
	check(game.profile_store.candidates()==baseline,"all test changes remain in RAM")
	# Return through the real pause flow, then load the same class checkpoint.
	check(game.pause_menu.back_to_pause() and game.pause_menu._save.disabled,"Escape returns to normal pause with save disabled")
	check(game._return_title(),"exit Admin session through title")
	for i in 4:await process_frame
	check(current_scene.scene_file_path.ends_with("start_menu.tscn") and not paused,"normal title after test")
	var store=Store.new();store.directory=class_directory
	check(store.candidates()==baseline and float(store.candidates()[0].profile.progression.totalXp)==original_xp,"previous profile retained exactly")
	print("ADMIN_NORMAL: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
func inventory_level()->int:return game.inventory.level
