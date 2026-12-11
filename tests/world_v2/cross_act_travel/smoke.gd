extends SceneTree
const Travel = preload("res://scripts/world_v2/cross_act_travel/cross_act_travel.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")
func _initialize()->void:
	var access: Array=["town","i0","i1","i2","i3"]
	var ctx: Dictionary={}
	for row in World.list_regions():
		access.append(row.id)
		ctx[row.id]={"level":row.actIndex*14+1,"difficultyIndex":1}
	for row in World.list_hubs():
		access.append(row.id)
	for id in access:
		for to in World.neighbors(id):
			var gate:=World.gate(id,to)
			var a:=Travel.edge(id,to,gate.id,17,70,access,ctx,true)
			var b:=Travel.edge(to,id,gate.returnGateId,17,70,access,ctx,true)
			if a.is_empty() or b.is_empty() or a.travelAllowed or b.travelAllowed or not Travel.edge(id,to,"invalid",17,70,access,ctx,true).is_empty():
				push_error(id+" -> "+to)
				quit(1)
				return
			if a.geometryComplete and (a.arrival!=b.departure or a.departure!=b.arrival):
				quit(1)
				return
	if Travel.route("hub/act-0","hub/act-4",17,70,access).is_empty() or not Travel.route("hub/act-0","hub/act-4",17,14,access).is_empty():
		quit(1)
		return
	print("081B candidate smoke OK")
	quit(0)
