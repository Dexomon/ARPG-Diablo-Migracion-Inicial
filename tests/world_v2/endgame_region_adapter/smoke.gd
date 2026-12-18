extends SceneTree
const Adapter = preload("res://scripts/world_v2/endgame_region_adapter/adapter.gd")
func _initialize() -> void:
	var checked := 0
	for plan in Adapter.Plans.Data.DATA:
		var access := []
		for zone in plan.route:
			if zone not in access: access.append(zone)
		access.append("hub/act-"+str(plan.act))
		var m := Adapter.Travel.Fixture.layout(plan.route.front(),42,plan.act*14+1,3)
		var c := {"activityType":plan.activityType,"cls":"guerrero","level":70,"difficultyIndex":3,
			"unlockedTorment":0,"highestRift":0,"tier":1 if plan.activityType=="extreme_rift" else 0,
			"stones":1,"seed":42,"runId":"fixture/"+str(checked)}
		var quote := Adapter.Plans.Activities.entry_quote(c)
		var a := Adapter.project(plan.id,quote,access,m,Adapter.Mods.METRICS)
		if a.is_empty() or a.hub!=a.returnZone or a.legs.size()!=plan.route.size()*2 or a.travelAllowed or a.mutators.selected.is_empty():
			printerr(plan.id," ",a.get("mutators",{}))
			quit(1)
			return
		if not Adapter.project(plan.id,quote,plan.route,m,[]).is_empty():
			quit(1)
			return
		quote.stoneCost+=1
		if not Adapter.project(plan.id,quote,access,m,[]).is_empty():
			quit(1)
			return
		checked+=1
	print("100B roundtrips=",checked)
	quit(0 if checked==12 else 1)
