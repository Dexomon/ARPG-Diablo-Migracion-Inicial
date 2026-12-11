extends Node3D
const Kit=preload("res://scripts/presentation_v2/environment_dressing/dressing.gd")
func _ready()->void:
	var kit:=Kit.new()
	var cam:=Camera3D.new()
	add_child(cam)
	cam.position=Vector3(18,21,25)
	cam.look_at(Vector3(0,0,0))
	cam.current=true
	var light:=DirectionalLight3D.new()
	add_child(light)
	light.rotation_degrees=Vector3(-55,-30,0)
	for act in range(5):
		var folder:="world_placement" if act==0 else "landmark_act"+str(act+1)
		var dto:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://tests/presentation_v2/"+folder+"/fixtures/f"+str(act)+".json"))
		var p:=kit.plan(dto,[],"low")
		var sample:=Node3D.new()
		add_child(sample)
		sample.position=Vector3(-7,0,act*3-6)
		var rows:=kit.catalog(p.get("biome",""))
		for i in range(rows.size()):
			var r:Dictionary=rows[i]
			var node:=MeshInstance3D.new()
			node.mesh=kit._mesh(r,0)
			if r.shape=="sphere": node.scale=Vector3(r.size[0],r.size[1],r.size[2])
			node.position=Vector3(i*1.25,float(r.size[1])*.5,0)
			var material:=kit._terrain.resolve(r.biome,r.surface,"weathered","standard")
			node.material_override=material.get("material")
			sample.add_child(node)
