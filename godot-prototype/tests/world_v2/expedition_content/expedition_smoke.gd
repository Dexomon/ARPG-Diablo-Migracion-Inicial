extends SceneTree
const Catalog = preload("res://scripts/world_v2/expedition_content/expedition_catalog.gd")
func _initialize()->void:
	if not Catalog.validate_catalog():
		quit(1)
		return
	for act in range(1,5):
		var zones: Array=[]
		for prefix in ["f","c","h","r","m","s","l"]:
			zones.append(prefix+str(act))
		for seed in range(100):
			var a := Catalog.list_candidates(act,seed,70,["contract","rift","extreme_rift"],zones)
			if a.size()!=3 or a!=Catalog.list_candidates(act,seed,70,["contract","rift","extreme_rift"],zones):
				quit(1)
				return
			if Catalog.list_candidates(act,seed,69,["contract","rift","extreme_rift"],zones).size()!=2:
				quit(1)
				return
			if not Catalog.list_candidates(act,seed,70,[],zones).is_empty():
				quit(1)
				return
	print("056B candidate smoke OK")
	quit(0)
