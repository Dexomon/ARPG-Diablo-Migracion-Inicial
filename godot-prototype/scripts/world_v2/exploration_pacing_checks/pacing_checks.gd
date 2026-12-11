extends RefCounted
const Distribution = preload("res://scripts/world_v2/population_distribution/population_distribution.gd")
const EventPlacement = preload("res://scripts/world_v2/event_placement_adapter/event_placement.gd")
const Acceptance = preload("res://scripts/world_v2/waypoint_route_acceptance/waypoint_acceptance.gd")
const Fixture = preload("res://scripts/world_v2/integration_fixtures/world_fixture.gd")
const Pacing = preload("res://scripts/world_v2/route_pacing/route_pacing.gd")
const Sites = preload("res://scripts/open_world_content/catalog.gd")

static func _distances(m: Dictionary,rows: Array)->Dictionary:
	var roots: Array[Vector2i]=[]
	for row in rows:
		roots.append(Vector2i(row.x,row.y))
	return Pacing._distances(m,roots)

static func _measure(m: Dictionary,path: Array,groups: Array,sites: Array,speed: float)->Dictionary:
	var members: Array=[]
	var group_distances: Dictionary={}
	for group in groups:
		group_distances[group.id]=_distances(m,group.members)
		members.append_array(group.members)
	var nearest:=_distances(m,members)
	var site_distances: Dictionary={}
	for site in sites:
		site_distances[site.siteId]=_distances(m,[site])
	var encountered: Dictionary={}
	var poi: Dictionary={}
	var gap:=0
	var peak:=0
	var empty:=0
	for row in path:
		var p:=Vector2i(row.x,row.y)
		var d:int=nearest.get(p,-1)
		if d<0 or d>Pacing.GAP_CELLS:
			gap+=1
			peak=maxi(peak,gap)
			empty+=1
		else:
			gap=0
		for id in group_distances:
			var dist:int=group_distances[id].get(p,-1)
			if dist>=0 and dist<=Pacing.GAP_CELLS:
				encountered[id]=true
		for id in site_distances:
			var dist:int=site_distances[id].get(p,-1)
			if dist>=0 and dist<=Pacing.GAP_CELLS:
				poi[id]=true
	var meters: float=maxi(0,path.size()-1)*float(m.tileSize)
	return {"steps":maxi(0,path.size()-1),"meters":meters,"secondsAtSuppliedSpeed":meters/speed,"distinctGroups":encountered.size(),"distinctConfirmedSites":poi.size(),"uncoveredPoints":empty,"longestGapCells":peak}

## Same layout and original ordinary budget; optional event budget external.
## Alternative is never a new live population or activation recommendation.
static func compare(m: Dictionary,speed_mps: float,site_ids: Array,event_requests: Array=[],event_budget: int=0,protected: Array=[])->Dictionary:
	if not is_finite(speed_mps) or speed_mps<=0.0 or speed_mps>100.0 or site_ids.size()>12:
		return {}
	var distribution:=Distribution.project(m,m.get("metrics",{}).get("memberCount",0),protected)
	if not distribution.get("ok",false):
		return {}
	var old_events:=EventPlacement.project(m,event_requests,event_budget,site_ids,[],protected)
	var extra:=protected.duplicate(true)
	for pack in distribution.alternative.packs:
		extra.append({"id":"alt/"+pack.id,"kind":"placement","rect":pack.footprint})
	var new_events:=EventPlacement.project(m,event_requests,event_budget,site_ids,[],extra)
	if not old_events.get("ok",false) or not new_events.get("ok",false):
		return {}
	var before_groups: Array=m.packs.duplicate(true)
	var after_groups: Array=distribution.alternative.packs.duplicate(true)
	for e in old_events.events:
		before_groups.append({"id":"event/"+e.eventId,"members":e.slots})
	for e in new_events.events:
		after_groups.append({"id":"event/"+e.eventId,"members":e.slots})
	var sites: Array=[]
	for p in m.sites:
		if p.siteId in site_ids and Sites.get_site(p.siteId).get("kind","")!="secret":
			sites.append(p)
	var routes: Array[Dictionary]=[]
	for path in m.routes:
		routes.append({"id":path.id,"kind":"sector_route","before":_measure(m,path.points,before_groups,sites,speed_mps),"after":_measure(m,path.points,after_groups,sites,speed_mps)})
	var ctx: Dictionary={m.zoneId:{"level":m.level,"difficultyIndex":m.difficultyIndex}}
	var wp:=Acceptance.project(m.zoneId,m.seed,m.level,ctx,[m.zoneId],[],[],protected)
	if wp.get("ok",false):
		for path in wp.gatePaths:
			routes.append({"id":path.gateId,"kind":"waypoint_return","before":_measure(m,path.toGate,before_groups,sites,speed_mps),"after":_measure(m,path.toGate,after_groups,sites,speed_mps)})
	return {"zoneId":m.zoneId,"seed":m.seed,"difficultyIndex":m.difficultyIndex,"sameGeometry":true,"speedMps":speed_mps,"routes":routes,"waypointAccepted":wp.get("ok",false),"waypointDiagnostic":wp.get("reason",""),"beforeMembers":distribution.before.memberCount,"afterMembers":distribution.after.memberCount,"beforeEventMembers":old_events.usedEventMembers,"afterEventMembers":new_events.usedEventMembers,"keepOriginalByDefault":true,"runtimeEnabled":false}
