extends SceneTree
## Run in the imported project, with and without --no-bloom.
const Radiance = preload("res://scripts/landscapes_c/radiance.gd")
const Presentation = preload("res://scripts/world_presentation_view/view.gd")
const Strokes = preload("res://scripts/expeditions_c/skills/strokes.gd")
const ExitPortal = preload("res://scripts/world/dungeon_portal.gd")
var failures := 0

func _initialize() -> void:
	call_deferred("_run")

func check(ok: bool, label: String) -> void:
	if not ok:
		push_error(label)
		failures += 1

func _run() -> void:
	var enabled := "--no-bloom" not in OS.get_cmdline_user_args()
	var world := WorldEnvironment.new()
	root.add_child(world)
	var base := Environment.new()
	Radiance.configure(base)
	world.environment = base
	check(base.glow_enabled==enabled,"base glow")
	for biome in Radiance.PROFILES:
		if biome=="base": continue
		var env := Presentation.make_environment(biome)
		var fog := env.fog_density
		var ambient := env.ambient_light_color
		Radiance.configure(env,biome)
		world.environment = env
		var recipe: Array = Radiance.PROFILES[biome]
		check(env.glow_enabled==enabled and is_zero_approx(env.glow_bloom),biome+" selective")
		check(is_equal_approx(env.glow_hdr_threshold,recipe[0]),biome+" threshold")
		check(is_equal_approx(env.glow_hdr_scale,recipe[1]),biome+" transition")
		check(is_equal_approx(env.glow_intensity,recipe[2]),biome+" intensity")
		check(is_equal_approx(env.glow_hdr_luminance_cap,recipe[3]),biome+" ceiling")
		check(env.fog_density==fog and env.ambient_light_color==ambient,biome+" unchanged palette")
		world.environment = base
		check(world.environment.glow_enabled==enabled,biome+" return")
	var portal := ExitPortal.new()
	root.add_child(portal)
	var low: StandardMaterial3D = portal._ring.material_override
	portal.set_unlocked(true)
	var high: StandardMaterial3D = portal._ring.material_override
	check(high.emission_energy_multiplier>low.emission_energy_multiplier,"accessible exit")
	var stage := Strokes.new()
	root.add_child(stage)
	stage.start_frame()
	stage.stroke(Vector3.ZERO,Vector3.RIGHT,.1,Color.CYAN)
	stage.finish_frame()
	check(stage.multimesh.visible_instance_count==1 and stage.material_override is ShaderMaterial,"one stroke")
	stage.free()
	portal.free()
	world.free()
	print("Radiance failures: ",failures)
	quit(1 if failures else 0)
