extends RefCounted
const World = preload("res://scripts/world_v2/world_catalog.gd")
const Forest = preload("res://scripts/world_v2/layout/forest_layout.gd")
const Ash = preload("res://scripts/world_v2/layout/acts_ii_v/act_ii_layout.gd")

## Boundary reference only. No permission, travel, save or fallback mutation.
static func boundary(from_id: String, to_id: String, seed: int) -> Dictionary:
	if seed<0 or seed>4294967295:
		return {}
	var supported := [["f0","f1"],["f0","hub/act-0"],["f1","hub/act-1"],["town","hub/act-0"],["town","hub/act-1"],["f1","f2"],["f2","hub/act-2"],["town","hub/act-2"],["f2","f3"],["f3","hub/act-3"],["town","hub/act-3"],["f3","f4"],["f4","hub/act-4"],["town","hub/act-4"]]
	if not [from_id,to_id] in supported and not [to_id,from_id] in supported:
		return {}
	var gate := World.gate(from_id,to_id)
	if gate.is_empty():
		return {}
	return {"from":from_id,"to":to_id,"gateId":gate.id,"returnGateId":gate.returnGateId,"seed":seed,"requiresAuthority":true,"requiresNewExpedition":true,"candidateOnly":true,"travelAllowed":false,"fallback":"v1","preserveLegacyReceipts":true}
