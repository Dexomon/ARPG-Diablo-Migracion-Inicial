extends SceneTree
## Full-project optional test; fail explicitly without real scene.
const Audit=preload("res://scripts/presentation_v2/lifecycle_actual_release/lifecycle_audit.gd")
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->bool:
	checks+=1
	if not ok:failures+=1;push_error(msg)
	return ok
func _initialize()->void:call_deferred("_run")
func _settle(game,previous:Dictionary,scope:String)->void:
	# The production physics loop normally performs this same stage transition.
	# Drive it once immediately if pending, before new audio/HUD activity.
	var current:Variant=game._dungeon if is_instance_valid(game._dungeon) else game._view
	if game._stage!=current:
		game._stage_changed()
		var reset:=Audit.stage_reset(game)
		check(reset.issues.is_empty() and reset.unknown.is_empty(),"HUD/audio reset "+str(reset))
	await process_frame
	await process_frame
	var state:=Audit.inspect(game,scope)
	var retired:=Audit.retired(previous,Audit.snapshot(game))
	check(state.issues.is_empty(),"actual scope "+str(state.issues))
	check(Audit.unreleased(retired)==0,"retired owner refs after deferred")
	print("D171_STAGE ",JSON.stringify(state))
func _travel(game,world:Script,destination:String)->bool:
	var start:String=game._journey.current()
	var route:Variant=world.route(start,destination,42,4)
	if not check(route is Array and not route.is_empty(),"canonical route "+destination):return false
	for i in range(1,route.size()):
		var gate:Dictionary={}
		for candidate in game._view.projection_snapshot().layout.gates:
			if candidate.toZone==route[i]:gate=candidate;break
		if not check(not gate.is_empty(),"canonical gate "+str(route[i])):return false
		var previous:=Audit.snapshot(game)
		game._actor.global_position=game._view.position_for(gate)
		if not check(game._travel_gate(),"actual travel "+str(route[i])):return false
		await _settle(game,previous,"hub" if str(route[i]).begins_with("hub/") else "field")
	return true
func _exercise(game,world:Script)->void:
	check(game._menu.visible and not game._started,"fresh selection menu")
	game._embark(0,"master")
	if not check(game._started and game._journey.current()=="hub/act-4","real master hub"):return
	var previous:=Audit.snapshot(game)
	await _settle(game,previous,"hub")
	var hero_id:int=game._actor.get_instance_id()
	game._pause()
	check(game._menu.visible and paused and not game._display.visible,"pause HUD")
	game._close_menu()
	check(not paused and not game._menu.visible,"resume input")
	if not await _travel(game,world,"f4"):return
	if not await _travel(game,world,"r4"):return
	var site:Dictionary=game._entrance_site()
	if not check(not site.is_empty(),"confirmed ruin threshold"):return
	game._actor.global_position=game._view.position_for(site)
	previous=Audit.snapshot(game)
	if not check(game._enter_dungeon(),"actual dungeon"):return
	await _settle(game,previous,"dungeon")
	game._actor.global_position=game._dungeon.entrance()
	previous=Audit.snapshot(game)
	if not check(game._return_dungeon(),"actual dungeon return"):return
	await _settle(game,previous,"field")
	if not await _travel(game,world,"hub/act-4"):return
	previous=Audit.snapshot(game)
	if not check(game._start_rift(false),"actual normal rift"):return
	await _settle(game,previous,"rift")
	game._actor.global_position=game._dungeon.entrance()
	previous=Audit.snapshot(game)
	if not check(game._return_dungeon(),"actual rift return"):return
	await _settle(game,previous,"hub")
	check(game._actor.get_instance_id()==hero_id,"same actor across transitions")
	check(not game._full_checkpoint.has_files() and not game._checkpoint.has_files(),"no save files created")
func _run()->void:
	if "--no-save" not in OS.get_cmdline_user_args():
		push_error("Requires --no-save")
		quit(2)
		return
	if not ResourceLoader.exists("res://tools/world_v2/expedition.tscn"):
		push_error("Full game project required")
		quit(3)
		return
	var scene:=load("res://tools/world_v2/expedition.tscn") as PackedScene
	var world:=load("res://scripts/world_v2/world_catalog.gd") as Script
	if scene==null or world==null:
		push_error("Missing real host")
		quit(3)
		return
	var game=scene.instantiate()
	var suffix:=Crypto.new().generate_random_bytes(8).hex_encode()
	game.full_checkpoint_directory="user://edran-v2-expedition-test-"+suffix
	game.checkpoint_directory="user://edran-v2-checkpoint-test-"+suffix
	root.add_child(game)
	current_scene=game
	await process_frame
	await _exercise(game,world)
	var refs:=Audit.retired(Audit.snapshot(game),{})
	var game_ref:WeakRef=weakref(game)
	game.queue_free()
	paused=false
	await process_frame
	await process_frame
	check(game_ref.get_ref()==null and Audit.unreleased(refs)==0,"final scene teardown")
	print("GODOT-171D-ACTUAL: %d/%d"%[checks-failures,checks])
	quit(1 if failures else 0)
