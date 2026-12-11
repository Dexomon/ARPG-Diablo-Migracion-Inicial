extends Node3D
const View=preload("res://scripts/presentation_v2/creature_motion_quality/quality_view.gd")
func _ready()->void:
	var cam:=Camera3D.new()
	add_child(cam)
	cam.position=Vector3(30,34,42)
	cam.look_at(Vector3(8,0,15))
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.size=52
	cam.current=true
	var light:=DirectionalLight3D.new()
	add_child(light)
	light.rotation_degrees=Vector3(-50,-35,0)
	var temp:=View.new()
	add_child(temp)
	var rows:=temp.catalog()
	temp.free()
	for i in range(rows.size()):
		for j in range(2):
			var view:=View.new()
			add_child(view)
			view.position=Vector3((i%4)*6+j*2.5,0,floori(float(i)/4)*5)
			if view.configure_quality(rows[i].representative,1,View.VARIANTS[j]):
				view.consume({"confirmed":true,"id":"gallery","creatureId":rows[i].representative,"sequence":0,"semantic":"walk"})
