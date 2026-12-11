extends SceneTree
const Entrance = preload("res://scripts/world_v2/dungeon_entrance_distribution/entrance_distribution.gd")
const Data = preload("res://scripts/world_v2/dungeon_entrance_distribution/entrance_data.gd")
func _initialize()->void:
	for row in Data.DATA:
		var access: Array=[]
		var contexts: Dictionary={}
		for prefix in ["f","c","h","r","m","s","l"]:
			var id: String=prefix+str(row.act)
			access.append(id)
			contexts[id]={"level":row.act*14+1,"difficultyIndex":1}
		var a:=Entrance.project(row.id,17,row.act*14+1,contexts,access,{})
		if not a.is_empty() and a.get("available",false) and (a.travelAllowed or a.runtimeEnabled or row.kind=="sealed_crypt"):
			quit(1)
			return
		if not Entrance.project(row.id,17,row.act*14+1,contexts,[],{}).is_empty():
			quit(1)
			return
	print("089B candidate smoke OK")
	quit(0)
