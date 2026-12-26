extends Node3D
const Understory = preload("res://scripts/landscapes_c/understory.gd")
const Banks = preload("res://scripts/landscapes_c/banks.gd")
const Byways = preload("res://scripts/landscapes_c/byways.gd")
const Roadside = preload("res://scripts/roadside_c/encounters.gd")
const Settings = preload("res://scripts/ui/menu_settings.gd")
## One cosmetic layer per visit. Only source meshes and textures are cached.
const Profiles = preload("res://scripts/landscapes_c/profiles.gd")
const Vistas = preload("res://scripts/landscapes_c/vistas.gd")
const Paths = preload("res://scripts/landscapes_c/paths.gd")
const Surfaces = preload("res://scripts/world_texture_presentation/world_materials.gd")
const PBR = preload("res://scripts/landscapes_c/pbr.gd")
const Terrain = preload("res://scripts/landscapes_c/terrain.gdshader")
const Scenic = preload("res://scripts/landscapes_c/scenic.gdshader")
const Strata = preload("res://assets/edran_landscapes_c/strata.png")
const Relief = preload("res://assets/edran_landscapes_c/relief.png")
const Patina = preload("res://assets/edran_landscapes_c/patina.png")
const Weather = preload("res://scripts/landscapes_c/weather.gdshader")
const Library = preload("res://assets/edran_landscapes_c/landscapes.glb")
const SECTOR := 9
const SKY := ["dust","pollen","ember","wisp","mist","sand","snow"]
const RIMS := {"forest":"mossbank","ash":"badlands","frost":"snowbank","citadel":"coping","abyss":"basalt"}
static var _textures := Surfaces.new()
static var _meshes := {}
static var _paint: ShaderMaterial
static var _motion_materials := {}
var ground: ShaderMaterial
var encounters: Roadside
var walls: ShaderMaterial
var _trail_mask: Image
var _atlas: ImageTexture
var _profile: Array
var _court := 0
var _roads := {}
var _rng := RandomNumberGenerator.new()
var _counts := {}
var _shelves := {}

var _veils: Array[MultiMesh] = []
var _density := 100

func _enter_tree() -> void:
	if not is_in_group(Settings.WEATHER_GROUP):
		add_to_group(Settings.WEATHER_GROUP)
	set_ambient_density(Settings.read_display().density)

func set_ambient_density(percent: int) -> void:
	_density = clampi(percent,0,100)
	for layer in _veils:
		layer.visible_instance_count = roundi(layer.instance_count * _density * .01)

static func supports(zone: String) -> bool:
	return Profiles.DISTRICTS.has(zone)

static func _warm() -> void:
	if not _meshes.is_empty():
		return
	var library := Library.instantiate()
	for node in library.find_children("*","MeshInstance3D",true,false):
		var part := node as MeshInstance3D
		_meshes[str(part.name)] = part.mesh
	library.free()
	_paint = ShaderMaterial.new()
	_paint.shader = Scenic

func _surface(layout: Dictionary, size: float, wall: bool) -> ShaderMaterial:
	var mat := ShaderMaterial.new()
	var tones: Array = Profiles.FINISH[_profile[4]]
	var detail := _textures.resolve("stone" if wall and _court>0 else "ground",layout.paletteId)
	var stone: bool = _profile[0] in [1,3,5] or _court > 0
	mat.shader = Terrain
	PBR.bind(mat,layout.zoneId,layout.paletteId,_profile[0],_court>0)
	mat.set_shader_parameter("wall_surface",wall)
	mat.set_shader_parameter("earth",Color(tones[0]))
	mat.set_shader_parameter("masonry",stone)
	mat.set_shader_parameter("grid_size",Vector2(layout.width,layout.height))
	mat.set_shader_parameter("tile_size",size)
	mat.set_shader_parameter("atlas",_atlas)
	mat.set_shader_parameter("strata",Strata)
	mat.set_shader_parameter("relief",Relief)
	mat.set_shader_parameter("patina",Patina)
	mat.set_shader_parameter("province",Surfaces.BIOMES.find(layout.paletteId))
	mat.set_shader_parameter("foundry",layout.zoneId in ["m2","f3","m3"])
	mat.set_shader_parameter("canyon",layout.zoneId=="c1")
	mat.set_shader_parameter("undercroft",layout.zoneId in ["c0","s0","l0"])
	mat.set_shader_parameter("base_tone",Color(tones[3] if wall else tones[0]))
	mat.set_shader_parameter("patch_tone",Color(tones[1]))
	mat.set_shader_parameter("paving",Color(tones[2]))
	mat.set_shader_parameter("inlay",Color(tones[4]))
	mat.set_shader_parameter("damp",tones[5])
	mat.set_shader_parameter("trail",_profile[0])
	mat.set_shader_parameter("court",_court)
	mat.set_shader_parameter("shift",Vector2(int(layout.seed)%283,floori(float(layout.seed)/283.0)%269))
	mat.set_shader_parameter("has_grain",detail.get("textured",false))
	mat.set_shader_parameter("span",detail.get("tileMeters",3.0))
	if detail.get("textured",false):
		mat.set_shader_parameter("grain",detail.material.albedo_texture)
	return mat

func prepare(layout: Dictionary, size: float, roads: Dictionary, sectors: Array) -> void:
	name = "RegionalLandscape"
	_profile = Profiles.DISTRICTS[layout.zoneId]
	_court = int(str(layout.zoneId).right(1)) if str(layout.zoneId).begins_with("hub/act-") else 0
	_rng.seed = int(layout.seed) ^ str(layout.zoneId).hash() ^ 0x82C
	_roads = roads
	var mask := Paths.mask(layout,_roads,sectors)
	_atlas = ImageTexture.create_from_image(mask)
	_trail_mask = mask if _court == 0 else null
	ground = _surface(layout,size,false)
	walls = _surface(layout,size,true)
	_warm()

func prepare_expedition(projection: Dictionary) -> void:
	prepare(projection.layout,projection.tileSize,Paths.expedition(projection),projection.sectors)

## Update the existing mask once the live service directory has approved its pads.
func service_paths(projection: Dictionary, destinations: Dictionary, reserved: Dictionary) -> void:
	if _court > 0:
		_roads = Paths.expedition(projection,destinations,reserved)
		_atlas.update(Paths.mask(projection.layout,_roads,projection.sectors))

static func dress_post(stall: Node3D, zone: String, side: int, pad: Rect2i, size: float) -> void:
	if not supports(zone) or not zone.begins_with("hub/act-"):
		return
	_warm()
	var frame := MeshInstance3D.new()
	frame.name = "RegionalFrame"
	frame.mesh = _meshes["court"+zone.right(1)]
	frame.material_override = _paint
	frame.position = Vector3(0,0.08,side*1.84)
	frame.rotation.y = PI if side>0 else 0.0
	frame.visibility_range_end = 65.0
	stall.add_child(frame)
	# A 3x3 guild plot has two additional rows behind the counter. Keep
	# cartography's existing landmark and the 1x1 stash/cube pads intact.
	if pad.size != Vector2i(3,3) or stall.name == &"mapa-routes":
		return
	var guild := MeshInstance3D.new()
	guild.name = "GuildHouse"
	guild.mesh = _meshes[Profiles.DISTRICTS[zone][1]]
	guild.material_override = _paint
	guild.position = Vector3(0,0,side*size)
	guild.rotation.y = frame.rotation.y
	guild.visibility_range_end = 92.0
	stall.add_child(guild)
	for wing in [-1,1]:
		var detail := MeshInstance3D.new()
		detail.mesh = _meshes[Profiles.DISTRICTS[zone][2]]
		detail.material_override = _paint
		detail.position = Vector3(wing*size*0.86,0,side*size*0.59)
		detail.rotation.y = frame.rotation.y
		detail.scale = Vector3.ONE*0.68
		detail.visibility_range_end = 66.0
		stall.add_child(detail)

static func _reserve(taken: Dictionary, p: Vector2i, radius: int) -> void:
	for y in range(-radius,radius+1):
		for x in range(-radius,radius+1):
			taken[p+Vector2i(x,y)] = true

func populate_expedition(projection: Dictionary, plan: Dictionary) -> void:
	var taken := {}
	if _court == 0:
		_reserve(taken,Paths.cell(projection.waypoint),2)
		for site in projection.sitePlacements:
			_reserve(taken,Paths.cell(site),1)
		for prop in plan.get("props",[]):
			var rect: Rect2i = prop.rect
			for y in range(rect.position.y,rect.end.y):
				for x in range(rect.position.x,rect.end.x):
					taken[Vector2i(x,y)] = true
		for patch in plan.get("surfaces",[]):
			taken[patch.cell] = true
		_roadside(projection.layout,projection.tileSize,2.0,taken,projection.members,projection.creatures,0)
		for p in _roads:
			_reserve(taken,p,1)
	_populate(projection.layout,projection.tileSize,2.0,taken)

func _roadside(layout: Dictionary, size: float, top: float, taken: Dictionary,
		members: Array, creatures: Dictionary, variation: int) -> void:
	encounters = Roadside.new()
	add_child(encounters)
	encounters.setup(layout,size,top,_roads,taken,members,creatures,variation)
	if _trail_mask != null:
		var trails := Byways.plan(layout,_roads,encounters.meeting_places(),taken)
		if not trails.is_empty():
			Byways.paint(_trail_mask,trails)
			_atlas.update(_trail_mask)
			taken.merge(trails)
		_trail_mask = null

func populate_region(layout: Dictionary, size: float, preserved: Array, existing: Array,
		members: Array = [], creatures: Dictionary = {}, variation: int = 0) -> void:
	var taken := {}
	for point in preserved:
		taken[Paths.cell(point)] = true
	for piece in existing:
		taken[piece.cell] = true
	if not members.is_empty():
		_roadside(layout,size,1.7,taken,members,creatures,variation)
	_populate(layout,size,1.7,taken,true)

func _landmarks(layout: Dictionary, size: float, top: float, taken: Dictionary, lots: Dictionary, occupied: Dictionary) -> void:
	_shelves = Vistas.plan(layout,_roads,taken)
	if _shelves.is_empty():
		return
	var model: String = Vistas.MODELS[layout.zoneId]
	if not _meshes.has(model):
		Vistas.cache_meshes(_meshes)
	var moving := model+"_moving"
	if not _meshes.has(model) or (Vistas.MOTION.has(model) and not _meshes.has(moving)):
		push_warning("Falta el hito regional "+model)
		_shelves.clear()
		return
	if Vistas.MOTION.has(model) and not _motion_materials.has(moving):
		var settings: Array = Vistas.MOTION[model]
		var surface := ShaderMaterial.new()
		surface.shader = Scenic
		surface.set_shader_parameter("motion",settings[0])
		surface.set_shader_parameter("hinge",Vector2(settings[1],settings[2]))
		surface.set_shader_parameter("rate",settings[3])
		surface.set_shader_parameter("amplitude",settings[4])
		_motion_materials[moving] = surface
	for shelf in _shelves:
		var face: Vector2i = _shelves[shelf]
		var center := Vector3((shelf.x+0.5-layout.width*0.5)*size,top-0.025,(shelf.y+0.5-layout.height*0.5)*size)
		center += Vector3(face.x,0,face.y)*maxf(0.0,size*0.5-2.65)
		var angle := atan2(float(face.x),float(face.y))
		var factor := minf(1.0,size/6.0)
		_record(lots,model,shelf,center,angle,factor)
		if _meshes.has(moving):
			_record(lots,moving,shelf,center,angle,factor)
		_reserve(occupied,shelf,2)

func _populate(layout: Dictionary, size: float, top: float, taken: Dictionary, region: bool = false) -> void:
	var spare: Array[Vector2i] = []
	if _court == 0:
		Banks.build(self,layout,size,top,walls)
	for point in layout.gates+[layout.entrance]:
		_reserve(taken,Paths.cell(point),3)
	for point in layout.spawns+layout.props:
		_reserve(taken,Paths.cell(point),3 if point.get("archetype")=="jefe" else 0)
	var lots := {}
	var rim: String = "coping" if _profile[0] in [1,3,5] else RIMS[layout.paletteId]
	var occupied := {}
	_landmarks(layout,size,top,taken,lots,occupied)
	for y in range(1,layout.height-1):
		for x in range(1,layout.width-1):
			var p := Vector2i(x,y)
			if taken.has(p) or _shelves.has(p):
				continue
			var pos := Vector3((x+0.5-layout.width*0.5)*size,0,(y+0.5-layout.height*0.5)*size)
			if Paths.open(layout,p):
				# Keep the entire playable market free, including moving citizen lanes.
				if _court == 0 and not _roads.has(p):
					if _rng.randf()<0.34:
						_verge(lots,p,pos,size)
					elif region:
						spare.append(p)
				continue
			var facing := Vector2i.ZERO
			for step in Paths.STEPS:
				if Paths.open(layout,p+step):
					facing = step
					break
			if facing == Vector2i.ZERO:
				continue
			var yaw := atan2(float(facing.x),float(facing.y))
			pos.y = top-0.025
			pos += Vector3(facing.x,0,facing.y)*maxf(0.0,size*0.5-2.65)
			if occupied.has(p) or _rng.randf() > (0.63 if _court>0 else 0.31):
				if _rng.randf() < 0.68:
					var lip := pos+Vector3(facing.x,0,facing.y)*1.11
					_record(lots,rim,p,lip,yaw,_rng.randf_range(0.83,1.08))
				continue
			# The taller facades face the camera. Use low accents on the near bank.
			var hero := facing.y >= 0 and _rng.randf() < (0.8 if _court>0 else 0.43)
			var key: String = _profile[1 if hero else 2]
			var scale_factor := _rng.randf_range(0.79,1.04)
			if facing.y < 0:
				scale_factor *= 0.55
			_record(lots,key,p,pos,yaw,scale_factor)
			_reserve(occupied,p,2 if hero else 1)
	for sector in lots:
		for key in lots[sector]:
			_batch(key,lots[sector][key])
	if not spare.is_empty():
		var mobile := OS.has_feature("mobile") or OS.has_feature("android")
		var patches := Understory.plan(layout,size,_profile[3],spare,mobile)
		_veils.append_array(Understory.install(self,patches,mobile))
	_air(layout,size,false)
	if _profile[5] in ["mist","wisp","sand"]:
		_air(layout,size,true)

func _verge(lots: Dictionary, p: Vector2i, pos: Vector3, size: float) -> void:
	var key: String = _profile[3]
	var yaw := _rng.randf()*TAU
	var across := Vector3(cos(yaw),0,sin(yaw))
	pos += Vector3(-across.z,0,across.x)*_rng.randf_range(-0.21,0.21)*size
	var along := [0.0,1.0,-1.0]
	for i in range(_rng.randi_range(1,3)):
		var at: Vector3 = pos+across*along[i]*size*0.2
		_record(lots,key,p,at,_rng.randf()*TAU,_rng.randf_range(0.66,1.05))

func _record(lots: Dictionary, key: String, p: Vector2i, pos: Vector3, yaw: float, factor: float) -> void:
	var sector := Vector2i(floori(float(p.x)/SECTOR),floori(float(p.y)/SECTOR))
	if not lots.has(sector):
		lots[sector] = {}
	if not lots[sector].has(key):
		lots[sector][key] = []
	var axis := Basis(Vector3.UP,yaw).scaled_local(Vector3.ONE*factor)
	lots[sector][key].append(Transform3D(axis,pos))
	_counts[key] = int(_counts.get(key,0))+1

func _batch(key: String, transforms: Array) -> void:
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.mesh = _meshes[key]
	multi.instance_count = transforms.size()
	for i in transforms.size():
		multi.set_instance_transform(i,transforms[i])
	var node := MultiMeshInstance3D.new()
	node.multimesh = multi
	node.material_override = _motion_materials.get(key,_paint)
	if _motion_materials.has(key):
		# The sundial hand can sweep more than two metres beyond its rest pose.
		node.extra_cull_margin = 3.0
	node.visibility_range_end = 120.0
	if key == _profile[3]:
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)

func _air(layout: Dictionary, size: float, banks: bool) -> void:
	var row: Array = Profiles.WEATHER[_profile[5]]
	var mat := ShaderMaterial.new()
	mat.shader = Weather
	mat.set_shader_parameter("tint",Color(row[0]))
	mat.set_shader_parameter("drift",Vector2(row[1],row[2]))
	mat.set_shader_parameter("diameter",row[3])
	mat.set_shader_parameter("banks",banks)
	mat.set_shader_parameter("sky",SKY.find(_profile[5]))
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_custom_data = true
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE
	multi.mesh = quad
	multi.instance_count = 13 if banks else (240 if _profile[5]=="snow" else 124)
	for i in multi.instance_count:
		multi.set_instance_transform(i,Transform3D.IDENTITY)
		multi.set_instance_custom_data(i,Color(_rng.randf(),_rng.randf(),_rng.randf(),_rng.randf()))
	var veil := MultiMeshInstance3D.new()
	veil.name = "LowMist" if banks else "Air"
	veil.multimesh = multi
	veil.material_override = mat
	veil.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var extent := Vector3(layout.width*size,12,layout.height*size)
	veil.custom_aabb = AABB(-extent*0.5,extent)
	add_child(veil)
	_veils.append(multi)
	set_ambient_density(_density)

func inspection() -> Dictionary:
	return {"court":_court,"meshes":_counts.duplicate(),"roads":_roads.duplicate(),
		"shelves":_shelves.duplicate()}
