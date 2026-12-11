extends RefCounted
const Data = preload("expedition_data.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")
const Ecology = preload("res://scripts/encounter_ecology_v2/ecology.gd")
const Dungeons = preload("res://scripts/dungeons/dungeon_catalog.gd")
const Activities = preload("res://scripts/activities/activity_catalog.gd")
const Regional = preload("res://scripts/regional_activity_content/catalog.gd")
const Sites = preload("res://scripts/open_world_content/catalog.gd")
const Campaign = preload("res://scripts/campaign_core/campaign_catalog.gd")

static func get_plan(id: String) -> Dictionary:
	for row in Data.DATA:
		if row.id==id:
			return row.duplicate(true)
	return {}

static func _rank(seed: int,id: String)->int:
	var h := 2166136261
	for b in ("%d|%s"%[seed,id]).to_utf8_buffer():
		h=((h^b)*16777619)&4294967295
	return h

## Caller supplies verified access and entry eligibility from canonical Activity API.
## No quote or receipt generated here, no travel, no activity start.
static func list_candidates(act: int, seed: int, level: int, allowed_types: Array, accessible_zones: Array)->Array[Dictionary]:
	var out: Array[Dictionary]=[]
	if act<1 or act>4 or seed<0 or seed>4294967295 or level<1 or level>70 or allowed_types.size()>3 or accessible_zones.size()>35:
		return out
	for row in Data.DATA:
		if row.act!=act or row.minLevel>level or row.activityType not in allowed_types:
			continue
		var permitted := true
		for zone in row.route:
			if zone not in accessible_zones:
				permitted=false
		if not permitted:
			continue
		var candidate: Dictionary=row.duplicate(true)
		candidate["guardianId"]=Ecology.guardian(row.guardianZone).get("creatureId","")
		candidate["requiresAuthority"]=true
		candidate["seed"]=seed
		out.append(candidate)
	out.sort_custom(func(a: Dictionary,b: Dictionary)->bool:
		var x := _rank(seed,a.id)
		var y := _rank(seed,b.id)
		return a.id<b.id if x==y else x<y)
	return out

static func validate_catalog()->bool:
	var ids := {}
	for row in Data.DATA:
		if ids.has(row.id) or Dungeons.get_activity(row.dungeonId).is_empty() or Activities.get_type(row.activityType).is_empty():
			return false
		ids[row.id]=true
		if row.route.front()!="f"+str(row.act) or row.route.back()!=row.guardianZone or Ecology.guardian(row.guardianZone).is_empty():
			return false
		for i in range(row.route.size()):
			if World.get_region(row.route[i]).get("actIndex",-1)!=row.act:
				return false
			if i>0 and (row.route[i] not in World.neighbors(row.route[i-1]) or row.route[i-1] not in World.neighbors(row.route[i])):
				return false
		var back: Array=row.route.duplicate()
		back.reverse()
		if back!=row.returnRoute:
			return false
		for objective in row.objectives:
			if objective.kind=="inspect":
				var site := Sites.get_site(objective.siteId)
				if site.is_empty() or site.zoneId not in row.route:
					return false
			elif objective.kind=="report":
				if Campaign.npc(objective.npcId).is_empty():
					return false
			else:
				return false
		var event_site := Sites.get_site(row.eventReference.siteId)
		var template := Regional.get_template(row.eventReference.templateId)
		if event_site.is_empty() or template.is_empty() or event_site.kind!=template.siteKind:
			return false
	return ids.size()==12
