extends Node3D
## Disposable physical exploration tool. No live character, loot, save or travel.
const View=preload("res://scripts/world/region_v2_view.gd")
const Fixture=preload("res://scripts/world_v2/integration_fixtures/world_fixture.gd")
const World=preload("res://scripts/world_v2/world_catalog.gd")
const Hubs=preload("res://scripts/world_v2/layout/hub_links/hub_layout.gd")
var _view:View
var _actor:CharacterBody3D
var _camera:Camera3D
var _choice:OptionButton
var _seed:SpinBox
var _markers:CheckButton
var _status:Label
var _regions:Array[Dictionary]=[]

func _ready()->void:
	var light:=DirectionalLight3D.new()
	light.rotation_degrees=Vector3(-55,-30,0)
	light.light_energy=1.4
	light.shadow_enabled=true
	add_child(light)
	var env:=WorldEnvironment.new()
	env.environment=Environment.new()
	env.environment.background_mode=Environment.BG_COLOR
	env.environment.background_color=Color("#151a20")
	env.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color=Color("#a8afbf")
	env.environment.ambient_light_energy=.7
	add_child(env)
	_camera=Camera3D.new()
	_camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	_camera.size=36.0
	_camera.far=500.0
	add_child(_camera)
	_camera.current=true
	_actor=CharacterBody3D.new()
	_actor.motion_mode=CharacterBody3D.MOTION_MODE_FLOATING
	_actor.collision_layer=2
	_actor.collision_mask=1
	var shape:=CollisionShape3D.new()
	var cap:=CapsuleShape3D.new()
	cap.radius=.45
	cap.height=1.5
	shape.shape=cap
	shape.position.y=.75
	_actor.add_child(shape)
	var mesh:=MeshInstance3D.new()
	var capsule:=CapsuleMesh.new()
	capsule.radius=.45
	capsule.height=1.5
	mesh.mesh=capsule
	mesh.position.y=.75
	var material:=StandardMaterial3D.new()
	material.albedo_color=Color("#e4c28e")
	mesh.material_override=material
	_actor.add_child(mesh)
	add_child(_actor)
	var layer:=CanvasLayer.new()
	add_child(layer)
	var panel:=PanelContainer.new()
	panel.position=Vector2(16,16)
	layer.add_child(panel)
	var stack:=VBoxContainer.new()
	panel.add_child(stack)
	var title:=Label.new()
	title.text="EDRAN · World V2 | Exploración física de QA"
	stack.add_child(title)
	_choice=OptionButton.new()
	_regions=World.list_regions()
	_regions.append_array(World.list_hubs())
	for row in _regions:_choice.add_item("%d · %s%s"%[int(row.actIndex)+1,"Refugio · " if row.id.begins_with("hub/") else "",row.name])
	stack.add_child(_choice)
	_seed=SpinBox.new()
	_seed.min_value=0
	_seed.max_value=4294967295
	_seed.step=1
	_seed.value=42
	_seed.prefix="Semilla "
	stack.add_child(_seed)
	_markers=CheckButton.new()
	_markers.text="Posiciones de grupos candidatos"
	_markers.button_pressed=true
	_markers.toggled.connect(func(enabled:bool):
		if is_instance_valid(_view):_view.set_member_preview(enabled))
	stack.add_child(_markers)
	var load_button:=Button.new()
	load_button.text="Cargar región"
	load_button.pressed.connect(_load_region)
	stack.add_child(load_button)
	_status=Label.new()
	stack.add_child(_status)
	var hint:=Label.new()
	hint.text="WASD: caminar · Marcadores: no son enemigos activos"
	stack.add_child(hint)
	_load_region()

func preview_context(row:Dictionary)->Dictionary:return {"level":int(row.actIndex)*14+1,"difficultyIndex":0}

func _load_region()->void:
	if _choice.selected<0 or _choice.selected>=_regions.size():return
	var row:Dictionary=_regions[_choice.selected]
	var ctx:=preview_context(row)
	var raw:=Hubs.generate_hub(row.id,int(_seed.value)) if row.id.begins_with("hub/") else Fixture.layout(row.id,int(_seed.value),ctx.level,ctx.difficultyIndex)
	var next:=View.new()
	if not next.configure_v2(raw):
		next.free()
		_status.text="Región rechazada por el adaptador; se conserva la anterior."
		return
	if is_instance_valid(_view):
		remove_child(_view)
		_view.queue_free()
	_view=next
	add_child(_view)
	_view.set_member_preview(_markers.button_pressed)
	_actor.position=_view.arrival_position()
	_actor.velocity=Vector3.ZERO
	_update_camera()
	var info:=_view.inspection()
	_status.text="%d × %d m · %d miembros candidatos · %d colisiones de muro"%[int(_view.dimensions_m().x),int(_view.dimensions_m().y),info.candidateMembers,info.wallRects]

func _physics_process(_delta:float)->void:
	if not is_instance_valid(_view):return
	var movement:=Vector3.ZERO
	if not get_viewport().gui_get_focus_owner() is LineEdit:
		movement.x=float(Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_A))
		movement.z=float(Input.is_physical_key_pressed(KEY_S))-float(Input.is_physical_key_pressed(KEY_W))
	_actor.velocity=movement.normalized()*9.0
	_actor.move_and_slide()
	_update_camera()

func _update_camera()->void:
	_camera.position=_actor.position+Vector3(0,24,20)
	_camera.look_at(_actor.position,Vector3.UP)
