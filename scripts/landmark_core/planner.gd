extends RefCounted
const Catalog:=preload("catalog.gd")
const Validator:=preload("res://scripts/region_core/region_validator.gd")
const Sites:=preload("res://scripts/open_world_content/catalog.gd")
const SitePlanner:=preload("res://scripts/open_world_content/planner.gd")
const DIRS:=[Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]

# sites is the complete/subset actual 028B placement list, not definitions.
static func plan(layout:Dictionary,sites:Array,landmarks:Array)->Dictionary:
	if sites.size()>16 or landmarks.size()>4 or not Validator.validate(layout): return {}
	var selected:Dictionary={}
	for row in landmarks:
		if typeof(row)!=TYPE_DICTIONARY or not Catalog.validate(row) or row.zoneId!=layout.zoneId or selected.has(row.id): return {}
		selected[row.id]=true
	var occupied:Dictionary={}
	var points:Array=[layout.entrance]+layout.gates+layout.spawns+layout.props
	for row in points: occupied[Vector2i(row.x,row.y)]=true
	var ids:Dictionary={}
	for site in sites:
		if typeof(site)!=TYPE_DICTIONARY or site.size()!=4 or typeof(site.get("siteId"))!=TYPE_STRING or site.siteId.length()>64 or typeof(site.get("x"))!=TYPE_INT or typeof(site.get("y"))!=TYPE_INT or typeof(site.get("sector"))!=TYPE_INT: return {}
		var spec:=Sites.get_site(site.siteId)
		if spec.is_empty() or spec.zoneId!=layout.zoneId or ids.has(site.siteId) or site.x<1 or site.x>=layout.width-1 or site.y<1 or site.y>=layout.height-1 or layout.tiles[site.y][site.x]!=0 or site.sector!=SitePlanner.sector(site.x,site.y,layout.width,layout.height): return {}
		var p:=Vector2i(site.x,site.y)
		for other in occupied:
			if _distance(p,other)<3: return {}
		occupied[p]=true;ids[site.siteId]=true
	# Reserve deterministic shortest paths to every gate and actual site.
	var start:=Vector2i(layout.entrance.x,layout.entrance.y)
	var tree:=_flood(layout,start,{})
	var reserved:Dictionary={}
	for row in layout.gates+sites:
		var p:=Vector2i(row.x,row.y)
		while not reserved.has(p):
			reserved[p]=true
			if p==start: break
			p=tree[p]
	# Buffer all activity points by two cells; reserve paths exactly.
	var forbidden:=reserved.duplicate()
	for p in occupied: _buffer(forbidden,p)
	var blocked:Dictionary={}
	var out:Array[Dictionary]=[]
	var omitted:Array[String]=[]
	var rng:=RandomNumberGenerator.new()
	rng.seed=layout.seed ^ 0x53d75e
	for row in Catalog.list_for_zone(layout.zoneId):
		if not selected.has(row.id): continue
		var side:int=row.footprintCells
		var candidates:Array[Vector2i]=[]
		for y in range(1,layout.height-side):
			for x in range(1,layout.width-side):
				var p:=Vector2i(x,y)
				if _fits(layout,p,side,forbidden): candidates.append(p)
		var placed:=false
		# Bounded trials; omissions honest even if another candidate could fit.
		for attempt in range(mini(24,candidates.size())):
			var i:=rng.randi_range(0,candidates.size()-1)
			var p:=candidates[i]
			candidates[i]=candidates[-1];candidates.pop_back()
			var trial:=blocked.duplicate()
			for dy in range(side):
				for dx in range(side): trial[p+Vector2i(dx,dy)]=true
			if _flood(layout,start,trial).size()!=tree.size()-trial.size(): continue
			blocked=trial
			for dy in range(side):
				for dx in range(side): _buffer(forbidden,p+Vector2i(dx,dy))
			out.append({"landmarkId":row.id,"x":p.x,"y":p.y,"width":side,"height":side})
			placed=true
			break
		if not placed: omitted.append(row.id)
	return {"version":"edran-landmarks-1","placements":out,"omitted":omitted}
static func _distance(a:Vector2i,b:Vector2i)->int:
	return absi(a.x-b.x)+absi(a.y-b.y)
static func _buffer(blocked:Dictionary,p:Vector2i)->void:
	for y in range(-2,3):
		for x in range(-2,3):
			if absi(x)+absi(y)<3: blocked[p+Vector2i(x,y)]=true
static func _fits(layout:Dictionary,p:Vector2i,side:int,forbidden:Dictionary)->bool:
	for y in range(side):
		for x in range(side):
			var c:=p+Vector2i(x,y)
			if layout.tiles[c.y][c.x]!=0 or forbidden.has(c): return false
	return true
static func _flood(layout:Dictionary,start:Vector2i,blocked:Dictionary)->Dictionary:
	var parents:Dictionary={start:start}
	var queue:Array[Vector2i]=[start]
	var head:=0
	while head<queue.size():
		var p:=queue[head];head+=1
		for d in DIRS:
			var q:Vector2i=p+d
			if not parents.has(q) and not blocked.has(q) and layout.tiles[q.y][q.x]==0:
				parents[q]=p;queue.append(q)
	return parents
