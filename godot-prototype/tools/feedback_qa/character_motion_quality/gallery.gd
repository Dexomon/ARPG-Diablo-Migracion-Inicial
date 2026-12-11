extends Node3D
const View=preload("res://scripts/presentation_v2/character_motion_quality/quality_view.gd")
func _ready()->void:
	var camera:=Camera3D.new()
	add_child(camera)
	camera.position=Vector3(12,15,20)
	camera.look_at(Vector3(6,1,3))
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=22
	camera.current=true
	var sun:=DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees=Vector3(-55,-35,0)
	var temp:=View.new()
	add_child(temp)
	var rows:=temp.catalog()
	temp.free()
	for i in range(rows.size()):
		var v:=View.new()
		add_child(v)
		v.position=Vector3((i%4)*3.5,0,floori(float(i)/4)*4)
		var r:Dictionary=rows[i]
		if v.configure({"profileId":"gallery","revision":1,"classId":r.classId,"equipment":{"arma":{"baseId":r.weapon,"rarity":"común"}}},0):
			v.consume({"profileId":"gallery","revision":1,"sequence":1,"semantic":"turn","yaw":1.2,"confirmed":true})
