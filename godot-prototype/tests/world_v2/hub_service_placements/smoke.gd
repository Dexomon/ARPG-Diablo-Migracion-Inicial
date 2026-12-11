extends SceneTree
const Services = preload("res://scripts/world_v2/hub_service_placements/hub_services.gd")
const Data = preload("res://scripts/world_v2/hub_service_placements/service_references.gd")
func _initialize()->void:
	for act in range(5):
		for seed in range(30):
			var p:=Services.project("hub/act-"+str(act),seed,Data.DATA.serviceIds)
			if p.is_empty() or p.mounts.size()!=9 or p.runtimeEnabled or p.waypointPath.is_empty():
				quit(1)
				return
			if not Services.project("hub/act-"+str(act),seed,["unknown"]).is_empty():
				quit(1)
				return
	print("094B candidate smoke OK")
	quit(0)
