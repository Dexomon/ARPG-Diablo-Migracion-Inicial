extends RefCounted
const C:=preload("catalog.gd")
const Landmark:=preload("res://scripts/landmark_core/catalog.gd")
const LP:=preload("res://scripts/landmark_core/planner.gd")
const Sites:=preload("res://scripts/open_world_content/catalog.gd")
const IV:=preload("res://scripts/interior_core/interior_validator.gd")
# All placement quotes are descriptive; existing services are only read back.
static func quote_placement(layout:Dictionary,sites:Array,landmarks:Array,preferred_site_id:String="")->Dictionary:
	if preferred_site_id.length()>64: return {}
	if layout.get("version")=="edran-interior-1":
		if not sites.is_empty() or not landmarks.is_empty() or not preferred_site_id.is_empty() or not IV.validate(layout): return {}
		var out:Array[Dictionary]=[]
		for marker in layout.services:
			out.append({"placementId":"placement/"+layout.id+"/"+marker.id,"x":marker.x,"y":marker.y,"siteId":"","npcId":marker.id,"serviceId":marker.serviceId,"status":"existing_marker"})
		return {"version":"edran-npc-placement-1","placements":out,"omitted":[]}
	if landmarks.size()>4 or LP.plan(layout,sites,[]).is_empty(): return {}
	var definitions:=C.list_for_zone(layout.zoneId)
	if definitions.size()!=1: return {}
	var def:=definitions[0]
	var occupied:Dictionary={}
	var avoid:Array[Vector2i]=[]
	for row in [layout.entrance]+layout.gates+layout.spawns+layout.props+sites:
		var p:=Vector2i(row.x,row.y)
		occupied[p]=true;avoid.append(p)
	var lm_ids:Dictionary={}
	var footprint:Dictionary={}
	for p in landmarks:
		if typeof(p)!=TYPE_DICTIONARY or p.size()!=5 or typeof(p.get("landmarkId"))!=TYPE_STRING or p.landmarkId.length()>64 or lm_ids.has(p.landmarkId): return {}
		var spec:=Landmark.get_landmark(p.landmarkId)
		if spec.is_empty() or spec.zoneId!=layout.zoneId: return {}
		for key in ["x","y","width","height"]:
			if typeof(p.get(key))!=TYPE_INT: return {}
		if p.width!=spec.footprintCells or p.height!=p.width or p.x<1 or p.y<1 or p.x>layout.width-1-p.width or p.y>layout.height-1-p.height: return {}
		var cells:Array[Vector2i]=[]
		for y in range(p.y,p.y+p.height):
			for x in range(p.x,p.x+p.width):
				var v:=Vector2i(x,y)
				if layout.tiles[y][x]!=0: return {}
				for other in occupied:
					if _dist(v,other)<3: return {}
				cells.append(v)
		for v in cells: occupied[v]=true;avoid.append(v);footprint[v]=true
		lm_ids[p.landmarkId]=true
	var anchor:=Vector2i(layout.entrance.x,layout.entrance.y)
	var reachable:=_reachable(layout,anchor,footprint)
	var site_id:=""
	# A can prefer an actual compatible site. Otherwise deterministic lexical selection.
	for p in sites:
		if Sites.get_site(p.siteId).kind!=def.preferredKind: continue
		if not preferred_site_id.is_empty() and p.siteId!=preferred_site_id: continue
		if site_id.is_empty() or p.siteId<site_id:
			site_id=p.siteId;anchor=Vector2i(p.x,p.y)
	if not preferred_site_id.is_empty() and site_id.is_empty(): return {}
	var best:=Vector2i(-1,-1)
	var best_dist:=9999
	for y in range(2,layout.height-2):
		for x in range(2,layout.width-2):
			var p:=Vector2i(x,y)
			if not reachable.has(p): continue
			var d:=_dist(anchor,p)
			if d>=best_dist: continue
			# An observer is merely provisional, never blocks the site itself.
			var clear:=true
			for other in avoid:
				if _dist(p,other)<4:
					clear=false;break
			if not clear: continue
			var neighbours:=0
			for v in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
				var q:Vector2i=p+v
				if layout.tiles[q.y][q.x]==0: neighbours+=1
			if neighbours<3: continue
			best=p;best_dist=d
	var placements:Array[Dictionary]=[]
	var omitted:Array[String]=[]
	# Never claim an unrelated site: cap the suggested local vicinity at 10 cells.
	if best.x<0 or (not site_id.is_empty() and best_dist>10):
		omitted.append(def.id)
	else:
		placements.append({"placementId":def.id,"x":best.x,"y":best.y,"siteId":site_id,"npcId":"","serviceId":"","status":"candidate_only"})
	return {"version":"edran-npc-placement-1","placements":placements,"omitted":omitted}
static func _dist(a:Vector2i,b:Vector2i)->int:
	return absi(a.x-b.x)+absi(a.y-b.y)
static func _reachable(layout:Dictionary,start:Vector2i,blocked:Dictionary)->Dictionary:
	var seen:Dictionary={start:true}
	var queue:Array[Vector2i]=[start]
	var head:=0
	while head<queue.size():
		var p:=queue[head];head+=1
		for d in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
			var q:Vector2i=p+d
			if layout.tiles[q.y][q.x]==0 and not blocked.has(q) and not seen.has(q):
				seen[q]=true;queue.append(q)
	return seen
