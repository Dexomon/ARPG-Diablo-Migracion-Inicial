extends RefCounted
const Data = preload("secret_data.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")
const Sites = preload("res://scripts/open_world_content/catalog.gd")
const Rules = preload("res://scripts/activities/activity_rules.gd")
const DIRS := [Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT]

static func _cell(m: Dictionary, value: Variant) -> Vector2i:
	if typeof(value) != TYPE_DICTIONARY or not Rules.integer(value.get("x"),1,m.width-2) or not Rules.integer(value.get("y"),1,m.height-2):
		return Vector2i(-1,-1)
	return Vector2i(value.x,value.y)

static func _floor(m: Dictionary, p: Vector2i) -> bool:
	return p.x>0 and p.y>0 and p.x<m.width-1 and p.y<m.height-1 and m.tiles[p.y][p.x]==0

static func _valid_grid(m: Dictionary) -> bool:
	if m.get("version")!="edran-world-v2-layout-1" or not Rules.integer(m.get("width"),3,512) or not Rules.integer(m.get("height"),3,512):
		return false
	if not Rules.integer(m.get("seed"),0,Rules.MAX_SEED) or typeof(m.get("zoneId"))!=TYPE_STRING:
		return false
	if typeof(m.get("tiles"))!=TYPE_ARRAY or m.tiles.size()!=m.height:
		return false
	for row in m.tiles:
		if typeof(row)!=TYPE_ARRAY or row.size()!=m.width:
			return false
		for tile in row:
			if not Rules.integer(tile,0,1):
				return false
	for key in ["sites","gates"]:
		if typeof(m.get(key))!=TYPE_ARRAY or m[key].size()>32:
			return false
	return typeof(m.get("guardian"))==TYPE_DICTIONARY and typeof(m.get("waypoint"))==TYPE_DICTIONARY

static func validate_catalog() -> bool:
	var seen := {}
	for row in Data.DATA:
		if seen.has(row.zoneId) or World.get_region(row.zoneId).is_empty() or Sites.get_site(row.siteId).get("kind","")!="secret":
			return false
		seen[row.zoneId]=true
	return seen.size()==35

static func _path(m: Dictionary, start: Vector2i, goal: Vector2i, blocked: Dictionary) -> Array[Dictionary]:
	var out: Array[Dictionary]=[]
	if not _floor(m,start) or not _floor(m,goal) or blocked.has(start) or blocked.has(goal):
		return out
	var queue: Array[Vector2i]=[start]
	var prev: Dictionary={start:start}
	var i:=0
	while i<queue.size():
		var p:=queue[i]
		i+=1
		if p==goal:
			while true:
				out.push_front({"x":p.x,"y":p.y})
				if p==start:
					return out
				p=prev[p]
		for dir in DIRS:
			var q: Vector2i=p+dir
			if _floor(m,q) and not blocked.has(q) and not prev.has(q):
				prev[q]=p
				queue.append(q)
	return out

## Only confirmed access AND discovery may disclose a secret.
## reserved_cells are additional occupied cells from A/D, not a physics query.
static func project(m: Dictionary, accessible_zones: Array, discovered_site_ids: Array, reserved_cells: Array) -> Dictionary:
	if not _valid_grid(m) or accessible_zones.size()>35 or discovered_site_ids.size()>35 or reserved_cells.size()>m.width*m.height:
		return {}
	if m.zoneId not in accessible_zones:
		return {}
	var row: Dictionary={}
	for candidate in Data.DATA:
		if candidate.zoneId==m.zoneId and candidate.siteId in discovered_site_ids:
			row=candidate
			break
	if row.is_empty():
		return {}
	var target:=Vector2i(-1,-1)
	var found:=0
	var blocked: Dictionary={}
	for value in reserved_cells:
		var p:=_cell(m,value)
		if not _floor(m,p):
			return {}
		blocked[p]=true
	for site in m.sites:
		var p:=_cell(m,site)
		if not _floor(m,p) or typeof(site.get("siteId"))!=TYPE_STRING:
			return {}
		if site.siteId==row.siteId:
			found+=1
			target=p
		else:
			blocked[p]=true
	if found!=1:
		return {}
	for anchor in m.gates+[m.waypoint]+([m.guardian] if not m.guardian.is_empty() else []):
		var p:=_cell(m,anchor)
		if not _floor(m,p):
			return {}
		blocked[p]=true
		if maxi(absi(target.x-p.x),absi(target.y-p.y))<=1:
			return {}
	var start:=_cell(m,m.get("entrance"))
	var path:=_path(m,start,target,blocked)
	if path.is_empty() or path.size()<3:
		return {}
	var back:=path.duplicate(true)
	back.reverse()
	return {"version":"edran-secret-candidate-1","id":row.id,"zoneId":row.zoneId,"siteId":row.siteId,
		"clue":row.clue,"route":path,"returnRoute":back,"optional":true,"requiresAuthority":true,"runtimeEnabled":false}
