extends Node3D
const Kit=preload("res://scripts/presentation_v2/horde_identity/horde_identity.gd")
const Catalog=preload("res://scripts/encounter_core/creature_catalog.gd")
func _ready()->void:
	var kit:=Kit.new()
	var cam:=Camera3D.new()
	add_child(cam)
	cam.position=Vector3(24,28,34)
	cam.look_at(Vector3(8,0,13))
	cam.projection=Camera3D.PROJECTION_ORTHOGONAL
	cam.size=37
	cam.current=true
	var light:=DirectionalLight3D.new()
	add_child(light)
	light.rotation_degrees=Vector3(-50,-25,0)
	for g in kit.groups():
		var c:=Catalog.get_creature(g.representative)
		var members:Array=[]
		for i in range(9): members.append({"id":"fixture/"+str(i),"creatureId":c.id,"role":c.role,"position":Vector3(i%3*2.0,0,floori(float(i)/3)*2.0)})
		var stage:=kit.mount_preview(self,{"confirmed":true,"groupId":g.id,"faction":int(g.index),"members":members},1,false,true)
		if stage!=null: stage.position=Vector3(int(g.index)%2*10,0,floori(float(g.index)/2)*8)
