extends RefCounted
const Fixture = preload("res://scripts/world_v2/integration_fixtures/world_fixture.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")
const Replay = preload("res://scripts/world_v2/world_replay_fixtures/replay.gd")

static func check(m: Dictionary) -> Dictionary:
	if m.is_empty(): return {}
	var audit := Fixture.audit(m)
	if not audit.get("valid",false) or audit.reservationConflicts!=0: return {}
	var ids := {}
	var groups := {}
	var gates := {}
	for group in m.packs:
		if groups.has(group.id) or group.members.size()<6 or group.members.size()>15: return {}
		groups[group.id]=true
		for row in group.members:
			if ids.has(row.id) or not row.id.begins_with(group.id+"/"): return {}
			ids[row.id]=true
	for g in m.gates:
		var back := World.gate(g.toZone,m.zoneId)
		if back.is_empty() or back.id!=g.returnGateId or back.returnGateId!=g.gateId or gates.has(g.toZone): return {}
		gates[g.toZone]=g.gateId
	if gates.size()!=World.neighbors(m.zoneId).size() or ids.size()!=m.metrics.memberCount: return {}
	return {"zone":m.zoneId,"seed":m.seed,"difficulty":m.difficultyIndex,"members":ids.size(),"groups":groups.size(),
		"floor":audit.connectedFloor,"squareWarnings":audit.squareReservationConflicts,"gates":gates}

static func roundtrip(m: Dictionary, hub: Dictionary) -> bool:
	var a: String=hub.zoneId
	var b: String=m.zoneId
	var events := [{"kind":"travel","zoneId":a,"targetId":World.gate(a,b).id,"receiptId":"test/1"},
		{"kind":"travel","zoneId":b,"targetId":World.gate(b,a).id,"receiptId":"test/2"}]
	var visit := Replay.project(a,{a:hub,b:m},{},events)
	return visit.get("visits",[])==[a,b,a]
