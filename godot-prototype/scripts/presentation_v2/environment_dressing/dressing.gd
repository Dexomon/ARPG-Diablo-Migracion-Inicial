extends RefCounted
const Bridge=preload("res://scripts/presentation_v2/world_placement/world_placement.gd")
const Terrain=preload("res://scripts/presentation_v2/terrain_materials/terrain_materials.gd")
const Art=preload("res://scripts/presentation_v2/world/act_art_kit.gd")
const ROOT="res://assets/edran_environment_dressing_v2/"
const CAP=128
const PROFILES={"low":4,"standard":8,"high":12}
var _bridge:=Bridge.new()
var _terrain:=Terrain.new()
var _art:=Art.new()
var _rows:Dictionary={}
var _meshes:Dictionary={}
func _init()->void:
	var raw:Variant=JSON.parse_string(FileAccess.get_file_as_string(ROOT+"manifest.json"))
	if raw is Dictionary and raw.get("schema")=="edran-dressing-1":
		for r in raw.rows: _rows[r.id]=r
func catalog(biome:String)->Array:
	var result:Array=[]
	for r in _rows.values():
		if r.biome==biome: result.append(r.duplicate(true))
	return result
static func _rank(value:String)->int:
	var h:=2166136261
	for b in value.to_utf8_buffer(): h=((h^b)*16777619)&4294967295
	return h
func plan(layout:Dictionary,occupied_cells:Array=[],quality:String="standard")->Dictionary:
	if not PROFILES.has(quality) or occupied_cells.size()>65536: return {}
	var valid:=_bridge._validate(layout,quality)
	if valid.is_empty(): return {}
	var act:=int(String(layout.zoneId)[1])
	var biome:String=Art.BIOMES[act]
	if _art.act_style(act).is_empty(): return {}
	var rows:=catalog(biome)
	if rows.size()!=12: return {}
	var blocked:Dictionary=valid.blocked
	var occupied:Dictionary={}
	var w:=int(layout.width)
	var h:=int(layout.height)
	var tile:=float(layout.tileSize)
	for k in occupied_cells:
		if not Bridge._integer(k,0,w*h-1): return {}
		occupied[int(k)]=true
	var out:Array[Dictionary]=[]
	var sectors:Array=layout.sectors.duplicate()
	sectors.sort_custom(func(a,b):return String(a.id)<String(b.id))
	for s in sectors:
		if out.size()>=CAP: break
		var candidates:Array[Dictionary]=[]
		var x0:=int(s.x)-floori(float(s.w)*.5)
		var y0:=int(s.y)-floori(float(s.h)*.5)
		for y in range(maxi(0,y0),mini(h,y0+int(s.h))):
			for x in range(maxi(0,x0),mini(w,x0+int(s.w))):
				var k:=y*w+x
				if Bridge._floor(layout,x,y) and not blocked.has(k) and not occupied.has(k):
					candidates.append({"x":x,"y":y,"rank":_rank("%d|%s|%d|%d"%[int(layout.seed),s.id,x,y])})
		candidates.sort_custom(func(a,b):return a.rank<b.rank if a.rank!=b.rank else (a.y<b.y if a.y!=b.y else a.x<b.x))
		var n:=0
		for c in candidates:
			if n>=int(PROFILES[quality]) or out.size()>=CAP: break
			var k:=int(c.y)*w+int(c.x)
			if occupied.has(k): continue
			var r:Dictionary=rows[int(c.rank)%12]
			var scale_factor:float=r.variants[(int(c.rank)>>8)%3]
			var size:=Vector2(float(r.size[0]),float(r.size[2]))*scale_factor
			var turns:=(int(c.rank)>>16)%4
			if turns%2==1: size=Vector2(size.y,size.x)
			# Only center placement; footprint plus margin must fit wholly in this cell.
			if maxf(size.x,size.y)+2*float(r.clearance)>=tile: continue
			occupied[k]=true
			n+=1
			out.append({"id":"dress/%s/%d-%d"%[layout.zoneId,c.x,c.y],"kitId":r.id,"cell":k,"sectorId":s.id,"scale":scale_factor,"turns":turns,"position":Vector3(float(layout.origin.x)+(float(c.x)+.5)*tile,float(layout.origin.y),float(layout.origin.z)+(float(c.y)+.5)*tile)})
	return {"biome":biome,"placements":out,"occupiedCells":occupied.keys(),"reservedCells":blocked.size(),"cap":CAP}
func _mesh(row:Dictionary,lod:int)->PrimitiveMesh:
	var key:String=row.id+"/"+str(lod)
	if not _meshes.has(key):
		var mesh:PrimitiveMesh
		var size:=Vector3(row.size[0],row.size[1],row.size[2])
		match row.shape:
			"box":
				var box:=BoxMesh.new()
				box.size=size
				mesh=box
			"sphere":
				var sphere:=SphereMesh.new()
				sphere.radius=.5
				sphere.height=1
				sphere.radial_segments=10 if lod==0 else 6
				sphere.rings=5 if lod==0 else 3
				mesh=sphere
			_:
				var cylinder:=CylinderMesh.new()
				cylinder.top_radius=0.0 if row.shape=="cone" else size.x*.5
				cylinder.bottom_radius=size.x*.5
				cylinder.height=size.y
				cylinder.radial_segments=8 if lod==0 else 4
				cylinder.rings=0
				mesh=cylinder
		_meshes[key]=mesh
	return _meshes[key]
func build(layout:Dictionary,occupied_cells:Array=[],quality:String="standard",lod:int=0)->Node3D:
	if lod not in [0,1]: return null
	var p:=plan(layout,occupied_cells,quality)
	if p.is_empty(): return null
	var stage:=Node3D.new()
	var groups:Dictionary={}
	for row in p.placements:
		if not groups.has(row.kitId): groups[row.kitId]=[]
		groups[row.kitId].append(row)
	var fallback:=0
	for key in groups:
		var r:Dictionary=_rows[key]
		var mat:=_terrain.resolve(r.biome,r.surface,"weathered","low" if quality=="low" else "standard")
		if mat.is_empty():
			stage.free()
			return null
		var mm:=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=_mesh(r,lod)
		mm.instance_count=groups[key].size()
		for i in range(mm.instance_count):
			var item:Dictionary=groups[key][i]
			var s:float=item.scale
			var scale:=Vector3.ONE*s
			if r.shape=="sphere": scale*=Vector3(r.size[0],r.size[1],r.size[2])
			var basis:=Basis(Vector3.UP,float(item.turns)*PI*.5).scaled(scale)
			var pos:Vector3=item.position+Vector3.UP*float(r.size[1])*s*.5
			mm.set_instance_transform(i,Transform3D(basis,pos))
		var view:=MultiMeshInstance3D.new()
		view.multimesh=mm
		view.material_override=mat.material
		view.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		stage.add_child(view)
		if mat.fallback: fallback+=mm.instance_count
	stage.set_meta("report",{"placements":p.placements.size(),"batches":groups.size(),"fallbacks":fallback,"lod":lod,"occupiedCells":p.occupiedCells})
	return stage
func clear()->void:
	_meshes.clear()
	_terrain.clear()
	_bridge.clear()
	_art.clear()
