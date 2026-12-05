extends Node3D
## Montaje opcional de candidatos. No colisión, interacción, puertas ni actores.
const RV := preload("res://scripts/region_core/region_validator.gd")
const SC := preload("res://scripts/open_world_content/catalog.gd")
const SP := preload("res://scripts/open_world_content/planner.gd")
const LC := preload("res://scripts/landmark_core/catalog.gd")
const LP := preload("res://scripts/landmark_core/planner.gd")
const Meshes := preload("res://assets/edran_slice_world/mesh_library.gd")
const World := preload("res://scripts/world_core/world_catalog.gd")
const VERSION := "edran-slice-landmark-view-1"
const MAX_MESHES := 32
const MAX_LIGHTS := 0
const MAX_DRAWS := 32 # superficies opacas, no estimación GPU
const SITE_IDS := ["site/f0/shelter","site/f0/trail","site/f0/secret","site/r0/ruin","site/r0/camp"]
const LANDMARK_IDS := ["landmark/f0/ridge","landmark/f0/bridge","landmark/r0/arch","landmark/r0/pillar"]
const PALETTE := {"bark":"#61463a","roof":"#89754a","moss":"#5b7351","stone":"#8b9183","ruin":"#aaa194","copper":"#b2874f","shadow":"#4b5650"}
var _root: Node3D
var _cache: Dictionary = {}
var _materials: Dictionary = {}
var _report: Dictionary = {}
var _tile := 0.0
var _records: Array[Dictionary] = []

static func plan(layout: Dictionary) -> Dictionary:
	if not RV.validate(layout) or layout.zoneId not in ["f0","r0"]: return {}
	var site_report := SP.plan_report(layout,SC.list_for_zone(layout.zoneId))
	var landmark_report := LP.plan(layout,site_report.placements,LC.list_for_zone(layout.zoneId))
	return {"sites":site_report,"landmarks":landmark_report}

static func route() -> Array[Dictionary]:
	return [World.get_gate("town","f0"),World.get_gate("f0","r0"),World.get_gate("r0","f0"),World.get_gate("f0","town")]

func build(layout: Dictionary, placements: Dictionary, options: Dictionary) -> bool:
	if options.size()!=3 or typeof(options.get("origin"))!=TYPE_VECTOR3 or typeof(options.get("tileSize")) not in [TYPE_INT,TYPE_FLOAT] or typeof(options.get("protectedCells"))!=TYPE_ARRAY: return false
	var origin: Vector3 = options.origin
	if not origin.is_finite() or origin.length()>100000 or options.protectedCells.size()>512: return false
	var expected := plan(layout)
	if expected.is_empty() or not SP.exact(placements,expected): return false
	var tile: float = options.tileSize
	if tile != (9.0 if layout.zoneId=="f0" else 6.0): return false
	var protected := {}
	for cell in options.protectedCells:
		if typeof(cell)!=TYPE_VECTOR2I or cell.x<0 or cell.x>=layout.width or cell.y<0 or cell.y>=layout.height or protected.has(cell): return false
		protected[cell]=true
	clear()
	_tile=tile
	_root=Node3D.new()
	_root.name="SliceLandmarks"
	_root.position=origin
	add_child(_root)
	var omitted: Array[String]=[]
	var selected: Array[String]=[]
	for id in placements.sites.omitted:
		if id in SITE_IDS: omitted.append(id)
	for id in placements.landmarks.omitted:
		if id in LANDMARK_IDS: omitted.append(id)
	for site in placements.sites.placements:
		var id: String=site.siteId
		if id not in SITE_IDS: continue
		var cell:=Vector2i(site.x,site.y)
		if protected.has(cell):
			omitted.append(id)
			continue
		var p:=Vector3(cell.x+.5,0,cell.y+.5)*tile
		_site(id,cell,p)
		selected.append(id)
	for lm in placements.landmarks.placements:
		var id: String=lm.landmarkId
		if id not in LANDMARK_IDS: continue
		var footprint:=Rect2i(lm.x,lm.y,lm.width,lm.height)
		var blocked:=false
		for cell in protected:
			if footprint.has_point(cell): blocked=true
		if blocked:
			omitted.append(id)
			continue
		var p:=Vector3(lm.x+lm.width*.5,0,lm.y+lm.height*.5)*tile
		_landmark(id,footprint,p)
		selected.append(id)
	var draws:=0
	var triangles:=0
	for child in _root.get_children():
		draws+=child.mesh.get_surface_count()
		for surface in range(child.mesh.get_surface_count()):
			triangles+=int(child.mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX].size()/3)
	if _records.size()>MAX_MESHES or draws>MAX_DRAWS:
		clear()
		return false
	_report={"version":VERSION,"zoneId":layout.zoneId,"seed":layout.seed,"origin":origin,
		"tileSize":tile,"selected":selected,"omitted":omitted,"meshes":_records.size(),
		"lights":0,"drawUpperBound":draws,"triangles":triangles,"uniqueMeshes":_cache.size(),
		"uniqueMaterials":_materials.size(),"pieces":_records.duplicate(true)}
	return true

func _piece(id: String, footprint: Rect2i, key: String, paint: String, pos: Vector3, scale_: Vector3) -> void:
	if not _cache.has(key): _cache[key]=Meshes.make(key)
	if not _materials.has(paint):
		var material:=StandardMaterial3D.new()
		material.albedo_color=Color(PALETTE[paint])
		material.roughness=.88
		material.cull_mode=BaseMaterial3D.CULL_DISABLED
		_materials[paint]=material
	var n:=MeshInstance3D.new()
	n.mesh=_cache[key]
	n.material_override=_materials[paint]
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.position=pos
	n.scale=scale_*_tile
	_root.add_child(n)
	_records.append({"id":id,"meshKey":key,"paint":paint,"footprint":footprint,"bounds":n.transform*n.mesh.get_aabb()})

func _site(id: String, cell: Vector2i, p: Vector3) -> void:
	# Esquina NW o SE: deja una cruz central del 40% de cada celda intacta.
	var fp:=Rect2i(cell,Vector2i.ONE)
	var corner:=p+Vector3(-.34,0,-.34)*_tile
	var other:=p+Vector3(.34,0,.34)*_tile
	match id:
		"site/f0/shelter":
			_piece(id,fp,"braced_post","bark",corner,Vector3(.16,.21,.16))
			_piece(id,fp,"roof","roof",corner+Vector3(0,.16,0)*_tile,Vector3(.28,.10,.28))
			_piece(id,fp,"clay_vessel","copper",other,Vector3(.15,.16,.15))
		"site/f0/trail":
			_piece(id,fp,"braced_post","bark",corner,Vector3(.13,.23,.13))
			_piece(id,fp,"route_notch","copper",corner+Vector3(0,.16,0)*_tile,Vector3(.27,.10,.08))
		"site/f0/secret":
			# Discreto, sin brillo, rótulo, recompensa ni indicador de secreto.
			_piece(id,fp,"relief","moss",corner,Vector3(.22,.07,.21))
		"site/r0/ruin":
			_piece(id,fp,"broken_pier","ruin",corner,Vector3(.28,.27,.25))
			_piece(id,fp,"relief","stone",other,Vector3(.25,.09,.20))
		"site/r0/camp":
			_piece(id,fp,"relief","shadow",corner,Vector3(.25,.12,.24))
			_piece(id,fp,"clay_vessel","copper",other,Vector3(.19,.17,.19))

func _landmark(id: String, fp: Rect2i, p: Vector3) -> void:
	match id:
		"landmark/f0/ridge":
			_piece(id,fp,"root_ridge","stone",p,Vector3(2.35,.72,1.3))
			for offset in [-.75,.75]:
				_piece(id,fp,"root_column","moss",p+Vector3(offset,0,.47)*_tile,Vector3(.68,.54,.69))
		"landmark/f0/bridge":
			# Restos, nunca puente transitable ni una puerta.
			for offset in [-.45,.45]:
				_piece(id,fp,"broken_pier","stone",p+Vector3(offset,0,0)*_tile,Vector3(.55,.42,.77))
		"landmark/r0/arch":
			_piece(id,fp,"arch","ruin",p,Vector3(1.55,.78,.48))
			_piece(id,fp,"relief","shadow",p+Vector3(.60,0,.52)*_tile,Vector3(.47,.16,.40))
		"landmark/r0/pillar":
			_piece(id,fp,"broken_pier","ruin",p,Vector3(.68,.66,.68))

func inspection() -> Dictionary:
	return _report.duplicate(true)

func clear() -> void:
	if is_instance_valid(_root):
		remove_child(_root)
		_root.free()
	_root=null
	_records.clear()
	_report.clear()
	# Resources are deliberately held for rebuilds; bounded by fixed authored palette.
