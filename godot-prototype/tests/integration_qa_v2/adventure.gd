extends SceneTree
## Isolated QA for the assembled project. No player save or live preference writes.
const Settings = preload("res://scripts/ui/menu_settings.gd")
const Pause = preload("res://scripts/ui/pause_menu.gd")
const Waypoints = preload("res://scenes/waypoint_view/waypoint_view.tscn")
const Fixture = preload("res://tests/waypoint_view/fixture.gd")
const Journal = preload("res://scripts/campaign_view/journal.gd")
const Expedition = preload("res://scripts/expeditions_c/expedition_menu.gd")
const Landscape = preload("res://scripts/landscapes_c/landscape.gd")
var failures := 0
var checks := 0
var requests := []

func _initialize() -> void:
	call_deferred("_run")

func check(condition: bool, message: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		push_error(message)

func _settings() -> void:
	var path := "user://adventure-qa-%d.cfg" % Time.get_ticks_usec()
	var basic := {"volume":0,"fullscreen":false}
	var display := {"fps":90,"density":25,"vsync":false}
	check(Settings.read_display(path)==Settings.DISPLAY_DEFAULTS,"legacy defaults")
	check(Settings.write_combat_mode(2,path),"seed independent combat preference")
	check(Settings.write_adventure(basic,display,path),"save five values")
	check(Settings.read(path)==basic and Settings.read_display(path)==display,"round trip")
	check(Settings.write(Settings.DEFAULTS,path),"title write")
	check(Settings.read_display(path)==display and Settings.read_combat_mode(path)==2,"no discarded keys")
	for invalid in [{"fps":-1},{"density":125},{"density":50.0},{"vsync":1}]:
		check(not Settings.write_adventure(basic,display.merged(invalid,true),path),"invalid option")
	check(Settings.read(path)==Settings.DEFAULTS and Settings.read_display(path)==display,"unchanged after rejection")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

func _run() -> void:
	_settings()
	var menu := Pause.new()
	root.add_child(menu)
	menu.toggle()
	await process_frame
	menu._settings_button.pressed.emit()
	await process_frame
	check(menu._options.is_visible_in_tree() and not menu._home.visible,"options replace home")
	menu._options._defaults()
	check(menu.back_to_pause() and menu.panel.visible and menu._home.visible,"cancel stays paused")
	check(not menu.back_to_pause(),"second cancel belongs to arena")
	menu.free()

	var sheet = Waypoints.instantiate()
	sheet.configure(Fixture.authority())
	root.add_child(sheet)
	sheet.action_requested.connect(func(intent): requests.append(intent))
	await process_frame
	sheet.select_waypoint("waypoint/f1")
	sheet._travel.pressed.emit()
	check(sheet._pending=="travel" and requests.is_empty(),"first click only arms travel")
	sheet._choose_act(0)
	check(sheet._pending.is_empty() and sheet._travel.disabled,"act change disarms hidden destination")
	sheet._filter.select(2)
	sheet._filter.item_selected.emit(2)
	for row in sheet._rows.values():
		check(sheet._buttons[row.waypoint.id].visible==row.allowed,"filter matches authority")
	sheet.select_waypoint("waypoint/c0")
	check(sheet._filter.selected==0 and sheet._travel.disabled,"inspect an unsupported map point")
	check(requests.is_empty(),"browsing never emits travel")
	sheet.free()

	var journal := Journal.new()
	root.add_child(journal)
	var service := {"id":"mercader-shop","available":true,"revision":8}
	journal.configure(func(): return {"chapterId":0,"quests":[],"services":[service],"dialogue":{}},
		func(intent):
			requests.append(intent)
			return true)
	journal.toggle()
	await process_frame
	check(journal._journal.visible and not journal._tabs.visible,"shopkeeper focuses the conversation")
	journal._journal.button_pressed = true
	check(journal._tabs.visible,"quest tabs remain reachable")
	journal._journal.button_pressed = false
	var button := journal.panel.find_child("Action_service_mercader-shop",true,false) as Button
	button.pressed.emit()
	button.pressed.emit()
	check(requests==[{"id":"mercader-shop","revision":8,"kind":"service"}],"single service intent")
	journal.free()

	var overlay := Expedition.new()
	root.add_child(overlay)
	overlay._open_options()
	check(paused and overlay._frame.has_node("AdventureOptions"),"expedition options retain pause")
	overlay.close()
	check(not paused,"expedition owner restores pause")
	overlay.free()
	var layer := Landscape.new()
	root.add_child(layer)
	var mesh := MultiMesh.new()
	mesh.mesh = QuadMesh.new()
	mesh.instance_count = 124
	layer._veils.append(mesh)
	for amount in Settings.DENSITIES:
		call_group(Settings.WEATHER_GROUP,&"set_ambient_density",amount)
		check(mesh.visible_instance_count==roundi(1.24*amount),"live density")
	layer.free()
	print("ADVENTURE ",checks-failures,"/",checks)
	quit(int(failures>0))
