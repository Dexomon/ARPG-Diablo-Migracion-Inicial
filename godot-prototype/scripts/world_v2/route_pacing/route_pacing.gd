extends RefCounted
const Fixture = preload("res://scripts/world_v2/integration_fixtures/world_fixture.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")
const DIRS := [Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT]
const GAP_CELLS := 4

static func _pos(p: Dictionary) -> Vector2i:
	return Vector2i(p.x,p.y)

static func _floor(m: Dictionary,p: Vector2i) -> bool:
	return p.x>0 and p.y>0 and p.x<m.width-1 and p.y<m.height-1 and m.tiles[p.y][p.x]==0

static func _distances(m: Dictionary, starts: Array[Vector2i]) -> Dictionary:
	var d:Dictionary={}
	var queue:Array[Vector2i]=[]
	for p in starts:
		if _floor(m,p) and not d.has(p):
			d[p]=0
			queue.append(p)
	var i:=0
	while i<queue.size():
		var p:=queue[i]
		i+=1
		for dir in DIRS:
			var q:Vector2i=p+dir
			if _floor(m,q) and not d.has(q):
				d[q]=int(d[p])+1
				queue.append(q)
	return d

## Internal analysis only, not a map reveal DTO. Generates the exact B layout.
static func measure(zone_id: String, seed: int, level: int, difficulty: int) -> Dictionary:
	if World.get_region(zone_id).is_empty():
		return {}
	var m:=Fixture.layout(zone_id,seed,level,difficulty)
	if m.is_empty():
		return {}
	var audit:=Fixture.audit(m)
	if not audit.get("valid",false):
		return {"zoneId":zone_id,"seed":seed,"valid":false,"audit":audit,"runtimeEnabled":false}
	var origin: Array[Vector2i]=[_pos(m.entrance)]
	var arrival:=_distances(m,origin)
	var member_cells: Array[Vector2i]=[]
	var sector_counts: Dictionary={}
	for sector in m.sectors:
		sector_counts[sector.id]=0
	for pack in m.packs:
		if not sector_counts.has(pack.sectorId):
			return {"zoneId":zone_id,"seed":seed,"valid":false,"reason":"unknown_sector","runtimeEnabled":false}
		sector_counts[pack.sectorId]+=pack.members.size()
		for member in pack.members:
			member_cells.append(_pos(member))
	var nearest:=_distances(m,member_cells)
	var anchors: Array[Dictionary]=[]
	var tile:float=float(m.tileSize)
	for gate in m.gates:
		var p:=_pos(gate)
		anchors.append({"id":gate.gateId,"kind":"gate","steps":arrival.get(p,-1)})
	anchors.append({"id":m.waypoint.id,"kind":"waypoint","steps":arrival.get(_pos(m.waypoint),-1)})
	for site in m.sites:
		anchors.append({"id":site.siteId,"kind":"site","steps":arrival.get(_pos(site),-1)})
	if not m.guardian.is_empty():
		anchors.append({"id":m.guardian.creatureId,"kind":"guardian","steps":arrival.get(_pos(m.guardian),-1)})
	var max_arrival:=0
	for anchor in anchors:
		if anchor.steps<0:
			return {"zoneId":zone_id,"seed":seed,"valid":false,"reason":"unreachable_anchor","runtimeEnabled":false}
		anchor["meters"]=float(anchor.steps)*tile
		max_arrival=maxi(max_arrival,anchor.steps)
	var far_count:=0
	var max_nearest:=0
	var narrow:=0
	for p in arrival:
		var distance:int=nearest.get(p,-1)
		if distance<0 or distance>GAP_CELLS:
			far_count+=1
		max_nearest=maxi(max_nearest,distance)
		var degree:=0
		for dir in DIRS:
			if _floor(m,p+dir):
				degree+=1
		if degree<=2:
			narrow+=1
	var route_stats: Array[Dictionary]=[]
	var longest_gap:=0
	var total_route_steps:=0
	for route in m.routes:
		var run:=0
		var peak:=0
		var uncovered:=0
		var narrow_points:=0
		for point in route.points:
			var p:=_pos(point)
			if nearest.get(p,-1)<0 or nearest.get(p,-1)>GAP_CELLS:
				run+=1
				uncovered+=1
				peak=maxi(peak,run)
			else:
				run=0
			var degree:=0
			for dir in DIRS:
				if _floor(m,p+dir):
					degree+=1
			if degree<=2:
				narrow_points+=1
		var steps:=maxi(0,route.points.size()-1)
		total_route_steps+=steps
		longest_gap=maxi(longest_gap,peak)
		route_stats.append({"routeId":route.id,"steps":steps,"lengthMeters":steps*tile,"uncoveredCells":uncovered,"longestGapCells":peak,"narrowPoints":narrow_points})
	var empty_sectors: Array[String]=[]
	for id in sector_counts:
		if sector_counts[id]==0:
			empty_sectors.append(id)
	var warnings: Array[String]=[]
	if not empty_sectors.is_empty():
		warnings.append("review_empty_sectors")
	if longest_gap>8:
		warnings.append("review_long_uncovered_route")
	if audit.get("squareReservationConflicts",0)>0:
		warnings.append("review_square_reservations")
	if narrow>0:
		warnings.append("review_narrow_floor_cells")
	return {"version":"edran-route-pacing-1","zoneId":zone_id,"seed":seed,"level":level,"difficultyIndex":difficulty,
		"valid":true,"tileSize":tile,"floorCount":arrival.size(),"memberCount":member_cells.size(),
		"packCount":m.packs.size(),"sectorCounts":sector_counts,"emptySectors":empty_sectors,
		"anchorDistances":anchors,"maxAnchorMeters":max_arrival*tile,"routeStats":route_stats,
		"routeLengthMeters":total_route_steps*tile,"maxUncoveredRouteCells":longest_gap,
		"uncoveredFloorCells":far_count,"uncoveredFloorFraction":float(far_count)/float(arrival.size()),
		"maxNearestMemberCells":max_nearest if not nearest.is_empty() else -1,"narrowFloorCells":narrow,
		"squareReservationConflicts":audit.get("squareReservationConflicts",-1),"warnings":warnings,
		"internalQaOnly":true,"runtimeEnabled":false}

static func compare_same_seed(zone_id: String, seed: int, level: int, before_difficulty: int, after_difficulty: int) -> Dictionary:
	var before:=measure(zone_id,seed,level,before_difficulty)
	var after:=measure(zone_id,seed,level,after_difficulty)
	if not before.get("valid",false) or not after.get("valid",false):
		return {}
	return {"zoneId":zone_id,"seed":seed,"before":before,"after":after,
		"sameGeometry":before.floorCount==after.floorCount and before.routeLengthMeters==after.routeLengthMeters and before.anchorDistances==after.anchorDistances,
		"deltaMemberCount":after.memberCount-before.memberCount,
		"deltaUncoveredFloorCells":after.uncoveredFloorCells-before.uncoveredFloorCells,
		"deltaMaxUncoveredRouteCells":after.maxUncoveredRouteCells-before.maxUncoveredRouteCells,
		"runtimeEnabled":false}
