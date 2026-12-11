extends RefCounted
const Index = preload("res://scripts/world_v2/reservation_index/reservation_index.gd")
const Factions = preload("res://scripts/world_v2/faction_packs/faction_packs.gd")
const Creatures = preload("res://scripts/encounter_core/creature_catalog.gd")
const Ecology = preload("res://scripts/encounter_ecology_v2/ecology.gd")
const Pacing = preload("res://scripts/world_v2/route_pacing/route_pacing.gd")
const Rules = preload("res://scripts/activities/activity_rules.gd")

## A provides confirmed living owner, due slots, remaining budget and current
## actor/model footprints. No ledger, IDs, timing, stat or reward calculation.
static func project(m: Dictionary,owner: Dictionary,due_slots: Array,remaining_budget: int,remaining_batch: int,protected: Array)->Dictionary:
	if not Rules.ascii_id(owner.get("id"),128) or owner.id.begins_with("summon/") or owner.get("eligibleConfirmed")!=true or owner.get("aliveConfirmed")!=true or owner.get("zoneId")!=m.get("zoneId") or not Rules.ascii_id(owner.get("creatureId"),128):
		return {}
	if not Rules.integer(remaining_budget,0,48) or not Rules.integer(remaining_batch,0,32) or due_slots.size()>4:
		return {}
	var idx:=Index.build(m,protected,true)
	if idx.is_empty() or not Rules.integer(owner.get("x"),1,m.width-2) or not Rules.integer(owner.get("y"),1,m.height-2) or m.tiles[owner.y][owner.x]!=0:
		return {}
	var guardian: bool=owner.get("archetype")=="jefe"
	var pool: Array[String]=[]
	var creature:=Creatures.get_creature(owner.creatureId)
	if creature.is_empty():
		return {}
	var family: String=owner.creatureId.get_slice("-",1)
	var faction:=Factions.faction_for(family)
	if guardian:
		if Ecology.guardian(m.zoneId).get("creatureId","")!=owner.creatureId or owner.get("reinforcedConfirmed")!=false or due_slots!=[0,1,2,3] or remaining_budget<4 or remaining_batch<4:
			return {}
	else:
		if family not in ["cultist","mage","ghost"] or faction<0 or owner.get("archetype") not in creature.archetypes:
			return {}
		var legal:=false
		for row in Creatures.list_for_zone(m.zoneId,owner.archetype):
			if row.id==owner.creatureId:
				legal=true
		if not legal:
			return {}
	for row in Creatures.list_for_zone(m.zoneId,"normal"):
		if guardian or (row.role!="support" and Factions.faction_for(row.id.get_slice("-",1))==faction):
			pool.append(row.id)
	if pool.is_empty():
		return {}
	pool.sort()
	var slots: Array[int]=[]
	for slot in due_slots:
		if not Rules.integer(slot,0,3 if guardian else 2) or slot in slots:
			return {}
		slots.append(slot)
	slots.sort()
	var count:=4 if guardian else mini(slots.size(),mini(2,mini(remaining_budget,remaining_batch)))
	var origin:=Vector2i(owner.x,owner.y)
	var distances:=Pacing._distances(m,[origin])
	var options: Array[Vector2i]=[]
	for p in Index.free_cells(idx):
		var distance: int=distances.get(p,-1)
		if distance>=1 and distance<=12:
			options.append(p)
	options.sort_custom(func(a: Vector2i,b: Vector2i)->bool:
		var da:int=distances[a]
		var db:int=distances[b]
		if da!=db:
			return da<db
		var ra:=Factions._rank(m.seed,"%s/%d/%d"%[owner.id,a.x,a.y])
		var rb:=Factions._rank(m.seed,"%s/%d/%d"%[owner.id,b.x,b.y])
		return ra<rb if ra!=rb else (a.y<b.y if a.y!=b.y else a.x<b.x))
	if guardian and options.size()<4:
		return {}
	var out: Array[Dictionary]=[]
	for i in range(mini(count,options.size())):
		var p:=options[i]
		out.append({"slot":slots[i],"x":p.x,"y":p.y,"stepsFromOwner":distances[p],"legalCreatureIds":pool.duplicate(),"archetype":"normal","level":m.level})
	return {"zoneId":m.zoneId,"ownerId":owner.id,"guardian":guardian,"slots":out,"requiresAuthority":true,"runtimeEnabled":false}
