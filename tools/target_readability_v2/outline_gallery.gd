extends SceneTree
# Separate QA room, no runtime movement, damage or save actions.
const Visual = preload("res://scripts/visual.gd")
const Assets = preload("res://scripts/asset_core/asset_catalog.gd")
const Creatures = preload("res://scripts/presentation_v2/creatures/creature_presentation.gd")
const Outline = preload("res://scripts/presentation_v2/target_readability/outline_preview.gd")
var world := Node3D.new()
var controller := Outline.new()
var camera := Camera3D.new()
var actors: Array[Node3D] = []
var selected := 0
var candidate := false
var palette := 0
var camera_mode := 0
var wall: MeshInstance3D
var label := Label.new()
var last_keys := {}

func _initialize() -> void:
	call_deferred("_build")

func _block(p: Vector3, size: Vector3, color: Color) -> MeshInstance3D:
	var mesh := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	mesh.mesh = box
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	mesh.material_override = material
	world.add_child(mesh)
	mesh.position = p
	return mesh

func _actor(path: String, front: bool, name: String, i: int) -> void:
	var actor := Visual.new()
	world.add_child(actor)
	actor.setup(path, Color("#a09a8e"), 0.35, 1.6, front)
	actor.position = Vector3((float(i % 5) - 2.0) * 2.35, 0.0, (floorf(float(i) / 5.0) - 1.0) * 2.7)
	actor.set_meta("qa_label", name)
	actor.play("walk")
	actors.append(actor)

func _build() -> void:
	root.add_child(world)
	world.add_child(controller)
	controller.configure(world)
	_block(Vector3(-4.5, -0.14, 0), Vector3(9, 0.2, 12), Color("#302d36"))
	_block(Vector3(4.5, -0.14, 0), Vector3(9, 0.2, 12), Color("#b5aa94"))
	wall = _block(Vector3(0, 0.8, 1.3), Vector3(2.5, 1.6, 0.4), Color("#56565d"))
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-50, -25, 0)
	key.light_energy = 1.3
	world.add_child(key)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-35, 140, 0)
	fill.light_energy = 0.6
	world.add_child(fill)
	world.add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.rotation_degrees.x = -50.0
	camera.position = Vector3(0, 10, 8.39)
	camera.size = 13.0
	camera.current = true
	for cls in Assets.CLASSES:
		var asset := Assets.class_asset(cls)
		_actor(asset.resourcePath, true, cls, actors.size())
	var creatures := Creatures.new()
	for id in ["forest-wolf", "ash-scorp", "ash-bat", "frost-golem", "citadel-knight", "abyss-lavaImp", "forest-slime"]:
		var asset := creatures.resolve(id)
		_actor(asset.get("resourcePath", ""), asset.get("sourceFrontX", false), id, actors.size())
	_actor("", false, "fallback", actors.size())
	var canvas := CanvasLayer.new()
	root.add_child(canvas)
	canvas.add_child(label)
	label.position = Vector2(12, 12)
	label.add_theme_font_size_override("font_size", 16)
	_apply()
	process_frame.connect(_tick)
	if DisplayServer.get_name() == "headless":
		await process_frame
		print("OUTLINE_GALLERY ", actors.size())
		quit(0 if actors.size() == 15 else 1)

func _pressed(key: Key) -> bool:
	var down := Input.is_physical_key_pressed(key)
	var old: bool = last_keys.get(key, false)
	last_keys[key] = down
	return down and not old

func _tick() -> void:
	var changed := false
	if _pressed(KEY_RIGHT):
		selected = (selected + 1) % actors.size()
		changed = true
	if _pressed(KEY_LEFT):
		selected = (selected + actors.size() - 1) % actors.size()
		changed = true
	if _pressed(KEY_1):
		candidate = not candidate
		changed = true
	if _pressed(KEY_2):
		palette = (palette + 1) % 3
		changed = true
	if _pressed(KEY_3):
		camera_mode = 1 - camera_mode
		camera.size = 18.0 if camera_mode else 13.0
		changed = true
	if _pressed(KEY_4):
		wall.visible = not wall.visible
		changed = true
	if changed:
		_apply()
	if _pressed(KEY_ESCAPE):
		quit()

func _apply() -> void:
	controller.clear()
	for actor in actors:
		actor.call("set_selected", false)
	var name: String = ["amber", "cyan", "dark"][palette]
	controller.set_style(name, 0.055)
	if candidate:
		controller.set_target(actors[selected])
	else:
		actors[selected].call("set_selected", true)
	label.text = "Flechas: objetivo · 1: original/candidato · 2: contraste · 3: cámara 13/18 · 4: muro · Esc: salir\n%s | %s | cámara %.0f | %s" % [actors[selected].get_meta("qa_label"), "candidato " + name if candidate else "original", camera.size, "muro visible" if wall.visible else "muro oculto"]
