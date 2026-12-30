extends Node3D
## Patio de entrenamiento con el material de la ciudadela y el encuadre de campaña.
const FLOOR = preload("res://assets/edran_world_textures/citadel_ground.png")
const STONE = preload("res://assets/edran_world_textures/citadel_stone.png")
var camera := Camera3D.new()

func _ready() -> void:
	add_child(camera)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=18
	camera.rotation_degrees.x=-53
	camera.current=true
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-56,32,0)
	sun.light_color=Color("#ffecd1")
	sun.shadow_enabled=true
	sun.light_energy=1.2
	add_child(sun)
	var sky := Environment.new()
	sky.background_mode=Environment.BG_COLOR
	sky.background_color=Color("#091615")
	sky.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	sky.ambient_light_color=Color("#c3ece8")
	sky.ambient_light_energy=.56
	camera.environment=sky
	_box(Vector3(0,-.25,0),Vector3(40,.5,40),true)
	for side in [-1,1]:
		_box(Vector3(14*side,.65,0),Vector3(.6,1.3,28))
		_box(Vector3(0,.65,14*side),Vector3(28,1.3,.6))
		for offset in [-12,-6,0,6,12]:
			var pos := Vector3(offset,0,side*14)
			_box(pos+Vector3.UP,Vector3(1.1,2,1.1))
			_box(pos+Vector3.UP*2.05,Vector3(1.4,.18,1.4))
			var flame := OmniLight3D.new()
			flame.position=pos+Vector3(0,2.5,-side*.75)
			flame.light_color=Color("#f4a24e")
			flame.omni_range=5.5
			flame.light_energy=3
			add_child(flame)
	for x in [-1,1]:
		for z in [-1,1]:
			_box(Vector3(x*8,.8,z*5),Vector3(1.4,1.6,1.4))
			_box(Vector3(x*8,1.65,z*5),Vector3(1.7,.2,1.7))

func follow(actor: Node3D) -> void:
	var p := actor.position
	camera.position=Vector3(clampf(p.x,-6,6),16,clampf(p.z,-8,8)+12.05)

func _box(pos: Vector3, extent: Vector3, ground: bool = false) -> void:
	var body := StaticBody3D.new()
	body.position=pos
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size=extent
	collider.shape=shape
	body.add_child(collider)
	var view := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size=extent
	var mat := StandardMaterial3D.new()
	mat.albedo_texture=FLOOR if ground else STONE
	mat.uv1_triplanar=true
	mat.uv1_scale=Vector3.ONE*(.18 if ground else .42)
	mat.albedo_color=Color("#b6c6b9") if ground else Color("#938a79")
	mesh.material=mat
	view.mesh=mesh
	body.add_child(view)
	add_child(body)
