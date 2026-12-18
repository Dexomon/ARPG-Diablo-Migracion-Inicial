extends RefCounted
const Chains = preload("res://scripts/world_v2/event_chains/event_chains.gd")
const Placement = Chains.Placement
const Rules = Chains.Rules
const LIMITS := {"ambush":[8,14],"cursed_altar":[5,8],"guarded_chest":[5,5],"wandering_boss":[1,1]}

# A supplies the IDs and the member allowance for this region only.
static func select(zone: String, seed: int, visit: int, pool: Array, recent: Array, budget: int) -> Dictionary:
	var meta := Placement.World.get_region(zone)
	if meta.is_empty() or not Rules.integer(seed,0,Rules.MAX_SEED) or not Rules.integer(visit,0,Rules.MAX_SEED): return {}
	if pool.size()>64 or recent.size()>64 or not Rules.integer(budget,0,4096): return {}
	var seen := {}
	for id in recent:
		if not Rules.ascii_id(id,80) or seen.has(id): return {}
		seen[id]=true
	var ranks := {}
	for req in pool:
		if not Rules.shape(req,["eventId","eventKind","memberCount"]) or not Rules.ascii_id(req.eventId,80): return {}
		if req.eventKind not in Placement.KINDS or ranks.has(req.eventId): return {}
		var bounds: Array=LIMITS[req.eventKind]
		if not Rules.integer(req.memberCount,bounds[0],bounds[1]): return {}
		ranks[req.eventId]=Chains.Regional._rank(seed,"%s/%d/%s"%[zone,visit,req.eventId])
	var ordered := pool.duplicate()
	ordered.sort_custom(func(a,b):
		if ranks[a.eventId]==ranks[b.eventId]: return a.eventId<b.eventId
		return ranks[a.eventId]<ranks[b.eventId])
	var families := {}
	var chosen := []
	var remaining := budget
	var cap := 10 if meta.kind=="field" else 4
	# Prefer a new family before admitting a second event of the same kind.
	for round_index in cap:
		var changed := false
		for req in ordered:
			if seen.has(req.eventId) or req.memberCount>remaining or families.get(req.eventKind,0)>round_index: continue
			chosen.append(req.duplicate(true))
			seen[req.eventId]=true
			remaining-=req.memberCount
			families[req.eventKind]=families.get(req.eventKind,0)+1
			changed=true
			if chosen.size()==cap: break
		if not changed or chosen.size()==cap: break
	return {"requests":chosen,"members":budget-remaining,"families":families,"runtimeEnabled":false}

static func place(m: Dictionary, visit: int, pool: Array, recent: Array, budget: int, protected: Array=[]) -> Dictionary:
	var pick := select(m.zoneId,m.seed,visit,pool,recent,budget)
	if pick.is_empty(): return {}
	return Placement.project(m,pick.requests,budget,[],[],protected)
