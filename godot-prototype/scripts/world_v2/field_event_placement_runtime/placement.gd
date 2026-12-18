extends RefCounted
## Filter a prepared RegionPopulation roster *before* any live actor exists.
## Event groups are indivisible. Reject unknown IDs, split and partial groups.
const BOUNDS := {"ambush":Vector2i(8,14),"cursed_altar":Vector2i(5,8),
	"guarded_chest":Vector2i(5,5),"wandering_boss":Vector2i(1,1)}

static func _reason(group: Array, blocked: Dictionary, m: Dictionary, elites: bool) -> String:
	var first: Dictionary=group[0]
	var kind: String=first.eventKind
	var limits: Vector2i=BOUNDS[kind]
	if group.size()<limits.x or group.size()>limits.y: return "size"
	var anchor := Vector2i(first.x,first.y)
	var prefix: String=first.id.get_slice("/roam/",0)
	var pack: String=first.id.get_slice("/roam/",1).get_slice("/",0)
	for row in group:
		var p := Vector2i(row.x,row.y)
		if p.x<1 or p.y<1 or p.x>=m.width-1 or p.y>=m.height-1 or m.tiles[p.y][p.x]!=0: return "terrain"
		if blocked.has(p): return "reserved"
		if p!=anchor or row.eventKind!=kind or not row.id.begins_with(prefix+"/roam/"+pack+"/"): return "split"
		var leader: bool=kind in ["cursed_altar","wandering_boss"] and row.id.ends_with("/0")
		if leader and elites:
			if row.archetype!="élite": return "missing_elite"
		elif row.archetype in ["élite","jefe"] or (not leader and row.archetype!="normal"):
			return "unexpected_elite_or_role"
	return ""

static func filter(m: Dictionary, roster: Array, canonical: Array, blocked: Dictionary,
		regular_cap: int, event_cap: int, member_budget: int, elites: bool) -> Dictionary:
	if canonical.is_empty() or regular_cap<0 or event_cap<0 or member_budget<0: return {}
	var expected := {}
	var groups := {}
	var counts := {}
	for row in canonical:
		if expected.has(row.id): return {}
		expected[row.id]=row
		if row.has("eventId"):
			counts[row.eventId]=int(counts.get(row.eventId,0))+1
	if counts.size()>event_cap: return {}
	var seen := {}
	var regular := 0
	var changed := {}
	for row in roster:
		if not row is Dictionary or not expected.has(row.get("id")) or seen.has(row.id): return {}
		seen[row.id]=true
		var source: Dictionary=expected[row.id]
		if not source.has("eventId"):
			if row!=source or ("/roam/" in row.id and row.archetype in ["élite","jefe"]): return {}
			regular+=1
			continue
		if source.eventKind not in BOUNDS or not source.eventId.begins_with("event/"+m.zoneId+"/"): return {}
		if row!=source: changed[source.eventId]=true
		if not groups.has(source.eventId): groups[source.eventId]=[]
		groups[source.eventId].append(source)
	if regular>regular_cap or regular!=canonical.size()-counts.values().reduce(func(a,b):return a+b,0): return {}
	var accepted := []
	var rejected := {}
	var used := 0
	for id in counts:
		var members: Array=groups.get(id,[])
		var reason := ""
		if members.size()!=counts[id]: reason="partial"
		elif changed.has(id): reason="changed_member"
		else: reason=_reason(members,blocked,m,elites)
		if reason.is_empty() and used+members.size()>member_budget: reason="budget"
		if not reason.is_empty():
			rejected[id]=reason
			continue
		used+=members.size()
		accepted.append({"eventId":id,"eventKind":members[0].eventKind,"members":members.duplicate(true)})
	return {"regular":regular,"eventMembers":used,"candidates":accepted,"rejected":rejected}
