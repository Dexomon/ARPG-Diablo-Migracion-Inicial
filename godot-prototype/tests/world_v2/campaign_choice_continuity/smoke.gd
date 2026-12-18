extends SceneTree
const B = preload("res://scripts/world_v2/campaign_choice_continuity/branches.gd")
func _initialize() -> void:
	if not _check():
		printerr("Failed campaign_choice_continuity")
		quit(1)
		return
	quit(0)

func _check() -> bool:
	var chains := 0
	for act in 5:
		var group := B.Circles.catalog(act)
		var edges := B.graph(act)
		if edges.size()!=8: return false
		var first: Dictionary=group.orders[0]
		var second: Dictionary=group.orders[1]
		var ids := [first.id,second.id]
		var hubs := [first.hub]
		var receipts := [{"order":first.id,"hub":first.hub},{"order":second.id,"hub":second.hub}]
		if B.project(act,ids,[],[],hubs).state!="choose": return false
		for a in edges[first.id]:
			if edges[edges[a][0]]!=[second.id]: return false
			if B.project(act,ids,[a],[],[]).state!="waiting_for_hub" or B.project(act,ids,[a],[],hubs).state!="return": return false
			if B.project(act,[],[a],[receipts[0]],hubs).state!="waiting": return false
			if not B.project(act,ids,[a],[receipts[1]],hubs).is_empty(): return false
			if not B.project(act,ids,edges[first.id],receipts,hubs).is_empty(): return false
			for b in edges[second.id]:
				if edges[edges[b][0]]!=[] or B.project(act,ids,[a,b],receipts,hubs).state!="complete": return false
				chains+=1
	print("116B complete branches=",chains)
	return chains==20
