extends RefCounted
const Legacy = preload("res://scripts/region_core/region_generator.gd")
const Rotation = preload("res://scripts/world_v2/regional_event_rotation/rotation.gd")
const Paths = preload("res://scripts/world_v2/secret_candidates/secret_routes.gd")
const Pacing = preload("res://scripts/world_v2/route_pacing/route_pacing.gd")

# Count logical occupants within four walking steps of the same route.
static func measure(m: Dictionary, gate: Dictionary, occupants: Array) -> Dictionary:
	var path := Paths._path(m,Paths._cell(m,m.entrance),Paths._cell(m,gate),{})
	if path.size()<2: return {}
	var cells: Array[Vector2i]=[]
	for p in path: cells.append(Paths._cell(m,p))
	var distances := Pacing._distances(m,cells)
	var close := 0
	for row in occupants:
		var cell := Paths._cell(m,row)
		if not distances.has(cell): return {}
		if distances[cell]<=4: close+=1
	return {"floor":distances.size(),"members":occupants.size(),"steps":path.size()-1,"near":close,
		"per1000Floor":1000.0*occupants.size()/distances.size(),"nearPer100Steps":100.0*close/(path.size()-1)}

static func compare(zone: String, seed: int, level: int, difficulty: int) -> Dictionary:
	var old := Legacy.generate(zone,seed,level,difficulty)
	var current := Rotation.Chains.Fixture.layout(zone,seed,level,difficulty)
	if old.is_empty() or current.is_empty(): return {}
	var actors := []
	for group in current.packs: actors.append_array(group.members)
	var matches := {}
	for first in old.gates:
		for second in current.gates:
			if first.toZone==second.toZone: matches[first.toZone]=[first,second]
	var keys := matches.keys()
	keys.sort()
	for dest in keys:
		var a := measure(old,matches[dest][0],old.spawns)
		var b := measure(current,matches[dest][1],actors)
		if a.is_empty() or b.is_empty(): continue
		return {"zone":zone,"biome":Paths.World.get_region(zone).biome,"seed":seed,"paired":true,"destination":dest,"legacy":a,"v2":b}
	# The two world graphs differ. Keep local densities, but flag that
	# these routes cannot be treated as one equivalent journey.
	for first in old.gates:
		for second in current.gates:
			var a := measure(old,first,old.spawns)
			var b := measure(current,second,actors)
			if a.is_empty() or b.is_empty(): continue
			return {"zone":zone,"biome":Paths.World.get_region(zone).biome,"seed":seed,"paired":false,
				"legacyDestination":first.toZone,"v2Destination":second.toZone,"legacy":a,"v2":b}
	return {}
