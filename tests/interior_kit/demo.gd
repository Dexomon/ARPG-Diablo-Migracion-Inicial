extends Node3D
const C:=preload("res://scripts/interior_kit/catalog.gd")
const V:=preload("res://scripts/interior_kit/view.gd")
func _ready()->void:
	var choices:=[["town","refuge"],["h0","dwelling"],["i2","inn"],["i0","workshop"],["r3","crypt"],["c2","cave"],["m1","mine"],["i3","temple"],["f0","camp"],["l4","fortress"]]
	for i in range(choices.size()):
		var row:Array=choices[i]
		var room:=C.make_room(row[0],row[1],4,4)
		var o:=Vector3((i%5-2)*14,0,(i/5)*14-7)
		var view:=V.new();add_child(view);view.build(room,3,o)
		var floor_mesh:=BoxMesh.new();floor_mesh.size=Vector3(12,0.1,12)
		var floor_node:=MeshInstance3D.new();floor_node.mesh=floor_mesh;floor_node.position=o+Vector3(6,-0.05,6)
		var material:=StandardMaterial3D.new();material.albedo_color=Color("#353038")
		floor_node.material_override=material;add_child(floor_node)
		var label:=Label3D.new();label.text=room.kind+" / "+room.biome;label.position=o+Vector3(6,0.1,6)
		label.rotation.x=-PI/2;label.pixel_size=0.012;add_child(label)
	var cam:=Camera3D.new();add_child(cam);cam.position=Vector3(6,70,48);cam.look_at(Vector3(6,0,6));cam.projection=Camera3D.PROJECTION_ORTHOGONAL;cam.size=78;cam.current=true
	var sun:=DirectionalLight3D.new();sun.rotation_degrees=Vector3(-60,-20,0);add_child(sun)
