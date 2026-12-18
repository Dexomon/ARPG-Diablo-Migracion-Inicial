extends SceneTree
const Objectives = preload("res://scripts/world_v2/regional_objective_variants/objectives.gd")
func _initialize() -> void:
	var ids := {}
	for act in 5:
		var tasks := Objectives.catalog(act)
		var access := ["hub/act-"+str(act)]
		for zone in Objectives.Routes.World.list_regions():
			if zone.actIndex==act: access.append(zone.id)
		for task in tasks:
			var level := act*14+1
			var m := Objectives.Routes.Fixture.layout(task.zone,42,level,0)
			var sites: Array=task.stages.map(func(step):return step.siteId)
			var result := Objectives.project(task.id,m,level,access,sites)
			if result.is_empty() or ids.has(task.id) or result["return"].back()!=task.hub or not Objectives.project(task.id,m,level,access,[]).is_empty():
				printerr(task.id)
				quit(1)
				return
			ids[task.id]=true
	print("110B tasks=",ids.size())
	quit(0 if ids.size()==25 else 1)
