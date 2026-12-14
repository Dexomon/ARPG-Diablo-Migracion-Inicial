extends RefCounted
## Fresh population alternatives only. No spawn or live actor manipulation.
const Index = preload("res://scripts/world_v2/reservation_index/reservation_index.gd")
const Factions = preload("res://scripts/world_v2/faction_packs/faction_packs.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")
const Rules = preload("res://scripts/activities/activity_rules.gd")
const VERSION := "edran-pack-placement-1"

static func _fail(reason: String)->Dictionary:
	return {"ok":false,"reason":reason,"runtimeEnabled":false}

static func _rank(seed: int,key: String)->int:
	var h:=2166136261
	for b in ("%d|%s"%[seed,key]).to_utf8_buffer():
		h=((h^b)*16777619)&4294967295
	return h

static func _sector_bounds(s: Dictionary)->Rect2i:
	return Rect2i(s.x-(s.w>>1),s.y-(s.h>>1),s.w,s.h)

## Enumerate compact rectangular candidate groups in a canonical sector.
## A full one-cell perimeter is reserved so packs never abut.
static func find_footprint(index: Dictionary,sector: Dictionary,count: int,seed: int,key: String)->Rect2i:
	if count<10 or count>30:
		return Rect2i()
	var area:=_sector_bounds(sector)
	var best:=Rect2i()
	var best_rank:=4294967296
	for width in range(3,7):
		var height:=ceili(float(count)/float(width))
		var size:=Vector2i(width+2,height+2)
		for y in range(area.position.y,area.end.y-size.y+1):
			for x in range(area.position.x,area.end.x-size.x+1):
				var candidate:=Rect2i(Vector2i(x,y),size)
				if not Index.query(index,candidate).ok:
					continue
				var rank:=_rank(seed,"%s/%d/%d/%d"%[key,x,y,width])
				if rank<best_rank:
					best_rank=rank
					best=candidate
	return best

## Requests: id, count, factionIndex (-1 auto), elite bool, sectorId (or "").
## Budget may only reduce the exact existing canonical member count.
## Omit unplaceable whole groups; never place a partial pack or relax reserves.
static func project(m: Dictionary,requests: Array,budget: int,protected: Array=[])->Dictionary:
	if World.get_region(m.get("zoneId","")).is_empty() or requests.size()>256 or not Rules.integer(budget,0,4096):
		return _fail("context")
	var idx:=Index.build(m,protected,false)
	if idx.is_empty():
		return _fail("layout")
	if budget>m.metrics.memberCount:
		return _fail("budget")
	var sectors: Dictionary={}
	for s in m.sectors:
		sectors[s.id]=s
	var ids: Dictionary={}
	var planned:=0
	for request in requests:
		if typeof(request)!=TYPE_DICTIONARY or not Rules.ascii_id(request.get("id"),80) or ids.has(request.id) or not Rules.integer(request.get("count"),10,30) or not Rules.integer(request.get("factionIndex"),-1,Factions.FACTIONS.size()-1) or typeof(request.get("elite"))!=TYPE_BOOL or typeof(request.get("sectorId"))!=TYPE_STRING or (not request.sectorId.is_empty() and not sectors.has(request.sectorId)):
			return _fail("request")
		ids[request.id]=true
		planned+=request.count
	if planned>budget:
		return _fail("requested_budget")
	var packs: Array[Dictionary]=[]
	var omitted: Array[Dictionary]=[]
	var total:=0
	var spawns: Array[Dictionary]=[]
	for request in requests:
		var roster:=Factions.compose(m.zoneId,m.seed,request.id,request.count,request.factionIndex,request.elite)
		if roster.is_empty():
			omitted.append({"id":request.id,"reason":"no_legal_faction"})
			continue
		var order: Array=sectors.keys() if request.sectorId.is_empty() else [request.sectorId]
		order.sort_custom(func(a,b):return _rank(m.seed,request.id+"/"+a)<_rank(m.seed,request.id+"/"+b) if _rank(m.seed,request.id+"/"+a)!=_rank(m.seed,request.id+"/"+b) else a<b)
		var rect:=Rect2i()
		var chosen: String=""
		for sector_id in order:
			rect=find_footprint(idx,sectors[sector_id],request.count,m.seed,request.id)
			if rect.has_area():
				chosen=sector_id
				break
		if chosen.is_empty():
			omitted.append({"id":request.id,"reason":"no_clear_footprint"})
			continue
		if not Index.reserve_candidate(idx,"pack-alt/"+request.id,rect):
			return _fail("reservation")
		var members: Array[Dictionary]=[]
		var columns:=rect.size.x-2
		for i in range(request.count):
			var member: Dictionary=roster.members[i].duplicate(true)
			var cell:=rect.position+Vector2i(1+i%columns,1+int(i/columns))
			var id: String="pack-alt/"+request.id+"/"+str(i)
			member.merge({"id":id,"baseId":id,"x":cell.x,"y":cell.y,"offsetX":0.0,"offsetZ":0.0,"level":m.level})
			members.append(member)
			spawns.append({"id":id,"x":cell.x,"y":cell.y,"archetype":member.archetype,"level":m.level})
		packs.append({"id":request.id,"sectorId":chosen,"factionIndex":roster.factionIndex,"members":members,"footprint":rect})
		total+=members.size()
	return {"ok":true,"version":VERSION,"zoneId":m.zoneId,"seed":m.seed,"budget":budget,"requested":planned,"memberCount":total,"packs":packs,"spawns":spawns,"omitted":omitted,"unusedBudget":budget-total,"populationProvider":"alternative_fresh_only","requiresAuthority":true,"runtimeEnabled":false}
