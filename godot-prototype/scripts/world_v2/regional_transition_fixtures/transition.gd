extends RefCounted
const Travel = preload("res://scripts/world_v2/cross_act_travel/cross_act_travel.gd")
const Replay = preload("res://scripts/world_v2/world_replay_fixtures/replay.gd")
const Nav = preload("res://scripts/world_v2/hub_navigation_contract/navigation.gd")

## One frozen visit, not a portal transaction. Contact must be reported by A.
static func freeze(hub_id: String, zone: String, seed: int, level: int, access: Array, contexts: Dictionary) -> Dictionary:
	if Travel.World.get_hub(hub_id).get("entryZone")!=zone: return {}
	var gate := Travel.World.gate(hub_id,zone)
	var corridor := Travel.edge(hub_id,zone,gate.id,seed,level,access,contexts)
	if not corridor.get("geometryComplete",false) or corridor.legacyBoundary: return {}
	var nav := Nav.project(hub_id,seed,[],[],gate.id)
	if nav.is_empty() or nav.source!=corridor.departure: return {}
	var layouts := {hub_id:Travel._layout(hub_id,seed,contexts),zone:Travel._layout(zone,seed,contexts)}
	return {"hub":hub_id,"region":zone,"maps":layouts,"edge":corridor,"context":contexts[zone].duplicate(true)}

static func trace(frozen: Dictionary, contacts: Array, aborted: bool=false) -> Dictionary:
	if frozen.is_empty() or contacts.size()>128: return {}
	var state := frozen.hub as String
	var edge: Dictionary=frozen.edge
	var receipts := []
	var field: Dictionary=frozen.maps[frozen.region]
	if field.level!=frozen.context.level or field.difficultyIndex!=frozen.context.difficultyIndex or edge.seed!=field.seed: return {}
	for contact in contacts:
		if not Travel.Rules.shape(contact,["zoneId","context","gateId","receiptId","cell","arrival"]): return {}
		if not contact.zoneId is String or not contact.gateId is String or not contact.context is Dictionary: return {}
		if not contact.cell is Dictionary or not contact.arrival is Dictionary: return {}
		if contact.zoneId!=state or contact.context!=frozen.context: return {}
		var outbound: bool=state==frozen.hub
		var gate: String=edge.gateId if outbound else edge.returnGateId
		var dest: String=frozen.region if outbound else frozen.hub
		var other: String=edge.returnGateId if outbound else edge.gateId
		var start := Travel._cell(frozen.maps[state],gate,dest)
		var end := Travel._cell(frozen.maps[dest],other,state)
		if start.is_empty() or end.is_empty() or contact.get("gateId")!=gate or contact.get("cell")!=start or contact.get("arrival")!=end: return {}
		receipts.append({"receiptId":contact.get("receiptId"),"zoneId":state,"kind":"travel","targetId":gate})
		state=dest
	var projection := Replay.project(frozen.hub,frozen.maps,{},receipts)
	if projection.is_empty(): return {}
	# Aborting an uncommitted next action does not roll back confirmed visits.
	projection["aborted"]=aborted
	projection["travelAllowed"]=false
	return projection
