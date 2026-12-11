extends RefCounted
const Adapter = preload("res://scripts/world_v2/runtime_adapter/runtime_adapter.gd")
const Region = preload("res://scripts/region_core/region_catalog.gd")
const Ecology = preload("res://scripts/encounter_ecology_v2/ecology.gd")
const Rules = preload("res://scripts/activities/activity_rules.gd")
const Roles = preload("res://scripts/world_v2/encounter_role_distribution/role_distribution.gd")

## Read-only profile identity check, not a Balance implementation.
static func _profile_valid(p: Variant,level: int,difficulty: int,archetype: String)->bool:
	if typeof(p)!=TYPE_DICTIONARY or not Rules.integer(p.get("level"),level,level) or not Rules.integer(p.get("difficultyIndex"),difficulty,difficulty) or p.get("archetype")!=archetype:
		return false
	for k in ["health","damage","xpBase"]:
		var value: Variant=p.get(k)
		if typeof(value) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(float(value)) or float(value)<=0.0:
			return false
	return true

static func request(m: Dictionary,player_level: int,combat_index: int)->Dictionary:
	var p:=Adapter.project(m,"")
	if not p.get("ok",false) or not Rules.integer(player_level,m.get("level",70),70) or not Rules.integer(combat_index,0,23) or (combat_index>3 and player_level!=70):
		return {}
	var region:=Region.get_region(m.zoneId)
	var required: Array[String]=[]
	for type in p.requiredProfiles:
		if type not in region.enemyArchetypes or (type=="jefe" and region.kind!="lair") or (type!="jefe" and Ecology.roster(m.zoneId,type).is_empty()):
			return {}
		required.append(type)
	return {"zoneId":m.zoneId,"seed":m.seed,"geometryLevel":m.level,"geometryDifficultyIndex":m.difficultyIndex,"playerLevel":player_level,"combatDifficultyIndex":combat_index,"torment":maxi(0,combat_index-3),"requiredProfiles":required,"requiresAuthority":true,"runtimeEnabled":false}

## Caller obtains snapshots from A CombatBridge.encounter. No coercion or
## scaling, and no conversion of a 0..3 geometry seed into a 4..23 seed.
static func bind(m: Dictionary,player_level: int,combat_index: int,snapshot: Dictionary)->Dictionary:
	var context:=request(m,player_level,combat_index)
	if context.is_empty() or snapshot.get("confirmed")!=true or snapshot.get("zoneId")!=m.zoneId or snapshot.get("seed")!=m.seed or snapshot.get("geometryDifficultyIndex")!=m.difficultyIndex or snapshot.get("combatDifficultyIndex")!=combat_index or typeof(snapshot.get("byArchetype"))!=TYPE_DICTIONARY:
		return {}
	var by_type: Dictionary=snapshot.byArchetype
	if by_type.size()!=context.requiredProfiles.size():
		return {}
	for type in context.requiredProfiles:
		if not _profile_valid(by_type.get(type),m.level,combat_index,type):
			return {}
	var p:=Adapter.project(m,"")
	var profiles: Dictionary={}
	for row in p.members:
		profiles[row.id]=by_type[row.archetype].duplicate(true)
	return {"context":context,"profiles":profiles,"memberCount":p.members.size(),"geometryUnchanged":true,"requiresAuthority":true,"runtimeEnabled":false}
