extends SceneTree
const B = preload("res://scripts/world_v2/island_expansion_routes/voyages.gd")
func _initialize() -> void:
	if not _check():
		printerr("Failed island_expansion_routes")
		quit(1)
		return
	quit(0)

func _check() -> bool:
	var ids := {}
	var before := B.Travel.World.list_regions()
	for line in 3:
		var act := str(B.LINES[line][0])
		var access := ["f"+act,"hub/act-"+act]
		var permits := ["islet/%d/0"%line,"islet/%d/1"%line]
		var result := B.route(line,70,access,permits)
		if result.is_empty() or result["return"].back()!=access[0] or result.travelAllowed: return false
		if not B.route(line,70,access,[permits[0]]).is_empty() or not B.route(line,70,[],permits).is_empty(): return false
		for i in 2:
			var r: Dictionary=result.regions[i]
			if ids.has(r.id) or r.previous!=result.outbound[i] or r.previous!=result["return"][2-i]: return false
			ids[r.id]=true
	print("114B routes=3 stops=",ids.size())
	return ids.size()==6 and before==B.Travel.World.list_regions()
