extends RefCounted
const Contacts = preload("res://scripts/world_v2/regional_transition_fixtures/transition.gd")
const Actors = preload("res://scripts/world_v2/region_population_preservation/population.gd")

# Scratch restoration, published only when BOTH the confirmed itinerary and
# the captured partition agree. The caller retains the prior state on failure.
static func resume(visit: Dictionary, receipts: Array, projection: Dictionary, snapshot: Dictionary, validate: Callable) -> Dictionary:
	if receipts.size()>4096 or not projection.get("ok",false): return {}
	var layout: Dictionary=projection.layout
	if layout.zoneId!=visit.region or layout.seed!=visit.edge.seed or layout.level!=visit.context.level or layout.difficultyIndex!=visit.context.difficultyIndex: return {}
	var replay := Contacts.Replay.project(visit.hub,visit.maps,{},receipts)
	if replay.get("current")!=visit.hub or replay.get("visits")!=[visit.hub,visit.region,visit.hub]: return {}
	var restored := Actors.restore(projection,snapshot,replay.defeated.keys(),validate)
	if restored.is_empty(): return {}
	return {"current":replay.current,"population":restored,"runtimeEnabled":false}
