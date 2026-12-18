extends RefCounted
## QA fixture for the world owner. Do not expose undiscovered POI to players.
const Regression = preload("res://scripts/world_v2/world_regression_pack/regression.gd")
const Secrets = preload("res://scripts/world_v2/secret_candidates/secret_routes.gd")
const Events = preload("res://scripts/world_v2/regional_event_variants/event_variants.gd")

static func case_for(zone: String, seed: int, difficulty: int, confirmed_sites: Array) -> Dictionary:
	var meta := Regression.World.get_region(zone)
	if meta.is_empty(): return {}
	var m := Regression.Fixture.layout(zone,seed,meta.actIndex*14+1,difficulty)
	var metrics := Regression.check(m)
	if metrics.is_empty(): return {}
	var secret := Secrets.project(m,[zone],confirmed_sites,[])
	var event := Events.project(m,confirmed_sites,Events.FAMILIES)
	var exit_ids := []
	for g in m.gates: exit_ids.append(g.gateId)
	return {"zone":zone,"seed":seed,"level":m.level,"difficulty":difficulty,"entry":m.entrance.duplicate(),
		"waypoint":m.waypoint.id,"gates":exit_ids,"logicalGroups":metrics.groups,"logicalMembers":metrics.members,
		"secret":secret.get("id",""),"event":event.get("id",""),"guardian":m.guardian.get("creatureId",""),
		"observation":{"build":"","device":"","firstContact":null,"active":null,"dormant":null,"pending":null,
		"gateReturn":null,"secretConcealed":null,"eventOnce":null,"guardianOnce":null,"notes":""}}
