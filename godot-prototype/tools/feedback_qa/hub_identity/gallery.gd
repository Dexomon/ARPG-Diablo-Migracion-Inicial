extends Node3D
const Kit=preload("res://scripts/presentation_v2/hub_identity/hub_art.gd")
func _ready()->void:
	var kit:=Kit.new()
	var cam:=Camera3D.new()
	add_child(cam)
	cam.position=Vector3(53,72,82)
	cam.look_at(Vector3(32,0,28))
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.size=105
	cam.current=true
	var sun:=DirectionalLight3D.new()
	add_child(sun)
	sun.rotation_degrees=Vector3(-50,-35,0)
	for act in range(5):
		var rows:=kit.catalog(act)
		for i in range(rows.size()):
			var r:Dictionary=rows[i]
			var dto:={"confirmed":true,"act":act,"serviceId":r.serviceId,"room":Rect2(-5,-5,10,10),"entrances":[Rect2(-1,-5,2,3)],"reserved":[Rect2(-1,-2,2,7)],"profile":"standard","signPosition":Vector3(0,2.5,4)}
			var stage:=kit.build(dto)
			if stage!=null:
				add_child(stage)
				stage.position=Vector3(i*13,0,act*13)
