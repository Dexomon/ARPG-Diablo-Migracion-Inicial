extends SceneTree
## Run with --no-save; all file fixtures live outside the real class directories.
const Summary = preload("res://scripts/ui/profile_summary.gd")
const Settings = preload("res://scripts/ui/menu_settings.gd")
const Classes = preload("res://scripts/character/class_catalog.gd")
const Store = preload("res://scripts/character/profile_store.gd")
const Profile = preload("res://scripts/character/character_profile.gd")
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
	if "--no-save" not in OS.get_cmdline_user_args():
		push_error("Use --no-save for isolated test.")
		quit(2)
		return
	var suffix := Crypto.new().generate_random_bytes(8).hex_encode()
	var folder := "user://menu-test-"+suffix
	var cfg := folder.path_join("prefs.cfg")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(folder))
	verify(Settings.read(cfg) == Settings.DEFAULTS,"missing settings use defaults")
	verify(not Settings.write({"volume":101,"fullscreen":false},cfg),"invalid volume rejected")
	verify(Settings.write({"volume":37,"fullscreen":true},cfg) and Settings.read(cfg) == {"volume":37,"fullscreen":true},"settings round trip")
	var raw := ConfigFile.new()
	raw.set_value("audio","master",-50)
	raw.set_value("display","fullscreen",1)
	raw.save(cfg)
	verify(Settings.read(cfg) == Settings.DEFAULTS,"invalid setting types fall back")
	var arena = load("res://scenes/refuge_start.tscn").instantiate()
	root.add_child(arena)
	current_scene = arena
	await physics_frame
	verify(arena.calibrated and arena.in_refuge,"fixture is actual calibrated refuge")
	var store = Store.new()
	store.directory = Classes.profile_directory(folder,Classes.DEFAULT)
	var profile := Profile.capture(arena.player.progression,arena.inventory,arena.workshop,arena.next_difficulty,arena.paragon)
	verify(store.save(profile),"real fixture checkpoint")
	var bytes := FileAccess.get_file_as_bytes(store.directory.path_join("profile_0.json"))
	var corrupted = Store.new()
	corrupted.directory = Classes.profile_directory(folder,"cazador")
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(corrupted.directory))
	var f := FileAccess.open(corrupted.directory.path_join("profile_0.json"),FileAccess.WRITE)
	f.store_string("invalid checkpoint")
	f.close()
	var wrong = Store.new()
	wrong.directory = Classes.profile_directory(folder,"asesino")
	verify(wrong.save(profile),"checksum-valid wrong class fixture")
	var data := Summary.inspect(folder,true,true)
	verify(data.size() == 7 and data.guerrero.status == "saved" and data.guerrero.level == 1,"valid reconstructed profile summary")
	verify(data.cazador.status == "blocked" and data.asesino.status == "blocked" and data.arcanista.status == "new","corrupt, foreign and missing checkpoints distinguished")
	verify(FileAccess.get_file_as_bytes(store.directory.path_join("profile_0.json")) == bytes,"profile inspection never rewrites save")
	var disposable := Summary.inspect(folder,false,true)
	verify(disposable.values().all(func(v): return v.status == "disposable"),"disposable mode never uses checkpoints")
	verify(Summary.inspect(folder,true,false).values().all(func(v):return v.status == "unavailable"),"missing calibrated core unavailable")
	arena._toggle_menu(arena.pause_menu)
	verify(paused and arena.pause_menu.panel.visible and arena.player.inventory_open and not arena.player.can_process(),"pause menu freezes simulation")
	arena.pause_menu._return.pressed.emit()
	verify(paused and arena.pause_menu._pending and current_scene == arena,"return requires explicit confirmation")
	arena.pause_menu._resume.pressed.emit()
	verify(not paused and not arena.pause_menu.panel.visible,"resume releases owned pause")
	arena._toggle_menu(arena.pause_menu)
	verify(not arena.pause_menu._pending and arena.pause_menu._save.disabled,"reopening cancels pending return; no save in disposable mode")
	arena._toggle_menu(arena.inventory_panel)
	verify(paused and not arena.pause_menu.panel.visible and arena.inventory_panel.panel.visible,"pause menu and inventory mutually exclusive")
	arena._close_panels()
	arena._toggle_menu(arena.pause_menu)
	arena.pause_menu._return.pressed.emit()
	arena.pause_menu._return.pressed.emit()
	await process_frame
	await process_frame
	await process_frame
	var title = current_scene
	verify(is_instance_valid(title) and title.scene_file_path.ends_with("start_menu.tscn") and not paused,"confirmed title return releases pause and changes scene")
	if not is_instance_valid(title) or not title.scene_file_path.ends_with("start_menu.tscn"):
		quit(1)
		return
	verify(title._cards.size() == 7 and title._tabs.get_tab_count() == 3,"seven cards, options and help")
	title._cards["arcanista"].pressed.emit()
	verify(title.selected == "arcanista" and title._hero.text == "Arcanista" and not title._launch.disabled,"class card selects and shows detail")
	title._select("not-a-class")
	verify(title.selected == "arcanista","unknown class ignored")
	for size in [Vector2i(1280,720),Vector2i(960,540)]:
		root.size = size
		await process_frame
		await process_frame
		verify(title.get_global_rect().size.x <= root.get_visible_rect().size.x and title.get_global_rect().size.y <= root.get_visible_rect().size.y,"title fits viewport "+str(size))
	title._tabs.current_tab = 0
	title._launch.pressed.emit()
	await process_frame
	await process_frame
	await process_frame
	var active = current_scene
	verify(is_instance_valid(active) and active.scene_file_path.ends_with("refuge_start.tscn") and active.selected_class == "arcanista" and active.in_refuge,"play enters refuge as selected class")
	if is_instance_valid(active):
		Input.action_press("close_menu")
		await process_frame
		await process_frame
		Input.action_release("close_menu")
		verify(paused and active.pause_menu.panel.visible,"Escape opens pause menu")
		active._close_panels()
		verify(not paused,"closing Escape panel resumes")
	# Only remove explicitly created fixtures; never touch any actual profile.
	for file in [cfg,store.directory.path_join("profile_0.json"),corrupted.directory.path_join("profile_0.json"),wrong.directory.path_join("profile_0.json")]:
		DirAccess.remove_absolute(file)
	for dir in [corrupted.directory,wrong.directory,folder]:
		DirAccess.remove_absolute(dir)
	print("START_MENU: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
