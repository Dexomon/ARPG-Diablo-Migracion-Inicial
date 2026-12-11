extends RefCounted
## Decorative miniature establishments. No NPC, shop transaction or collision.
const Signs = preload("res://scripts/presentation_v2/services/service_sign.gd")
const Materials = preload("res://scripts/world_texture_presentation/world_materials.gd")
var _materials = Materials.new()
var _signs = Signs.new()

func describe(id: String, biome: String) -> Dictionary:
	if id not in ["herrero-equipment","mercader-shop"] or biome not in Materials.BIOMES: return {}
	return {"serviceId":id,"biome":biome,"footprint":Vector2(4.6,3.6),"height":3.1,
		"clearance":0.75,"pivot":"ground_center"}

func _box(root: Node3D, label: String, size: Vector3, pos: Vector3, mat: Material) -> void:
	var part := MeshInstance3D.new()
	part.name = label
	var mesh := BoxMesh.new()
	mesh.size = size
	part.mesh = mesh
	part.position = pos
	part.material_override = mat
	root.add_child(part)

func _cylinder(root: Node3D, label: String, radius: float, height: float, pos: Vector3, mat: Material, top: float = -1.0) -> void:
	var part := MeshInstance3D.new()
	part.name = label
	var mesh := CylinderMesh.new()
	mesh.bottom_radius = radius
	mesh.top_radius = radius if top < 0 else top
	mesh.height = height
	mesh.radial_segments = 8
	mesh.rings = 1
	part.mesh = mesh
	part.position = pos
	part.material_override = mat
	root.add_child(part)

func build(id: String, biome: String, reduced: bool = false) -> Node3D:
	if describe(id,biome).is_empty(): return null
	var root := Node3D.new()
	root.name = "DecorativeServiceStation"
	var wood: Material = _materials.resolve("wood",biome,not reduced).material
	var stone: Material = _materials.resolve("stone",biome,not reduced).material
	var roof: Material = _materials.resolve("roof",biome,not reduced).material
	var iron := StandardMaterial3D.new()
	iron.albedo_color = Color("#555662")
	iron.metallic = 0.5
	iron.roughness = 0.72
	var fabric := StandardMaterial3D.new()
	fabric.albedo_color = Color("#8b6246")
	fabric.roughness = 1.0
	var ember := StandardMaterial3D.new()
	ember.albedo_color = Color("#a95b32")
	# No real light, fire, particles, sound or simulation.
	if id == "herrero-equipment":
		_box(root,"StoneBase",Vector3(1.65,0.55,1.2),Vector3(-1.05,0.275,-0.45),stone)
		_box(root,"ForgeHearth",Vector3(1.65,0.18,1.2),Vector3(-1.05,0.64,-0.45),iron)
		_box(root,"EmberInset",Vector3(1.2,0.07,0.72),Vector3(-1.05,0.76,-0.45),ember)
		_box(root,"Chimney",Vector3(0.64,2.8,0.68),Vector3(-1.05,1.4,-1.13),stone)
		_box(root,"ChimneyCap",Vector3(0.92,0.18,0.92),Vector3(-1.05,2.89,-1.13),stone)
		_cylinder(root,"AnvilStand",0.38,0.65,Vector3(0.95,0.325,0.15),wood)
		_box(root,"AnvilBase",Vector3(0.62,0.14,0.45),Vector3(0.95,0.72,0.15),iron)
		_box(root,"AnvilWaist",Vector3(0.35,0.32,0.33),Vector3(0.95,0.94,0.15),iron)
		_box(root,"AnvilFace",Vector3(0.95,0.17,0.45),Vector3(0.95,1.18,0.15),iron)
		_box(root,"WorkTable",Vector3(1.25,0.16,0.65),Vector3(0.95,0.89,-0.9),wood)
		for x in [0.48,1.42]:
			_box(root,"TableLeg",Vector3(0.14,0.82,0.14),Vector3(x,0.41,-0.9),wood)
	else:
		for x in [-1.6,1.6]:
			for z in [-1.2,0.65]:
				_box(root,"CanopyPost",Vector3(0.17,2.35,0.17),Vector3(x,1.175,z),wood)
		_box(root,"Canopy",Vector3(3.55,0.18,2.35),Vector3(0,2.44,-0.28),fabric)
		for x in [-1.2,0,1.2]:
			_box(root,"CanopyRib",Vector3(0.13,0.11,2.35),Vector3(x,2.56,-0.28),roof)
		_box(root,"Counter",Vector3(2.7,0.17,0.75),Vector3(0,1.03,0.35),wood)
		for x in [-1.1,1.1]:
			_box(root,"CounterLeg",Vector3(0.15,0.94,0.15),Vector3(x,0.47,0.35),wood)
		for x in [-0.8,0,0.8]:
			_box(root,"DisplayCrate",Vector3(0.55,0.32,0.5),Vector3(x,1.275,0.35),wood)
		_cylinder(root,"Barrel",0.34,0.74,Vector3(-1.3,0.37,-0.55),wood,0.29)
	var sign := _signs.build(id,biome,reduced)
	if sign != null:
		sign.position = Vector3(0,0,1.4)
		root.add_child(sign)
	root.set_meta("serviceId",id)
	root.set_meta("decorativeOnly",true)
	return root

func clear() -> void:
	_materials.clear()
	_signs.clear()
