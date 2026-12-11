extends RefCounted
const Campaign = preload("res://scripts/campaign_core/campaign_catalog.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")
const Services = preload("res://scripts/interior_core/service_catalog.gd")
const Sites = preload("res://scripts/open_world_content/catalog.gd")
const Ecology = preload("res://scripts/encounter_ecology_v2/ecology.gd")
const Events = preload("res://scripts/regional_event_core/event_catalog.gd")
const Forest = preload("res://scripts/quest_content_v2/forest_content_data.gd")
const Later = preload("res://scripts/quest_content_v2/acts_ii_v/act_content_data.gd")

## Internal diagnostic; never publish raw secret references to player UI.
static func report()->Dictionary:
	var errors: Array[Dictionary]=[]
	var warnings: Array[Dictionary]=[]
	var completed := {}
	var campaign: Array[Dictionary]=[]
	for row in Campaign.all_objectives():
		var missing: Array=[]
		for req in row.prerequisites:
			if not completed.has(req):
				missing.append(req)
		var target_ok := true
		match row.kind:
			"talk","interact": target_ok=not Campaign.npc(row.targetId).is_empty()
			"discover": target_ok=row.targetId in ["town","i0","i1","i2","i3"] or not World.get_region(row.targetId).is_empty()
			"defeat": target_ok=row.targetId=="élite" or not World.get_region(row.targetId).is_empty() or Ecology.guardian("l"+str(row.act)).get("creatureId","")==row.targetId
			_: target_ok=false
		if not target_ok or not missing.is_empty() or completed.has(row.id):
			errors.append({"kind":"campaign_reference","id":row.id,"missing":missing})
		if row.kind=="defeat" and row.targetId=="élite" and row.act==0:
			warnings.append({"kind":"runtime_gate_review","id":row.id,"reason":"Act I candidate roster excludes elite; separate canonical encounter authority required"})
		completed[row.id]=true
		campaign.append({"id":row.id,"act":row.act,"targetValid":target_ok,"orderedPrerequisites":missing.is_empty()})
	var services: Array[Dictionary]=[]
	for row in Services.ROWS:
		var npc:=Campaign.npc(row[1])
		if npc.is_empty():
			errors.append({"kind":"service_npc","id":row[0]})
		services.append({"id":row[0],"npcId":row[1],"zoneId":npc.get("zoneId","")})
	var quests: Array[Dictionary]=[]
	var all_quests: Array=Forest.DATA.quests+Later.DATA.quests
	var by_id: Dictionary={}
	for q in all_quests:
		if by_id.has(q.id):
			errors.append({"kind":"duplicate_quest","id":q.id})
		by_id[q.id]=q
	var reachable: Dictionary={}
	for pass_index in range(all_quests.size()):
		for q in all_quests:
			var ready:=true
			for req in q.get("prerequisites",[]):
				if not reachable.has(req):
					ready=false
			if ready:
				reachable[q.id]=true
	for q in all_quests:
		var valid:=reachable.has(q.id) and not Campaign.npc(q.npcId).is_empty() and not World.get_region(q.zoneId).is_empty()
		for req in q.campaignPrerequisites:
			if not completed.has(req):
				valid=false
		var secrets:=0
		for step in q.steps:
			match step.kind:
				"inspect":
					var site:=Sites.get_site(step.targetId)
					if site.get("zoneId","")!=step.zoneId:
						valid=false
					if site.get("kind","")=="secret":
						secrets+=1
						if q.get("secretSite","")!=step.targetId:
							warnings.append({"kind":"secret_gate_review","id":q.id})
				"npc":
					if Campaign.npc(step.targetId).get("zoneId","")!=step.zoneId:
						valid=false
				"event_result":
					if step.zoneId not in Events.get_event(step.targetId).get("zoneIds",[]):
						valid=false
				_: valid=false
		if not valid:
			errors.append({"kind":"quest_reference","id":q.id})
		quests.append({"id":q.id,"zoneId":q.zoneId,"valid":valid,"secretCount":secrets})
	var regions: Array[Dictionary]=[]
	for z in World.list_regions():
		var sites:=Sites.list_for_zone(z.id)
		var guardian:=Ecology.guardian(z.id)
		if sites.is_empty() or (z.id.begins_with("l") and guardian.is_empty()):
			errors.append({"kind":"region_content","id":z.id})
		regions.append({"id":z.id,"siteCount":sites.size(),"guardianId":guardian.get("creatureId","")})
	return {"fixture":true,"campaign":campaign,"services":services,"quests":quests,"regions":regions,"errors":errors,"warnings":warnings,"runtimeCertified":false}
