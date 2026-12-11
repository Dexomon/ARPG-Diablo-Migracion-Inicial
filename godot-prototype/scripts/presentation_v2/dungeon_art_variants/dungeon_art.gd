extends RefCounted
## Skin modules over explicit A/B-approved mounting points, no room generator.
const Terrain=preload("res://scripts/presentation_v2/terrain_materials/terrain_materials.gd")
const Interior=preload("res://scripts/presentation_v2/interiors/interior_kit.gd")
const ROOT="res://assets/edran_dungeon_art_variants_v2/"
const CAP=96
const KINDS=["floor","wall","corner","entry","exit","sign"]
var _rows:Dictionary={}
var _terrain:=Terrain.new()
var _interior:=Interior.new()
var _meshes:Dictionary={}
var _accents:Dictionary={}
func _init()->void:
	var raw:Variant=JSON.parse_string(FileAccess.get_file_as_string(ROOT+"manifest.json"))
	if raw is Dictionary and raw.get("schema")=="edran-dungeon-art-1":
		for row in raw.rows: _rows[row.id]=row
func catalog()->Array:
	return _rows.values().duplicate(true)
func _rect_valid(r:Variant)->bool:
	return r is Rect2 and r.position.is_finite() and r.size.is_finite() and minf(r.size.x,r.size.y)>0 and maxf(r.size.x,r.size.y)<=192
func plan(kit_id:String,points:Array,reserved:Array,profile:String="standard")->Dictionary:
	if not _rows.has(kit_id) or profile not in Terrain.PROFILES or points.size()>CAP or reserved.size()>128: return {}
	for r in reserved:
		if not _rect_valid(r): return {}
	var kit:Dictionary=_rows[kit_id]
	var seen:Dictionary={}
	var accepted:Array[Dictionary]=[]
	var omitted:Array[String]=[]
	var occupied:Array=reserved.duplicate()
	for p in points:
		if not p is Dictionary or p.get("confirmed")!=true or not p.get("id") is String or p.id.is_empty() or p.id.length()>128 or seen.has(p.id) or p.get("kind") not in KINDS or not p.get("position") is Vector3 or not p.position.is_finite() or not p.get("quarterTurns") is int or p.quarterTurns<0 or p.quarterTurns>3 or not _rect_valid(p.get("mount")): return {}
		seen[p.id]=true
		var spec:Dictionary=kit.modules[KINDS.find(p.kind)]
		var size:=Vector2(spec.size[0],spec.size[2])
		if p.quarterTurns%2==1: size=Vector2(size.y,size.x)
		var footprint:=Rect2(Vector2(p.position.x,p.position.z)-size*.5,size).grow(.05)
		var blocked:bool=not p.mount.encloses(footprint)
		for r in occupied:
			if footprint.intersects(r): blocked=true
		if blocked:
			omitted.append(p.id)
			continue
		occupied.append(footprint)
		accepted.append({"id":p.id,"kind":p.kind,"position":p.position,"quarterTurns":p.quarterTurns,"footprint":footprint})
	return {"kitId":kit_id,"profile":profile,"accepted":accepted,"omitted":omitted}
func _mesh(size:Vector3)->BoxMesh:
	var key:=str(size)
	if not _meshes.has(key):
		var m:=BoxMesh.new()
		m.size=size
		_meshes[key]=m
	return _meshes[key]
func _accent(kit:Dictionary,profile:String)->Material:
	var key:String=kit.id+"/"+profile
	if not _accents.has(key):
		var mat:=StandardMaterial3D.new()
		mat.albedo_color=Color(kit.accent).lightened(.2) if profile=="contrast" else Color(kit.accent)
		mat.roughness=.9
		_accents[key]=mat
	return _accents[key]
func build(kit_id:String,points:Array,reserved:Array,profile:String="standard",lod:int=0)->Node3D:
	if lod not in [0,1]: return null
	var p:=plan(kit_id,points,reserved,profile)
	if p.is_empty(): return null
	var stage:=Node3D.new()
	var kit:Dictionary=_rows[kit_id]
	var groups:Dictionary={}
	for row in p.accepted:
		var spec:Dictionary=kit.modules[KINDS.find(row.kind)]
		var size:=Vector3(spec.size[0],spec.size[1],spec.size[2])
		var basis:=Basis(Vector3.UP,float(row.quarterTurns)*PI*.5)
		var mat:=_terrain.resolve(kit.biome,spec.surface,kit.variant,profile)
		if mat.is_empty():
			stage.free()
			return null
		var origin:Vector3=row.position
		_add(groups,"base/"+row.kind,size,mat.material,Transform3D(basis,origin+Vector3.UP*size.y*.5))
		if lod==0 and row.kind!="floor":
			var band:=Vector3(size.x,.13,size.z)
			var height:=size.y*.72 if spec.detail=="band" else size.y-.065
			_add(groups,"detail/"+row.kind,band,_accent(kit,profile),Transform3D(basis,origin+Vector3.UP*height))
			if spec.detail=="ribs":
				_add(groups,"detail/"+row.kind,band,_accent(kit,profile),Transform3D(basis,origin+Vector3.UP*.24))
	var count:=0
	for key in groups:
		var g:Dictionary=groups[key]
		var mm:=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=g.mesh
		mm.instance_count=g.transforms.size()
		for i in range(mm.instance_count): mm.set_instance_transform(i,g.transforms[i])
		var view:=MultiMeshInstance3D.new()
		view.multimesh=mm
		view.material_override=g.material
		view.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		stage.add_child(view)
		count+=mm.instance_count
	stage.set_meta("report",p.merged({"batches":groups.size(),"partInstances":count,"lod":lod}))
	return stage
func _add(groups:Dictionary,key:String,size:Vector3,mat:Material,transform:Transform3D)->void:
	if not groups.has(key): groups[key]={"mesh":_mesh(size),"material":mat,"transforms":[]}
	groups[key].transforms.append(transform)
func clear()->void:
	_meshes.clear()
	_accents.clear()
	_terrain.clear()
	_interior.clear()
