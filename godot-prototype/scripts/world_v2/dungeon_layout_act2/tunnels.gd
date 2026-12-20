extends RefCounted
## Pure preview geometry. Each '#' in row zero specifies one legal entrance.
## No interpolation between cells, scene access or mutation of 090B.
const Base = preload("res://scripts/world_v2/dungeon_layout_variants/layout_variants.gd")
const V1 = preload("res://scripts/dungeons/dungeon_generator.gd")
const Axes := [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]

static func at(p: Dictionary) -> Vector2i:
	return Vector2i(p.x,p.y)

static func inside(room: Dictionary, p: Vector2i) -> bool:
	return Rect2i(room.x,room.y,room.width,room.height).has_point(p)

static func _fit(m: Dictionary, room: Dictionary, rows: Array, anchor: Vector2i, axis: Vector2i, side: Vector2i) -> Dictionary:
	var contacts: Dictionary = {}
	var cells: Array[Dictionary] = []
	var mouths: Array[Dictionary] = []
	for depth in rows.size():
		var line: String = rows[depth]
		for i in line.length():
			if line[i]!="#":
				continue
			var p := anchor+axis*(depth+1)+side*(i-(line.length()>>1))
			if p.x<=0 or p.y<=0 or p.x>=m.width-1 or p.y>=m.height-1 or m.tiles[p.y][p.x]!=1:
				return {}
			if depth==0:
				if not inside(room,p-axis):
					return {}
				mouths.append(V1._point(p-axis))
			for step in Axes:
				var q: Vector2i = p+step
				if m.tiles[q.y][q.x]==0:
					if depth!=0 or step!=-axis:
						return {}
					contacts[q] = true
			cells.append(V1._point(p))
	if mouths.is_empty() or contacts.size()!=mouths.size():
		return {}
	return {"roomId":room.id,"mouths":mouths,"cells":cells}

static func _carve(m: Dictionary, room: Dictionary, rows: Array, seed: int) -> Dictionary:
	var start := Base._rank(seed,room.id)
	for j in 4:
		var axis: Vector2i = Axes[(start+j)%4]
		var side := Vector2i(-axis.y,axis.x)
		var center := V1._center(room)
		if axis.x!=0:
			center.x = room.x if axis.x<0 else room.x+room.width-1
		else:
			center.y = room.y if axis.y<0 else room.y+room.height-1
		for shift in [0,-1,1]:
			for signum in [1,-1]:
				var branch := _fit(m,room,rows,center+side*int(shift),axis,side*int(signum))
				if branch.is_empty():
					continue
				for p in branch.cells:
					m.tiles[p.y][p.x] = 0
				return branch
	return {}

static func carve(plan: Dictionary, id: String, seed: int, level: int, difficulty: int) -> Dictionary:
	var spec := Base.get_spec(id)
	if spec.is_empty() or spec.act!=plan.act:
		return {}
	var base := Base.generate(id,seed,level,difficulty)
	if base.is_empty():
		return {}
	var m: Dictionary = base.layout.duplicate(true)
	var branches: Array[Dictionary] = []
	var count: int = base.floorCount
	var motifs: Array = plan.motifs[spec.activityId]
	# Leave both terminal rooms clear. Rotate the preferred shape by room.
	for i in range(1,m.rooms.size()-1):
		for j in motifs.size():
			var motif: Dictionary = motifs[(i-1+j)%motifs.size()]
			var branch := _carve(m,m.rooms[i],motif.rows,seed)
			if not branch.is_empty():
				branch["name"] = motif.name
				branches.append(branch)
				count += branch.cells.size()
				break
	if branches.is_empty():
		return {}
	m.version = plan.version
	return {"version":plan.version,"variantId":id,"base":base,"layout":m,
		"branches":branches,"floorCount":count,"runtimeEnabled":false}

static func finish(result: Dictionary) -> Dictionary:
	if result.is_empty():
		return {}
	var m: Dictionary = result.layout
	var start := at(m.entrance)
	var goal := at(m.exit)
	var reachable := Base.Validator._reachable(m.tiles,Vector2i(m.width,m.height),start)
	if reachable.size()!=result.floorCount or not reachable.has(goal):
		return {}
	var boss: Dictionary = m.spawns.back()
	var chamber: Dictionary = m.rooms.back()
	if not boss.boss or not inside(chamber,at(boss)) or not inside(chamber,goal) or at(boss)==goal:
		return {}
	var approach := Base.Variants._path(m,start,at(boss))
	var depart := Base.Variants._path(m,at(boss),goal)
	if approach.is_empty() or depart.is_empty():
		return {}
	var route: Array = approach+depart.slice(1)
	var back := route.duplicate(true)
	back.reverse()
	result["guardian"] = {"roomId":chamber.id,"spawnId":boss.id,"cell":V1._point(at(boss))}
	result["visitPath"] = route
	result["returnPath"] = back
	result["returnZone"] = result.base.returnZone
	return result

static func validate(candidate: Dictionary, plan: Dictionary, make: Callable) -> bool:
	if candidate.get("version")!=plan.version or typeof(candidate.get("variantId"))!=TYPE_STRING:
		return false
	if typeof(candidate.get("layout"))!=TYPE_DICTIONARY:
		return false
	var m: Dictionary = candidate.layout
	for key in ["seed","level","difficultyIndex"]:
		if typeof(m.get(key))!=TYPE_INT:
			return false
	var expected: Dictionary = make.call(candidate.variantId,m.seed,m.level,m.difficultyIndex)
	return not expected.is_empty() and expected==candidate

static func preview(candidate: Dictionary, id: String, seed: int, level: int, difficulty: int, plan: Dictionary, make: Callable) -> Dictionary:
	var spec := Base.get_spec(id)
	if spec.is_empty() or spec.act!=plan.act or level<spec.minLevel:
		return {}
	var expected: Dictionary = make.call(id,seed,level,difficulty)
	if not expected.is_empty() and candidate==expected:
		return expected.layout
	return V1.generate(spec.activityId,seed,level,difficulty)
