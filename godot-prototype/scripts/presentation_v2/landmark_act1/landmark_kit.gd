extends RefCounted
## Standalone authored landmark kit. No gameplay or physical nodes.
const Bridge=preload("res://scripts/presentation_v2/world_placement/world_placement.gd")
const ROOT="res://assets/edran_landmark_act1_v2/"
const ZONES=["f0","c0","h0","l0","r0","m0","s0"]
var _bridge:=Bridge.new()
var _data:Dictionary={}
var _materials:Dictionary={}
var _meshes:Dictionary={}
func _init()->void:
	var d:Variant=JSON.parse_string(FileAccess.get_file_as_string(ROOT+"manifest.json"))
	if d is Dictionary and d.get("schema")=="edran-landmark-kit-1": _data=d
func catalog(zone:String)->Array:
	var out:Array=[]
	if zone not in ZONES: return out
	for r in _data.get("rows",[]):
		if r.zoneId==zone: out.append(r.duplicate(true))
	return out
static func _rank(s:String)->int:
	var h:=2166136261
	for b in s.to_utf8_buffer(): h=((h^b)*16777619)&4294967295
	return h
func plan(layout:Dictionary,occupied_cells:Array=[])->Dictionary:
	if layout.get("zoneId") not in ZONES or occupied_cells.size()>65536: return {}
	# Pinned 024D validator: identical fail-closed Chebyshev reserves; not B authority.
	var valid:Dictionary=_bridge._validate(layout,"standard")
	if valid.is_empty(): return {}
	var blocked:Dictionary=valid.blocked
	var w:=int(layout.width)
	var h:=int(layout.height)
	var occupied:Dictionary={}
	for cell in occupied_cells:
		if not Bridge._integer(cell,0,w*h-1): return {}
		occupied[int(cell)]=true
	var candidates:Array[Dictionary]=[]
	for sector in layout.sectors:
		var x0:=int(sector.x)-floori(float(sector.w)/2.0)
		var y0:=int(sector.y)-floori(float(sector.h)/2.0)
		for y in range(maxi(0,y0),mini(h,y0+int(sector.h))):
			for x in range(maxi(0,x0),mini(w,x0+int(sector.w))):
				if Bridge._floor(layout,x,y) and not blocked.has(y*w+x):
					candidates.append({"x":x,"y":y,"sector":sector.id})
	var placements:Array[Dictionary]=[]
	var omitted:Array[String]=[]
	var half:float=(2.5+.35+.001)/float(layout.tileSize)
	for r in catalog(layout.zoneId):
		var ranked:Array[Dictionary]=[]
		for c in candidates:
			ranked.append(c.merged({"rank":_rank("%d|%s|%s|%d|%d"%[int(layout.seed),r.id,c.sector,c.x,c.y])}))
		ranked.sort_custom(func(a,b):
			if a.rank!=b.rank: return a.rank<b.rank
			if a.y!=b.y: return a.y<b.y
			if a.x!=b.x: return a.x<b.x
			return String(a.sector)<String(b.sector))
		var placed:=false
		for p in ranked:
			var ok:=true
			for a in placements:
				if maxi(absi(int(a.x)-int(p.x)),absi(int(a.y)-int(p.y)))<3: ok=false
			if not ok: continue
			var cells:Array[int]=[]
			for y in range(floori(float(p.y)+.5-half),floori(float(p.y)+.5+half)+1):
				for x in range(floori(float(p.x)+.5-half),floori(float(p.x)+.5+half)+1):
					var k:=y*w+x
					if not Bridge._floor(layout,x,y) or blocked.has(k) or occupied.has(k): ok=false
					else: cells.append(k)
			if not ok: continue
			for k in cells: occupied[k]=true
			placements.append({"id":r.id,"x":p.x,"y":p.y,"sectorId":p.sector,"quarterTurns":(int(p.rank)>>8)%4,"cells":cells,
				"position":Vector3(float(layout.origin.x)+(float(p.x)+.5)*float(layout.tileSize),float(layout.origin.y),float(layout.origin.z)+(float(p.y)+.5)*float(layout.tileSize))})
			placed=true
			break
		if not placed: omitted.append(r.id)
	return {"zoneId":layout.zoneId,"placements":placements,"omitted":omitted,"reservedCells":blocked.size(),"occupiedCells":occupied.keys()}
func _material(id:String)->StandardMaterial3D:
	if not _materials.has(id):
		var m:=StandardMaterial3D.new()
		m.albedo_color=Color(_data.palette[id])
		m.roughness=.9
		_materials[id]=m
	return _materials[id]
func _mesh(shape:String,size:Vector3,lod:int)->PrimitiveMesh:
	var key:="%s/%s/%d"%[shape,str(size),lod]
	if not _meshes.has(key):
		var mesh:PrimitiveMesh
		if shape=="box":
			var box:=BoxMesh.new()
			box.size=size
			mesh=box
		elif shape=="sphere":
			var sphere:=SphereMesh.new()
			sphere.radius=.5
			sphere.height=1.0
			sphere.radial_segments=12 if lod==0 else 6
			sphere.rings=6 if lod==0 else 3
			mesh=sphere
		else:
			var cylinder:=CylinderMesh.new()
			cylinder.top_radius=0.0 if shape=="cone" else size.x*.5
			cylinder.bottom_radius=size.x*.5
			cylinder.height=size.y
			cylinder.radial_segments=12 if lod==0 else 6
			cylinder.rings=0
			mesh=cylinder
		_meshes[key]=mesh
	return _meshes[key]
func build_landmark(id:String,lod:int=0)->Node3D:
	if lod not in [0,1]: return null
	for r in _data.get("rows",[]):
		if r.id!=id: continue
		var root:=Node3D.new()
		root.set_meta("landmarkId",id)
		var count:=r.parts.size() if lod==0 else int(r.core)
		for i in range(count):
			var p:Dictionary=r.parts[i]
			var size:=Vector3(p.size[0],p.size[1],p.size[2])
			var node:=MeshInstance3D.new()
			node.mesh=_mesh(p.shape,size,lod)
			if p.shape=="sphere": node.scale=size
			node.position=Vector3(p.p[0],p.p[1],p.p[2])
			node.material_override=_material(p.mat)
			root.add_child(node)
		return root
	return null
func build(layout:Dictionary,lod:int=0,occupied_cells:Array=[])->Node3D:
	if lod not in [0,1]: return null
	var p:=plan(layout,occupied_cells)
	if p.is_empty(): return null
	var stage:=Node3D.new()
	for row in p.placements:
		var model:=build_landmark(row.id,lod)
		if model==null:
			stage.free()
			return null
		model.position=row.position
		model.rotation.y=float(row.quarterTurns)*PI*.5
		stage.add_child(model)
	stage.set_meta("plan",p)
	return stage
func inspection()->Dictionary:
	return {"materials":_materials.size(),"meshes":_meshes.size()}
func clear()->void:
	_materials.clear()
	_meshes.clear()
	_bridge.clear()
