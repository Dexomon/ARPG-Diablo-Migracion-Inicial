extends Node3D
## Original technical hub. No enemies, rewards or travel authority.
const TownLife = preload("res://scripts/towns_c/town_life.gd")
const Streets = preload("res://scripts/towns_c/streets.gd")
const Catalog = preload("res://scripts/dungeons/dungeon_catalog.gd")
const Textures=preload("res://scripts/world_texture_presentation/world_materials.gd")
var surfaces=Textures.new()
const Detail = preload("res://scripts/world_detail/detail.gd")
const SPAWN := Vector3(0,0.1,9)
const EXTENT := 25.0
const LOCATIONS := {
	"crypt":Vector3(-16,0,-15),"ruins":Vector3(0,0,-19),"caverns":Vector3(16,0,-15),
	"world":Vector3(0,0,-9),"training":Vector3(0,0,20),"smith":Vector3(-16,0,4),"cube":Vector3(16,0,4),"stash":Vector3(5,0,12),
	"i0":Vector3(-15,0,13),"i1":Vector3(15,0,13),"i2":Vector3(-14,0,-5),"i3":Vector3(14,0,-5)
}
const NAMES := {"crypt":"Cripta","ruins":"Ruinas","caverns":"Cavernas","world":"Camino al mundo","training":"Campo de entrenamiento","smith":"Taller","cube":"Cubo","stash":"Alijo","i0":"Herrería","i1":"Tienda","i2":"Gremio","i3":"Templo"}
var _labels := {}
var _rings := {}
var _level := 1
var detailed_objects := 0

func configure(level: int) -> void:
	_level = level

func _ready() -> void:
	# Continuous navigable floor and perimeter; roads are noncolliding overlays.
	_box(Vector3(0,-0.25,0),Vector3(50,0.5,50),Color("#34443c"),true)
	for side in [-1,1]:
		_box(Vector3(side*25,1,0),Vector3(1,2,50),Color("#605d52"),true)
		_box(Vector3(0,1,side*25),Vector3(50,2,1),Color("#605d52"),true)
	_box(Vector3(0,0.015,0),Vector3(5,0.03,44),Color("#77705a"))
	_box(Vector3(0,0.022,-15),Vector3(36,0.04,4),Color("#77705a"))
	_box(Vector3(0,0.022,4),Vector3(34,0.04,4),Color("#77705a"))
	_box(Vector3(0,0.032,0),Vector3(12,0.06,12),Color("#77776a"))
	# Workshop and cube buildings flank the central plaza.
	_building(Vector3(-19,0,9),Color("#66534a"))
	_building(Vector3(19,0,9),Color("#526173"))
	_building(Vector3(-19,0,-5),Color("#675c4d"))
	_building(Vector3(19,0,-5),Color("#625b52"))
	for x in [-10.0,10.0]:
		for z in [-21.0,-8.0,13.0,20.0]:
			_tree(Vector3(x,0,z))
	for pos in [Vector3(-5,0,-7),Vector3(5,0,-7),Vector3(-5,0,7),Vector3(5,0,7)]:
		_lantern(pos)
	# Low central well, kept off the main crossing.
	var well := Vector3(-4,0,0)
	_cylinder(well+Vector3(0,.4,0),1.0,.8,Color("#585c60"),true)
	_cylinder(well+Vector3(0,.82,0),.77,.05,Color("#4d8190"))
	for id in LOCATIONS:
		if id == "training": continue
		_gate(id,LOCATIONS[id])
	var life := TownLife.new()
	life.name = "StreetLife"
	add_child(life)
	var routes := []
	for line in Streets.REFUGE:
		routes.append([line[0],Streets.stops(line,Vector3.UP*.057)])
	life.populate(routes)
	update_level(_level)

func _gate(id: String, pos: Vector3) -> void:
	var is_dungeon := id in ["crypt","ruins","caverns"]
	if is_dungeon or id in ["training","world"]:
		for shift in [-1.7,1.7]:
			_box(pos+Vector3(shift,1.5,0),Vector3(.65,3,1),Color("#69645c"),true)
		_box(pos+Vector3(0,3.0,0),Vector3(4,.55,1),Color("#69645c"),true)
	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = .9
	torus.outer_radius = 1.25
	ring.mesh = torus
	ring.position = pos+Vector3(0,.12,0)
	add_child(ring)
	_rings[id] = ring
	var label := Label3D.new()
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.font_size = 30
	label.outline_size = 8
	label.pixel_size = .008
	label.position = pos+Vector3(0,3.5 if is_dungeon or id in ["training","world"] else 2.1,0)
	add_child(label)
	_labels[id] = label

func update_level(level: int) -> void:
	_level = level
	for id in _rings:
		var entry := Catalog.get_activity(id)
		var locked: bool = not entry.is_empty() and level < entry.minLevel
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color("#9b676b") if locked else Color("#83c4b0")
		mat.emission_enabled = true
		mat.emission = mat.albedo_color
		_rings[id].material_override = mat
		_labels[id].text = NAMES[id] + (" · Nv. %d" % entry.minLevel if locked else " · E")

func nearby(actor: Node3D) -> String:
	if not is_instance_valid(actor): return ""
	var closest := ""
	var radius := 1.7
	for id in LOCATIONS:
		if id == "training": continue
		var distance: float = actor.global_position.distance_to(to_global(LOCATIONS[id]))
		if distance <= radius:
			radius = distance
			closest = id
	return closest

func _material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = .85
	return mat

func _box(pos: Vector3, size: Vector3, color: Color, solid: bool = false) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = _material(color)
	if size.x>=50 or size.z>=50 or size.y<.1:
		var row:=surfaces.material_for_span("ground" if size.y==.5 else "stone","forest",Vector2(maxf(size.x,size.y),maxf(size.z,size.y)))
		if row.get("textured",false):instance.material_override=row.material
	if solid:
		var body := StaticBody3D.new()
		body.collision_layer = 1
		body.collision_mask = 0
		body.position = pos
		var collider := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		collider.shape = shape
		body.add_child(collider)
		body.add_child(instance)
		add_child(body)
	else:
		instance.position = pos
		add_child(instance)

func _cylinder(pos: Vector3, radius: float, height: float, color: Color, solid: bool = false, top: float = -1.0) -> void:
	var mesh := CylinderMesh.new()
	mesh.bottom_radius = radius
	mesh.top_radius = radius if top < 0 else top
	mesh.height = height
	mesh.radial_segments = 10
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = _material(color)
	if solid:
		var body := StaticBody3D.new()
		body.collision_layer = 1
		body.collision_mask = 0
		body.position = pos
		var collider := CollisionShape3D.new()
		var shape := CylinderShape3D.new()
		shape.radius = radius
		shape.height = height
		collider.shape = shape
		body.add_child(collider)
		body.add_child(instance)
		add_child(body)
	else:
		instance.position = pos
		add_child(instance)

func _building(pos: Vector3, roof: Color) -> void:
	_box(pos+Vector3(0,1.8,0),Vector3(7,3.6,5.5),Color("#726c60"),true)
	if _use_detailed("refuge_house",pos,1.0):
		return
	# Two slopes with an original silhouette, no external art.
	for side in [-1,1]:
		var top := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(4.3,.25,6.1)
		top.mesh = mesh
		top.material_override = _material(roof)
		top.position = pos+Vector3(side*1.9,4.5,0)
		top.rotation.z = -side*.36
		add_child(top)
	_box(pos+Vector3(0,1.15,-2.77),Vector3(1.1,2.3,.12),Color("#43392f"))

func _tree(pos: Vector3) -> void:
	_cylinder(pos+Vector3(0,1.1,0),.25,2.2,Color("#6a5140"),true)
	if _use_detailed("forest_oak",pos,.78):
		return
	_cylinder(pos+Vector3(0,2.5,0),1.3,2.8,Color("#3c5b46"),false,.15)
	_cylinder(pos+Vector3(0,3.7,0),.86,2.0,Color("#426951"),false,.08)

func _lantern(pos: Vector3) -> void:
	_cylinder(pos+Vector3(0,1.05,0),.11,2.1,Color("#74644d"),true)
	_box(pos+Vector3(0,2.18,0),Vector3(.42,.42,.42),Color("#d4af68"))
	var light := OmniLight3D.new()
	light.position = pos+Vector3(0,2.2,0)
	light.light_color = Color("#dec080")
	light.light_energy = .8
	light.omni_range = 5
	add_child(light)

func _use_detailed(id: String,pos: Vector3,scale_: float) -> bool:
	var mesh := Detail.model_mesh(id)
	if mesh == null: return false
	# The last child is the original solid block/trunk; keep its collider.
	var old := get_child(get_child_count()-1)
	var old_mesh := old.get_child(1) as MeshInstance3D
	if old_mesh != null: old_mesh.hide()
	var visual := MeshInstance3D.new()
	visual.mesh = mesh
	visual.material_override=Detail.prop_material(id,"forest")
	visual.position = pos
	visual.scale = Vector3.ONE*scale_
	add_child(visual)
	detailed_objects += 1
	return true
