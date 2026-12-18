extends SceneTree
const B = preload("res://scripts/world_v2/regional_relic_events/relic.gd")
func _initialize() -> void:
	if not _check():
		printerr("Failed regional_relic_events")
		quit(1)
		return
	quit(0)

func _check() -> bool:
	var clues := {}
	for act in 5:
		var zone := "r"+str(act)
		var m := B.Rescue.Objectives.Routes.Fixture.layout(zone,42,act*14+1,0)
		var sites := ["site/"+zone+"/ruin","site/"+zone+"/altar"]
		var row := B.project(m,sites,"visit",[])
		if row.is_empty() or not B.project(m,sites,"visit",[row.anchor]).is_empty(): return false
		if not B.project(m,[sites[1]],"visit",[]).is_empty() or row.path.size()<2: return false
		clues[row.clue]=true
	print("144B relic clues=",clues.size())
	return clues.size()==5
