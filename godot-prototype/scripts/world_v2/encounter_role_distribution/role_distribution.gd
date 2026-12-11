extends RefCounted
const Placement = preload("res://scripts/world_v2/pack_placement_adapter/pack_placement.gd")
const Factions = preload("res://scripts/world_v2/faction_packs/faction_packs.gd")
const MODES := {"balanced":["melee","ranged","melee","ranged","support"],"melee":["melee","melee","ranged","melee","support"],"ranged":["ranged","ranged","melee","ranged","support"]}

static func _select(pool: Array,role: String,used: Dictionary,seed: int,key: String)->Dictionary:
	var best: Dictionary={}
	var score:=9223372036854775807
	for row in pool:
		if row.role!=role:
			continue
		var rank:int=int(used.get(row.familyKey,0))*4294967296+Factions._rank(seed,key+"/"+row.creatureId)
		if rank<score or (rank==score and (best.is_empty() or row.creatureId<best.creatureId)):
			score=rank
			best=row
	return best

## Recompose only normal slots in validated 083B alternative; preserve
## positions, IDs, archetypes, count and the elite's normal-family companion.
static func project(m: Dictionary,requests: Array,budget: int,mode: String,protected: Array=[])->Dictionary:
	if not MODES.has(mode):
		return {"ok":false,"reason":"mode","runtimeEnabled":false}
	var result:=Placement.project(m,requests,budget,protected)
	if not result.ok:
		return result
	var spec:=Factions.describe(m.zoneId)
	var summaries: Array[Dictionary]=[]
	for pack in result.packs:
		var group: Dictionary={}
		for g in spec.groups:
			if g.factionIndex==pack.factionIndex:
				group=g
		if group.is_empty():
			return {"ok":false,"reason":"faction","runtimeEnabled":false}
		var pool: Array=group.profiles.normal
		var roles: Array[String]=[]
		for role in Factions.ROLES:
			if role in group.normalRoles:
				roles.append(role)
		var pattern: Array[String]=[]
		for role in MODES[mode]:
			if role in roles:
				pattern.append(role)
		if roles.is_empty() or pattern.is_empty() or (not "melee" in roles and not "ranged" in roles):
			return {"ok":false,"reason":"roles","runtimeEnabled":false}
		var elite_family: String=""
		for row in pack.members:
			if row.archetype=="élite":
				elite_family=row.familyKey
		var preserved:=false
		var pending: Array[String]=roles.duplicate()
		var used: Dictionary={}
		var cursor:=0
		for row in pack.members:
			if row.archetype!="normal":
				continue
			if not elite_family.is_empty() and not preserved and row.familyKey==elite_family:
				preserved=true
				used[row.familyKey]=int(used.get(row.familyKey,0))+1
				pending.erase(row.role)
				continue
			var role: String
			if not pending.is_empty():
				role=pending.pop_front()
			else:
				role=pattern[cursor%pattern.size()]
				cursor+=1
			var selected:=_select(pool,role,used,m.seed,row.id)
			if selected.is_empty():
				return {"ok":false,"reason":"legal_pool","runtimeEnabled":false}
			for key in ["creatureId","familyKey","role","variantId"]:
				row[key]=selected[key]
			row["potentialSummonerFamily"]=row.familyKey in ["cultist","mage","ghost"] and ("melee" in roles or "ranged" in roles)
			row["leaderCandidate"]=false
			used[row.familyKey]=int(used.get(row.familyKey,0))+1
		var counts: Dictionary={}
		var normal_roles: Dictionary={}
		for row in pack.members:
			counts[row.role]=int(counts.get(row.role,0))+1
			if row.archetype=="normal":
				normal_roles[row.role]=true
		for role in roles:
			if not normal_roles.has(role):
				return {"ok":false,"reason":"coverage","runtimeEnabled":false}
		if not elite_family.is_empty() and not preserved:
			return {"ok":false,"reason":"elite_companion","runtimeEnabled":false}
		summaries.append({"packId":pack.id,"factionIndex":pack.factionIndex,"availableRoles":roles,"roleCounts":counts,"distinctNormalFamilies":used.size(),"fallbackSingleRole":roles.size()==1})
	result["roleMode"]=mode
	result["roleSummary"]=summaries
	return result
