extends RefCounted
const Scenic=preload("res://scripts/presentation_v2/world_v2_scenic_adapter/adapter.gd")
const KITS:="res://assets/edran_v2_exploration_detail/kits.json"
const SURFACE_CAP:=128
static func kit(biome:String)->Dictionary:
	var data=JSON.parse_string(FileAccess.get_file_as_string(KITS))
	if not data is Array:return {}
	for row in data:
		if row.biome==biome:return row.duplicate(true)
	return {}
## Uses the canonical reservation callback from 086D; does not reserve or generate.
static func plan(context:Dictionary,props:Array,surfaces:Array,query:Callable)->Dictionary:
	var style:=kit(str(context.get("biome","")))
	if style.is_empty() or surfaces.size()>SURFACE_CAP:return {}
	for p in props:
		if not p is Dictionary or not p.get("assetId") in style.assets:return {}
	var pplan:=Scenic.plan(context,props,query)
	if pplan.is_empty():return {}
	var tile:=float(context.tileSize)
	var origin:Vector3=context.origin
	var paths:Array[Dictionary]=[]
	var seen:Dictionary={}
	for row in surfaces:
		if not row is Dictionary or row.get("confirmed")!=true or not row.get("cell") is Vector2i or not row.get("visible") is bool:return {}
		if not row.visible:continue
		var cell:Vector2i=row.cell
		if seen.has(cell):continue
		seen[cell]=true
		var rect:=Rect2i(cell,Vector2i.ONE)
		var response=query.call(rect)
		if not response is Dictionary or not response.get("ok") is bool:return {}
		if not response.ok or pplan.rows.any(func(p):return p.rect.intersects(rect)):continue
		paths.append({"cell":cell,"position":origin+Vector3((cell.x+0.5)*tile,0.018,(cell.y+0.5)*tile)})
	return {"props":pplan.rows,"surfaces":paths,"tile":tile,"biome":style.biome,"runtimeEnabled":false}
static func build(plan_data:Dictionary)->Node3D:
	if plan_data.get("runtimeEnabled")!=false or not plan_data.get("props") is Array or not plan_data.get("surfaces") is Array:return null
	var style:=kit(str(plan_data.get("biome","")))
	var tile=float(plan_data.get("tile",0))
	if style.is_empty() or not is_finite(tile) or tile<0.5 or tile>16 or plan_data.props.size()>128 or plan_data.surfaces.size()>SURFACE_CAP:return null
	var root:=Node3D.new()
	var groups:Dictionary={}
	for p in plan_data.props:
		if not p is Dictionary or not p.get("assetId") in style.assets or not p.get("lod") is int or p.lod not in [0,1] or not p.get("position") is Vector3 or not p.position.is_finite() or not p.get("quarterTurn") is int or p.quarterTurn not in [0,1,2,3]:root.free();return null
		var path:String=Scenic.ROOT+Scenic.ART[p.assetId].files[p.lod]
		if not groups.has(path):groups[path]=[]
		groups[path].append(Transform3D(Basis(Vector3.UP,float(p.quarterTurn)*PI*0.5),p.position))
	var prop_material:=StandardMaterial3D.new()
	prop_material.albedo_color=Color(style.propColor)
	prop_material.roughness=0.92
	for path in groups:
		var mesh:=load(path) as Mesh if ResourceLoader.exists(path,"Mesh") else null
		if mesh!=null:_batch(root,mesh,groups[path],prop_material)
	var transforms:Array=[]
	for surface in plan_data.surfaces:
		if not surface is Dictionary or not surface.get("position") is Vector3 or not surface.position.is_finite():root.free();return null
		transforms.append(Transform3D(Basis.IDENTITY,surface.position))
	if not transforms.is_empty():
		var plane:=PlaneMesh.new()
		plane.size=Vector2.ONE*tile*0.78
		var mat:=StandardMaterial3D.new()
		mat.albedo_color=Color(style.pathColor)
		mat.roughness=0.94
		_batch(root,plane,transforms,mat)
	return root
static func _batch(root:Node3D,mesh:Mesh,transforms:Array,material:Material)->void:
	var mm:=MultiMesh.new()
	mm.transform_format=MultiMesh.TRANSFORM_3D
	mm.mesh=mesh
	mm.instance_count=transforms.size()
	for i in range(transforms.size()):mm.set_instance_transform(i,transforms[i])
	var instance:=MultiMeshInstance3D.new()
	instance.multimesh=mm
	instance.material_override=material
	root.add_child(instance)
