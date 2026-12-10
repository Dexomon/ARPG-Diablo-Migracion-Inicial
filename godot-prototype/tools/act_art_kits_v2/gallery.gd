extends SceneTree
const Kit = preload("res://scripts/presentation_v2/world/act_art_kit.gd")
var kit := Kit.new()
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	var world := Node3D.new()
	root.add_child(world)
	var camera := Camera3D.new()
	world.add_child(camera)
	camera.position = Vector3(23,43,48)
	camera.look_at(Vector3(23,0,0))
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 65
	camera.current = true
	var env := WorldEnvironment.new()
	env.environment = kit.make_environment(0)
	world.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52,-35,0)
	sun.light_energy = 0.85
	world.add_child(sun)
	for act in range(5):
		var style := kit.act_style(act)
		var items := []
		for i in range(style.kitIds.size()):
			items.append({"id":"demo/%d/%d"%[act,i],"kitId":style.kitIds[i],
				"position":Vector3(i%6*7,0,act*9 + floori(float(i)/6.0)*4)})
		# Independent sample rows, not region geometry.
		var sector := kit.build_sector(items,[],0)
		if sector != null:
			world.add_child(sector)
			print("ACT ",act," ",sector.get_meta("report"))
	if "--quit" in OS.get_cmdline_user_args():
		await process_frame
		world.queue_free()
		await process_frame
		kit.clear()
		quit()
