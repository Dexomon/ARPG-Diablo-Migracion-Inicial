extends SceneTree
## Regressions for player playtest 07/12; no personal data or saves.
const Title=preload("res://scenes/start_menu.tscn")
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if ok: print("PASS: "+label)
	else: failures+=1; push_error("FAIL: "+label)
func _initialize()->void: call_deferred("run")
func settle()->void:
	for i in 4: await process_frame
func escape_event()->InputEventKey:
	var event:=InputEventKey.new()
	event.keycode=KEY_ESCAPE
	event.pressed=true
	return event
func run()->void:
	check(ProjectSettings.get_setting("application/run/main_scene")=="res://scenes/start_menu.tscn","F5 main scene is title")
	var title:=Title.instantiate()
	root.add_child(title)
	current_scene=title
	await settle()
	var router=title.get_node_or_null("TitleRouter")
	check(is_instance_valid(router) and router.page=="cover","normal start uses actual cover")
	if not is_instance_valid(router): quit(1); return
	router.view.buttons.characters.pressed.emit()
	await settle()
	var lobby=router.view
	lobby._unhandled_key_input(escape_event())
	check(router.page=="cover" and not lobby.is_inside_tree(),"Escape removes lobby synchronously with no null viewport")
	await settle()
	router.view.buttons.options.pressed.emit()
	await settle()
	var options=router.view
	options._unhandled_input(escape_event())
	check(router.page=="cover" and not options.is_inside_tree(),"Escape removes options safely")
	await settle()
	router.view.buttons.characters.pressed.emit()
	await settle()
	router.view.request_action("open_create")
	await settle()
	check(router.page=="create","creation entered")
	router.view._unhandled_key_input(escape_event())
	check(router.page=="select","Escape creation returns to roster")
	router.view._unhandled_key_input(escape_event())
	check(router.page=="cover","Escape roster returns to cover")
	await settle()
	var arena=load("res://scenes/refuge_start.tscn").instantiate()
	arena.checkpoints_enabled=false
	root.add_child(arena)
	current_scene=arena
	title.queue_free()
	await physics_frame
	var player=arena.player
	player.set_physics_process(false)
	player.stamina=0.1
	check(not player._tick_sprint(true,true,0.1) and player.stamina==0.0 and player.sprint_exhausted,"zero stamina latches exhaustion")
	var early_restart:=false
	for i in 19:
		if player._tick_sprint(true,true,0.1): early_restart=true
	check(not early_restart and player.stamina<35.0 and player.sprint_exhausted,"holding Shift cannot restart below 35%")
	player.stamina=35.0
	check(not player._tick_sprint(true,true,0.1),"exact 35% remains locked")
	check(player._tick_sprint(true,true,0.1) and not player.sprint_exhausted,"above 35% restarts after cooldown")
	player.stamina=0.0
	player.sprint_exhausted=false
	player._tick_sprint(true,true,0.1)
	player.stamina=80.0
	check(not player._tick_sprint(true,true,0.1),"minimum time gate even if stamina rises instantly")
	player.stamina=0.1
	player.sprint_exhausted=false
	player.sprint_recovery_left=0.0
	player.set_physics_process(true)
	Input.action_press("move_forward")
	Input.action_press("run")
	for i in 12: await physics_frame
	check(player.sprint_exhausted and player.stamina<35.0 and player.visual.current_clip!="run","real held Shift uses walk animation while exhausted")
	Input.action_release("move_forward")
	Input.action_release("run")
	player.set_physics_process(false)
	check(not player.try_heal() and player.potion_cooldown==0,"full health no wasted potion")
	player.health.current=maxi(1,roundi(player.health.maximum*.25))
	var hp:int=player.health.current
	check(player.try_heal() and player.health.current==mini(player.health.maximum,hp+roundi(player.health.maximum*.35)),"reusable potion heals 35% maximum")
	check(is_equal_approx(player.potion_cooldown,30.0) and not player.try_heal(),"30s cooldown rejects repeated heal")
	player.reset_expedition(player.global_position)
	check(player.potion_cooldown==30.0,"expedition reset preserves potion cooldown")
	player.set_physics_process(true)
	arena._toggle_menu(arena.inventory_panel)
	for i in 10: await physics_frame
	check(player.potion_cooldown==30.0 and not player.try_heal(),"paused menu freezes cooldown and disallows heal")
	arena._toggle_menu(arena.inventory_panel)
	await physics_frame
	await physics_frame
	check(player.potion_cooldown<30.0,"cooldown advances in gameplay")
	player.set_physics_process(false)
	player.potion_cooldown=0.01
	player._physics_process(0.02)
	player.health.current=maxi(1,player.health.maximum/2)
	check(player.potion_cooldown==0 and player.try_heal(),"potion becomes reusable after time")
	print("PLAYTEST_HOTFIX: %d/%d"%[checks-failures,checks])
	quit(0 if failures==0 else 1)
