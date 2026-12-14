extends Button
## A private, on-demand world. No permanent 3D render loop in the backpack.
const Arsenal = preload("res://scripts/expeditions_c/arsenal.gd")
var _viewport: SubViewport
var _pivot: Node3D
var _path := ""
var _piece: Node3D

func _ready() -> void:
	hide()
	custom_minimum_size = Vector2(92, 88)
	pressed.connect(_turn)
	visibility_changed.connect(_redraw)

func _setup() -> void:
	_viewport = SubViewport.new()
	_viewport.size = Vector2i(216,216)
	_viewport.transparent_bg = true
	_viewport.own_world_3d = true
	_viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	_viewport.msaa_3d = Viewport.MSAA_2X
	add_child(_viewport)
	_pivot = Node3D.new()
	_viewport.add_child(_pivot)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.position.z = 4
	camera.size = 2.25
	camera.environment = Environment.new()
	camera.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	camera.environment.ambient_light_color = Color("#b3c5e8")
	camera.environment.ambient_light_energy = .75
	_viewport.add_child(camera)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-34, -38, 0)
	light.light_energy = 2.3
	_viewport.add_child(light)
	var image := TextureRect.new()
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	add_child(image)
	image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	image.texture = _viewport.get_texture()

func display(spec: Dictionary) -> bool:
	var next_path := str(spec.get("path", ""))
	if next_path == _path:
		return visible
	_path = next_path
	hide()
	if is_instance_valid(_piece):
		_piece.hide()
		_piece.queue_free()
		_piece = null
	if _path.is_empty():
		return false
	var scene := Arsenal.scene(_path)
	if scene == null:
		return false
	if _viewport == null:
		_setup()
	_piece = scene.instantiate() as Node3D
	_pivot.add_child(_piece)
	# Each arsenal GLB has exactly one mesh, possibly the scene root.
	var mesh := _piece as MeshInstance3D
	if mesh == null:
		var meshes := _piece.find_children("*","MeshInstance3D",true,false)
		if meshes.is_empty():
			return false
		mesh = meshes[0] as MeshInstance3D
	_pivot.transform = Transform3D.IDENTITY
	var bounds := (_pivot.global_transform.affine_inverse() * mesh.global_transform) * mesh.get_aabb()
	_piece.position -= bounds.get_center()
	_pivot.scale = Vector3.ONE * (2.0 / maxf(.01, bounds.size.length()))
	_pivot.rotation.y = .32
	tooltip_text = str(spec.label) + " · Pulsá para girar el modelo"
	show()
	_redraw()
	return true

func _turn() -> void:
	if visible and _pivot != null:
		_pivot.rotation.y += PI*.25
		_redraw()

func _redraw() -> void:
	if is_visible_in_tree() and _viewport != null:
		_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
