extends Node3D
## Decoración únicamente. El suelo, muros físicos, actores y puertas siguen en A.
const Validator := preload("res://scripts/region_core/region_validator.gd")
const Styles := preload("res://scripts/world_presentation_core/biome_style.gd")
const Props := preload("res://scripts/world_presentation_core/prop_catalog.gd")
const Poi := preload("res://scripts/world_presentation_core/poi_catalog.gd")
const MAX_PROPS := 256
var _content: Node3D
var _report := {}
var _groups := {}
var _meshes := {}

func build(layout: Dictionary, presentation: Dictionary) -> bool:
	if not Validator.validate(layout) or presentation.size() > 5:
		return false
	for key in presentation:
		if typeof(key) != TYPE_STRING or key not in ["style","pois","tileSize","origin","environment"]:
			return false
	var style := Styles.get_style(layout.paletteId)
	var pois := Poi.list_for_zone(layout.zoneId)
	if presentation.has("style") and not _matches(presentation.style,style):
		return false
	if presentation.has("pois") and not _matches(presentation.pois,pois):
		return false
	var size: Variant = presentation.get("tileSize",2.0)
	var origin: Variant = presentation.get("origin",Vector3.ZERO)
	var environment: Variant = presentation.get("environment",false)
	if typeof(size) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(float(size)) or size < 0.5 or size > 16:
		return false
	if typeof(origin) != TYPE_VECTOR3 or not origin.is_finite() or origin.abs().length() > 100000:
		return false
	if typeof(environment) != TYPE_BOOL:
		return false
	clear()
	_content = Node3D.new()
	_content.name = "RegionDecoration"
	add_child(_content)
	var actual: Array[Dictionary] = []
	var markers: Array[Dictionary] = []
	var candidates: Array[Dictionary] = []
	var occupied := {}
	for prop in layout.props:
		if actual.size() >= MAX_PROPS:
			break
		if not _safe(prop,layout):
			continue
		var data := Props.get_prop(prop.kind)
		if data.is_empty():
			continue
		var pos := _center(prop,size,origin)
		var variant := int((layout.seed + prop.x*73856093 + prop.y*19349663) & 0xffffffff)
		_decor(data,style,pos,size,variant)
		actual.append({"id":prop.id,"kind":prop.kind,"x":prop.x,"y":prop.y,"variant":variant})
		occupied[Vector2i(prop.x,prop.y)] = true
	# Gate POI: tiny flat rim around real arrival, never occupies the gate.
	for gate in layout.gates:
		var pos := _center(gate,size,origin)
		_piece("gate","ring",Color("#c3a576"),pos+Vector3(0,0.018,0),Vector3(size*0.32,0.015,size*0.32),0)
		markers.append({"id":"poi/"+layout.zoneId+"/gate/"+gate.toZone,"x":gate.x,"y":gate.y,"kind":"gate"})
	# Non-gate POIs are visual references only. Find safe free broad cells.
	for y in range(2,layout.height-2):
		for x in range(2,layout.width-2):
			var p := {"x":x,"y":y}
			if occupied.has(Vector2i(x,y)) or layout.tiles[y][x] != 0 or not _safe(p,layout):
				continue
			if layout.tiles[y-1][x]+layout.tiles[y+1][x]+layout.tiles[y][x-1]+layout.tiles[y][x+1] != 0:
				continue
			candidates.append(p)
	var local := RandomNumberGenerator.new()
	local.seed = layout.seed
	var lights := 0
	for poi in pois:
		if poi.kind == "gate" or candidates.is_empty() or actual.size()+markers.size() >= MAX_PROPS:
			continue
		var index := local.randi_range(0,candidates.size()-1)
		var p: Dictionary = candidates.pop_at(index)
		var pos := _center(p,size,origin)
		_piece("poi-base","stone",Color(style.wallColor),pos+Vector3(0,size*0.055,0),Vector3.ONE*size*0.2,0)
		_piece("poi-flame","flame",Color("#ffbc69"),pos+Vector3(0,size*0.16,0),Vector3(size*0.08,size*0.18,size*0.08),0,true)
		if lights < 4:
			var light := OmniLight3D.new()
			light.position = pos+Vector3(0,size*0.27,0)
			light.light_color = Color("#ffb45a")
			light.light_energy = 0.65
			light.omni_range = size*1.6
			light.shadow_enabled = false
			_content.add_child(light)
			lights += 1
		markers.append({"id":poi.id,"x":p.x,"y":p.y,"kind":poi.kind})
	_flush()
	if environment:
		var world_env := WorldEnvironment.new()
		world_env.environment = make_environment(style.id)
		_content.add_child(world_env)
	_report = {"zoneId":layout.zoneId,"seed":layout.seed,"paletteId":style.id,"props":actual,"pois":markers,
		"batches":_groups.size(),"lights":lights,"environment":environment,"style":style.duplicate(true)}
	_groups.clear()
	_meshes.clear()
	return true

func clear() -> void:
	if is_instance_valid(_content):
		remove_child(_content)
		_content.free()
	_content = null
	_report.clear()
	_groups.clear()
	_meshes.clear()

func inspection() -> Dictionary:
	return _report.duplicate(true)

## A puede aplicar esta receta a su WorldEnvironment, sin instalar un segundo.
static func make_environment(biome: String) -> Environment:
	var style := Styles.get_style(biome)
	if style.is_empty():
		return null
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(style.fogColor)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(style.ambientColor)
	env.ambient_light_energy = 0.65
	env.fog_enabled = true
	env.fog_light_color = Color(style.fogColor)
	env.fog_density = 0.0015
	return env

func _safe(p: Dictionary, layout: Dictionary) -> bool:
	if _dist(p,layout.entrance) < 3:
		return false
	for gate in layout.gates:
		if _dist(p,gate) < 3:
			return false
	for spawn in layout.spawns:
		if _dist(p,spawn) < 3:
			return false
	return true

static func _dist(a: Dictionary,b: Dictionary) -> int:
	return absi(a.x-b.x)+absi(a.y-b.y)

static func _center(point: Dictionary,size: float,origin: Vector3) -> Vector3:
	return origin+Vector3((point.x+0.5)*size,0,(point.y+0.5)*size)

func _decor(data: Dictionary,style: Dictionary,pos: Vector3,size: float,variant: int) -> void:
	# Dimensions from 020B are visual hints, uniformly bounded to the cell.
	var d := Vector3(data.dimensions[0],data.dimensions[1],data.dimensions[2])
	d *= minf(1.0,size*0.32/maxf(d.x,maxf(d.y,d.z)))
	var angle := float(variant % 360)*PI/180.0
	var col := Color(style.wallColor).lerp(Color(style.ambientColor),0.24)
	match data.kind:
		"wood":
			_piece(data.id,"wood",col.darkened(0.2),pos+Vector3(0,d.y*0.5,0),d,angle)
			_piece(data.id+"-leaf","stone",Color(style.ambientColor),pos+Vector3(d.x*0.15,d.y*0.55,0),d*0.48,angle)
		"crystal":
			_piece(data.id,"crystal",Color(style.ambientColor),pos+Vector3(0,d.y*0.5,0),d,angle)
		"cloth":
			_piece(data.id,"box",col,pos+Vector3(0,d.y*0.5,0),d,angle)
		"soil":
			_piece(data.id,"stone",Color(style.groundColor).lightened(0.18),pos+Vector3(0,d.y*0.5,0),d,angle)
		_:
			_piece(data.id,"stone",col,pos+Vector3(0,d.y*0.5,0),d,angle)

func _piece(key: String,shape: String,color: Color,pos: Vector3,scale_: Vector3,yaw: float,glow := false) -> void:
	if not _groups.has(key):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = color
		mat.roughness = 0.9
		if glow:
			mat.emission_enabled = true
			mat.emission = color
		var mesh: Mesh
		match shape:
			"ring":
				var ring := TorusMesh.new()
				ring.inner_radius = 0.72
				ring.outer_radius = 1.0
				ring.rings = 12
				ring.ring_segments = 6
				mesh = ring
			"box":
				mesh = BoxMesh.new()
			"crystal","flame":
				var cone := CylinderMesh.new()
				cone.top_radius = 0.0
				cone.bottom_radius = 0.5
				cone.height = 1.0
				cone.radial_segments = 5
				mesh = cone
			"wood":
				var branch := PrismMesh.new()
				mesh = branch
			_:
				var stone := SphereMesh.new()
				stone.radius = 0.5
				stone.height = 1.0
				stone.radial_segments = 6
				stone.rings = 3
				mesh = stone
		mesh.surface_set_material(0,mat)
		_meshes[key] = mesh
		_groups[key] = []
	_groups[key].append(Transform3D(Basis(Vector3.UP,yaw).scaled_local(scale_),pos))

func _flush() -> void:
	for key in _groups:
		var multi := MultiMesh.new()
		multi.transform_format = MultiMesh.TRANSFORM_3D
		multi.mesh = _meshes[key]
		multi.instance_count = _groups[key].size()
		for i in range(multi.instance_count):
			multi.set_instance_transform(i,_groups[key][i])
		var node := MultiMeshInstance3D.new()
		node.multimesh = multi
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_content.add_child(node)

# Compare only against trusted bounded record shapes, never recurse into unknown trees.
static func _matches(input: Variant, expected: Variant) -> bool:
	if typeof(input) != typeof(expected):
		return false
	if typeof(expected) == TYPE_DICTIONARY:
		if input.size() != expected.size():
			return false
		for key in expected:
			if not input.has(key) or not _matches(input[key],expected[key]):
				return false
		return true
	if typeof(expected) == TYPE_ARRAY:
		if input.size() != expected.size():
			return false
		for i in range(expected.size()):
			if not _matches(input[i],expected[i]):
				return false
		return true
	return input == expected
