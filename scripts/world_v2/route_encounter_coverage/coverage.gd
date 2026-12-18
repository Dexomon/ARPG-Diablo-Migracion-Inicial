extends RefCounted
## Walkable proximity on a confirmed layout, independent of actor/render state.
const Fixture = preload("res://scripts/world_v2/integration_fixtures/world_fixture.gd")
const Paths = preload("res://scripts/world_v2/secret_candidates/secret_routes.gd")
const REACH := 4 # route_pacing convention, in cardinal steps
const WINDOW := 8
const MIN_PACK := 6

static func _zones(m: Dictionary, extra: Array) -> Dictionary:
	var safe := {}
	for row in [m.entrance]+m.gates+([] if m.guardian.is_empty() else [m.guardian]):
		Fixture._reserve(safe,Fixture._pos(row),3,true)
	Fixture._reserve(safe,Fixture._pos(m.waypoint),2,true)
	for row in m.sites:
		Fixture._reserve(safe,Fixture._pos(row),1,true)
	var taken := safe.duplicate()
	for route in m.routes:
		for row in route.points:
			Fixture._reserve(taken,Fixture._pos(row),1,true)
	for pack in m.packs:
		for member in pack.members:
			taken[Fixture._pos(member)]=true
	for p in extra:
		if not p is Vector2i or not Fixture._floor(m,p):
			return {}
		taken[p]=true
	return {"safe":safe,"taken":taken}

# Multi-source BFS. Layout order breaks equal distances deterministically.
static func _nearest(m: Dictionary) -> Dictionary:
	var queue: Array[Vector2i]=[]
	var near := {}
	for pack in m.packs:
		for member in pack.members:
			var cell := Fixture._pos(member)
			near[cell]={"pack":pack.id,"steps":0}
			queue.append(cell)
	var cursor := 0
	while cursor<queue.size():
		var p := queue[cursor]
		cursor+=1
		var parent: Dictionary=near[p]
		if parent.steps==REACH: continue
		for d in Paths.DIRS:
			var q: Vector2i=p+d
			if not near.has(q) and Fixture._floor(m,q):
				near[q]={"pack":parent.pack,"steps":parent.steps+1}
				queue.append(q)
	return near

# Six contiguous cells in one 5x5 footprint, all reachable from the gap.
static func _candidate(m: Dictionary, mid: Vector2i, taken: Dictionary) -> Array:
	var distance := {mid:0}
	var queue := [mid]
	var cursor := 0
	while cursor<queue.size():
		var p: Vector2i=queue[cursor]
		cursor+=1
		if not taken.has(p):
			var cells := [p]
			var k := 0
			while k<cells.size():
				for d in Paths.DIRS:
					var q: Vector2i=cells[k]+d
					if q in cells or taken.has(q) or not Fixture._floor(m,q): continue
					if absi(q.x-p.x)>2 or absi(q.y-p.y)>2: continue
					cells.append(q)
					if cells.size()==MIN_PACK:
						var proposal := []
						for cell in cells:
							taken[cell]=true
							proposal.append({"x":cell.x,"y":cell.y})
						return proposal
				k+=1
		if distance[p]>=REACH: continue
		for d in Paths.DIRS:
			var q: Vector2i=p+d
			if not distance.has(q) and Fixture._floor(m,q):
				distance[q]=distance[p]+1
				queue.append(q)
	return []

static func _trace(m: Dictionary, path: Array, near: Dictionary, zones: Dictionary, budget: Dictionary) -> Dictionary:
	var covered := 0
	var safe := 0
	var run := 0
	var gaps := []
	var contacts := []
	var last := ""
	var previous := -1
	for i in range(path.size()+1):
		var p := Fixture._pos(path[i]) if i<path.size() else Vector2i(-1,-1)
		if i<path.size() and not zones.safe.has(p) and not near.has(p):
			run+=1
			last=""
			continue
		if run>=WINDOW:
			var mid: Dictionary=path[i-ceili(run*.5)]
			var plan := []
			if budget.left>=MIN_PACK:
				plan=_candidate(m,Fixture._pos(mid),zones.taken)
				budget.left-=plan.size()
			gaps.append({"first":path[i-run],"last":path[i-1],"length":run,"center":mid,"candidate":plan})
		run=0
		if i==path.size(): break
		if zones.safe.has(p):
			safe+=1
			last=""
			continue
		covered+=1
		if last!=near[p].pack:
			last=near[p].pack
			contacts.append({"packId":last,"cell":path[i],"offset":i,"approach":near[p].steps,
				"metersFromPrevious":(i-previous)*m.tileSize if previous>=0 else null})
			previous=i
	return {"steps":path.size()-1,"safe":safe,"covered":covered,"contacts":contacts,"gaps":gaps}

static func analyze(m: Dictionary, reserved_cells: Array=[]) -> Dictionary:
	if m.is_empty() or not Fixture.audit(m).get("valid",false): return {}
	var zones := _zones(m,reserved_cells)
	if zones.is_empty(): return {}
	var near := _nearest(m)
	var routes := []
	var budget := {"left":4095-int(m.metrics.memberCount)}
	var start := Fixture._pos(m.entrance)
	for gate in m.gates:
		var end := Fixture._pos(gate)
		var path := Paths._path(m,start,end,{})
		if path.is_empty(): return {}
		var route := {"gateId":gate.gateId,"main":_trace(m,path,near,zones,budget),"alternative":{}}
		if path.size()>2:
			var cut := Fixture._pos(path[path.size()>>1])
			var other := Paths._path(m,start,end,{cut:true})
			if not other.is_empty():
				route.alternative=_trace(m,other,near,zones,budget)
		routes.append(route)
	return {"zoneId":m.zoneId,"seed":m.seed,"difficulty":m.difficultyIndex,"logical":m.metrics.memberCount,
		"routes":routes,"runtimeEnabled":false,"visibleCount":null}
