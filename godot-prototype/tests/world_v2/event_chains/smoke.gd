extends SceneTree
const Chains = preload("res://scripts/world_v2/event_chains/event_chains.gd")
const Data = preload("res://scripts/world_v2/event_chains/chain_data.gd")
func _initialize()->void:
	for chain in Data.DATA:
		var access: Array=[]
		for prefix in ["f","c","h","r","m","s","l"]:
			access.append(prefix+str(chain.act))
		var sites: Array=[]
		for stage in chain.stages:
			if stage.siteId not in sites:
				sites.append(stage.siteId)
		var p:=Chains.plan(chain.id,17,chain.act*14+1,1,access,sites,["event/rescue","event/defend","event/clear","proposal/search-rescue","proposal/ruin-research"])
		if p.is_empty() or Chains.simulate(p,[],access).get("status")!="pending":
			quit(1)
			return
		var ev: Array=[]
		for stage in p.stages:
			ev.append({"evidenceId":"fixture/"+str(ev.size()),"confirmed":true,"stageId":stage.id,"siteId":stage.siteId,"candidateId":stage.get("candidateId",""),"status":"complete"})
		if Chains.simulate(p,ev,access).get("status")!="complete" or not Chains.simulate(p,ev+ev,access).is_empty():
			quit(1)
			return
	print("088B candidate smoke OK")
	quit(0)
