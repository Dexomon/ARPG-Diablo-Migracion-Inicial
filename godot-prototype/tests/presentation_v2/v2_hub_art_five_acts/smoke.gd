extends SceneTree
const Kit=preload("res://scripts/presentation_v2/v2_hub_art_five_acts/kit.gd")
func _initialize()->void:
	var bad:=0
	for i in range(5):
		var id:="hub/act-"+str(i)
		var n:=Kit.build(id,{"decorativeApproved":true,"position":Vector3.ZERO,"footprint":Vector2(6,6)})
		if n==null:bad+=1;continue
		if n.find_children("*","CollisionObject3D",true,false).size()!=0:bad+=1
		if n.find_children("*","MultiMeshInstance3D",true,false).size()!=1:bad+=1
		n.free()
		if Kit.build(id,{"decorativeApproved":false,"position":Vector3.ZERO,"footprint":Vector2(6,6)})!=null:bad+=1
		if Kit.build(id,{"decorativeApproved":true,"position":Vector3.ZERO,"footprint":Vector2(2,2)})!=null:bad+=1
	quit(1 if bad else 0)
