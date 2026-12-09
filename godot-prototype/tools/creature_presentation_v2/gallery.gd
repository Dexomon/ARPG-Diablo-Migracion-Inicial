extends SceneTree
# Independent gallery: no gameplay, AI, collisions, or save writes.
const Presentation = preload("res://scripts/presentation_v2/creatures/creature_presentation.gd")
var gallery := Node3D.new()
var actors: Array[Node3D] = []
var start_ms := 0
var phase := -1

func _initialize() -> void:
	call_deferred("_build")

func _build() -> void:
	root.add_child(gallery)
	var api := Presentation.new()
	var ids := ["forest-wolf", "forest-wolfdark", "forest-archer", "forest-treant",
		"forest-cultist", "ash-scorp", "ash-bat", "ash-ogre", "frost-frostwolf",
		"frost-wraith", "citadel-knight", "abyss-lavaImp", "forest-slime", "ash-archerS", "ash-mage"]
	var floor := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(20, 13)
	floor.mesh = plane
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("#393a3c")
	floor.material_override = material
	gallery.add_child(floor)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-52, -35, 0)
	light.light_energy = 1.45
	gallery.add_child(light)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-35, 135, 0)
	fill.light_energy = 0.65
	gallery.add_child(fill)
	var camera := Camera3D.new()
	gallery.add_child(camera)
	camera.position = Vector3(10, 15, 17)
	camera.look_at(Vector3(0, 0.7, 0))
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 18.0
	camera.current = true
	for i in range(ids.size()):
		var actor := api.build_preview(ids[i], 0)
		if actor == null:
			continue
		gallery.add_child(actor)
		actor.position = Vector3((float(i % 5) - 2.0) * 3.3, 0.0, (floorf(float(i) / 5.0) - 1.0) * 3.4)
		actors.append(actor)
		var label := Label3D.new()
		label.text = ids[i]
		label.font_size = 32
		label.pixel_size = 0.009
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		label.position = Vector3(0, 0.04, 1.6)
		actor.add_child(label)
	start_ms = Time.get_ticks_msec()
	process_frame.connect(_tick)
	if DisplayServer.get_name() == "headless":
		await process_frame
		var missing := actors.filter(func(actor: Node3D) -> bool: return actor.get_meta("fallback", true)).size()
		print("CREATURE_GALLERY ", actors.size(), " previews; fallback=", missing)
		quit(0 if actors.size() == ids.size() and missing == 0 else 1)

func _tick() -> void:
	var next := int(float(Time.get_ticks_msec() - start_ms) / 2400.0) % 3
	if next != phase:
		phase = next
		for actor in actors:
			Presentation.play_preview(actor, ["idle", "walk", "attack"][phase])
