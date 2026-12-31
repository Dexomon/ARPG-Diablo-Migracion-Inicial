extends Node3D
const TradeSign = preload("res://scripts/ui/obsidian/trade_sign.gd")
## Campaign plaza. Every entrance uses the same threshold for drawing, return and interaction.
const TownLife = preload("res://scripts/towns_c/town_life.gd")
const Streets = preload("res://scripts/towns_c/streets.gd")
const Catalog = preload("res://scripts/dungeons/dungeon_catalog.gd")
const Detail = preload("res://scripts/world_detail/detail.gd")
const District = preload("res://scripts/towns_c/district_art.gd")
const Plan = preload("res://scripts/towns_c/quarter_plan.gd")
const City = preload("res://assets/edran_refuge_c/refuge.glb")
const SPAWN := Vector3(0,0.1,9)
const EXTENT := Plan.EXTENT
const LOCATIONS := Plan.LOCATIONS
const NAMES := {"crypt":"Cripta","ruins":"Ruinas","caverns":"Cavernas","world":"Camino al mundo","training":"Campo de entrenamiento","smith":"Taller","cube":"Cubo","stash":"Alijo","i0":"Herrería","i1":"Tienda","i2":"Gremio","i3":"Templo"}
var _labels := {}
var _rings := {}
var _level := 1
var _act:=0
const Transit=preload("res://scripts/integration/settlement/transit_catalog.gd")
const BANNERS=[Color("#688c64"),Color("#b87747"),Color("#81b8c7"),Color("#b39b6b"),Color("#8f76b4")]
var detailed_objects := 0

func configure(level: int,act:int=0) -> void:
	_level = level
	_act=clampi(act,0,4)

func _ready() -> void:
	var district := District.new()
	district.name = "FortifiedRefuge"
	add_child(district)
	district.install(City,Plan.TOWN,EXTENT*2,EXTENT*2)
	for row in Plan.TOWN.buildings:
		if district.find_child(row[0],true,false) is MeshInstance3D: detailed_objects += 1
	var biome:String=["forest","ash","frost","citadel","abyss"][_act]
	var prop:String=Detail.KIT[biome][0]
	for point in Plan.TOWN.trees:
		var tree := MeshInstance3D.new()
		tree.mesh = Detail.model_mesh(prop)
		if tree.mesh==null:
			tree.free()
			continue
		tree.material_override = Detail.prop_material(prop,biome)
		tree.position = Vector3(point[0],0,point[1])
		tree.scale = Vector3.ONE*.78
		add_child(tree)
		detailed_objects += 1
	for id in LOCATIONS:
		if id != "training": _gate(id,LOCATIONS[id])
	_neighbors("StreetLife",Streets.REFUGE)
	_neighbors("QuarterLife",Streets.QUARTERS)
	update_level(_level)
	# Regional identity and service hub; preserve established walkable layout.
	var label:=Label3D.new()
	label.text=Transit.REFUGES[_act]
	label.position=Vector3(0,4.3,0)
	label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	label.font_size=52
	label.outline_size=9
	label.modulate=BANNERS[_act].lightened(.35)
	add_child(label)
	for x in [-3.0,3.0]:
		var flag:=MeshInstance3D.new()
		var mesh:=PlaneMesh.new()
		mesh.size=Vector2(1.0,2.7)
		mesh.orientation=PlaneMesh.FACE_Z
		var mat:=StandardMaterial3D.new()
		mat.albedo_color=BANNERS[_act]
		mat.cull_mode=BaseMaterial3D.CULL_DISABLED
		mesh.material=mat
		flag.mesh=mesh
		flag.position=Vector3(x,2.7,-1.2)
		add_child(flag)

func _neighbors(group_name: String, circuits: Array) -> void:
	var life := TownLife.new()
	life.name = group_name
	add_child(life)
	var routes := []
	for line in circuits:
		routes.append([line[0],Streets.stops(line,Vector3.UP*.017)])
	var pool := ["human","orvel","sairen","human","lethari","mavari","durgan","grivak","avarim"]
	if group_name=="QuarterLife":
		pool = ["human","khorai","vaelun","nethren","drakhen","gharok","zareth","kireth","elyndar","demares"]
	life.populate(routes,-1,pool,("%d/%s"%[_act,group_name]).hash())

func _gate(id: String, pos: Vector3) -> void:
	var is_dungeon := id in ["crypt","ruins","caverns"]
	var ring := MeshInstance3D.new()
	var torus := TorusMesh.new()
	torus.inner_radius = 1.03
	torus.outer_radius = 1.19
	torus.rings = 32
	torus.ring_segments = 6
	ring.mesh = torus
	ring.position = pos+Vector3(0,.12,0)
	add_child(ring)
	_rings[id] = ring
	var label := Label3D.new()
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.font_size = 30
	label.visibility_range_end = 28.0
	label.outline_size = 8
	label.pixel_size = .008
	label.position = pos+Vector3(0,3.5 if is_dungeon or id in ["training","world"] else 2.1,0)
	add_child(label)
	_labels[id] = label
	TradeSign.attach(self,id,label.position,1.17)

func update_level(level: int) -> void:
	_level = level
	for id in _rings:
		var entry := Catalog.get_activity(id)
		var locked: bool = not entry.is_empty() and level < entry.minLevel
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color("#9b676b") if locked else Color("#83c4b0")
		mat.emission_enabled = true
		mat.emission = mat.albedo_color
		mat.emission_energy_multiplier = 1.65 if not locked else 0.55
		_rings[id].material_override = mat
		_labels[id].text = NAMES[id] + (" · Nv. %d" % entry.minLevel if locked else " · E")

func nearby(actor: Node3D) -> String:
	if not is_instance_valid(actor): return ""
	var local := to_local(actor.global_position)
	var closest := ""
	var radius := 1.7
	for id in LOCATIONS:
		if id == "training": continue
		var offset: Vector3 = local - LOCATIONS[id]
		if id in Plan.ROOMS and (offset.z < -1.18 or absf(offset.x)>1.36): continue
		var distance := offset.length()
		if distance <= radius:
			radius = distance
			closest = id
	return closest
