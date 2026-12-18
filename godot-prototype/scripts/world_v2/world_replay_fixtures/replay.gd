extends RefCounted
const Rules = preload("res://scripts/activities/activity_rules.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")

# Frozen layouts and per-zone {registeredId: ownerId} come from A. The
# projection cannot allocate a summon, infer rewards or manufacture receipts.
static func project(start: String, maps: Dictionary, registered: Dictionary, receipts: Array) -> Dictionary:
	if not maps.has(start) or maps.size()>40 or receipts.size()>4096: return {}
	var seed: int=maps[start].seed
	var members := {}
	var sites := {}
	var gates := {}
	for zone in maps:
		var m: Dictionary=maps[zone]
		if m.zoneId!=zone or m.seed!=seed: return {}
		members[zone]={}
		sites[zone]={}
		gates[zone]={}
		for g in m.gates:
			var canonical := World.gate(zone,g.toZone)
			if canonical.is_empty() or canonical.id!=g.gateId or canonical.returnGateId!=g.returnGateId or gates[zone].has(g.gateId): return {}
			gates[zone][g.gateId]=g
		for s in m.sites: sites[zone][s.siteId]=true
		for pack in m.packs:
			for row in pack.members:
				if members[zone].has(row.id): return {}
				members[zone][row.id]=true
		if not m.guardian.is_empty(): members[zone]["guardian-v2/"+zone]=true
	var current := start
	var seen := {}
	var dead := {}
	var used := {}
	var summons := {}
	var visits := [start]
	for r in receipts:
		if not Rules.shape(r,["receiptId","zoneId","kind","targetId"]) or r.zoneId!=current: return {}
		if not Rules.ascii_id(r.receiptId,128) or seen.has(r.receiptId) or not r.targetId is String: return {}
		seen[r.receiptId]=true
		var id: String=r.targetId
		# Gate IDs contain > and must match the canonical graph exactly.
		if r.kind!="travel" and not Rules.ascii_id(id,128): return {}
		match r.kind:
			"travel":
				var gate: Dictionary=gates[current].get(id,{})
				if gate.is_empty() or not gates.has(gate.toZone) or not gates[gate.toZone].has(gate.returnGateId): return {}
				current=gate.toZone
				visits.append(current)
			"defeat":
				if dead.has(id) or not (members[current].has(id) or summons.get(id)==current): return {}
				dead[id]=current
			"site":
				if not sites[current].has(id) or used.has(id): return {}
				used[id]=current
			"reinforcement":
				var owner: Variant=registered.get(current,{}).get(id)
				if not members[current].has(owner) or dead.has(owner) or members[current].has(id) or summons.has(id): return {}
				summons[id]=current
			_: return {}
	return {"current":current,"visits":visits,"defeated":dead,"consumed":used,"registered":summons,
		"receiptIds":seen.keys(),"runtimeEnabled":false}
