extends RefCounted

const Catalog = preload("effect_catalog.gd")
const MAX_CLOCK := 9007199254730000
const MAX_RECEIPTS := 1024
const MAX_ACTIVE := 32

static func _id(v: Variant) -> bool:
	return v is String and not v.strip_edges().is_empty() and v.length() <= 128

static func empty(actor_id: String) -> Dictionary:
	if not _id(actor_id):
		return {}
	return {"schema":"edran-effects-1","actorId":actor_id,"clock":0,"seen":{},"active":{}}

static func _duration(kind: String, power: Variant) -> int:
	if kind in ["ward","haste"]:
		if not (power is int or power is float) or not is_finite(power) or power < 0:
			return -1
		var seconds: float = 1.0 + minf(power,2.0) if kind == "ward" else 4.0 + power
		if seconds > (MAX_CLOCK / 1000.0):
			return -1
		return roundi(seconds * 1000.0)
	return Catalog.ROWS[kind][1] if power == null else -1

static func _valid(s: Dictionary) -> bool:
	if s.size() != 5 or s.get("schema") != "edran-effects-1" or not _id(s.get("actorId")) or not s.get("clock") is int or s.clock < 0 or s.clock > MAX_CLOCK:
		return false
	if not s.get("seen") is Dictionary or s.seen.size() > MAX_RECEIPTS or not s.get("active") is Dictionary or s.active.size() > MAX_ACTIVE:
		return false
	for id in s.seen:
		if not _id(id) or not is_same(s.seen[id],true):
			return false
	var active_ids := {}
	for key in s.active:
		var e: Variant = s.active[key]
		if not e is Dictionary or e.size() != 7 or not _id(e.get("sourceId")) or not s.seen.has(e.get("id")) or not Catalog.ROWS.has(e.get("kind")):
			return false
		if active_ids.has(e.id):
			return false
		active_ids[e.id] = true
		var r: Array = Catalog.ROWS[e.kind]
		if key != (r[0] if r[0] else "instant/"+e.id):
			return false
		if not e.get("start") is int or e.start < 0 or e.start > s.clock or not e.get("next") is int or not e.get("expiresAt") is int or not e.has("power"):
			return false
		var duration := _duration(e.kind,e.power)
		if duration < 0 or e.expiresAt != e.start + duration or e.expiresAt < s.clock or e.expiresAt > MAX_CLOCK:
			return false
		if r[2] and (e.next < s.clock or e.next < e.start or e.next > e.expiresAt or (e.next-e.start) % int(r[2]) != 0):
			return false
	return true

static func apply(state: Dictionary, spec: Dictionary, event_id: String, now_ms: int) -> Dictionary:
	if not _valid(state) or not _id(event_id) or state.seen.has(event_id) or state.seen.size() >= MAX_RECEIPTS or not _id(spec.get("sourceId")) or spec.get("targetId") != state.actorId:
		return {}
	if not Catalog.ROWS.has(spec.get("kind")) or spec.size() != (4 if spec.has("power") else 3) or now_ms < state.clock or now_ms > MAX_CLOCK:
		return {}
	if now_ms != state.clock and not state.active.is_empty():
		return {}
	var kind: String = spec.kind
	var r: Array = Catalog.ROWS[kind]
	var duration := _duration(kind,spec.get("power"))
	if duration < 0 or now_ms + duration > MAX_CLOCK:
		return {}
	var key: String = r[0] if r[0] else "instant/"+event_id
	if not state.active.has(key) and state.active.size() >= MAX_ACTIVE:
		return {}
	var next := state.duplicate(true)
	next.clock = now_ms
	next.seen[event_id] = true
	# Original shock schedules restoration on the first timer.
	if kind == "shock" and next.active.has(key):
		return next
	next.active[key] = {"id":event_id,"kind":kind,"sourceId":spec.sourceId,"start":now_ms,"expiresAt":now_ms+duration,"next":now_ms,"power":spec.get("power")}
	return next

static func _event(e: Dictionary, target: String, phase: String, time: int) -> Dictionary:
	return {"id":"%s/%s/%d" % [e.id,phase,time],"kind":e.kind+"."+phase,"sourceId":e.sourceId,"targetId":target,"at":time,"expiresAt":e.expiresAt}

static func advance(state: Dictionary, now_ms: int) -> Dictionary:
	if not _valid(state) or now_ms < state.clock or now_ms > MAX_CLOCK:
		return {}
	var next := state.duplicate(true)
	var events: Array[Dictionary] = []
	for key in next.active.keys():
		var e: Dictionary = next.active[key]
		var interval: int = Catalog.ROWS[e.kind][2]
		while interval > 0 and e.next <= now_ms and e.next < e.expiresAt:
			events.append(_event(e,next.actorId,"tick",e.next))
			e.next += interval
		if now_ms >= e.expiresAt:
			events.append(_event(e,next.actorId,"instant" if e.start == e.expiresAt else "expire",e.expiresAt))
			next.active.erase(key)
	events.sort_custom(func(a,b): return a.at < b.at or (a.at == b.at and a.id < b.id))
	next.clock = now_ms
	return {"state":next,"events":events}

static func snapshot(state: Dictionary) -> Dictionary:
	return state.duplicate(true) if _valid(state) else {}
