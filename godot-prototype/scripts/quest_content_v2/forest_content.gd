extends RefCounted
## Catálogo y proyección; ninguna autoridad de eventos o recompensas.
const Data = preload("forest_content_data.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")
const Forest = preload("res://scripts/world_v2/layout/forest_layout.gd")
const Campaign = preload("res://scripts/campaign_core/campaign_catalog.gd")
const Sites = preload("res://scripts/open_world_content/catalog.gd")
const Activity = preload("res://scripts/regional_activity_content/catalog.gd")
const EventCatalog = preload("res://scripts/regional_event_core/event_catalog.gd")
const Slice = preload("res://scripts/slice_quest_core/catalog.gd")
const VERSION := "edran-forest-content-2-candidate"

static func get_quest(id: String) -> Dictionary:
	for row in Data.DATA.quests:
		if row.id==id:
			return row.duplicate(true)
	return {}

static func faction_reference(id: String) -> Dictionary:
	return Data.DATA.factions.get(id,{}).duplicate(true)

static func campaign_projection() -> Array[Dictionary]:
	# Usar los mismos objetivos, conteos y prerequisitos de campaña.
	return Campaign.objectives(0).duplicate(true)

static func _ids(value: Variant,cap: int) -> bool:
	if typeof(value)!=TYPE_ARRAY or value.size()>cap:
		return false
	var seen: Dictionary={}
	for id in value:
		if typeof(id)!=TYPE_STRING or id.is_empty() or id.length()>128 or seen.has(id):
			return false
		seen[id]=true
	return true

static func _identity(id: Variant)->bool:
	if typeof(id)!=TYPE_STRING or id.is_empty() or id.length()>80:
		return false
	for c in id:
		if not "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789:/_-".contains(c):
			return false
	return true

static func _authority(a: Dictionary)->bool:
	var keys := ["characterId","activeCharacterId","revision","capabilities","completedCampaignIds","completedQuestIds",
		"activeQuestIds","discoveredSiteIds","placedSiteIds","nextStepByQuest","resultReadyQuestIds","availableEventIds"]
	if a.size()!=keys.size():
		return false
	for k in keys:
		if not a.has(k):
			return false
	if not _identity(a.characterId) or a.characterId!=a.activeCharacterId or typeof(a.revision)!=TYPE_INT or a.revision<0 or a.revision>9007199254740991:
		return false
	for k in ["capabilities","completedCampaignIds","completedQuestIds","activeQuestIds","discoveredSiteIds","placedSiteIds","resultReadyQuestIds","availableEventIds"]:
		if not _ids(a[k],128):
			return false
	for id in a.completedCampaignIds:
		if id not in Data.DATA.campaignIds:
			return false
	for id in a.completedQuestIds+a.activeQuestIds:
		if get_quest(id).is_empty():
			return false
	for id in a.activeQuestIds:
		if id in a.completedQuestIds:
			return false
	for id in a.resultReadyQuestIds:
		if id not in a.completedQuestIds:
			return false
	for id in a.discoveredSiteIds+a.placedSiteIds:
		var site:=Sites.get_site(id)
		if site.is_empty() or World.get_region(site.zoneId).get("actIndex",-1)!=0:
			return false
	if typeof(a.nextStepByQuest)!=TYPE_DICTIONARY or a.nextStepByQuest.size()!=a.activeQuestIds.size():
		return false
	for id in a.nextStepByQuest:
		if id not in a.activeQuestIds or typeof(a.nextStepByQuest[id])!=TYPE_STRING:
			return false
		var valid:=false
		for step in get_quest(id).steps:
			if step.id==a.nextStepByQuest[id]:
				valid=true
		if not valid:
			return false
	for id in a.availableEventIds:
		var found:=false
		for row in Data.DATA.events:
			if row.id==id:
				found=true
		if not found:
			return false
	return true

static func _eligible(q: Dictionary,a: Dictionary)->bool:
	if q.is_empty() or "quest/forest-v2" not in a.capabilities:
		return false
	for id in q.campaignPrerequisites:
		if id not in a.completedCampaignIds:
			return false
	for id in q.prerequisites:
		if id not in a.completedQuestIds:
			return false
	if not q.secretSite.is_empty() and q.secretSite not in a.discoveredSiteIds:
		return false
	for step in q.steps:
		if step.kind=="inspect" and step.targetId not in a.placedSiteIds:
			return false
		if step.kind=="event_result" and "event/clear" not in a.capabilities:
			return false
	return true

# Consultar desde el NPC real. A revalida contacto, perfil, revisión y requisitos.
static func offers(npc_id: String,a: Dictionary)->Array[Dictionary]:
	var out: Array[Dictionary]=[]
	if not _authority(a) or Campaign.npc(npc_id).is_empty():
		return out
	for q in Data.DATA.quests:
		if q.npcId==npc_id and _eligible(q,a) and q.id not in a.activeQuestIds and q.id not in a.completedQuestIds:
			out.append({"id":q.id,"title":q.title,"zoneId":q.zoneId,"npcId":q.npcId,"revision":a.revision,
				"kind":"quest_offer","status":"proposal","characterId":a.characterId})
	return out

# Sólo el paso suministrado por autoridad, sin exponer cadena completa.
static func objective(quest_id: String,a: Dictionary)->Dictionary:
	if not _authority(a) or quest_id not in a.activeQuestIds:
		return {}
	var q:=get_quest(quest_id)
	if not _eligible(q,a):
		return {}
	for s in q.steps:
		if s.id==a.nextStepByQuest.get(quest_id,""):
			return {"questId":q.id,"title":q.title,"step":s.duplicate(true),"revision":a.revision,
				"characterId":a.characterId,"dialogue":q.dialogue if s.kind=="npc" else ""}
	return {}

# No amount, receipt, wallet, loot, XP ni efecto. A decide y concede una vez.
static func result_intent(quest_id: String,a: Dictionary)->Dictionary:
	if not _authority(a) or "quest/forest-v2" not in a.capabilities or quest_id not in a.resultReadyQuestIds:
		return {}
	var q:=get_quest(quest_id)
	if q.is_empty() or (not q.secretSite.is_empty() and q.secretSite not in a.discoveredSiteIds):
		return {}
	return {"kind":"quest_result_intent","questId":quest_id,"rewardKind":q.rewardKind,
		"characterId":a.characterId,"revision":a.revision,"requiresAuthority":true}

# No pasar layout v2 a offers.gd v1; reutilizar sólo Candidate declarativo exacto.
static func event_offers(layout: Dictionary,a: Dictionary)->Array[Dictionary]:
	var out: Array[Dictionary]=[]
	if not _authority(a) or not Forest.validate(layout):
		return out
	var placed: Dictionary={}
	for s in layout.sites:
		placed[s.siteId]=true
	for row in Data.DATA.events:
		if row.zoneId!=layout.zoneId or row.id not in a.availableEventIds or row.capability not in a.capabilities or row.siteId not in a.placedSiteIds or not placed.has(row.siteId):
			continue
		var legacy_id: String="regional/%s/%s"%[row.templateId,row.siteId]
		var candidate:=Activity.get_candidate(layout.zoneId,layout.seed,layout.level,layout.difficultyIndex,legacy_id)
		if candidate.is_empty() or candidate.eventId!=row.eventId or candidate.capability!=row.capability or candidate.source!="existing-event":
			continue
		out.append({"id":row.id,"candidate":candidate,"revision":a.revision,"characterId":a.characterId,
			"rewardKind":row.rewardKind,"requiresAuthority":true})
	return out

static func validate_catalog()->bool:
	var ids: Array[String]=[]
	for o in campaign_projection():
		ids.append(o.id)
	if ids!=Data.DATA.campaignIds:
		return false
	var prior: Dictionary={}
	for q in Data.DATA.quests:
		if prior.has(q.id) or World.get_region(q.zoneId).get("actIndex",-1)!=0 or faction_reference(q.factionId).is_empty():
			return false
		for p in q.prerequisites:
			if not prior.has(p):
				return false
		for p in q.campaignPrerequisites:
			if p not in ids:
				return false
		if not q.secretSite.is_empty() and Sites.get_site(q.secretSite).get("kind","")!="secret":
			return false
		var steps: Dictionary={}
		for s in q.steps:
			if steps.has(s.id) or s.count!=1 or s.text.is_empty():
				return false
			steps[s.id]=true
			match s.kind:
				"inspect":
					if Sites.get_site(s.targetId).get("zoneId","")!=s.zoneId:
						return false
				"npc":
					if Campaign.npc(s.targetId).get("zoneId","")!=s.zoneId:
						return false
				"event_result":
					var event:=EventCatalog.get_event(s.targetId)
					if event.is_empty() or s.zoneId not in event.zoneIds:
						return false
				_:
					return false
		if q.steps.is_empty() or q.steps.back().kind!="npc" or q.steps.back().targetId!=q.npcId:
			return false
		prior[q.id]=true
	for e in Data.DATA.events:
		var c:=Activity.get_candidate(e.zoneId,0,1,0,"regional/%s/%s"%[e.templateId,e.siteId])
		if c.is_empty() or c.eventId!=e.eventId or c.capability!=e.capability:
			return false
	return Slice.validate_chain()
