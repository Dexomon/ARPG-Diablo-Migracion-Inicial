extends SceneTree
const O:=preload("res://scripts/campaign_encounter_core/overlay.gd")
const C:=preload("res://scripts/campaign_encounter_core/catalog.gd")
const G:=preload("res://scripts/region_core/region_generator.gd")
func _initialize()->void:
	var l:=G.generate("r0",713,7,1)
	var enabled:Array[String]=[]
	for row in C.list_for_zone(l.zoneId): enabled.append(row.creatureId)
	var a:={"characterId":"demo","activeCharacterId":"demo","campaignId":"demo-story","activeCampaignId":"demo-story","objectiveId":O.OBJECTIVE,"progress":0,"revision":0,"bindings":[],"unavailableBaseIds":[],"blockedCells":[],"enabledCreatureIds":enabled,"defeatReceipts":{}}
	var q:=O.quote(l,a)
	if not q.get("allowed",false) or q.placements.size()!=3: quit(1);return
	a=O.bind(l,q,a)
	print("DEMO ONLY: ",q.placements)
	for i in range(3):
		var p:Dictionary=q.placements[i]
		# Simulated verified proof solely for resolution demonstration.
		a=O.record_defeat(l,a,{"characterId":"demo","campaignId":"demo-story","encounterId":p.encounterId,"baseSpawnId":p.baseSpawnId,"creatureId":p.creatureId,"receiptId":"demo/"+str(i),"zoneId":l.zoneId,"archetype":"élite","seed":l.seed,"level":l.level})
		if a.is_empty(): quit(1);return
		print("SIMULATED receipt ",i+1,"/3, remaining ",O.quote(l,a).placements.size())
	quit(int(a.progress!=3))
