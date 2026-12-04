extends SceneTree
## Integration: real checkpoint writes only to a fresh, explicitly isolated XDG root.
const Store = preload("res://scripts/character/profile_store.gd")
const Classes = preload("res://scripts/character/class_catalog.gd")
var checks := 0
var failures := 0
func verify(ok: bool, caption: String) -> void:
	checks += 1
	if ok: print("PASS: "+caption)
	else:
		failures += 1
		push_error("FAIL: "+caption)
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var root_path := Store.new().directory
	var isolation := OS.get_environment("XDG_DATA_HOME")
	if OS.get_name() != "Linux" or not isolation.get_file().begins_with("edran-menu-save-test-") or not "--isolated-menu-test" in OS.get_cmdline_user_args() or DirAccess.dir_exists_absolute(root_path):
		push_error("Use fresh XDG_DATA_HOME ending in edran-menu-save-test-<unique> and --isolated-menu-test.")
		quit(2)
		return
	var title = load("res://scenes/start_menu.tscn").instantiate()
	root.add_child(title)
	current_scene = title
	await process_frame
	verify(title.summaries.values().all(func(s): return s.status == "new"),"fresh actual title has seven new profiles")
	title._select("paladín")
	title._launch.pressed.emit()
	for i in 3: await process_frame
	var arena = current_scene
	verify(is_instance_valid(arena) and arena.selected_class == "paladín" and arena.in_refuge and arena._save_allowed,"new paladin launches calibrated refuge")
	if not is_instance_valid(arena) or not arena.scene_file_path.ends_with("refuge_start.tscn"):
		quit(1)
		return
	arena.player.progression.grant("menu-test",1000)
	var before := int(arena.player.progression.snapshot().totalXp)
	arena._toggle_menu(arena.pause_menu)
	arena.pause_menu._save.pressed.emit()
	var store = Store.new()
	store.directory = Classes.profile_directory(root_path,"paladín")
	verify(store.candidates().size() == 1,"pause save wrote class-specific checkpoint")
	arena._save_blocked = true
	arena.pause_menu._return.pressed.emit()
	arena.pause_menu._return.pressed.emit()
	verify(current_scene == arena and paused and not arena.pause_menu._pending,"blocked save rejects return, scene and pause preserved")
	arena._save_blocked = false
	arena.pause_menu._return.pressed.emit()
	arena.pause_menu._return.pressed.emit()
	for i in 3: await process_frame
	title = current_scene
	verify(is_instance_valid(title) and title.scene_file_path.ends_with("start_menu.tscn") and not paused,"save and return actually enters title")
	if not is_instance_valid(title) or not title.scene_file_path.ends_with("start_menu.tscn"):
		quit(1)
		return
	verify(title.selected == "paladín" and title.summaries["paladín"].status == "saved" and title._launch.text == "Continuar aventura","actual saved profile marked continue")
	verify(title.summaries.guerrero.status == "new","other class stays independent")
	title._tabs.current_tab = 1
	title._volume.value = 41
	title._fullscreen.button_pressed = false
	title._apply_settings.pressed.emit()
	verify(title.settings.volume == 41 and title.Settings.read().volume == 41 and is_equal_approx(AudioServer.get_bus_volume_db(0),linear_to_db(.41)),"options apply and persist actual master volume")
	title._tabs.current_tab = 0
	title._launch.pressed.emit()
	for i in 3: await process_frame
	arena = current_scene
	verify(is_instance_valid(arena) and arena.selected_class == "paladín" and int(arena.player.progression.snapshot().totalXp) == before and arena.in_refuge,"continue reconstructs exact XP and returns to refuge")
	print("START_MENU_SAVE: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
