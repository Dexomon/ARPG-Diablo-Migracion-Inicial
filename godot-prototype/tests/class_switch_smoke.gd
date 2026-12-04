extends SceneTree
const Classes = preload("res://scripts/character/class_catalog.gd")
var checks := 0
var failures := 0
func verify(ok: bool, label: String) -> void:
	checks += 1
	if ok: print("PASS: " + label)
	else:
		failures += 1
		push_error("FAIL: " + label)
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	if "--no-save" not in OS.get_cmdline_user_args():
		push_error("Use --no-save: this smoke exercises actual scene reloads.")
		quit(1)
		return
	ProjectSettings.set_setting("edran/calibrated_combat",true)
	ProjectSettings.set_setting("edran/session_class","guerrero")
	change_scene_to_file("res://scenes/arena.tscn")
	await scene_changed
	await physics_frame
	var arena = current_scene
	verify(arena.calibrated and arena.selected_class == "guerrero" and not arena._save_allowed,"initial disposable warrior")
	var panel = arena.class_panel
	Input.action_press("character_select")
	await process_frame
	await process_frame
	Input.action_release("character_select")
	verify(panel.panel.visible and arena.player.inventory_open,"N opens selector and gates controls")
	var select_index := 1
	panel.options.select(select_index)
	panel._selection(select_index)
	panel._confirm()
	verify(not arena._changing_class,"no reload before second click")
	panel._confirm()
	await scene_changed
	await physics_frame
	arena = current_scene
	verify(arena.selected_class == "cazador" and arena.player.character_class == "cazador" and not arena._save_allowed,"confirmed class change reloads actual arena")
	verify(arena.player.skill_ids == ["hunter_shot","hunter_volley"] and not arena.class_panel.panel.visible,"new class controls and closed panel")
	arena.player.set_physics_process(false)
	for mob in get_nodes_in_group("enemies"): mob.set_physics_process(false)
	verify(not arena.switch_character("fake") and not arena.switch_character("cazador"),"invalid or current class cannot reload")
	verify(arena.switch_character("paladín"),"exact accented class can reload")
	await scene_changed
	await physics_frame
	verify(current_scene.selected_class == "paladín" and current_scene.player.character_class == "paladín","paladin identity through actual reload")
	ProjectSettings.set_setting("edran/session_class","guerrero")
	print("CLASS_SWITCH: ",checks-failures,"/",checks)
	quit(1 if failures else 0)
