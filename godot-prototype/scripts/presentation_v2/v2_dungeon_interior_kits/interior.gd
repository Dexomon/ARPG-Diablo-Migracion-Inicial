extends RefCounted
const Detail=preload("res://scripts/presentation_v2/v2_exploration_detail/detail.gd")
const MAX_PROPS:=96
const KITS:="res://assets/edran_v2_dungeon_interior_kits/kits.json"
static func plan(context:Dictionary,rows:Array,query:Callable)->Dictionary:
	if context.get("confirmed")!=true or context.get("visible")!=true or not query.is_valid() or rows.size()>MAX_PROPS:return {}
	var style:=Detail.kit(str(context.get("biome","")))
	if style.is_empty():return {}
	var out:Array[Dictionary]=[]
	var used:Array[Rect2i]=[]
	for row in rows:
		if not row is Dictionary or not row.get("cell") is Vector2i or not row.get("position") is Vector3 or not row.position.is_finite() or row.get("role") not in ["room","corridor","chamber"] or not row.get("visible") is bool or not row.get("decorativeApproved") is bool:return {}
		if not row.visible or not row.decorativeApproved or (row.role=="chamber" and row.get("discoveryConfirmed")!=true):continue
		var rect:=Rect2i(row.cell,Vector2i.ONE)
		if used.any(func(r):return r.intersects(rect)):continue
		var result=query.call(rect)
		if not result is Dictionary or not result.get("ok") is bool or not result.get("walkable") is bool:return {}
		if not result.ok or result.walkable:continue
		used.append(rect)
		out.append({"position":row.position,"role":row.role,"cell":row.cell})
	return {"biome":style.biome,"rows":out,"runtimeEnabled":false}
static func build(data:Dictionary)->Node3D:
	if data.get("runtimeEnabled")!=false or not data.get("rows") is Array or data.rows.size()>MAX_PROPS:return null
	var style:=Detail.kit(str(data.get("biome","")))
	if style.is_empty():return null
	var root:=Node3D.new()
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=Color(style.propColor)
	mat.roughness=.9
	var groups:Dictionary={"room":[],"corridor":[],"chamber":[]}
	for row in data.rows:
		if not row is Dictionary or not groups.has(row.get("role")) or not row.get("position") is Vector3 or not row.position.is_finite():root.free();return null
		groups[row.role].append(Transform3D(Basis.IDENTITY,row.position))
	for role in groups:
		if groups[role].is_empty():continue
		var mesh:=CylinderMesh.new()
		mesh.radial_segments=6 if role=="chamber" else 4
		mesh.top_radius=.16 if role=="corridor" else .28
		mesh.bottom_radius=.22 if role=="corridor" else .34
		mesh.height=.7 if role=="chamber" else 1.15
		Detail._batch(root,mesh,groups[role],mat)
	return root
