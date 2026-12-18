extends SceneTree
const B = preload("res://scripts/world_v2/hub_service_route_acceptance/walk.gd")
func _initialize() -> void:
	if not _check():
		printerr("Failed hub_service_route_acceptance")
		quit(1)
		return
	quit(0)

func _check() -> bool:
	var passed := 0
	for h in B.Posts.Services.World.list_hubs():
		var ids := B.Posts.Services.Data.DATA.serviceIds
		var tour := B.tour(h.id,42,ids,{},[])
		if tour.is_empty() or tour.unavailable!=["stash","portal"] or tour.legs.size()!=4: return false
		var stash := Vector2i(tour.legs[0].path[1].x,tour.legs[0].path[1].y)
		var portal := Vector2i(tour.back[1].x,tour.back[1].y)
		var extras := {"stash":stash,"portal":portal}
		var sample := B.tour(h.id,42,ids,extras,[])
		if sample.is_empty() or sample.legs.size()!=6 or not sample.unavailable.is_empty(): return false
		if not B.tour(h.id,42,ids,extras,[stash]).is_empty(): return false
		if not B.tour(h.id,42,ids,{"unknown":portal},[]).is_empty(): return false
		passed+=1
	print("141B hubs=",passed)
	return passed==5
