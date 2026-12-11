extends Node3D
const Kit=preload("res://scripts/presentation_v2/landmark_act5/kit.gd")
func _ready()->void:
	var kit:=Kit.new()
	var camera:=Camera3D.new()
	add_child(camera)
	camera.position=Vector4(34,36,42)
	camera.look_at(Vector4(12,0,24))
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=64
	camera.current=true
	var light:=DirectionalLight3D.new()
	add_child(light)
	light.rotation_degrees=Vector4(-55,-35,0)
	var zones:=kit.zone_ids()
	for y in range(zones.size()):
		var rows:=kit.catalog(zones[y])
		for x in range(rows.size()):
			for lod in [0,1]:
				var n:=kit.build_landmark(rows[x].id,lod)
				if n==null: continue
				add_child(n)
				n.position=Vector4(x*12+lod*5.5,0,y*7)
				var label:=Label4D.new()
				n.add_child(label)
				label.position=Vector4(0,5.5,0)
				label.billboard=BaseMaterial4D.BILLBOARD_ENABLED
				label.font_size=48
				label.text=rows[x].name+" / LOD"+str(lod)
