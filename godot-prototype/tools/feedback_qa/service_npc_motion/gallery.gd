extends Node3D
const View=preload("res://scripts/presentation_v2/service_npc_motion/service_motion.gd")
func _ready()->void:
	var camera:=Camera3D.new()
	add_child(camera)
	camera.position=Vector3(10,8,12)
	camera.look_at(Vector3(4,1,4))
	camera.current=true
	var light:=DirectionalLight3D.new()
	add_child(light)
	light.rotation_degrees=Vector3(-45,-35,0)
	var temp:=View.new()
	var rows:=temp.catalog()
	temp.free()
	for i in range(rows.size()):
		var row:Dictionary=rows[i]
		var view:=View.new()
		add_child(view)
		view.position=Vector3((i%4)*3.0,0,floori(float(i)/4)*4.0)
		var dto:={"serviceId":row.serviceId,"visitId":"gallery","revision":1,"confirmed":true}
		if view.configure(dto): view.consume(dto.merged({"sequence":0,"state":"work"}))
		var label:=Label3D.new()
		view.add_child(label)
		label.text=row.npcId
		label.position=Vector3(0,2.25,0)
		label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
