extends RefCounted
## Geometry QA only. One grid unit is a metre in town, a V2 tile in hubs.
const Paths = preload("res://scripts/world_v2/secret_candidates/secret_routes.gd")
const OFFSET := Vector2i(38,38)

static func _xy(point: Vector3) -> Vector2i:
	return OFFSET+Vector2i(roundi(point.x),roundi(point.z))

static func _grid(extent: int, solids: Array) -> Dictionary:
	var length := extent*2+1
	var tiles := []
	for y in length:
		var line := []
		line.resize(length)
		line.fill(0)
		tiles.append(line)
	for box in solids:
		var size := Vector2(box[2],box[3])
		var rect := Rect2(Vector2(box[0],box[1])-size*.5,size).grow(.42)
		for y in range(maxi(-extent,ceili(rect.position.y)),mini(extent,floori(rect.end.y))+1):
			for x in range(maxi(-extent,ceili(rect.position.x)),mini(extent,floori(rect.end.x))+1):
				tiles[y+extent][x+extent]=1
	return {"width":length,"height":length,"tiles":tiles}

static func _routes(grid: Dictionary, start: Vector2i, targets: Dictionary, blocked: Dictionary, walks: Array) -> Dictionary:
	var result := {"paths":{},"unreachable":[],"wait":[],"obstructions":[]}
	var occupied := blocked.duplicate()
	for id in targets:
		var cell: Vector2i=targets[id]
		var path := Paths._path(grid,start,cell,blocked)
		if path.is_empty() or occupied.has(cell):
			result.unreachable.append(id)
			continue
		occupied[cell]=true
		var back := path.duplicate(true)
		back.reverse()
		result.paths[id]={"out":path,"back":back}
	for i in walks.size():
		var wait := {}
		for p in walks[i]:
			if not Paths._floor(grid,p) or blocked.has(p):
				result.obstructions.append({"route":i,"x":p.x,"y":p.y})
				wait={}
				break
			if not wait.is_empty(): continue
			var clear := true
			for q in occupied:
				if p.distance_squared_to(q)<4:
					clear=false
					break
			if clear and not Paths._path(grid,start,p,blocked).is_empty():
				wait={"route":i,"x":p.x,"y":p.y}
		if not wait.is_empty():
			occupied[Vector2i(wait.x,wait.y)]=true
			result.wait.append(wait)
	return result

static func _samples(points: PackedVector3Array, to_cell: Callable) -> Array:
	var cells := []
	for i in points.size():
		var a := points[i-1]
		var b := points[i]
		var n := maxi(1,ceili(a.distance_to(b)*4))
		for j in n:
			var p: Vector2i=to_cell.call(a.lerp(b,float(j)/n))
			if cells.is_empty() or cells.back()!=p: cells.append(p)
	return cells

static func refuge(extent: int, solids: Array, locations: Dictionary, spawn: Vector3, circuits: Array) -> Dictionary:
	if extent!=OFFSET.x or solids.is_empty() or not spawn.is_finite(): return {}
	var targets := {}
	for id in locations:
		if id!="training": targets[id]=_xy(locations[id])
	var walks := []
	for points in circuits: walks.append(_samples(points,_xy))
	return _routes(_grid(extent,solids),_xy(spawn),targets,{},walks)

static func hub(view, directory, circuits: Array, extra: Array=[]) -> Dictionary:
	var projection: Dictionary=view.projection_snapshot()
	if not projection.get("safeHub",false) or directory.posts.is_empty(): return {}
	var grid: Dictionary=projection.layout
	var blocked: Dictionary=directory.reserved.duplicate()
	for p in extra:
		if not p is Vector2i or not Paths._floor(grid,p): return {}
		blocked[p]=true
	var targets := {}
	for id in directory.destinations: targets[id]=directory.destinations[id].cell
	var seen := {}
	for id in directory.posts:
		var rect: Rect2i=directory.posts[id].footprint
		for other in seen.values():
			if rect.grow(1).intersects(other): return {}
		seen[id]=rect
	var walks := []
	for group in circuits: walks.append(_samples(group[1],view.cell_at))
	return _routes(grid,Vector2i(grid.entrance.x,grid.entrance.y),targets,blocked,walks)
