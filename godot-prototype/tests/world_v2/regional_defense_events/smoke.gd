extends SceneTree
const B = preload("res://scripts/world_v2/regional_defense_events/defense.gd")
func _initialize() -> void:
	if not _check():
		printerr("Failed regional_defense_events")
		quit(1)
		return
	quit(0)

func _check() -> bool:
	var total := 0
	for act in 5:
		var zone := "f"+str(act)
		var m := B.Rescue.Objectives.Routes.Fixture.layout(zone,42,act*14+1,0)
		var sites := ["site/"+zone+"/camp","site/"+zone+"/enclave"]
		var ids := []
		for pack in m.packs:
			for row in pack.members: ids.append(row.id)
		var view := B.project(m,sites,"visit",ids)
		if view.is_empty() or not B.project(m,sites,"visit",[]).is_empty(): return false
		var selected := {}
		for wave in view.waves:
			for id in wave:
				if selected.has(id) or id not in ids: return false
				selected[id]=true
		if selected.size()!=view.phases[1].targetCount: return false
		total+=selected.size()
	print("143B defenders=",total)
	return total==25
