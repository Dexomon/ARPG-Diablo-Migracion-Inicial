extends RefCounted
## A candidate on the floor, never a collider, portal, scene or discovery.
const C := preload("catalog.gd")
const RV := preload("res://scripts/region_core/region_validator.gd")
const Sites := preload("res://scripts/open_world_content/catalog.gd")
const SitePlanner := preload("res://scripts/open_world_content/planner.gd")
const DIRS := [Vector2i.UP,Vector2i.LEFT,Vector2i.RIGHT,Vector2i.DOWN]
const MAX_EXTRA := 256
const VERSION := "edran-waypoint-placement-1"

static func _pos(row:Dictionary)->Vector2i:
	return Vector2i(row.x,row.y)

static func _floor(layout:Dictionary,p:Vector2i)->bool:
	return p.x>0 and p.y>0 and p.x<layout.width-1 and p.y<layout.height-1 and layout.tiles[p.y][p.x]==0

static func _distance(a:Vector2i,b:Vector2i)->int:
	return absi(a.x-b.x)+absi(a.y-b.y)

static func _cell_valid(layout:Dictionary,row:Variant,keys:Array)->bool:
	if typeof(row)!=TYPE_DICTIONARY or row.size()!=keys.size(): return false
	for key in row:
		if typeof(key)!=TYPE_STRING or key not in keys: return false
	if typeof(row.x)!=TYPE_INT or typeof(row.y)!=TYPE_INT: return false
	if row.x<1 or row.y<1 or row.x>=layout.width-1 or row.y>=layout.height-1: return false
	return _floor(layout,_pos(row))

static func _flood(layout:Dictionary,starts:Array)->Dictionary:
	var dist:Dictionary={}
	var parent:Dictionary={}
	var queue:Array[Vector2i]=[]
	for p in starts:
		if dist.has(p): continue
		dist[p]=0;parent[p]=p;queue.append(p)
	var head:=0
	while head<queue.size():
		var p:=queue[head];head+=1
		for d in DIRS:
			var n:Vector2i=p+d
			if _floor(layout,n) and not dist.has(n):
				dist[n]=dist[p]+1;parent[n]=p;queue.append(n)
	return {"dist":dist,"parent":parent}

static func _reserve(blocked:Dictionary,p:Vector2i,radius:int)->void:
	for dy in range(-radius+1,radius):
		for dx in range(-radius+1,radius):
			if absi(dx)+absi(dy)<radius: blocked[p+Vector2i(dx,dy)]=true

static func _rank(seed_value:int,id:String,p:Vector2i)->int:
	var h:=2166136261
	for b in ("%d|%s|%d|%d"%[seed_value,id,p.x,p.y]).to_utf8_buffer():
		h=((h^b)*16777619)&4294967295
	return h

static func project_town()->Dictionary:
	# v1 center of the plaza, away from well (-4,0,0), lanterns,
	# world marker (0,0,-9), spawn (0,0,9) and all portals/buildings.
	return {"version":VERSION,"waypointId":C.HUB_ID,"zoneId":"town","layoutVersion":"edran-refuge-1",
		"seed":-1,"level":0,"difficultyIndex":-1,"cell":{},"position":{"x":0.0,"y":0.0,"z":0.0},
		"nearSiteId":"","roadDistanceCells":0}

static func project_region(layout:Dictionary,sites:Array,extra_reserved:Array=[])->Dictionary:
	if sites.size()>16 or extra_reserved.size()>MAX_EXTRA or not RV.validate(layout): return {}
	var meta:=C.for_zone(layout.zoneId)
	var blocked:Dictionary={}
	var minimum_blocked:Dictionary={}
	var points:Dictionary={}
	for row in [layout.entrance]+layout.gates+layout.spawns:
		_reserve(blocked,_pos(row),4)
		_reserve(minimum_blocked,_pos(row),3)
		points[_pos(row)]=true
	for row in layout.props:
		_reserve(blocked,_pos(row),3)
		_reserve(minimum_blocked,_pos(row),2)
		points[_pos(row)]=true
	var site_ids:Dictionary={}
	var visible_sites:Array[Dictionary]=[]
	for site in sites:
		if not _cell_valid(layout,site,["siteId","x","y","sector"]) or typeof(site.siteId)!=TYPE_STRING or site.siteId.length()>64 or typeof(site.sector)!=TYPE_INT: return {}
		var spec:=Sites.get_site(site.siteId)
		if spec.is_empty() or spec.zoneId!=layout.zoneId or site_ids.has(site.siteId) or site.sector!=SitePlanner.sector(site.x,site.y,layout.width,layout.height): return {}
		var p:=_pos(site)
		for q in points:
			if _distance(p,q)<3: return {}
		points[p]=true
		site_ids[site.siteId]=true
		_reserve(blocked,p,3)
		_reserve(minimum_blocked,p,2)
		if spec.kind!="secret": visible_sites.append(site)
	var extra_seen:Dictionary={}
	for cell in extra_reserved:
		if not _cell_valid(layout,cell,["x","y"]): return {}
		var p:=_pos(cell)
		if extra_seen.has(p): return {}
		extra_seen[p]=true
		_reserve(blocked,p,2)
		_reserve(minimum_blocked,p,2)
	# Canonical cardinal path tree from entrance to actual gates/sites.
	var tree:=_flood(layout,[_pos(layout.entrance)])
	var roads:Dictionary={_pos(layout.entrance):true}
	for row in layout.gates+visible_sites:
		var p:=_pos(row)
		while not roads.has(p):
			roads[p]=true
			p=tree.parent[p]
	var road_distance:Dictionary=_flood(layout,roads.keys()).dist
	# Multi-source BFS in canonical ID order provides nearest visible POI.
	visible_sites.sort_custom(func(a:Dictionary,b:Dictionary)->bool:return a.siteId<b.siteId)
	var site_roots:Array[Vector2i]=[]
	var site_id_at:Dictionary={}
	for site in visible_sites:
		var p:=_pos(site)
		site_roots.append(p);site_id_at[p]=site.siteId
	var nearest:=_flood(layout,site_roots)
	# Propagate source ID in increasing BFS insertion order.
	for p in nearest.parent:
		if not site_id_at.has(p): site_id_at[p]=site_id_at[nearest.parent[p]]
	var best:=Vector2i(-1,-1)
	var near_id:=""
	var best_score:=2147483647
	var best_rank:=4294967296
	for p in tree.dist:
		if minimum_blocked.has(p) or road_distance[p]>6: continue
		# Reserve a cross of floor for arrival; no chokepoint marker with wall on one side.
		var wide:=true
		for d in DIRS:
			if not _floor(layout,p+d) or extra_seen.has(p+d) or points.has(p+d): wide=false;break
		if not wide: continue
		var near:String=site_id_at.get(p,"")
		var near_dist:int=nearest.dist.get(p,1000)
		# Prefer nearby visible POI; avoid same route cell where possible.
		var score:int=mini(near_dist,16)*4+absi(int(road_distance[p])-1)*3
		if blocked.has(p): score+=1000
		var tie:=_rank(layout.seed,meta.id,p)
		if score<best_score or (score==best_score and tie<best_rank):
			best=p;best_score=score;best_rank=tie;near_id=near if near_dist<=12 else ""
	if best.x<0: return {}
	var scale:=9.0 if meta.kind=="field" else 6.0
	return {"version":VERSION,"waypointId":meta.id,"zoneId":meta.zoneId,"layoutVersion":layout.version,
		"seed":layout.seed,"level":layout.level,"difficultyIndex":layout.difficultyIndex,
		"cell":{"x":best.x,"y":best.y},"position":{"x":(best.x+.5-layout.width*.5)*scale,"y":0.0,"z":(best.y+.5-layout.height*.5)*scale},
		"nearSiteId":near_id,"roadDistanceCells":road_distance[best]}
