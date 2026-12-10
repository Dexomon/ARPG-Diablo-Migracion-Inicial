extends SceneTree
const Q = preload("res://scripts/quest_content_v2/forest_content.gd")
const Data = preload("res://scripts/quest_content_v2/forest_content_data.gd")
const F = preload("res://scripts/world_v2/layout/forest_layout.gd")
const FD = preload("res://scripts/world_v2/layout/forest_data.gd")
var checks:=0
var failures:=0
func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error(label)
func has_offer(rows:Array,id:String)->bool:
	for r in rows:
		if r.id==id:
			return true
	return false
func _initialize()->void:
	check(Q.validate_catalog(),"catalog")
	check(Q.campaign_projection().size()==13,"campaign unchanged")
	var sites:Array[String]=[]
	for zone in FD.DATA.zones.values():
		sites.append_array(zone.siteIds)
	var capabilities:=["quest/forest-v2","event/clear","event/rescue","event/roaming","event/relic","event/defend"]
	var a:Dictionary={"characterId":"qa","activeCharacterId":"qa","revision":1,"capabilities":capabilities,
		"completedCampaignIds":Data.DATA.campaignIds.duplicate(),"completedQuestIds":[],"activeQuestIds":[],
		"discoveredSiteIds":["site/s0/secret"],"placedSiteIds":sites,"nextStepByQuest":{},"resultReadyQuestIds":[],"availableEventIds":[]}
	for q in Data.DATA.quests:
		var v:=a.duplicate(true)
		v.completedQuestIds=q.prerequisites.duplicate()
		check(has_offer(Q.offers(q.npcId,v),q.id),"offer")
		var bad:=v.duplicate(true)
		bad.activeCharacterId="other"
		check(Q.offers(q.npcId,bad).is_empty(),"identity")
		bad=v.duplicate(true)
		bad.capabilities=[]
		check(Q.offers(q.npcId,bad).is_empty(),"capability")
		bad=v.duplicate(true)
		bad.completedCampaignIds=[]
		check(not has_offer(Q.offers(q.npcId,bad),q.id),"campaign prereq")
		bad=v.duplicate(true)
		bad.placedSiteIds=[]
		check(not has_offer(Q.offers(q.npcId,bad),q.id),"site missing")
		if not q.secretSite.is_empty():
			bad=v.duplicate(true)
			bad.discoveredSiteIds=[]
			check(not has_offer(Q.offers(q.npcId,bad),q.id),"secret")
		check(Q.result_intent(q.id,v).is_empty(),"no unearned result")
		v.activeQuestIds=[q.id]
		for s in q.steps:
			v.nextStepByQuest={q.id:s.id}
			var view:=Q.objective(q.id,v)
			check(view.get("step",{}).get("id","")==s.id,"visible step")
			check(not has_offer(Q.offers(q.npcId,v),q.id),"no duplicate active")
		v.activeQuestIds=[]
		v.nextStepByQuest={}
		v.completedQuestIds.append(q.id)
		v.resultReadyQuestIds=[q.id]
		check(Q.result_intent(q.id,v).get("requiresAuthority",false),"intent")
		check(not has_offer(Q.offers(q.npcId,v),q.id),"no repeat")
		v.resultReadyQuestIds=[]
		check(Q.result_intent(q.id,v).is_empty(),"not ready")
	for e in Data.DATA.events:
		var layout:=F.generate(e.zoneId,42,1,0)
		check(not layout.is_empty(),"layout")
		if layout.is_empty():
			continue
		var v:=a.duplicate(true)
		v.availableEventIds=[e.id]
		var out:=Q.event_offers(layout,v)
		check(out.size()==1 and out[0].candidate.eventId==e.eventId,"legacy event")
		v.availableEventIds=[]
		check(Q.event_offers(layout,v).is_empty(),"no authority")
	print("FOREST_CONTENT ",checks-failures,"/",checks)
	quit(0 if failures==0 else 1)
