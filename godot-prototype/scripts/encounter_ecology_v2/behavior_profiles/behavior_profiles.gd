extends RefCounted
const Data = preload("behavior_data.gd")
const Ecology = preload("res://scripts/encounter_ecology_v2/ecology.gd")
const Canon = preload("res://scripts/encounter_ecology_v2/ecology_data.gd")
const LIMITS := {"frágil":1,"normal":2,"resistente":3,"élite":4}
static func describe(zone_id: String,creature_id: String,archetype: String)->Dictionary:
	if not LIMITS.has(archetype):
		return {}
	for v in Ecology.roster(zone_id,archetype):
		if v.creatureId!=creature_id:
			continue
		var p: Dictionary=Data.DATA.get(v.familyKey,{}).duplicate(true)
		if p.is_empty():
			return {}
		var family: Dictionary=Canon.DATA.families[v.familyKey]
		p.merge({"creatureId":creature_id,"familyKey":v.familyKey,"archetype":archetype,"role":v.role,"formationRole":family.formationRole,"patternId":v.patternId,"designWeight":LIMITS[archetype],"runtimeEnabled":false})
		return p
	return {}

static func guardian(zone_id: String)->Dictionary:
	var g := Ecology.guardian(zone_id)
	if g.is_empty():
		return {}
	return {"creatureId":g.creatureId,"patternId":g.patternId,"archetype":"jefe","runtimeEnabled":false,"separateFromPack":true}

## Only canonical members supplied by existing layout; no spawning or formation movement.
static func project_pack(zone_id: String,members: Array)->Dictionary:
	if members.size()<6 or members.size()>15:
		return {}
	var seen := {}
	var rows: Array[Dictionary]=[]
	var weight:=0
	for member in members:
		if typeof(member)!=TYPE_DICTIONARY:
			return {}
		for key in ["id","creatureId","archetype","familyKey"]:
			if typeof(member.get(key))!=TYPE_STRING:
				return {}
		if member.id.is_empty() or seen.has(member.id):
			return {}
		seen[member.id]=true
		var p:=describe(zone_id,member.creatureId,member.archetype)
		if p.is_empty() or p.familyKey!=member.familyKey:
			return {}
		p["memberId"]=member.id
		weight+=p.designWeight
		rows.append(p)
	return {"members":rows,"designWeight":weight,"maxDesignWeight":members.size()*4,"runtimeEnabled":false}

static func validate_catalog()->bool:
	if Data.DATA.size()!=Canon.DATA.families.size():
		return false
	for id in Canon.DATA.families:
		if not Data.DATA.has(id):
			return false
		var p: Dictionary=Data.DATA[id]
		if p.minDistance<1 or p.maxDistance<p.minDistance or p.maxDistance>9 or p.recoveryMs<500 or p.recoveryMs>2500:
			return false
	return true
