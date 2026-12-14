extends SubViewportContainer
## Un único modelo original, nunca se carga para una entrada oculta.
const Assets := preload("res://scripts/asset_core/asset_catalog.gd")
var _viewport: SubViewport
var _stage: Node3D
var _camera: Camera3D
var _model: Node3D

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
	if is_instance_valid(_model):
		_stage.remove_child(_model)
		_model.free()
	_model=null
	hide()

func show_creature(id: String) -> bool:
	_ensure()
	clear()
	var a:=Assets.creature_asset(id)
	if a.is_empty() or not a.available or not a.resourcePath.begins_with(Assets.PREFIX) or not ResourceLoader.exists(a.resourcePath,"PackedScene"):
		return false
	var packed:=load(a.resourcePath) as PackedScene
	if packed==null:
		return false
	var model:=packed.instantiate()
	if not model is Node3D:
		model.free()
		return false
	_model=model
	_stage.add_child(_model)
	_model.rotation.y=a.forwardYaw
	_model.scale=Vector3.ONE*a.scale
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
	var center:=bounds.get_center()
	var span:=maxf(bounds.size.x,maxf(bounds.size.y,bounds.size.z))
	_camera.size=maxf(0.1,span*1.75)
	_camera.position=center+Vector3(0.8,0.42,1.0)*maxf(1.0,span*2.4)
	_camera.look_at(center)
	_camera.far=maxf(100.0,span*8)
	show()
	return true

func has_model() -> bool:
	return is_instance_valid(_model)

func _bounds(node: Node, out: Array[AABB]) -> void:
	if node is MeshInstance3D and node.mesh!=null:
		out.append(node.global_transform*node.get_aabb())
	if node is AnimationPlayer:
		node.stop()
		node.active=false
	for child in node.get_children():
		_bounds(child,out)
