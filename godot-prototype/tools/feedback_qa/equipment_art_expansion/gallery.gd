extends Node3D
const Kit=preload("res://scripts/presentation_v2/equipment_art_expansion/equipment_art.gd")
func _ready()->void:
	var kit:=Kit.new()
	var cam:=Camera3D.new()
	add_child(cam)
	cam.position=Vector3(12,15,18)
	cam.look_at(Vector3(5,0,5))
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.size=24
	cam.current=true
	var light:=DirectionalLight3D.new()
	add_child(light)
	light.rotation_degrees=Vector3(-55,-35,0)
	var rows:=kit.catalog()
	for i in range(rows.size()):
		var r:Dictionary=rows[i]
		var n:=kit.build_reference({"confirmed":true,"baseId":r.bases[0],"slot":r.slot,"quality":"ancestral"},r.classId,0)
		if n==null: continue
		add_child(n)
		n.position=Vector3((i%7)*1.8,0,floori(float(i)/7)*2)
		var label:=Label3D.new()
		n.add_child(label)
		label.text=r.classId+" / "+r.slot
		label.position.y=1.4
		label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
