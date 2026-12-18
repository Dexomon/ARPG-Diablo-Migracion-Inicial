extends RefCounted
## The physics grid remains authoritative. Only its exposed perimeter needs
## tessellation. Solid interiors share a single quad per cell.
const Steps = preload("res://scripts/landscapes_c/paths.gd")
const NEIGHBORS := [Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT,
	Vector2i(-1,-1),Vector2i(1,-1),Vector2i(1,1),Vector2i(-1,1)]
const CHUNK := 12

static func build(parent: Node3D, layout: Dictionary, size: float, height: float, material: ShaderMaterial) -> void:
	material.set_shader_parameter("bank_height",height)
	var meshes := []
	for splits in [0,7]:
		var plane := PlaneMesh.new()
		plane.size = Vector2.ONE * size
		plane.subdivide_width = splits
		plane.subdivide_depth = splits
		meshes.append(plane)
	var origin := Vector3(-layout.width * size * .5,0,-layout.height * size * .5)
	for y in range(0,layout.height,CHUNK):
		for x in range(0,layout.width,CHUNK):
			var batches := [[],[]]
			for j in range(y,mini(y+CHUNK,layout.height)):
				for i in range(x,mini(x+CHUNK,layout.width)):
					if layout.tiles[j][i] == 0: continue
					var mask := 0
					for k in NEIGHBORS.size():
						if Steps.open(layout,Vector2i(i,j)+NEIGHBORS[k]):
							mask |= 1 << k
					batches[int(mask!=0)].append(Vector3i(i,j,mask))
			for index in 2:
				var cells: Array = batches[index]
				if cells.is_empty(): continue
				var batch := MultiMesh.new()
				batch.transform_format = MultiMesh.TRANSFORM_3D
				batch.use_custom_data = true
				batch.mesh = meshes[index]
				batch.instance_count = cells.size()
				for i in cells.size():
					var cell: Vector3i = cells[i]
					var p := origin + Vector3((cell.x+.5)*size,0,(cell.y+.5)*size)
					batch.set_instance_transform(i,Transform3D(Basis.IDENTITY,p))
					batch.set_instance_custom_data(i,Color(cell.z/255.0,0,0,1))
				var part := MultiMeshInstance3D.new()
				part.multimesh = batch
				part.material_override = material
				part.extra_cull_margin = height+.4
				parent.add_child(part)
