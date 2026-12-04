extends Node3D
const View := preload("res://scripts/world_presentation_view/view.gd")
const Gen := preload("res://scripts/region_core/region_generator.gd")
const Styles := preload("res://scripts/world_presentation_core/biome_style.gd")
func _ready() -> void:
	var layout := Gen.generate("f0",42,1,0)
	var style := Styles.get_style(layout.paletteId)
	var floor_mesh := BoxMesh.new()
	floor_mesh.size = Vector3(2,0.12,2)
	var floor_mat := StandardMaterial3D.new()
	floor_mat.albedo_color = Color(style.groundColor)
	floor_mesh.material = floor_mat
	var wall_mesh := BoxMesh.new()
	wall_mesh.size = Vector3(2,0.7,2)
	var wall_mat := StandardMaterial3D.new()
	wall_mat.albedo_color = Color(style.wallColor)
	wall_mesh.material = wall_mat
	for tile in [0,1]:
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = floor_mesh if tile==0 else wall_mesh
		var positions: Array[Vector3] = []
		for y in range(layout.height):
			for x in range(layout.width):
				if layout.tiles[y][x]==tile:
					positions.append(Vector3((x+0.5)*2,-0.06 if tile==0 else 0.3,(y+0.5)*2))
		mm.instance_count=positions.size()
		for i in range(positions.size()):
			mm.set_instance_transform(i,Transform3D(Basis.IDENTITY,positions[i]))
		var node := MultiMeshInstance3D.new()
		node.multimesh=mm
		add_child(node)
	var view := View.new()
	add_child(view)
	view.build(layout,{"environment":true})
	var camera := Camera3D.new()
	add_child(camera)
	camera.position=Vector3(layout.width,layout.width*1.35,layout.height*1.63)
	camera.look_at(Vector3(layout.width,0,layout.height))
	camera.current=true
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-60,-30,0)
	sun.light_energy=0.6
	add_child(sun)
