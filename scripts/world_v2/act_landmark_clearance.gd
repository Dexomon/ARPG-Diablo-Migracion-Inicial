extends RefCounted
## Internal exclusion mask for Landscape._landmarks. Operates on cells, not meshes.
const Fixture = preload("res://scripts/world_v2/integration_fixtures/world_fixture.gd")
const FACES := [Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]

static func _mark(mask: Dictionary, point: Vector2i, r: int, id: String) -> void:
	for y in range(-r,r+1):
		for x in range(-r,r+1):
			var p := point+Vector2i(x,y)
			if not mask.has(p): mask[p]=id

static func _cell(p: Vector2i) -> Dictionary:
	return {"x":p.x,"y":p.y}

static func plan(m: Dictionary, roads: Dictionary, shelves: Dictionary, reserved: Dictionary={}) -> Dictionary:
	if m.get("version")!="edran-world-v2-layout-1" or not m.has("entrance"): return {}
	var mask := reserved.duplicate()
	_mark(mask,Fixture._pos(m.entrance),3,"entrance/"+m.zoneId)
	for gate in m.gates: _mark(mask,Fixture._pos(gate),3,gate.gateId)
	_mark(mask,Fixture._pos(m.waypoint),2,m.waypoint.id)
	for site in m.sites: _mark(mask,Fixture._pos(site),1,site.siteId)
	if not m.guardian.is_empty(): _mark(mask,Fixture._pos(m.guardian),3,m.guardian.creatureId)
	for route in m.routes:
		for row in route.points: _mark(mask,Fixture._pos(row),1,route.id)
	for p in roads: _mark(mask,p,1,"road/"+m.zoneId)
	var accepted := {}
	var exclusions := {}
	var conflicts := []
	for p in shelves:
		var face: Variant=shelves[p]
		if not p is Vector2i or not face is Vector2i: return {}
		var reason := ""
		if p.x<1 or p.y<1 or p.x>=m.width-1 or p.y>=m.height-1 or m.tiles[p.y][p.x]!=1:
			reason="wall_required"
		elif face not in FACES or not Fixture._floor(m,p+face):
			reason="closed_front"
		elif mask.has(p):
			reason=str(mask[p])
		else:
			for other in accepted:
				if p.distance_squared_to(other)<49:
					reason="spacing/%d/%d"%[other.x,other.y]
					break
		if reason.is_empty():
			accepted[p]=face
		else:
			exclusions[p]=true
			conflicts.append({"id":"shelf/%s/%d/%d"%[m.zoneId,p.x,p.y],"cell":_cell(p),"owner":reason})
	return {"zoneId":m.zoneId,"seed":m.seed,"keep":accepted,"exclude":exclusions,"conflicts":conflicts}
