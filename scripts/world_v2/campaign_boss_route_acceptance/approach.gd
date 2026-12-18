extends RefCounted
const Chapters = preload("res://scripts/world_v2/campaign_chain_catalog/campaign.gd")
const Travel = preload("res://scripts/world_v2/cross_act_travel/cross_act_travel.gd")
const Paths = preload("res://scripts/world_v2/secret_candidates/secret_routes.gd")

static func project(act: int, seed: int, level: int, access: Array, allowed_gates: Array, blocked: Array) -> Dictionary:
	if act<0 or act>=5 or not Travel._valid_access(access): return {}
	var task: Dictionary=Chapters.CHAPTERS[act].chapter()[10]
	var lair: String=task.zone
	if level<task.minLevel or level>70 or task.hub not in access or lair not in access: return {}
	# Exclude a blocked intermediate zone, never introduce a bypass.
	var available := access.filter(func(z): return z not in blocked)
	var route := Travel.route(task.hub,lair,seed,level,available)
	if route.is_empty(): return {}
	var legs := []
	for i in range(1,route.nodes.size()):
		var edge := Travel.World.gate(route.nodes[i-1],route.nodes[i])
		if edge.id not in allowed_gates or edge.returnGateId not in allowed_gates: return {}
		legs.append(edge)
	var m := Travel.Fixture.layout(lair,seed,mini(level,(act+1)*14),0)
	if m.is_empty() or m.guardian.get("creatureId")!=task.target: return {}
	var gate := Travel._cell(m,legs.back().returnGateId,route.nodes[-2])
	if gate.is_empty(): return {}
	var path := Paths._path(m,Paths._cell(m,gate),Paths._cell(m,m.guardian),{})
	if path.is_empty(): return {}
	var back: Array=route.nodes.duplicate()
	back.reverse()
	var exit := path.duplicate(true)
	exit.reverse()
	return {"boss":task.target,"nodes":route.nodes,"return":back,"path":path,"exit":exit,"runtimeEnabled":false}
