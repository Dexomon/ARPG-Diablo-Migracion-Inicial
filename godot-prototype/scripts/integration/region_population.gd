extends RefCounted
## Projection layer only: canonical B spawns remain unchanged.
const Catalog = preload("res://scripts/region_core/region_catalog.gd")
const Validator = preload("res://scripts/region_core/region_validator.gd")
const Sites = preload("res://scripts/open_world_content/catalog.gd")
const SitePlanner = preload("res://scripts/open_world_content/planner.gd")
const Waypoints = preload("res://scripts/waypoint_core/projection.gd")
const FIELD_TARGET := 1450
const FIELD_CAP := 1834
const OTHER_TARGET := 420
const OTHER_CAP := 612
const PACK_SPACING := 2
const Scatter = preload("res://scripts/expeditions_c/pack_scatter.gd")

static func tile_size(zone_id: String) -> float:
	return 9.0 if Catalog.get_region(zone_id).get("kind","") == "field" else 6.0

static func compose(layout: Dictionary) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	if not Validator.validate(layout): return result
	var spacing := tile_size(layout.zoneId)*.27
	var wings := 2 if tile_size(layout.zoneId) == 9.0 else 1
	for spawn in layout.spawns:
		var member: Dictionary = spawn.duplicate(true)
		member.merge({"baseId":spawn.id,"offsetX":0.0,"offsetZ":0.0})
		result.append(member)
		if spawn.archetype == "jefe": continue
		var scatter := Scatter.new(layout.seed,spawn.id)
		var bearing := scatter.unit()*TAU
		for i in range(wings):
			var companion := member.duplicate(true)
			companion.id = "%s/wing/%d" % [spawn.id,i+1]
			var offset := Vector2.from_angle(bearing)*spacing*(.77+scatter.unit()*.44)
			bearing+=1.54+scatter.unit()*2.98
			companion.offsetX = offset.x
			companion.offsetZ = offset.y
			result.append(companion)
	_add_roaming_packs(layout,result)
	return result

## Additional packs use only the projection layer. Canonical IDs and boss
## placements stay untouched; every extra member refers to an existing species.
static func _cell(row: Dictionary) -> Vector2i:
	return Vector2i(row.x,row.y)

static func _distance(a: Vector2i,b: Vector2i) -> int:
	return absi(a.x-b.x)+absi(a.y-b.y)

static func _reserve(blocked: Dictionary,point: Vector2i,radius: int) -> void:
	for dy in range(-radius,radius+1):
		for dx in range(-radius,radius+1):
			if absi(dx)+absi(dy)<=radius: blocked[point+Vector2i(dx,dy)]=true

static func _add_roaming_packs(layout: Dictionary,result: Array[Dictionary]) -> void:
	var field := tile_size(layout.zoneId)==9.0
	var target := mini(FIELD_CAP,FIELD_TARGET+128*int(layout.difficultyIndex)) if field else mini(OTHER_CAP,OTHER_TARGET+64*int(layout.difficultyIndex))
	var bases: Array[Dictionary] = []
	var centers: Array[Vector2i] = []
	var blocked := {}
	for spawn in layout.spawns:
		centers.append(_cell(spawn))
		if spawn.archetype not in ["jefe","élite"]: bases.append(spawn)
	if bases.is_empty(): return
	for row in layout.gates+[layout.entrance]:
		_reserve(blocked,_cell(row),1)
	for row in layout.props:
		_reserve(blocked,_cell(row),0)
	var sites := SitePlanner.plan(layout,Sites.list_for_zone(layout.zoneId))
	for row in sites:
		_reserve(blocked,_cell(row),2)
	if field:
		var stone := Waypoints.project_region(layout,sites)
		if not stone.is_empty(): _reserve(blocked,_cell(stone.cell),2)
	var candidates: Array[Vector2i] = []
	var distances: Array[int] = []
	for y in range(1,layout.height-1):
		for x in range(1,layout.width-1):
			var p := Vector2i(x,y)
			if layout.tiles[y][x]!=0 or blocked.has(p): continue
			var nearest := 128
			for center in centers:
				nearest = mini(nearest,_distance(center,p))
			if nearest>=1:
				candidates.append(p)
				distances.append(nearest)
	var rng := RandomNumberGenerator.new()
	rng.seed = layout.seed ^ 0x4ED0A
	var pack_index := 0
	var minimum_spacing := PACK_SPACING
	var event_index:=0
	var event_limit:=10 if field else 4
	var event_offset:=posmod(int(layout.seed),4)
	var packs: Array[Dictionary] = []
	# Greedy farthest-first placement fills empty sectors instead of stacking
	# more actors at the original encounter clusters. Bounded by target.
	while (result.size()<target or event_index<event_limit) and not candidates.is_empty():
		var best := -1
		var best_distance := minimum_spacing-1
		for i in range(candidates.size()):
			if distances[i]>best_distance:
				best=i
				best_distance=distances[i]
		if best<0:
			if minimum_spacing>1:
				minimum_spacing=1
				continue
			break
		var point := candidates[best]
		candidates.remove_at(best)
		distances.remove_at(best)
		for i in range(candidates.size()):
			distances[i]=mini(distances[i],_distance(point,candidates[i]))
		var base: Dictionary = bases[rng.randi_range(0,bases.size()-1)]
		var desired:=rng.randi_range(10,20) if field else rng.randi_range(6,12)
		if field and pack_index%4==0:desired=rng.randi_range(22,30)
		var is_event:=result.size()>=target
		var event_kind:=""
		if is_event:
			event_kind=["ambush","cursed_altar","guarded_chest","wandering_boss"][(event_index+event_offset)%4]
			desired=1 if event_kind=="wandering_boss" else (5 if event_kind=="guarded_chest" else (rng.randi_range(8,14) if event_kind=="ambush" else rng.randi_range(5,8)))
		var count:=desired if is_event else mini(desired,target-result.size())
		packs.append({"point":point,"start":result.size(),"count":count,"event":is_event})
		for i in range(count):
			var member: Dictionary = base.duplicate(true)
			member["id"] = "%s/roam/%03d/%d" % [base.id,pack_index,i]
			member["baseId"] = base.id
			# Most roaming actors are regular enemies, not wall-to-wall elites.
			# Other allowed regular archetypes retain their canonical profiles.
			if i % 3 != 0: member["archetype"] = "normal"
			if is_event:
				member["eventKind"]=event_kind
				member["eventId"]="event/%s/%02d"%[layout.zoneId,event_index]
				member["archetype"]="normal"
				if event_kind in ["cursed_altar","wandering_boss"] and i==0:
					var permitted:Array=Catalog.get_region(layout.zoneId).enemyArchetypes
					member["archetype"]="élite" if "élite" in permitted else base.archetype
			member["x"] = point.x
			member["y"] = point.y
			member["offsetX"] = 0.0
			member["offsetZ"] = 0.0
			result.append(member)
		pack_index+=1
		if is_event:event_index+=1
	# All original centres have already been chosen. Lend only unused, legal
	# neighbours to a single pack. Event ambushes stay in their trigger tile.
	var unused := {}
	for candidate in candidates: unused[candidate]=true
	var tile := tile_size(layout.zoneId)
	for pack in packs:
		var point: Vector2i = pack.point
		var floor_cells := {Vector2i.ZERO:true}
		if not pack.event:
			for direction in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
				if unused.erase(point+direction): floor_cells[direction]=true
		var first: Dictionary = result[pack.start]
		var scatter := Scatter.new(layout.seed,first.id)
		var offsets := scatter.scatter(pack.count,tile,floor_cells)
		if pack.count<2: continue
		if offsets.size()!=pack.count:
			push_error("Insufficient pack floor: "+first.id)
			continue
		for i in range(pack.count):
			var member: Dictionary = result[pack.start+i]
			var offset := offsets[i]
			var delta := Scatter.cell(offset,tile)
			var within := offset-Vector2(delta)*tile
			member.x = point.x+delta.x
			member.y = point.y+delta.y
			member.offsetX = within.x
			member.offsetZ = within.y
