extends RefCounted
## One isolated stream per expedition/zone. No changes to layout, spawn records
## or the simulation RNG. The caller reserves our footprints before vegetation.
const Paths = preload("res://scripts/landscapes_c/paths.gd")
const Stories = preload("res://scripts/roadside_c/events.gd")
const Roster = preload("res://scripts/towns_c/roster.gd")
const Factions = preload("res://scripts/world_v2/faction_packs/faction_packs.gd")
const Wayfarers = preload("res://scripts/roadside_c/wayfarers.gd")
const BANNERS := [0,2,1,3,4,0,3,4]
const EMPTY := Vector2i(-1,-1)

static func flood(layout: Dictionary, start: Vector2i, limit: int = -1) -> Dictionary:
	if not Paths.open(layout,start): return {}
	var queue: Array[Vector2i] = [start]
	var distances := {start:0}
	var index := 0
	while index < queue.size():
		var p := queue[index]
		index += 1
		if distances[p] == limit: continue
		for step in Paths.STEPS:
			var q: Vector2i = p + step
			if not distances.has(q) and Paths.open(layout,q):
				distances[q] = distances[p]+1
				queue.append(q)
	return distances

static func _exclude(used: Dictionary, p: Vector2i, radius: int) -> void:
	for y in range(-radius,radius+1):
		for x in range(-radius,radius+1):
			used[p+Vector2i(x,y)] = true

static func _adjacent(p: Vector2i, cells: Dictionary) -> bool:
	for delta in Paths.STEPS:
		if cells.has(p+delta): return true
	return false

static func _groups(members: Array, creatures: Dictionary, distances: Dictionary, used: Dictionary) -> Array:
	var packs := {}
	for member in members:
		# Late summons/reinforcements live in the journey roster too. They
		# must not re-roll a previously accepted request on re-entry.
		if member.has("summonedBy"): continue
		var cell := Paths.cell(member)
		used[cell] = true
		var id := str(member.id)
		if not ("/roam/" in id or id.begins_with("pack-v2/")): continue
		if member.get("eventKind","") != "" or member.archetype == "jefe": continue
		var key := id.get_base_dir()
		if not packs.has(key):
			var species: String = creatures.get(id,member).get("creatureId","")
			var family: String = member.get("familyKey",species.get_slice("-",1) if "-" in species else "")
			packs[key] = {"center":cell,"ids":[],"reachable":true,"faction":Factions.faction_for(family)}
		var group: Dictionary = packs[key]
		group.ids.append(id)
		if not distances.has(cell): group.reachable = false
	var valid := []
	for group in packs.values():
		if group.reachable and group.ids.size() >= 2:
			valid.append(group)
	return valid

## Solid shelves facing the walkable component. Buildings and barricades
## never create a new collider or occupy the player's route.
static func _banks(layout: Dictionary, distances: Dictionary, used: Dictionary) -> Dictionary:
	var shelves := {}
	for p in distances:
		for face in [Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
			var q: Vector2i = p-face
			if q.x<0 or q.y<0 or q.x>=layout.width or q.y>=layout.height: continue
			if not used.has(q) and not shelves.has(q) and layout.tiles[q.y][q.x]==1:
				shelves[q] = face
	return shelves

static func _scenery(layout: Dictionary, shelves: Dictionary, groups: Array, roads: Dictionary,
		rng: RandomNumberGenerator, marks: Dictionary) -> Array:
	var sites := []
	var camps := []
	for group in groups:
		var center: Vector2i = group.center
		var near := EMPTY
		if camps.any(func(c): return center.distance_squared_to(c.center)<36): continue
		# Look only near this pack. Prefer a shelf facing its patrol, with
		# room for the faction's stockade on either flank.
		var best := INF
		var patrol := flood(layout,center,2)
		for approach in patrol:
			for face in Paths.STEPS:
				var p: Vector2i = approach-face
				if shelves.get(p)!=face or marks.has(p): continue
				var score := float(patrol[approach])
				if not _adjacent(p,shelves): score += 2.5
				if score<best:
					near = p
					best = score
		if near == EMPTY: continue
		camps.append(group)
		sites.append(["camp",near,shelves[near]])
		marks[near] = true
		var faction: int = group.faction
		var banner := int(str(layout.zoneId).right(1)) if faction<0 else int(BANNERS[faction])
		var count := 0
		for step in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN,
				Vector2i(-1,-1),Vector2i(1,-1),Vector2i(-1,1),Vector2i(1,1)]:
			var post: Vector2i = near+step
			if not shelves.has(post) or marks.has(post): continue
			sites.append(["stockade%d"%banner,post,shelves[post]])
			marks[post] = true
			count += 1
			if count == 2: break
		if camps.size() == 3: break
	for model in ["inn","shell"]:
		var best_score := INF
		var pick := EMPTY
		for p in shelves:
			if marks.has(p) or _adjacent(p,marks): continue
			var score := rng.randf() + (0.0 if roads.has(p+shelves[p]) else 1.0)
			if score < best_score:
				best_score = score
				pick = p
		if pick != EMPTY:
			sites.append([model,pick,shelves[pick]])
			marks[pick] = true
	return [sites,camps]

static func _home(distances: Dictionary, roads: Dictionary, used: Dictionary, first: bool,
		rng: RandomNumberGenerator) -> Vector2i:
	var pick := EMPTY
	var best := INF
	for p in distances:
		if used.has(p): continue
		var d: int = distances[p]
		var score := rng.randf()*3.0 + absf(d-(4.0 if first else 13.0))*.55
		if not roads.has(p) and not _adjacent(p,roads): score += 3.5
		if score < best:
			best = score
			pick = p
	return pick

static func _target(layout: Dictionary, home: Vector2i, used: Dictionary, rng: RandomNumberGenerator) -> Vector2i:
	var local := flood(layout,home,8)
	var choices := []
	for p in local:
		if local[p]>=2 and not used.has(p): choices.append(p)
	return EMPTY if choices.is_empty() else choices[rng.randi()%choices.size()]

static func plan(layout: Dictionary, members: Array, roads: Dictionary, reserved: Dictionary,
		creatures: Dictionary = {}, variation: int = 0) -> Dictionary:
	var offers := []
	var marks := {}
	var result := {"offers":offers,"sites":[],"marks":marks,"neutral":[]}
	if not Stories.STORIES.has(layout.zoneId): return result
	var rng := RandomNumberGenerator.new()
	rng.seed = int(layout.seed) ^ str(layout.zoneId).hash() ^ 0x85c ^ variation
	var distances := flood(layout,Paths.cell(layout.entrance))
	var used := reserved.duplicate()
	for row in layout.gates+[layout.entrance]:
		_exclude(used,Paths.cell(row),1)
	for row in layout.props+layout.spawns:
		_exclude(used,Paths.cell(row),2 if row.get("archetype")=="jefe" else 0)
	var groups := _groups(members,creatures,distances,used)
	var scenery := _scenery(layout,_banks(layout,distances,used),groups,roads,rng,marks)
	result.sites = scenery[0]
	var camps: Array = scenery[1]
	var stories: Array = Stories.STORIES[layout.zoneId].duplicate()
	while offers.size()<2 and not stories.is_empty():
		var row: Array = stories.pop_at(rng.randi()%stories.size())
		if row[2]=="guardia" and camps.is_empty(): continue
		var home := _home(distances,roads,used,offers.is_empty(),rng)
		if home==EMPTY: break
		var guards := []
		var goal := EMPTY
		if row[2]=="guardia":
			var closest := INF
			for camp in camps:
				var d := home.distance_squared_to(camp.center)
				if d<closest:
					closest = d
					guards = camp.ids
					goal = camp.center
		else:
			goal = _target(layout,home,used,rng)
		if goal==EMPTY: continue
		var profile := Roster.resident(rng)
		if not offers.is_empty() and profile[13]==offers[0].profile[13]:
			profile[13] = Roster.COATS[(Roster.COATS.find(profile[13])+1)%Roster.COATS.size()]
		offers.append({"story":row,"home":home,"goal":goal,"guards":guards,"profile":profile})
		_exclude(used,home,2)
		_exclude(used,goal,1)
		marks[home] = true
		marks[goal] = true
	# Neutral stops come last so they cannot displace a request or its target.
	result.neutral = _rest_stops(layout,members,distances,roads,used,marks,rng)
	return result

static func _rest_stops(layout: Dictionary, members: Array, distances: Dictionary, roads: Dictionary,
		used: Dictionary, marks: Dictionary, rng: RandomNumberGenerator) -> Array:
	var hostile := {}
	for member in members:
		if not member.has("summonedBy"):
			hostile[Paths.cell(member)] = true
	var unsafe := {}
	for cell in hostile:
		_exclude(unsafe,cell,1)
	var stops := []
	var kind := int(rng.randi() % Wayfarers.FIRES.size())
	var limit := 2 if str(layout.zoneId).begins_with("f") else 1
	for i in limit:
		var best := INF
		var home := EMPTY
		for p in distances:
			if distances[p] < 4 or used.has(p) or unsafe.has(p) or roads.has(p): continue
			if i > 0 and p.distance_squared_to(stops[0].home) < 144: continue
			var score := rng.randf()*3.0
			if not _adjacent(p,roads): score += 5.0
			if i == 0: score += absf(float(distances[p])-9.0)*.24
			else: score -= minf(float(distances[p]),40.0)*.1
			if score < best:
				home = p
				best = score
		if home == EMPTY: break
		var first := Roster.resident(rng)
		var second := Roster.resident(rng)
		if first[13] == second[13]:
			second[13] = Roster.COATS[(Roster.COATS.find(first[13])+1)%Roster.COATS.size()]
		stops.append({"home":home,"kind":(kind+i)%Wayfarers.FIRES.size(),
			"profiles":[first,second],"steps":distances[home]})
		marks[home] = true
	return stops
