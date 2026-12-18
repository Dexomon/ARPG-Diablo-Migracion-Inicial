extends RefCounted
const Difficulty = preload("res://scripts/world_v2/regional_difficulty_projection/difficulty_projection.gd")
const Events = preload("res://scripts/world_v2/event_placement_adapter/event_placement.gd")
const Paths = preload("res://scripts/world_v2/secret_candidates/secret_routes.gd")

static func _trip(m: Dictionary, target: Vector2i, blocked: Dictionary) -> Dictionary:
	var stone := Vector2i(m.waypoint.x,m.waypoint.y)
	for d in Paths.DIRS:
		var cell: Vector2i=target+d
		if blocked.has(cell): continue
		var route := Paths._path(m,stone,cell,blocked)
		if not route.is_empty():
			var back := route.duplicate(true)
			back.reverse()
			return {"approach":route,"return":back}
	return {}

## Caller owns IDs, member allowance and discovery. No rerolls or new grants.
static func project(m: Dictionary, level: int, combat: int, requests: Array, budget: int, sites: Array, discovered: Array, protected: Array=[]) -> Dictionary:
	var context := Difficulty.request(m,level,combat)
	if context.is_empty(): return {}
	for req in requests:
		if not req is Dictionary or req.get("eventKind") not in ["wandering_boss","guarded_chest"]: return {}
	var plan := Events.project(m,requests,budget,sites,discovered,protected)
	if not plan.get("ok",false): return {}
	var blocked := {}
	for pack in m.packs:
		for member in pack.members: blocked[Vector2i(member.x,member.y)]=true
	for event in plan.events:
		for slot in event.slots: blocked[Vector2i(slot.x,slot.y)]=true
	for item in protected:
		var rect: Rect2i=item.rect
		for y in range(rect.position.y,rect.end.y):
			for x in range(rect.position.x,rect.end.x): blocked[Vector2i(x,y)]=true
	var result := []
	var omitted: Array=plan.omittedEventIds.duplicate()
	for event in plan.events:
		var slot: Dictionary=event.slots.front()
		var trip := _trip(m,Vector2i(slot.x,slot.y),blocked)
		if trip.is_empty():
			omitted.append(event.eventId)
			continue
		result.append({"id":event.eventId,"kind":event.eventKind,"slots":event.slots.duplicate(true),
			"trip":trip,"sourceRef":event.eventId})
	for site in plan.sitePlacements:
		if site.kind not in ["buried","wandering_merchant"]: continue
		var trip := _trip(m,Vector2i(site.x,site.y),blocked)
		if trip.is_empty(): continue
		result.append({"id":site.siteId,"kind":site.kind,"trip":trip,"sourceRef":site.siteId})
	return {"context":context,"entries":result,"omittedEvents":omitted,"runtimeEnabled":false}
