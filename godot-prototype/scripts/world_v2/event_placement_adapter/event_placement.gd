extends RefCounted
const Index = preload("res://scripts/world_v2/reservation_index/reservation_index.gd")
const Pack = preload("res://scripts/world_v2/pack_placement_adapter/pack_placement.gd")
const Variants = preload("res://scripts/world_v2/regional_event_variants/event_variants.gd")
const Treasure = preload("res://scripts/world_v2/regional_treasure_sites/treasure_sites.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")
const Sites = preload("res://scripts/open_world_content/catalog.gd")
const Rules = preload("res://scripts/activities/activity_rules.gd")
const KINDS := ["ambush","cursed_altar","guarded_chest","wandering_boss"]

static func _fail(reason: String)->Dictionary:
	return {"ok":false,"reason":reason,"runtimeEnabled":false}

## Each request references an event ID and kind already allocated by A.
## No additional population beyond caller-confirmed budget. Optional existing
## 083B pack footprints are supplied as protected rectangles.
static func project(m: Dictionary,requests: Array,event_member_budget: int,accessible_sites: Array,discovered_sites: Array,protected: Array=[],supported_families: Array=[])->Dictionary:
	var z:=World.get_region(m.get("zoneId",""))
	if z.is_empty() or not Rules.integer(event_member_budget,0,4096):
		return _fail("context")
	var cap:=10 if z.kind=="field" else 4
	if requests.size()>cap or accessible_sites.size()>12 or discovered_sites.size()>12:
		return _fail("cap")
	var idx:=Index.build(m,protected,true)
	if idx.is_empty():
		return _fail("layout")
	var placed_sites: Dictionary={}
	for row in m.sites:
		placed_sites[row.siteId]=row
	for list in [accessible_sites,discovered_sites]:
		var seen: Dictionary={}
		for id in list:
			if typeof(id)!=TYPE_STRING or not placed_sites.has(id) or seen.has(id):
				return _fail("site")
			seen[id]=true
	var seen_requests: Dictionary={}
	var total:=0
	for req in requests:
		if typeof(req)!=TYPE_DICTIONARY or not Rules.ascii_id(req.get("eventId"),80) or seen_requests.has(req.eventId) or req.get("eventKind") not in KINDS or not Rules.integer(req.get("memberCount"),1,14):
			return _fail("request")
		var n: int=req.memberCount
		match req.eventKind:
			"ambush":
				if n<8 or n>14:
					return _fail("ambush_count")
			"cursed_altar":
				if n<5 or n>8:
					return _fail("altar_count")
			"guarded_chest":
				if n!=5:
					return _fail("chest_count")
			"wandering_boss":
				if n!=1:
					return _fail("champion_count")
		seen_requests[req.eventId]=true
		total+=n
	if total>event_member_budget:
		return _fail("budget")
	var events: Array[Dictionary]=[]
	var omitted: Array[String]=[]
	var event_cells: Array[Dictionary]=[]
	for req in requests:
		var n:int=req.memberCount
		var size:=Vector2i(ceili(sqrt(float(n)))+2,ceili(float(n)/float(ceili(sqrt(float(n)))))+2)
		var best:=Rect2i()
		var best_rank:=4294967296
		for sector in m.sectors:
			var area:=Pack._sector_bounds(sector)
			for y in range(area.position.y,area.end.y-size.y+1):
				for x in range(area.position.x,area.end.x-size.x+1):
					var rect:=Rect2i(Vector2i(x,y),size)
					if Index.query(idx,rect).ok:
						var rank:=Pack._rank(m.seed,"%s/%d/%d"%[req.eventId,x,y])
						if rank<best_rank:
							best_rank=rank
							best=rect
		if not best.has_area():
			omitted.append(req.eventId)
			continue
		if not Index.reserve_candidate(idx,"event-placement/"+req.eventId,best,"event"):
			return _fail("reservation")
		var slots: Array[Dictionary]=[]
		for i in range(n):
			var p:=best.position+Vector2i(1+i%(best.size.x-2),1+int(i/(best.size.x-2)))
			slots.append({"slotIndex":i,"x":p.x,"y":p.y,"eventId":req.eventId,"eventKind":req.eventKind})
			event_cells.append({"x":p.x,"y":p.y})
		events.append({"eventId":req.eventId,"eventKind":req.eventKind,"slots":slots,"footprint":best,"requiresAuthority":true})
	# Reserved POI is intentionally a site, never an ordinary free-cell slot.
	# Exclude overlaps with caller protected cells and the event rectangles.
	var extra: Array[Dictionary]=[]
	for row in protected:
		for y in range(row.rect.position.y,row.rect.end.y):
			for x in range(row.rect.position.x,row.rect.end.x):
				extra.append({"x":x,"y":y})
	for row in event_cells:
		extra.append(row)
	if extra.size()>m.width*m.height:
		return _fail("protected_cap")
	# Chest remains owned by existing event, not another free site reward.
	var site_plan:=Treasure.project(m,accessible_sites,discovered_sites,extra,[])
	if site_plan.is_empty():
		return _fail("site_projection")
	var event_variant:=Variants.project(m,accessible_sites,supported_families)
	return {"ok":true,"zoneId":m.zoneId,"seed":m.seed,"events":events,"omittedEventIds":omitted,"sitePlacements":site_plan.placements,"regionalVariant":event_variant,"eventBudget":event_member_budget,"usedEventMembers":event_cells.size(),"requiresAuthority":true,"runtimeEnabled":false}
