extends SceneTree
const Scene=preload("res://scenes/refuge_start.tscn")
const Settings=preload("res://scripts/ui/menu_settings.gd")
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
	var path:="user://combat-preferences-smoke.cfg"
	check(Settings.read_combat_mode(path)==1,"legacy defaults to mobile manual")
	check(Settings.write_combat_mode(2,path) and Settings.read_combat_mode(path)==2,"persist combat mode")
	check(Settings.write({"volume":67,"fullscreen":false},path) and Settings.read_combat_mode(path)==2,"volume setting does not erase combat")
	check(not Settings.write_combat_mode(3,path) and Settings.read_combat_mode(path)==2,"invalid combat mode rejected")
	var arena=Scene.instantiate()
	arena.checkpoints_enabled=false
	root.add_child(arena);current_scene=arena
	await settle()
	arena._toggle_menu(arena.pause_menu)
	await settle()
	var mode=arena.pause_menu._combat_option
	check(mode!=null and mode.item_count==3 and arena.pause_menu.panel.get_global_rect().encloses(mode.get_global_rect()),"3 visible combat options")
	mode.select(2);mode.item_selected.emit(2)
	check(arena.player.attack_mode==2,"actual auto mode selected")
	arena._close_panels()
	arena._set_combat_mode(1)
	Input.action_press("attack")
	await physics_frame
	check(arena.player._wants_basic_attack(),"holding attack requests basic swing")
	for i in 4:await physics_frame
	check(arena.player._wants_basic_attack(),"held action repeats without just pressed")
	Input.action_release("attack")
	check(not arena.player._wants_basic_attack(),"release stops requests")
	arena._toggle_menu(arena.pause_menu)
	await settle()
	check(arena.pause_menu._combat_option.selected==1,"pause reflects actual F3 setting")
	print("COMBAT_PREFERENCES: ",checks-fail,"/",checks)
	quit(int(fail>0))
