extends SubViewportContainer
## Un único modelo original, nunca se carga para una entrada oculta.
const Registry = preload("res://scripts/presentation_v2/creatures/creature_presentation.gd")
const Assets := preload("res://scripts/asset_core/asset_catalog.gd")
var _viewport: SubViewport
var _stage: Node3D
var _camera: Camera3D
var _model: Node3D
var _center := Vector3.ZERO
var _span := 1.0
var _angle := 0.0
var _zoom := 1.0
var _rest: Dictionary = {}

func _ready() -> void:
	_ensure()

func _ensure() -> void:
	if is_instance_valid(_viewport):
		return
	stretch=true
	custom_minimum_size=Vector2(250,180)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	_viewport=SubViewport.new()
	_viewport.size=Vector2i(300,220)
	_viewport.own_world_3d=true
	_viewport.render_target_update_mode=SubViewport.UPDATE_WHEN_VISIBLE
	add_child(_viewport)
	_stage=Node3D.new()
	_viewport.add_child(_stage)
	var env:=WorldEnvironment.new()
	env.environment=Environment.new()
	env.environment.background_mode=Environment.BG_COLOR
	env.environment.background_color=Color("#0a1915")
	_viewport.transparent_bg = true
	env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color=Color("#c9bca8")
	env.environment.ambient_light_energy=0.8
	_stage.add_child(env)
	_camera=Camera3D.new()
	_camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	_camera.current=true
	_stage.add_child(_camera)
	var light:=DirectionalLight3D.new()
	light.rotation_degrees=Vector3(-45,-35,0)
	light.light_energy=0.9
	_stage.add_child(light)

func clear() -> void:
	_rest.clear()
	if is_instance_valid(_model):
		_stage.remove_child(_model)
		_model.free()
	_model=null
	if is_instance_valid(_viewport): _viewport.render_target_update_mode = SubViewport.UPDATE_DISABLED
	hide()

func show_creature(id: String) -> bool:
	_ensure()
	clear()
	var a:=Assets.creature_asset(id)
	if a.is_empty() or not a.available or not a.resourcePath.begins_with(Assets.PREFIX) or not ResourceLoader.exists(a.resourcePath,"PackedScene"):
		return false
	return _mount(a.resourcePath,a.forwardYaw,a.scale)

# Called exclusively for the checked, unlocked ID selected by Collection.
func show_field(id: String, registry: Registry) -> bool:
	_ensure()
	var record: Dictionary = registry.resolve(id,0)
	if record.is_empty() or record.get("creatureId","")!=id: return false
	var path: String = preload("res://scripts/bestiary_c/look.gd").resolve(record.resourcePath)
	if path.get_base_dir()!="res://assets/edran_bestiary_c" or not path.ends_with(".glb"): return false
	return _mount(path,-PI/2.0 if record.sourceFrontX else 0.0,record.scale)

func _mount(path: String, yaw: float, scale_factor: float) -> bool:
	var packed:=load(path) as PackedScene
	if packed==null:
		return false
	var model:=packed.instantiate()
	if not model is Node3D:
		model.free()
		return false
	clear()
	_model=model
	_stage.add_child(_model)
	_model.rotation.y=yaw
	_model.scale=Vector3.ONE*scale_factor
	var boxes: Array[AABB]=[]
	_bounds(_model,boxes)
	if boxes.is_empty():
		clear()
		return false
	var bounds:=boxes[0]
	for box in boxes:
		bounds=bounds.merge(box)
	if not bounds.position.is_finite() or not bounds.size.is_finite() or bounds.size.length()<0.001 or bounds.size.length()>1000:
		clear()
		return false
	_center = bounds.get_center()
	_span = maxf(bounds.size.x,maxf(bounds.size.y,bounds.size.z))
	_angle = atan2(.8,1.0)
	_zoom = 1.0
	_camera.far = maxf(100.0,_span*8)
	orbit(0.0,0.0)
	_viewport.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	show()
	return true

func orbit(turn: float, magnify: float) -> void:
	if not has_model(): return
	_angle = wrapf(_angle+turn,-PI,PI)
	_zoom = clampf(_zoom+magnify,.7,2.0)
	_camera.size = maxf(.1,_span*1.75/_zoom)
	_camera.position = _center+Vector3(sin(_angle),.32,cos(_angle))*maxf(1.0,_span*3.0)
	_camera.look_at(_center)

func animator() -> AnimationPlayer:
	if not has_model(): return null
	return Registry.animation_player(_model)

func restore_pose() -> void:
	# A fall and a walk need not key the same joints.
	for joint: Node3D in _rest:
		joint.transform = _rest[joint]

func has_model() -> bool:
	return is_instance_valid(_model)

func _bounds(node: Node, out: Array[AABB]) -> void:
	if node is Node3D: _rest[node] = node.transform
	if node is MeshInstance3D and node.mesh!=null:
		out.append(node.global_transform*node.get_aabb())
	if node is AnimationPlayer:
		node.stop()
		node.active=false
	for child in node.get_children():
		_bounds(child,out)
