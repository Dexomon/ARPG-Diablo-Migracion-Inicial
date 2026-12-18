extends SceneTree
const Itinerary = preload("res://scripts/world_v2/region_route_stress/itinerary.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")
func _initialize() -> void:
	var ids := []
	var ctx := {}
	var examples := []
	var total := 0
	var legs := 0
	for z in World.list_regions():
		ids.append(z.id)
		ctx[z.id]={"level":z.actIndex*14+1,"difficultyIndex":0}
	for h in World.list_hubs(): ids.append(h.id)
	for hub in World.list_hubs():
		for target in World.neighbors(hub.entryZone):
			if World.get_region(target).get("actIndex")!=hub.actIndex: continue
			var level: int=hub.actIndex*14+1
			for seed in [0,7,42]:
				var report := Itinerary.compare(hub.id,target,seed,level,ids,ctx)
				if report.is_empty() or report.outbound.size()!=report.optimal.size() or report.outbound.size()!=3 or report["return"].size()!=3 or report.travelAllowed:
					printerr(report)
					quit(1)
					return
				if not report.issues.is_empty(): examples.append(report)
				elif report.legs.size()!=4:
					quit(1)
					return
				legs+=report.legs.size()
				total+=1
			var restricted := ids.duplicate()
			restricted.erase(target)
			var denied := Itinerary.compare(hub.id,target,0,level,restricted,ctx)
			if denied.issues[0].reason!="access" or not denied.legs.is_empty():
				quit(1)
				return
			if level>1 and Itinerary.compare(hub.id,target,0,level-1,ids,ctx).issues[0].reason!="level":
				quit(1)
				return
	for example in examples:
		print("example ",JSON.stringify(example))
		if not example.issues[0].get("clearWithoutMembers",false):
			quit(1)
			return
	print("175B roundtrips=",total," legs=",legs," withIssues=",examples.size())
	quit(0 if total==27 and legs>=102 else 1)
