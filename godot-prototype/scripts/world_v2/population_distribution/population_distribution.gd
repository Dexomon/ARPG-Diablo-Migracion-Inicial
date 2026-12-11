extends RefCounted
const Index = preload("res://scripts/world_v2/reservation_index/reservation_index.gd")
const Placement = preload("res://scripts/world_v2/pack_placement_adapter/pack_placement.gd")
const Pacing = preload("res://scripts/world_v2/route_pacing/route_pacing.gd")
const Rules = preload("res://scripts/activities/activity_rules.gd")

## Internal metric on exact same geometry. No time/FPS estimates.
static func metrics(m: Dictionary, packs: Array)->Dictionary:
	var cells: Array[Vector2i]=[]
	var sector_counts: Dictionary={}
	for s in m.sectors:
		sector_counts[s.id]=0
	for p in packs:
		if not sector_counts.has(p.sectorId):
			return {}
		sector_counts[p.sectorId]+=p.members.size()
		for row in p.members:
			cells.append(Vector2i(row.x,row.y))
	var distances:=Pacing._distances(m,cells)
	var longest:=0
	var uncovered:=0
	var points:=0
	for route in m.routes:
		var run:=0
		for p in route.points:
			points+=1
			if distances.get(Vector2i(p.x,p.y),-1)<0 or distances.get(Vector2i(p.x,p.y),-1)>Pacing.GAP_CELLS:
				run+=1
				uncovered+=1
				longest=maxi(longest,run)
			else:
				run=0
	var empty:=0
	var peak:=0
	for count in sector_counts.values():
		empty+=int(count==0)
		peak=maxi(peak,count)
	return {"memberCount":cells.size(),"routePoints":points,"uncoveredRoutePoints":uncovered,"maxUncoveredRouteCells":longest,"emptySectors":empty,"peakSectorMembers":peak,"sectorCounts":sector_counts}

## Weighted allocation: contiguous free footprint required; favor sectors
## with free density and reachable proximity to existing routes.
static func project(m: Dictionary,budget: int,protected: Array=[])->Dictionary:
	var idx:=Index.build(m,protected,false)
	if idx.is_empty() or not Rules.integer(budget,0,m.get("metrics",{}).get("memberCount",0)) or budget>4096:
		return {"ok":false,"reason":"context","runtimeEnabled":false}
	var route_cells: Array[Vector2i]=[]
	for route in m.routes:
		for p in route.points:
			route_cells.append(Vector2i(p.x,p.y))
	var distances:=Pacing._distances(m,route_cells)
	var sectors: Dictionary={}
	var weights: Dictionary={}
	var assigned: Dictionary={}
	var free:=Index.free_cells(idx)
	for s in m.sectors:
		var bounds:=Placement._sector_bounds(s)
		var n:=0
		var close:=0
		for cell in free:
			if bounds.has_point(cell):
				n+=1
				var d:int=distances.get(cell,-1)
				if d>=0 and d<=Pacing.GAP_CELLS:
					close+=1
		var density:=float(n)/float(bounds.get_area())
		sectors[s.id]=s
		weights[s.id]={"freeCells":n,"nearRouteCells":close,"freeDensity":density,"weight":float(n+2*close)*density}
		assigned[s.id]=0
	var requests: Array[Dictionary]=[]
	var remaining:=budget
	# Avoid sub-ten tail when possible. Use 20-member design target; not an
	# enemy cap. Placement will omit unavailable footprints, never inflate budget.
	while remaining>=10 and requests.size()<256:
		var count:=mini(20,remaining)
		if remaining>20 and remaining<30:
			count=remaining
		var best: String=""
		var best_score:=-1.0
		for id in sectors:
			var w: Dictionary=weights[id]
			if w.freeCells-assigned[id]<count:
				continue
			var score:float=w.weight/float(1+assigned[id])
			if score>best_score or (score==best_score and (best.is_empty() or id<best)):
				best=id
				best_score=score
		if best.is_empty():
			break
		requests.append({"id":"distribution/%s/%d"%[m.zoneId,requests.size()],"count":count,"factionIndex":-1,"elite":false,"sectorId":best})
		assigned[best]+=count
		remaining-=count
	var alternative:=Placement.project(m,requests,budget,protected)
	if not alternative.ok:
		return alternative
	var before:=metrics(m,m.packs)
	var after:=metrics(m,alternative.packs)
	# Metrics are not an activation decision. Keep original if alternative
	# cannot match the original budget or degrades route coverage.
	var coverage_improved:bool=after.uncoveredRoutePoints<=before.uncoveredRoutePoints and after.maxUncoveredRouteCells<=before.maxUncoveredRouteCells
	return {"ok":true,"zoneId":m.zoneId,"seed":m.seed,"weights":weights,"requests":requests,"alternative":alternative,"before":before,"after":after,"deltaUncoveredRoutePoints":after.uncoveredRoutePoints-before.uncoveredRoutePoints,"deltaLongestGap":after.maxUncoveredRouteCells-before.maxUncoveredRouteCells,"recommendForReview":coverage_improved and after.memberCount==before.memberCount,"keepOriginalByDefault":true,"runtimeEnabled":false}
