extends RefCounted
const World = preload("res://scripts/world_v2/world_catalog.gd")
const Regions = preload("res://scripts/region_core/region_catalog.gd")
const Creatures = preload("res://scripts/encounter_core/creature_catalog.gd")
const Ecology = preload("res://scripts/encounter_ecology_v2/ecology.gd")
const Rules = preload("res://scripts/activities/activity_rules.gd")
# Mirrors A's region_scene_bridge.gd factions at #270; no independent authority.
const FACTIONS := [["goblin","ogre","archer","cultist","mage"],["wolf","wolfdark","frostwolf"],["spider","scorp"],["skeleton","archerS","ghoul","ghost","wraith","knight"],["imp","lavaImp"],["treant","golem"],["bat"],["slime"]]
const ROLES := ["melee","ranged","support"]
const PROFILES := ["normal","frágil","resistente","élite"]

static func faction_for(family: String) -> int:
	for i in range(FACTIONS.size()):
		if family in FACTIONS[i]:
			return i
	return -1

static func _rank(seed: int, key: String) -> int:
	var h:=2166136261
	for b in ("%d|%s"%[seed,key]).to_utf8_buffer():
		h=((h^b)*16777619)&4294967295
	return h

## Intersection with A's current list_for_zone, not expanded field union.
static func describe(zone_id: String) -> Dictionary:
	var region:=Regions.get_region(zone_id)
	if region.is_empty() or World.get_region(zone_id).is_empty():
		return {}
	var groups: Array[Dictionary]=[]
	for i in range(FACTIONS.size()):
		var by_profile := {}
		var roles: Array[String]=[]
		for profile in PROFILES:
			var pool: Array[Dictionary]=[]
			var legal:=Creatures.list_for_zone(zone_id,profile)
			for row in legal:
				var family: String=row.id.get_slice("-",1)
				if faction_for(family)!=i:
					continue
				var spec:=Ecology.variant("ecology/"+region.biome+"/"+family+"/local")
				if spec.is_empty() or spec.creatureId!=row.id or profile not in spec.archetypes:
					continue
				pool.append({"creatureId":row.id,"familyKey":family,"role":row.role,"archetype":profile,"variantId":spec.id})
				if profile=="normal" and row.role not in roles:
					roles.append(row.role)
			if not pool.is_empty():
				by_profile[profile]=pool
		if not by_profile.has("normal") or (not "melee" in roles and not "ranged" in roles):
			continue
		var elite_options: Array[Dictionary]=[]
		for elite in by_profile.get("élite",[]):
			for normal in by_profile.normal:
				if elite.familyKey==normal.familyKey:
					elite_options.append(elite.duplicate(true))
					break
		groups.append({"factionIndex":i,"profiles":by_profile,"normalRoles":roles,"eliteOptions":elite_options})
	return {"zoneId":zone_id,"groups":groups,"levelRange":[region.minLevel,region.maxLevel],"runtimeEnabled":false}

static func matrix() -> Array[Dictionary]:
	var out: Array[Dictionary]=[]
	for region in World.list_regions():
		out.append(describe(region.id))
	return out

## Count is supplied by A, never created here. Elite variant is at most one.
## Index -1 chooses a supported faction deterministically.
static func compose(zone_id: String, seed: int, pack_id: String, count: int, faction_index: int, elite_requested: bool) -> Dictionary:
	if seed<0 or seed>Rules.MAX_SEED or not Rules.ascii_id(pack_id,80) or count<10 or count>30 or faction_index < -1 or faction_index>=FACTIONS.size():
		return {}
	var spec:=describe(zone_id)
	if spec.is_empty():
		return {}
	var options: Array[Dictionary]=[]
	for group in spec.groups:
		if (faction_index==-1 or faction_index==group.factionIndex) and (not elite_requested or not group.eliteOptions.is_empty()):
			options.append(group)
	if options.is_empty():
		return {}
	var selected: Dictionary=options[_rank(seed,pack_id)%options.size()]
	var members: Array[Dictionary]=[]
	var pool: Array=selected.profiles.normal
	var elite: Dictionary={}
	var used_roles: Dictionary={}
	var wanted_roles: Array=[]
	for role in ROLES:
		if role in selected.normalRoles:
			wanted_roles.append(role)
	if elite_requested:
		elite=selected.eliteOptions[_rank(seed,pack_id+"/elite")%selected.eliteOptions.size()].duplicate(true)
		members.append(elite)
		for normal in pool:
			if normal.familyKey==elite.familyKey:
				members.append(normal.duplicate(true))
				break
	for j in range(members.size(),count):
		var role: String=wanted_roles[j%wanted_roles.size()]
		var matching: Array=[]
		for candidate in pool:
			if candidate.role==role:
				matching.append(candidate)
		if matching.is_empty():
			matching=pool
		members.append(matching[_rank(seed,"%s/%d"%[pack_id,j])%matching.size()].duplicate(true))
	# If first two slots consumed roles, ensure all available roles occur in regular members.
	for role in wanted_roles:
		var found:=false
		for member in members:
			if member.role==role and member.archetype=="normal":
				found=true
		if not found:
			for candidate in pool:
				if candidate.role==role:
					members[members.size()-1-wanted_roles.find(role)]=candidate.duplicate(true)
					break
	for j in range(members.size()):
		var member: Dictionary=members[j]
		member["slotIndex"]=j
		used_roles[member.role]=true
		var can_summon:=false
		for candidate in pool:
			if candidate.role!="support":
				can_summon=true
		member["potentialSummonerFamily"]=member.familyKey in ["cultist","mage","ghost"] and can_summon
		# No actual selection/hash/affix assignment here.
		member["leaderCandidate"]=member.archetype=="élite" and not elite.is_empty() and pool.any(func(n):return n.familyKey==member.familyKey)
		member["guardian"]=false
	return {"version":"edran-faction-pack-plan-1","zoneId":zone_id,"packId":pack_id,"seed":seed,
		"factionIndex":selected.factionIndex,"members":members,"roleCount":used_roles.size(),
		"requiresAuthority":true,"runtimeEnabled":false}
