extends Node3D
const Kit=preload("res://scripts/presentation_v2/landmark_act1/landmark_kit.gd")
var kit:=Kit.new()
func _ready()->void:
	var camera:=Camera3D.new()
	add_child(camera)
	camera.position=Vector3(34,36,42)
	camera.look_at(Vector3(12,0,24))
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=64
	camera.current=true
	var light:=DirectionalLight3D.new()
	add_child(light)
	light.rotation_degrees=Vector3(-55,-35,0)
	for y in range(Kit.ZONES.size()):
		var rows:=kit.catalog(Kit.ZONES[y])
		for x in range(rows.size()):
			for lod in [0,1]:
				var n:=kit.build_landmark(rows[x].id,lod)
				if n==null: continue
				add_child(n)
				n.position=Vector3(x*12+lod*5.5,0,y*7)
				var label:=Label3D.new()
				n.add_child(label)
				label.position=Vector3(0,5,0)
				label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
				label.font_size=48
				label.text=rows[x].name+" / LOD"+str(lod)
