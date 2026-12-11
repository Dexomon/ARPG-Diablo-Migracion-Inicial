extends RefCounted
const Data = preload("act_content_data.gd")
const Campaign = preload("res://scripts/campaign_core/campaign_catalog.gd")
const Forest = preload("res://scripts/quest_content_v2/forest_content.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")
const Sites = preload("res://scripts/open_world_content/catalog.gd")
const Activities = preload("res://scripts/regional_activity_content/catalog.gd")

static func campaign_projection(act: int) -> Array[Dictionary]:
	if act<1 or act>4:
		return []
	return Campaign.objectives(act).duplicate(true)

static func get_quest(id: String) -> Dictionary:
	for row in Data.DATA.quests:
		if row.id==id:
			return row.duplicate(true)
	return {}

## Internal catalog lookup only. No player-visible offer without A's authority.
static func list_for_zone(zone_id: String) -> Array[Dictionary]:
	var out: Array[Dictionary]=[]
	for row in Data.DATA.quests:
		if row.zoneId==zone_id:
			out.append(row.duplicate(true))
	return out

static func activity_references(id: String, seed: int, level: int, difficulty: int) -> Array[Dictionary]:
	var out: Array[Dictionary]=[]
	var q := get_quest(id)
	if q.is_empty():
		return out
	for row in q.activityReferences:
		var candidate := Activities.get_candidate(q.zoneId,seed,level,difficulty,"regional/%s/%s"%[row.templateId,row.siteId])
		if not candidate.is_empty():
			out.append(candidate)
	return out

## Snapshot is supplied by A, not authenticated here. No state mutation.
static func offers(npc_id: String, zone_id: String, a: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary]=[]
	if not Forest._identity(a.get("characterId")) or a.get("characterId")!=a.get("activeCharacterId") or typeof(a.get("revision"))!=TYPE_INT or a.revision<0 or a.revision>9007199254740991:
		return out
	for key in ["capabilities","completedCampaignIds","activeQuestIds","completedQuestIds","placedSiteIds"]:
		if not Forest._ids(a.get(key),256):
			return out
	if npc_id!="tablon" or "quest/acts-v2" not in a.capabilities:
		return out
	for q in list_for_zone(zone_id):
		if q.id in a.activeQuestIds or q.id in a.completedQuestIds:
			continue
		var allowed := true
		for requirement in q.campaignPrerequisites:
			if requirement not in a.completedCampaignIds:
				allowed=false
		for step in q.steps:
			if step.kind=="inspect" and step.targetId not in a.placedSiteIds:
				allowed=false
		if allowed:
			out.append({"id":q.id,"title":q.title,"zoneId":q.zoneId,"npcId":npc_id,"characterId":a.characterId,"revision":a.revision,"status":"proposal","requiresAuthority":true})
	return out

static func validate_catalog() -> bool:
	var ids := {}
	for q in Data.DATA.quests:
		if ids.has(q.id) or World.get_region(q.zoneId).get("actIndex",-1)!=q.act or Campaign.npc(q.npcId).is_empty() or Forest.faction_reference(q.factionReference).is_empty():
			return false
		ids[q.id]=true
		var objectives := {}
		for objective in campaign_projection(q.act):
			objectives[objective.id]=true
		for requirement in q.campaignPrerequisites:
			if not objectives.has(requirement):
				return false
		for step in q.steps:
			if step.kind=="inspect" and Sites.get_site(step.targetId).get("zoneId","")!=q.zoneId:
				return false
			if step.kind=="npc" and Campaign.npc(step.targetId).get("zoneId","")!=step.zoneId:
				return false
		for ref in q.activityReferences:
			var site := Sites.get_site(ref.siteId)
			var template := Activities.get_template(ref.templateId)
			if site.get("zoneId","")!=q.zoneId or template.is_empty() or site.kind!=template.siteKind:
				return false
	return ids.size()==28
