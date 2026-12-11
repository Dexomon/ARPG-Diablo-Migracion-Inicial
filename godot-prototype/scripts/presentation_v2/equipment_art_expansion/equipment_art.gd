extends RefCounted
## Modular display candidates, never replace fitted skin or canonical item identity.
const Catalog=preload("res://scripts/equipment_presentation/catalog.gd")
const ROOT="res://assets/edran_equipment_art_expansion_v2/"
const QUALITIES=["ordinaria","ancestral","primordial"]
var _rows:Dictionary={}
var _catalog:=Catalog.new()
var _materials:Dictionary={}
var _meshes:Dictionary={}
func _init()->void:
	var raw:Variant=JSON.parse_string(FileAccess.get_file_as_string(ROOT+"manifest.json"))
	if raw is Dictionary and raw.get("schema")=="edran-equipment-art-expansion-1":
		for r in raw.rows: _rows[r.classId+"/"+r.slot]=r
func catalog()->Array:
	return _rows.values().duplicate(true)
func describe(item:Dictionary,class_id:String,lod:int=0)->Dictionary:
	if lod not in [0,1] or item.get("confirmed")!=true or not item.get("baseId") is String or not item.get("slot") is String or item.get("quality") not in QUALITIES: return {}
	var canonical:=Catalog.describe(item.baseId,item.slot)
	if canonical.is_empty() or class_id not in canonical.classes: return {}
	var row:Dictionary=_rows.get(class_id+"/"+item.slot,{})
	if row.is_empty() or item.baseId not in row.bases: return {}
	return row.duplicate(true).merged({"baseId":item.baseId,"quality":item.quality,"lod":lod,"referenceOnly":true,"canonicalPivot":canonical.pivot})
func _mat(color:Color)->StandardMaterial3D:
	var key:=color.to_html()
	if not _materials.has(key):
		var m:=StandardMaterial3D.new()
		m.albedo_color=color
		m.metallic=.35
		m.roughness=.68
		_materials[key]=m
	return _materials[key]
func _part(root:Node3D,shape:String,size:Vector3,position:Vector3,color:Color,lod:int)->void:
	var key:=shape+"/"+str(size)+"/"+str(lod)
	if not _meshes.has(key):
		var mesh:PrimitiveMesh
		if shape=="torus":
			var t:=TorusMesh.new()
			t.inner_radius=.35
			t.outer_radius=.5
			t.rings=16 if lod==0 else 8
			t.ring_segments=8 if lod==0 else 4
			mesh=t
		elif shape=="sphere":
			var s:=SphereMesh.new()
			s.radius=.5
			s.height=1.0
			s.radial_segments=12 if lod==0 else 6
			s.rings=6 if lod==0 else 3
			mesh=s
		else:
			var b:=BoxMesh.new()
			b.size=Vector3.ONE
			mesh=b
		_meshes[key]=mesh
	var n:=MeshInstance3D.new()
	n.mesh=_meshes[key]
	n.scale=size
	n.position=position
	if shape=="torus": n.rotation.x=PI*.5
	n.material_override=_mat(color)
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(n)
func build_reference(item:Dictionary,class_id:String,lod:int=0)->Node3D:
	var r:=describe(item,class_id,lod)
	if r.is_empty(): return null
	var stage:=Node3D.new()
	var accent:=Color(r.accent).lightened(.12*QUALITIES.find(r.quality))
	var fallback:=false
	# Existing true weapon/armor geometry, retain its canonical pivot. No new mount.
	var original:=_catalog.instantiate_model(r.baseId,r.slot)
	if original!=null:
		stage.add_child(original)
	else:
		fallback=true
		var size:=Vector3(r.size[0],r.size[1],r.size[2])
		_part(stage,r.shape,size,Vector3.UP*size.y*.5,accent,lod)
	# Separate display ornament below the reference, NOT a wearable overlay or socket.
	var emblem:=Node3D.new()
	stage.add_child(emblem)
	_part(emblem,"box",Vector3(.42,.05,.42),Vector3(0,-.09,0),Color("#383538"),lod)
	for i in range(QUALITIES.find(r.quality)+1):
		_part(emblem,"box",Vector3(.07,.07,.07),Vector3((i-.8)*.12,-.045,.17),accent,lod)
	if lod==0:
		_part(emblem,"sphere",Vector3(.13,.08,.13),Vector3(0,-.045,-.13),accent,lod)
	stage.set_meta("report",{"baseId":r.baseId,"slot":r.slot,"quality":r.quality,"classId":class_id,"lod":lod,"fallback":fallback,"referenceOnly":true,"crest":r.crest})
	return stage
func clear()->void:
	_catalog.clear()
	_materials.clear()
	_meshes.clear()
