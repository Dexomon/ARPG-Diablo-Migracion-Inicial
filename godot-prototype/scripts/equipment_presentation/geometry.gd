extends RefCounted
## Pure geometric diagnostics; transform-aware local bounds. No colliders.
static func meshes(node:Node,origin:Node3D) -> Dictionary:
	var box:=AABB()
	var has:=false
	var triangles:=0
	var surfaces:=0
	var instances:=0
	var materials:Dictionary={}
	if node is MeshInstance3D and node.mesh!=null:
		instances+=1
		var xf:Transform3D=origin.global_transform.affine_inverse()*node.global_transform
		var local:AABB=node.mesh.get_aabb()
		for i in 8:
			var point:Vector3=xf*local.get_endpoint(i)
			box=box.expand(point) if has else AABB(point,Vector3.ZERO)
			has=true
		for i in node.mesh.get_surface_count():
			surfaces+=1
			var arrays:Array=node.mesh.surface_get_arrays(i)
			var indices=arrays[Mesh.ARRAY_INDEX]
			triangles+=int(indices.size()/3) if indices!=null else int(arrays[Mesh.ARRAY_VERTEX].size()/3)
			var mat:Material=node.mesh.surface_get_material(i)
			if mat!=null: materials[mat.get_instance_id()]=true
	for child in node.get_children():
		var part:=meshes(child,origin)
		if part.has:
			box=box.merge(part.bounds) if has else part.bounds
			has=true
		triangles+=part.triangles
		surfaces+=part.surfaces
		instances+=part.instances
		materials.merge(part.materials)
	return {"has":has,"bounds":box,"triangles":triangles,"surfaces":surfaces,"instances":instances,"materials":materials}
