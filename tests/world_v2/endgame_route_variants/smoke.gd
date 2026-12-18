extends SceneTree
const V = preload("res://scripts/world_v2/endgame_route_variants/variants.gd")
func _initialize() -> void:
	var cases := 0
	var steps := 0
	for plan in V.Adapter.Plans.Data.DATA:
		var access := ["hub/act-"+str(plan.act)]
		for region in V.Adapter.Plans.World.list_regions():
			if region.actIndex==plan.act: access.append(region.id)
		var field := V.Adapter.Travel.Fixture.layout(plan.route.front(),42,plan.act*14+1,3)
		var ctx := {"activityType":plan.activityType,"cls":"guerrero","level":70,"difficultyIndex":3,
			"unlockedTorment":0,"highestRift":0,"tier":1 if plan.activityType=="extreme_rift" else 0,
			"stones":1,"seed":42,"runId":"paths/"+str(cases)}
		var q := V.Adapter.Plans.Activities.entry_quote(ctx)
		var v := V.compare(plan.id,q,access,field,[])
		if v.is_empty() or v.timeLimitMs!=q.timeLimitMs or v.per1000Floor<=0 or v.additionalSteps<=0 or v.exitRoute.back()!=access.front():
			printerr(plan.id)
			quit(1)
			return
		if v.inspection not in v.optional or v.inspection in v.direct or v.optional.front()!=v.direct.front() or v.optional.back()!=v.direct.back():
			quit(1)
			return
		for i in range(1,v.optional.size()):
			if V._cell(v.optional[i]).distance_squared_to(V._cell(v.optional[i-1]))!=1:
				quit(1)
				return
		steps+=v.additionalSteps
		cases+=1
	print("101B variants=",cases," additionalSteps=",steps)
	quit(0 if cases==12 else 1)
