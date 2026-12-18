extends RefCounted
const Layout = preload("res://scripts/world_v2/integration_fixtures/world_fixture.gd")
const Events = preload("res://scripts/world_v2/regional_event_variants/event_variants.gd")

# A owns site eligibility. A missing event is not an invalid region.
static func read(zone: String, seed: int, level: int, difficulty: int, sites: Array, families: Array) -> Dictionary:
	var m := Layout.layout(zone,seed,level,difficulty)
	if not Layout.audit(m).get("valid",false): return {}
	var event := Events.project(m,sites,families)
	return {"zone":zone,"seed":seed,"doors":m.gates.size(),"event":event,"runtimeEnabled":false}
