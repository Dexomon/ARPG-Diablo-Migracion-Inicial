extends RefCounted
## Preview Formation on copies. Never apply a partial or unsafe formation.
static func preview(view, key: String, rows: Array, saved: Dictionary, dead: Array,
		occupied: Array[Vector3], arrange: Callable) -> Dictionary:
	if rows.is_empty() or not arrange.is_valid(): return {}
	var m: Dictionary=view.projection_snapshot().layout
	var gates := {}
	for row in m.gates+[m.entrance]:
		gates[Vector2i(row.x,row.y)]=true
	var trial := rows.duplicate(true)
	var seen := {}
	var neighbours := occupied.duplicate()
	for row in trial:
		var id: String=row.spawn.id
		if id in dead or seen.has(id) or not id.begins_with(key+"/"): return {}
		seen[id]=true
		if saved.has(id):
			if row.pos!=saved[id].position: return {}
			neighbours.append(row.pos)
		elif view.cell_at(row.pos)!=Vector2i(row.spawn.x,row.spawn.y): return {}
	var plan: Dictionary=arrange.call(key,trial,m.seed,view.tile_size,saved.duplicate(true),neighbours)
	if plan.is_empty(): return {"ok":false,"cause":"defer"}
	var positions := {}
	for i in trial.size():
		var row: Dictionary=trial[i]
		var id: String=row.spawn.id
		if id!=rows[i].spawn.id or not plan.lanes.has(id): return {}
		var pos: Vector3=row.pos
		if not pos.is_finite() or (saved.has(id) and pos!=saved[id].position): return {}
		if not saved.has(id):
			for point in neighbours:
				if Vector2(pos.x-point.x,pos.z-point.z).length_squared()<1.91:
					return {"ok":false,"cause":"occupied","id":id}
			neighbours.append(pos)
		var patrol: Vector3=plan.lanes[id].patrol
		for step in range(13):
			var cell: Vector2i=view.cell_at(pos+patrol*(step/12.0))
			if not view.walkable(cell) or gates.has(cell):
				return {"ok":false,"cause":"terrain_or_gate","id":id}
		positions[id]=pos
	return {"ok":true,"positions":positions,"plan":plan}
