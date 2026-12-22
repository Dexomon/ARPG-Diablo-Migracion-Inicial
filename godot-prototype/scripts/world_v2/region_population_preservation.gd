extends RefCounted
## In-memory visit contract. A supplies the canonical projection and validates
## each actor against its actual profile, shields, position and boss phase.
const Rules = preload("res://scripts/activities/activity_rules.gd")
const VERSION := "edran-visit-population-1"
const FIELDS := ["version","context","live","dead","pending"]

static func _context(layout: Dictionary) -> Dictionary:
	return {"zoneId":layout.zoneId,"seed":layout.seed,"level":layout.level,"difficultyIndex":layout.difficultyIndex}

static func capture(projection: Dictionary, live: Dictionary, dead: Array, pending: Array, validate: Callable) -> Dictionary:
	if not projection.get("ok",false) or projection.get("populationProvider")!="v2_exact_members" or not validate.is_valid(): return {}
	var roster: Array=projection.members
	if live.size()+dead.size()+pending.size()!=roster.size() or roster.size()>4096: return {}
	var remaining := {}
	for row in roster:
		if remaining.has(row.id): return {}
		remaining[row.id]=row
	for id in dead+pending:
		if not id is String or not remaining.erase(id): return {}
	for id in live:
		if not remaining.has(id) or not live[id] is Dictionary or live[id].is_empty(): return {}
		if validate.call(remaining[id].duplicate(true),live[id].duplicate(true))!=true: return {}
		remaining.erase(id)
	if not remaining.is_empty(): return {}
	return {"version":VERSION,"context":_context(projection.layout),"live":live.duplicate(true),
		"dead":dead.duplicate(),"pending":pending.duplicate()}

# Require the exact authoritative defeated set, even if a modified snapshot
# still partitions the whole roster. A later visit needs a fresh capture.
static func restore(projection: Dictionary, snapshot: Dictionary, confirmed_dead: Array, validate: Callable) -> Dictionary:
	if not Rules.shape(snapshot,FIELDS) or snapshot.version!=VERSION or not snapshot.context is Dictionary: return {}
	if not snapshot.live is Dictionary or not snapshot.dead is Array or not snapshot.pending is Array: return {}
	if not projection.has("layout") or snapshot.context!=_context(projection.layout): return {}
	var deaths := {}
	for id in confirmed_dead:
		if not id is String or deaths.has(id): return {}
		deaths[id]=true
	if deaths.size()!=snapshot.dead.size(): return {}
	for id in snapshot.dead:
		if not deaths.erase(id): return {}
	return capture(projection,snapshot.live,snapshot.dead,snapshot.pending,validate)
