extends SceneTree
## Run with a disposable preferences file. Does not open a campaign or load a hero.
const Settings = preload("res://scripts/ui/menu_settings.gd")
const Graphics = preload("res://scripts/landscapes_c/graphics.gd")
const EditorPanel = preload("res://scripts/ui/graphics_panel.gd")
const Page = preload("res://scenes/front_menu/options.tscn")
const Radiance = preload("res://scripts/landscapes_c/radiance.gd")
const Strokes = preload("res://scripts/expeditions_c/skills/strokes.gd")
var failures := 0
var requests := []

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, text: String) -> void:
	if not ok:
		push_error(text)
		failures += 1

func _run() -> void:
	var path := "user://graphics-qa-%d.cfg" % Time.get_ticks_usec()
	var defaults := Settings.visual_defaults()
	var old := {"fps":90,"vsync":false,"density":25}
	check(Settings.write_combat_mode(2,path),"seed control preference")
	check(Settings.write_adventure(Settings.DEFAULTS,old,path),"legacy prefs")
	check(Settings.read_visual(path)==defaults.merged(old,true),"preserve old display")
	var custom := defaults.merged({"brightness":110,"flashes":25,"vsync":false,"fps":60},true)
	for profile in Graphics.PRESETS:
		var next := custom.merged(Graphics.PRESETS[profile],true)
		check(Settings.write_visual(Settings.DEFAULTS,next,path),"write "+profile)
		check(Settings.read_visual(path)==next,"round trip "+profile)
		check(Settings.read_combat_mode(path)==2,"keep controls")
	var before := Settings.read_visual(path)
	for invalid in [{"scale":0},{"brightness":1.0},{"fog":1},{"msaa":3},{"extra":1},{"density":-1},{"flashes":101}]:
		check(not Settings.write_visual(Settings.DEFAULTS,custom.merged(invalid,true),path),"reject invalid")
		check(Settings.read_visual(path)==before,"no partial write")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))

	var page := Page.instantiate()
	root.add_child(page)
	page.action_requested.connect(func(req): requests.append(req))
	var model := {"revision":1,"page":"options","status":"ready","options":{"master":80,"fullscreen":false,"graphics":custom},
		"capabilities":{"master":true,"fullscreen":true,"graphics":true}}
	check(page.configure(model),"title accepts visual options")
	var editor := page.find_child("GraphicsPanel",true,false) as EditorPanel
	check(editor != null,"graphics tab")
	if editor != null:
		editor._preset.item_selected.emit(0)
		check(editor.values().flashes==25 and editor.values().scale==67,"preset preserves flashes")
		check(model.options.graphics==custom and requests.is_empty(),"no implicit change")
		page.apply.pressed.emit()
		page.cancel.pressed.emit()
		check(requests.is_empty(),"cancel keeps draft private")
		page.apply.pressed.emit()
		page.confirm.pressed.emit()
		check(requests.size()==1 and requests[0]["values"].graphics==editor.values(),"one confirmed request")
	page.free()

	var env := Environment.new()
	env.fog_enabled = true
	Radiance.configure(env,"forest")
	var peak := env.glow_intensity
	var active := env.glow_enabled
	var light := defaults.merged(Graphics.PRESETS.Ligero,true)
	Graphics.environment(env,light)
	check(not env.fog_enabled and not env.glow_enabled,"reduced lighting")
	Graphics.environment(env,custom)
	Graphics.environment(env,custom)
	check(env.glow_enabled==active and is_equal_approx(env.glow_intensity,peak),"no cumulative glow")
	check(env.adjustment_enabled and env.fog_enabled,"restore fog, calibrate")
	var mat := StandardMaterial3D.new()
	Graphics.watch(mat)
	Graphics.apply(self,light)
	check(is_zero_approx(mat.normal_scale),"live relief off")
	var late := StandardMaterial3D.new()
	Graphics.watch(late)
	check(is_zero_approx(late.normal_scale),"new map inherits setting")
	var effect := Strokes.new()
	root.add_child(effect)
	effect.start_frame()
	Graphics.apply(self,custom)
	check(is_equal_approx(mat.normal_scale,0.78) and is_equal_approx(late.normal_scale,0.78),"live relief on")
	var dye := effect.material_override as ShaderMaterial
	check(is_equal_approx(dye.get_shader_parameter("flash_gain"),0.25),"flash gain")
	effect.free()
	Graphics.apply(self,defaults)
	print("Graphics failures ",failures)
	quit(1 if failures else 0)
