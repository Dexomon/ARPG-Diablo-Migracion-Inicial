extends RefCounted
const Graphics = preload("res://scripts/landscapes_c/graphics.gd")
## Runtime projection only; no collider, travel, spawn or reward changes.
const Architecture = preload("res://scripts/world_detail/architecture.gd")
const PropSurface=preload("res://scripts/world_detail/prop_surface.gdshader")
static var _surfaces := Architecture.palette
static var _prop_materials:Dictionary={}
const Terrain = preload("res://scripts/world_detail/terrain.gdshader")
const Validator = preload("res://scripts/region_core/region_validator.gd")
const STEPS := [Vector2i(0,-1),Vector2i(1,0),Vector2i(0,1),Vector2i(-1,0)]
const KIT := {
	"forest":["forest_oak","forest_mossrock","#52604b","#716044"],
	"ash":["ash_deadwood","ash_strata","#a88a65","#887252"],
	"frost":["frost_pine","frost_crystal","#728d98","#718c9c"],
	"citadel":["citadel_ruin","citadel_rubble","#777281","#8c8077"],
	"abyss":["abyss_fracture","abyss_basalt","#92534a","#634840"]
}
const PREFIX := "res://assets/edran_world_detail/"
static var _meshes: Dictionary = {}

static func _open(layout: Dictionary,c: Vector2i) -> bool:
	return c.x >= 0 and c.y >= 0 and c.x < layout.width and c.y < layout.height and layout.tiles[c.y][c.x] == 0

## A single shortest-path tree from the entrance; each road is made up of
## reciprocal cardinal edges, never crosses a solid cell or relocates a gate.
static func road_plan(layout: Dictionary, sites: Array = []) -> Dictionary:
	if not Validator.validate(layout): return {}
	var start := Vector2i(layout.entrance.x,layout.entrance.y)
	var queue: Array[Vector2i] = [start]
	var parents := {start:start}
	var at := 0
	while at < queue.size():
		var c := queue[at]
		at += 1
		for step in STEPS:
			var nxt: Vector2i = c+step
			if _open(layout,nxt) and not parents.has(nxt):
				parents[nxt] = c
				queue.append(nxt)
	var roads := {}
	for gate in layout.gates+sites:
		var cur := Vector2i(gate.x,gate.y)
		while cur != start and parents.has(cur):
			var next: Vector2i = parents[cur]
			var direction := STEPS.find(next-cur)
			roads[cur] = int(roads.get(cur,0)) | (1 << direction)
			roads[next] = int(roads.get(next,0)) | (1 << ((direction+2)%4))
			cur = next
	return roads

static func material(layout: Dictionary, size: float, ground: Color, accent: Color, roads: Dictionary, wall: bool) -> ShaderMaterial:
	var img := Image.create_empty(layout.width,layout.height,false,Image.FORMAT_RGBA8)
	img.fill(Color(0,0,0,0))
	for cell in roads:
		var bits: int = roads[cell]
		img.set_pixelv(cell,Color(float(bits&1),float((bits>>1)&1),float((bits>>2)&1),float((bits>>3)&1)))
	var mat := ShaderMaterial.new()
	mat.shader = Terrain
	Graphics.watch(mat)
	mat.set_shader_parameter("grid_size",Vector2(layout.width,layout.height))
	mat.set_shader_parameter("tile_size",size)
	mat.set_shader_parameter("ground_color",ground)
	mat.set_shader_parameter("accent_color",accent)
	mat.set_shader_parameter("road_color",Color(KIT[layout.paletteId][3]))
	mat.set_shader_parameter("road_mask",ImageTexture.create_from_image(img))
	mat.set_shader_parameter("wall_surface",wall)
	var surface:=_surfaces.resolve("stone" if wall else "ground",layout.paletteId)
	if surface.get("textured",false):
		mat.set_shader_parameter("detail_texture_available",true)
		mat.set_shader_parameter("surface_tex",surface.material.albedo_texture)
		mat.set_shader_parameter("texture_span",surface.tileMeters)
		if surface.material.normal_enabled:
			mat.set_shader_parameter("surface_normal",surface.material.normal_texture)
			mat.set_shader_parameter("relief_enabled",true)
	return mat

static func _find_mesh(node: Node) -> Mesh:
	if node is MeshInstance3D: return node.mesh
	for child in node.get_children():
		var mesh := _find_mesh(child)
		if mesh != null: return mesh
	return null

static func model_mesh(id: String) -> Mesh:
	if _meshes.has(id): return _meshes[id]
	var path := PREFIX+id+".glb"
	if not ResourceLoader.exists(path): return null
	var packed := load(path) as PackedScene
	if packed == null: return null
	var node := packed.instantiate()
	var mesh := _find_mesh(node)
	node.free()
	if mesh != null: _meshes[id] = mesh
	return mesh

static func center(layout: Dictionary,cell: Vector2i,tile_size: float) -> Vector3:
	return Vector3((cell.x+.5-layout.width*.5)*tile_size,0,(cell.y+.5-layout.height*.5)*tile_size)

static func prop_material(id:String,biome:String)->ShaderMaterial:
	var key:=id+"/"+biome
	if _prop_materials.has(key):return _prop_materials[key]
	var style:=1 if id in ["forest_oak","ash_deadwood","frost_pine"] else (2 if id=="refuge_house" else 0)
	var surfaces:Array=["bark","leaves","wood"] if style==1 else (["plaster","roof","wood"] if style==2 else ["stone","stone","stone"])
	var mat:=ShaderMaterial.new()
	mat.shader=PropSurface
	Graphics.watch(mat)
	mat.set_shader_parameter("style",style)
	var spans:=Vector3.ONE
	var relief:=true
	for i in 3:
		var row:=_surfaces.resolve(surfaces[i],biome)
		if not row.get("textured",false):return null
		mat.set_shader_parameter(["surface_a","surface_b","surface_c"][i],row.material.albedo_texture)
		spans[i]=row.tileMeters
		if row.material.normal_enabled:
			mat.set_shader_parameter(["normal_a","normal_b","normal_c"][i],row.material.normal_texture)
		else:
			relief=false
	mat.set_shader_parameter("tile_metres",spans)
	mat.set_shader_parameter("relief_enabled",relief)
	_prop_materials[key]=mat
	return mat

static func _batch(owner: Node3D, mesh: Mesh, transforms: Array[Transform3D], name_text: String, model_id:String, biome:String) -> void:
	if mesh == null or transforms.is_empty(): return
	var batch := MultiMesh.new()
	batch.transform_format = MultiMesh.TRANSFORM_3D
	batch.mesh = mesh
	batch.instance_count = transforms.size()
	for i in range(transforms.size()): batch.set_instance_transform(i,transforms[i])
	var node := MultiMeshInstance3D.new()
	node.name = name_text
	node.multimesh = batch
	node.material_override=prop_material(model_id,biome)
	# Geometry is instanced by sector. Cast real shadows only on the border
	# silhouettes; low ground decorations remain inexpensive.
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if name_text.begins_with("Border") else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	owner.add_child(node)

static func build(owner: Node3D,layout: Dictionary,tile_size: float,roads: Dictionary, sites: Array = []) -> Dictionary:
	if not KIT.has(layout.paletteId): return {}
	var model_ids: Array = KIT[layout.paletteId]
	var main := model_mesh(model_ids[0])
	var secondary := model_mesh(model_ids[1])
	if main == null or secondary == null: return {}
	var reserved := {}
	for p in layout.gates+layout.spawns+layout.props+[layout.entrance]+sites:
		reserved[Vector2i(p.x,p.y)] = true
	var rng := RandomNumberGenerator.new()
	rng.seed = layout.seed ^ 0x6D9F8
	var border := {}
	var small := {}
	var edge_count := 0
	var small_count := 0
	var positions: Array[Dictionary] = []
	var max_span := maxf(main.get_aabb().size.x,main.get_aabb().size.z)
	var small_span := maxf(secondary.get_aabb().size.x,secondary.get_aabb().size.z)
	var sector_size := 12
	for y in range(1,layout.height-1):
		for x in range(1,layout.width-1):
			var c := Vector2i(x,y)
			var sector := Vector2i(x/sector_size,y/sector_size)
			if not _open(layout,c):
				if rng.randf() > .60 or not STEPS.any(func(d): return _open(layout,c+d)): continue
				var scale_ := minf(tile_size*.64/max_span,rng.randf_range(.8,1.32))
				var pos := center(layout,c,tile_size)+Vector3(rng.randf_range(-.10,.10)*tile_size,1.15,rng.randf_range(-.10,.10)*tile_size)
				var basis := Basis(Vector3.UP,rng.randf()*TAU).scaled_local(Vector3.ONE*scale_)
				if not border.has(sector): border[sector]=[] as Array[Transform3D]
				border[sector].append(Transform3D(basis,pos))
				edge_count += 1
				positions.append({"cell":c,"kind":"border"})
			elif not reserved.has(c) and not roads.has(c) and rng.randf() < .27:
				var scale_ := minf(tile_size*.15/small_span,rng.randf_range(.09,.24))
				var pos := center(layout,c,tile_size)+Vector3(rng.randf_range(-.35,.35)*tile_size,0.01,rng.randf_range(-.35,.35)*tile_size)
				if not small.has(sector): small[sector]=[] as Array[Transform3D]
				small[sector].append(Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled_local(Vector3(scale_,scale_*.55,scale_)),pos))
				small_count += 1
				positions.append({"cell":c,"kind":"ground"})
	for sector in border: _batch(owner,main,border[sector],"Border_%d_%d"%[sector.x,sector.y],model_ids[0],layout.paletteId)
	for sector in small: _batch(owner,secondary,small[sector],"Ground_%d_%d"%[sector.x,sector.y],model_ids[1],layout.paletteId)
	return {"models":model_ids.slice(0,2),"borderCount":edge_count,"groundCount":small_count,"batches":border.size()+small.size(),"positions":positions}
