extends SceneTree
const B = preload("res://scripts/world_v2/campaign_boss_route_acceptance/approach.gd")
func _initialize() -> void:
	if not _check():
		printerr("Failed campaign_boss_route_acceptance")
		quit(1)
		return
	quit(0)

func _check() -> bool:
	var alternatives := 0
	for act in 5:
		var hub := "hub/act-"+str(act)
		var access := [hub]
		var ids := []
		for region in B.Travel.World.list_regions():
			if region.actIndex==act: access.append(region.id)
		for zone in access:
			for dest in B.Travel.World.neighbors(zone):
				if dest in access: ids.append(B.Travel.World.gate(zone,dest).id)
		var level := act*14+1
		var main := B.project(act,42,level,access,ids,[])
		if main.is_empty() or main["return"].back()!=hub or main.exit.back()!=main.path.front(): return false
		if not B.project(act,42,level-1,access,ids,[]).is_empty() or not B.project(act,42,level,access,[],[]).is_empty(): return false
		if not B.project(act,42,level,access,ids,["f"+str(act)]).is_empty(): return false
		for zone in main.nodes.slice(2,-1):
			var alt := B.project(act,42,level,access,ids,[zone])
			if not alt.is_empty() and zone not in alt.nodes:
				alternatives+=1
				break
	print("139B bosses=5 alternatives=",alternatives)
	return alternatives==5
