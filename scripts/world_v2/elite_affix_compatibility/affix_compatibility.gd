extends RefCounted
const DifficultyProjection = preload("res://scripts/world_v2/regional_difficulty_projection/difficulty_projection.gd")
const Adapter = preload("res://scripts/world_v2/runtime_adapter/runtime_adapter.gd")
const Factions = preload("res://scripts/world_v2/faction_packs/faction_packs.gd")
const Roles = preload("res://scripts/world_v2/encounter_role_distribution/role_distribution.gd")
const Rules = preload("res://scripts/activities/activity_rules.gd")
const BASE_IDS := ["fast","armored","furious"]

## Structural compatibility only. The hash-selected affix, shield and leader
## booleans must come from A, not this validator.
static func inspect(member: Dictionary,flags: Dictionary,same_family_allies: int)->Dictionary:
	if not Rules.ascii_id(member.get("id"),128) or not Rules.ascii_id(member.get("creatureId"),128) or typeof(member.get("archetype"))!=TYPE_STRING or not Rules.integer(same_family_allies,0,4096):
		return {}
	if not Rules.shape(flags,["base","vampiric","leader","regionalShield","summoner","wanderingBoss","campaignElite","guardianPhaseShield","confirmed"]) or flags.confirmed!=true or typeof(flags.base)!=TYPE_STRING or (not flags.base.is_empty() and flags.base not in BASE_IDS):
		return {}
	for key in ["vampiric","leader","regionalShield","summoner","wanderingBoss","campaignElite","guardianPhaseShield"]:
		if typeof(flags[key])!=TYPE_BOOL:
			return {}
	var issues: Array[String]=[]
	var warnings: Array[String]=[]
	var boss: bool=member.archetype=="jefe"
	var summoned: bool=member.id.begins_with("summon/")
	var regular: bool=not boss and not summoned and not flags.wanderingBoss and not flags.campaignElite
	var elite: bool=regular and member.archetype=="élite"
	var roaming: bool=regular and ("/roam/" in member.id or member.id.begins_with("pack-v2/"))
	if not flags.base.is_empty() and not elite:
		issues.append("base_requires_regional_elite")
	if flags.vampiric and (not elite or flags.base.is_empty()):
		issues.append("vamp_requires_base")
	if flags.leader and not elite:
		issues.append("leader_requires_regional_elite")
	if flags.leader and same_family_allies==0:
		warnings.append("leader_has_no_same_family_ally")
	if flags.regionalShield and not roaming:
		issues.append("shield_requires_roaming_identity")
	if flags.guardianPhaseShield and not boss:
		issues.append("phase_shield_requires_guardian")
	if flags.guardianPhaseShield and flags.regionalShield:
		issues.append("shield_modes_conflict")
	var family: String=member.creatureId.get_slice("-",1)
	if flags.summoner and (boss or summoned or family not in ["cultist","mage","ghost"]):
		issues.append("summoner_family_or_recursion")
	if flags.summoner and flags.leader and same_family_allies==0:
		warnings.append("summoner_leader_needs_legal_companions")
	return {"id":member.id,"compatible":issues.is_empty(),"issues":issues,"warnings":warnings,"runtimeEnabled":false}

## Canonical 075B population plus 097B verified profile context. Flags are
## supplied by A for exact member IDs; absent flags are not inferred.
static func project(m: Dictionary,player_level: int,combat_index: int,profile_snapshot: Dictionary,flags_by_id: Dictionary)->Dictionary:
	var bound:=DifficultyProjection.bind(m,player_level,combat_index,profile_snapshot)
	if bound.is_empty():
		return {}
	var p:=Adapter.project(m,"")
	var groups: Dictionary={}
	for pack in m.packs:
		var families: Dictionary={}
		for member in pack.members:
			families[member.familyKey]=int(families.get(member.familyKey,0))+1
		for member in pack.members:
			groups[member.id]=int(families[member.familyKey])-1
	var rows: Array[Dictionary]=[]
	var failures:=0
	for id in flags_by_id:
		if not p.creatures.has(id):
			return {}
		var member: Dictionary=p.creatures[id].duplicate(true)
		member["id"]=id
		var row:=inspect(member,flags_by_id[id],groups.get(id,0))
		if row.is_empty():
			return {}
		failures+=int(not row.compatible)
		rows.append(row)
	return {"zoneId":m.zoneId,"seed":m.seed,"rows":rows,"confirmedCount":rows.size(),"unconfirmedCount":p.members.size()-rows.size(),"incompatibleCount":failures,"requiresAuthority":true,"runtimeEnabled":false}
