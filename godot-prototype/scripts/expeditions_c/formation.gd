extends RefCounted
## Keep canonical IDs, delayed entrances and wings. Only fresh actors move.
const Rhythm = preload("res://scripts/expeditions_c/encounter_rhythm.gd")
const Scatter = preload("res://scripts/expeditions_c/pack_scatter.gd")

static func _index(row: Dictionary) -> int:
	return row.spawn.id.get_slice("/",3).to_int()

static func _floor(ordered: Array, origin: Vector3, tile: float) -> Dictionary:
	# The layout already checked this group's cells against sites and walls.
	# A diagonal contact alone must never allow spreading through a corner.
	var cells := {}
	for row in ordered:
		var delta: Vector3 = row.pos-origin
		cells[Scatter.cell(Vector2(delta.x,delta.z),tile)]=true
	var connected := {Vector2i.ZERO:true}
	var pending: Array[Vector2i] = [Vector2i.ZERO]
	while not pending.is_empty():
		var cell: Vector2i = pending.pop_back()
		for step in [Vector2i.LEFT,Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN]:
			var other: Vector2i = cell+step
			if cells.has(other) and not connected.has(other):
				connected[other]=true
				pending.append(other)
	return connected

static func arrange(key: String, rows: Array, seed: int, tile: float, restored: Dictionary, neighbours: Array[Vector3] = []) -> Dictionary:
	if not key.begins_with("pack-v2/") or rows.is_empty():
		return {}
	var kind := Rhythm.select_pattern(key,seed,rows)
	var pattern: Dictionary = Rhythm.PATTERNS[kind]
	var ordered := rows.duplicate()
	ordered.sort_custom(func(a,b): return _index(a)<_index(b))
	var origin: Vector3 = ordered[0].pos
	var stream := Scatter.new(seed,key)
	var blocked: Array[Vector2] = []
	for point in neighbours:
		var delta := Vector2(point.x-origin.x,point.z-origin.z)
		if delta.length_squared()<=144: blocked.append(delta)
	var fresh := true
	for row in ordered:
		if restored.has(row.spawn.id):
			fresh=false
			break
	var offsets: Array[Vector2] = []
	if fresh:
		offsets=stream.scatter(ordered.size(),tile,_floor(ordered,origin,tile),blocked)
		if offsets.size()!=ordered.size(): return {}
	var lanes := {}
	var sites := {}
	for i in ordered.size():
		var row: Dictionary = ordered[i]
		var id: String = row.spawn.id
		var index := _index(row)
		var lane := Rhythm.lane(kind,row,index)
		lane.patrol=Vector3.ZERO
		lanes[id]=lane
		if restored.has(id): continue
		# Mixed checkpoints retain each unsaved member's original tile.
		var original: Vector3 = row.pos
		var site := original
		if offsets.size()==ordered.size():
			site=origin+Vector3(offsets[i].x,0,offsets[i].y)
		else:
			var found := false
			for attempt in 24:
				var offset := stream.disk(tile*.5-1.15)
				site=original+Vector3(offset.x,0,offset.y)
				var clear := true
				for neighbour in neighbours:
					if Vector2(site.x-neighbour.x,site.z-neighbour.z).length_squared()<1.91:
						clear=false
						break
				if clear:
					found=true
					break
			if not found: return {}
		sites[id]=site
		if index%3==1 and row.spawn.archetype not in ["resistente","élite"]:
			var anchor := original
			if not offsets.is_empty():
				var cell := Scatter.cell(offsets[i],tile)
				anchor=origin+Vector3(cell.x*tile,0,cell.y*tile)
			var step := stream.disk(tile*.5-1.15)
			var goal := anchor+Vector3(step.x,0,step.y)
			if goal.distance_to(origin)<=Scatter.RADIUS:
				lane.patrol=(goal-site).limit_length(2.2)
	# Commit only after the complete group fits. A deferred pack keeps its
	# original positions and pending spatial index.
	for row in ordered:
		if sites.has(row.spawn.id): row.pos=sites[row.spawn.id]
	return {"title":pattern.name,"hint":pattern.hint,"lanes":lanes}
