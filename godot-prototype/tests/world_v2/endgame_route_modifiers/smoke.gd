extends SceneTree
const B = preload("res://scripts/world_v2/endgame_route_modifiers/modifiers.gd")
func _initialize() -> void:
	if not _check():
		printerr("Failed endgame_route_modifiers")
		quit(1)
		return
	quit(0)

func _check() -> bool:
	var cases := 0
	var steps := 0
	var variants := {}
	for plan in B.Adapter.Plans.Data.DATA:
		var access := ["hub/act-"+str(plan.act)]
		for region in B.Adapter.Plans.World.list_regions():
			if region.actIndex==plan.act: access.append(region.id)
		for seed in 30:
			var difficulty := 3+seed%4
			var ctx := {"activityType":plan.activityType,"cls":"guerrero","level":70,"difficultyIndex":difficulty,
				"unlockedTorment":3,"highestRift":0,"tier":1 if plan.activityType=="extreme_rift" else 0,
				"stones":1,"seed":seed,"runId":"check"}
			var q := B.Adapter.Plans.Activities.entry_quote(ctx)
			var m := B.Adapter.Travel.Fixture.layout(plan.route.front(),seed,plan.act*14+1,3)
			var v := B.project(plan.id,q,access,m,B.Adapter.Mods.METRICS,999)
			if v.is_empty() or v.timeLimitMs!=q.timeLimitMs or v.optionalSteps<=v.directSteps or v.combatDifficulty!=difficulty:
				printerr(plan.id," ",seed)
				return false
			if seed==0 and (not B.project(plan.id,q,access,m,[],999).is_empty() or not B.project(plan.id,q,access,m,B.Adapter.Mods.METRICS,0).is_empty()): return false
			steps+=v.optionalSteps-v.directSteps
			variants[v.modifier.id]=true
			cases+=1
		print("checked ",plan.id)
	print("120B cases=",cases," extra=",steps," modifiers=",variants.size())
	return cases==360
