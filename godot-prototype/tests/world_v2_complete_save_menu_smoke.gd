extends SceneTree
const Expedition=preload("res://tools/world_v2/expedition.tscn")
const Full=preload("res://scripts/integration/world_v2_complete_checkpoint.gd")
const Legacy=preload("res://scripts/integration/world_v2_character_checkpoint.gd")
var checks:=0
var failures:=0
func check(ok:bool,msg:String)->bool:
	checks+=1
	if not ok:
		failures+=1
		push_error(msg)
	return ok
func _initialize()->void:call_deferred("_run")

func _run()->void:
	var game:=Expedition.instantiate()
	var suffix:=Crypto.new().generate_random_bytes(8).hex_encode()
	game.full_checkpoint_directory=Full.TEST_PREFIX+suffix
	game.checkpoint_directory=Legacy.TEST_PREFIX+suffix
	root.add_child(game)
	current_scene=game
	await process_frame
	_exercise(game)
	for store in [game._full_checkpoint._store,game._checkpoint._store]:
		for slot in range(2):DirAccess.remove_absolute(store._path(slot))
		DirAccess.remove_absolute(store.directory)
	game.queue_free()
	await process_frame
	print("WORLD_V2_COMPLETE_SAVE_MENU: ",checks-failures,"/",checks)
	quit(1 if failures else 0)

func _gate(game,to:String)->Dictionary:
	for gate in game._view.projection_snapshot().layout.gates:
		if gate.toZone==to:return gate
	return {}

func _exercise(game)->void:
	game._menu._toggle_editor()
	game._menu._editor._select_channel("cloth")
	game._menu._editor._color(Color("#3768c5"))
	var look:Dictionary=game._menu.appearance_for("guerrero")
	if not check(look.get("colors",{}).get("cloth")=="3768c5","actual expedition appearance editor"):return
	game._embark(0,"hub/act-0")
	if not check(game._started and game._checkpoint_allowed and game._checkpoint_can_save(),"actual expedition ready"):return
	var hero=game._actor
	check(hero.appearance==look and game._rewards.appearance==look,"appearance bound to actor and reward profile")
	check(hero.visual.model.has_node("HeroRig") and hero.visual.animation_player.has_animation_library(&"edran_c"),"custom hero and motion in real expedition")
	var life:Node=game._hub_art.get_node_or_null("StreetLife")
	check(is_instance_valid(life) and life.get_child_count()==21,"21 walking residents instantiated in actual expedition refuge")
	check(game._hub_art.find_children("Resident_*","Node3D",true,false).size()==5,"five real service NPC actors")
	# The old character checkpoint remains a separate, recoverable journal.
	if not check(game._save_character(),"old character-only journal"):return
	var legacy:Dictionary=game._checkpoint.load_latest(game._battle)
	hero.global_position=game._view.position_for(_gate(game,"f0"))
	if not check(game._travel_gate(),"travel to field"):return
	var member:Dictionary=game._view.projection_snapshot().members[0]
	hero.global_position=game._view.position_for(member)
	game._map.update_marker(game._view.cell_at(hero.global_position))
	for i in range(3):game._population.tick()
	var enemy=game._population._live.get(member.id)
	if not check(is_instance_valid(enemy),"actual encounter"):return
	enemy.receive_hit(enemy.health.maximum+enemy.shield_remaining+1)
	hero.global_position=game._view.position_for(_gate(game,"hub/act-0"))
	if not check(game._travel_gate(),"return to refuge"):return
	if not check(game._start_rift(false),"actual normal rift"):return
	hero.global_position=game._dungeon.entrance()
	if not check(game._return_dungeon(),"abandon normal rift"):return
	var terminal:Dictionary=game._last_rift_result.duplicate(true)
	var owner:String=game._rewards.workshop_owner()
	hero.health.damage(2)
	hero.stamina=64.0
	hero.potion_cooldown=9.0
	var hp:int=hero.health.current
	game._pause()
	if not check(game._menu.visible and paused,"actual pause menu"):return
	game._command("save")
	if not check(game._full_save_exists(),"menu command writes complete journal"):return
	var saved:Dictionary=game._full_checkpoint.load_latest(game._battle)
	if not check(not saved.is_empty() and saved.sequence==1,"complete checkpoint readback"):return
	check(game._legacy_load_available() and game._checkpoint.load_latest(game._battle).sequence==legacy.sequence,"legacy checkpoint untouched")
	game._close_menu()
	hero.stamina=20.0
	hero.health.heal(1)
	var retired=hero.equipment_actor
	game._pause()
	game._command("ask_load")
	game._command("load")
	if not check(game._started and game._actor!=hero and not game._menu.visible and not paused,"menu installs fresh scene and closes pause"):return
	check(not retired.is_inside_tree() and not retired.first_pickup({}),"retired equipment ignores deferred pickup")
	hero=game._actor
	check(hero.appearance==look and game._rewards.appearance==look,"appearance survives complete save/menu restore")
	check(game._rewards.workshop_owner()==owner and hero.health.current==hp and hero.stamina==64.0 and hero.potion_cooldown==9.0,"character and session restored")
	check(game._last_rift_result==terminal and game._rift_serial==1,"last rift preserved through start session")
	check(game._journey.defeated_for("f0").has(member.id),"regional defeat preserved")
	check(game._endgame.snapshot().progress.k100==1,"journal retained")
	hero.global_position=game._view.position_for(_gate(game,"f0"))
	if not check(game._travel_gate(),"return to restored field"):return
	hero.global_position=game._view.position_for(member)
	game._population.tick()
	check(not game._population._live.has(member.id) and game._population.defeated_ids().has(member.id),"no defeated respawn")
	game._pause()
	game._command("ask_load_character")
	game._command("load_character")
	check(game._journey.current()=="hub/act-0" and game._rewards.workshop_owner()!=owner and game._journey.defeated_for("f0").is_empty(),"explicit old character starts new expedition")
	check(game._actor.appearance==look,"appearance survives character-only restore")
	check(game._full_checkpoint.load_latest(game._battle).sequence==1,"loading legacy does not overwrite full checkpoint")
