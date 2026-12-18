extends RefCounted
const Rescue = preload("res://scripts/world_v2/regional_rescue_events/rescue.gd")
const Defense = preload("res://scripts/world_v2/regional_defense_events/defense.gd")
const Relic = preload("res://scripts/world_v2/regional_relic_events/relic.gd")
const Hunt = preload("res://scripts/world_v2/regional_hunt_events/hunt.gd")
const State = Rescue.State

static func propose(kind: String, m: Dictionary, sites: Array, visit: String, eligible: Array, blocked: Array) -> Dictionary:
	match kind:
		"rescue": return Rescue.project(m,sites,visit,blocked)
		"defend": return Defense.project(m,sites,visit,eligible)
		"relic": return Relic.project(m,sites,visit,blocked)
		"roaming":
			var task := Hunt.project(m,sites,visit,eligible)
			return task if task.get("available",false) else {}
	return {}

# Use only the actual journal from RegionalEventState. Travel and death
# invalidate the display, but do not create an abandonment or timeout.
static func view(task: Dictionary, state: Dictionary, authority: Dictionary, current_zone: String, alive: bool, defeated: Array) -> Dictionary:
	if not alive or task.is_empty() or task.get("zone")!=current_zone: return {}
	var status := Rescue.observe(task,state,authority)
	if status.is_empty(): return {}
	if status.status=="success":
		if task.has("requiresEliteEvidence"): return Hunt.result(task,state,authority,defeated)
		if task.has("waves"):
			for wave in task.waves:
				for id in wave:
					if defeated.count(id)!=1: return {}
	return status
