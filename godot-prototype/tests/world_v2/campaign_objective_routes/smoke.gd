extends SceneTree
const Routes = preload("res://scripts/world_v2/campaign_objective_routes/objective_routes.gd")
const Data = preload("res://scripts/quest_content_v2/acts_ii_v/act_content_data.gd")
func _initialize()->void:
	for q in Data.DATA.quests:
		var access: Array=["hub/act-"+str(q.act)]
		for prefix in ["f","c","h","r","m","s","l"]:
			access.append(prefix+str(q.act))
		var sites: Array=[]
		for s in q.steps:
			if s.kind=="inspect":
				sites.append(s.targetId)
		var p:=Routes.project(q.id,42,q.act*14+1,0,access,sites,q.campaignPrerequisites)
		if p.is_empty() or p.steps.size()!=3 or p.runtimeEnabled or not p.reportRequiresHubServiceBinding or p.steps.back().locationResolved:
			quit(1)
			return
		if not Routes.project(q.id,42,q.act*14+1,0,access,sites,[]).is_empty():
			quit(1)
			return
	print("093B candidate smoke OK")
	quit(0)
