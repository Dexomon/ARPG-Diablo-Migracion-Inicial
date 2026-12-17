extends RefCounted
## Isolated candidate fixtures, not a scene or travel provider.
const World = preload("res://scripts/world_v2/world_catalog.gd")
const Forest = preload("res://scripts/world_v2/layout/forest_layout.gd")
const Ash = preload("res://scripts/world_v2/layout/acts_ii_v/act_ii_layout.gd")
const Frost = preload("res://scripts/world_v2/layout/acts_ii_v/act_iii_layout.gd")
const Citadel = preload("res://scripts/world_v2/layout/acts_ii_v/act_iv_layout.gd")
const Abyss = preload("res://scripts/world_v2/layout/acts_ii_v/act_v_layout.gd")
const Hubs = preload("res://scripts/world_v2/layout/hub_links/hub_layout.gd")
const Boundary = preload("res://scripts/world_v2/layout/hub_links/boundary.gd")
const Campaign = preload("res://scripts/campaign_core/campaign_catalog.gd")
const ForestData = preload("res://scripts/quest_content_v2/forest_content_data.gd")
const Content = preload("res://scripts/quest_content_v2/acts_ii_v/act_content.gd")
const Sites = preload("res://scripts/open_world_content/catalog.gd")
const Ecology = preload("res://scripts/encounter_ecology_v2/ecology.gd")
const Density = preload("res://scripts/integration/world_v2_density.gd")

static func layout(zone: String,seed: int,level: int,difficulty: int)->Dictionary:
	return Density.expand(base_layout(zone,seed,level,difficulty))

# Keep the previous generator available for migration/regression tests.
static func base_layout(zone: String,seed: int,level: int,difficulty: int)->Dictionary:
	match int(World.get_region(zone).get("actIndex",-1)):
		0: return Forest.generate(zone,seed,level,difficulty)
		1: return Ash.generate_act_ii(zone,seed,level,difficulty)
		2: return Frost.generate_act_iii(zone,seed,level,difficulty)
		3: return Citadel.generate_act_iv(zone,seed,level,difficulty)
		4: return Abyss.generate_act_v(zone,seed,level,difficulty)
	return {}

static func _pos(p: Dictionary)->Vector2i:
	return Vector2i(p.x,p.y)

static func _floor(m: Dictionary,p: Vector2i)->bool:
	return p.x>0 and p.y>0 and p.x<m.width-1 and p.y<m.height-1 and m.tiles[p.y][p.x]==0

static func _reserve(blocked: Dictionary,p: Vector2i,r: int,square: bool)->void:
	for y in range(-r,r+1):
		for x in range(-r,r+1):
			if square or absi(x)+absi(y)<=r:
				blocked[p+Vector2i(x,y)]=true

static func audit(m: Dictionary)->Dictionary:
	if m.is_empty():
		return {"valid":false,"error":"empty_layout"}
	var blocked := {}
	var square := {}
	var points: Array=[m.entrance,m.waypoint]+m.gates+m.sites
	if not m.guardian.is_empty():
		points.append(m.guardian)
	for p in points:
		if not _floor(m,_pos(p)):
			return {"valid":false,"error":"invalid_point"}
	for p in [m.entrance]+m.gates+([m.guardian] if not m.guardian.is_empty() else []):
		_reserve(blocked,_pos(p),3,false)
		_reserve(square,_pos(p),3,true)
	_reserve(blocked,_pos(m.waypoint),2,false)
	_reserve(square,_pos(m.waypoint),2,true)
	for p in m.sites:
		_reserve(blocked,_pos(p),1,false)
		_reserve(square,_pos(p),1,true)
	for route in m.routes:
		for p in route.points:
			_reserve(blocked,_pos(p),1,false)
			_reserve(square,_pos(p),1,true)
	var queue: Array[Vector2i]=[_pos(m.entrance)]
	var visited: Dictionary={queue[0]:true}
	var cursor:=0
	while cursor<queue.size():
		var p:=queue[cursor]
		cursor+=1
		for d in [Vector2i.UP,Vector2i.DOWN,Vector2i.LEFT,Vector2i.RIGHT]:
			var q: Vector2i=p+d
			if _floor(m,q) and not visited.has(q):
				visited[q]=true
				queue.append(q)
	var count:=0
	var conflicts:=0
	var square_conflicts:=0
	var members: Dictionary={}
	var span_conflicts:=0
	for pack in m.packs:
		if pack.members.size()<6 or pack.members.size()>15:
			return {"valid":false,"error":"pack_size"}
		var anchor:=_pos(pack.members[0])
		for member in pack.members:
			var p:=_pos(member)
			if not _floor(m,p) or blocked.has(p) or members.has(p):
				conflicts+=1
			if square.has(p):
				square_conflicts+=1
			if maxi(absi(p.x-anchor.x),absi(p.y-anchor.y))>2:
				span_conflicts+=1
			members[p]=true
			count+=1
	return {"valid":visited.size()==m.metrics.floorCount and count==m.metrics.memberCount and conflicts==0,"connectedFloor":visited.size(),"memberCount":count,"reservationConflicts":conflicts,"squareReservationConflicts":square_conflicts,"memberZeroSpanConflicts":span_conflicts,"presentationReady":false}

static func build(seed: int,difficulty: int)->Dictionary:
	if seed<0 or seed>4294967295 or difficulty<0 or difficulty>3:
		return {}
	var maps: Dictionary={}
	var reports: Dictionary={}
	var references: Dictionary={}
	for region in World.list_regions():
		var id: String=region.id
		var act: int=region.actIndex
		var m:=layout(id,seed,act*14+1+seed%14,difficulty)
		if m.is_empty():
			return {"fixture":true,"error":"generation_failed","zoneId":id}
		maps[id]=m
		reports[id]=audit(m)
		var quests: Array=[]
		if act==0:
			for q in ForestData.DATA.quests:
				if q.zoneId==id:
					quests.append(q.id)
		else:
			for q in Content.list_for_zone(id):
				quests.append(q.id)
		var poi_ids: Array=[]
		for s in m.sites:
			if Sites.get_site(s.siteId).get("zoneId","")!=id:
				return {"fixture":true,"error":"unknown_site","zoneId":id}
			poi_ids.append(s.siteId)
		var campaign_ids: Array=[]
		for obj in Campaign.objectives(act):
			if obj.targetId==id or (not m.guardian.is_empty() and obj.targetId==m.guardian.creatureId):
				campaign_ids.append(obj.id)
		references[id]={"questIds":quests,"siteIds":poi_ids,"campaignIds":campaign_ids,"guardianId":Ecology.guardian(id).get("creatureId","")}
	for hub in World.list_hubs():
		var m:=Hubs.generate_hub(hub.id,seed)
		if m.is_empty():
			return {"fixture":true,"error":"hub_failed","zoneId":hub.id}
		maps[hub.id]=m
		reports[hub.id]=audit(m)
	var external: Array[Dictionary]=[]
	var errors: Array[String]=[]
	for id in maps:
		var destinations: Array=[]
		for gate in maps[id].gates:
			destinations.append(gate.toZone)
			if maps.has(gate.toZone):
				var found:=false
				for other in maps[gate.toZone].gates:
					if other.toZone==id and other.gateId==gate.returnGateId and other.returnGateId==gate.gateId:
						found=true
				if not found:
					errors.append(gate.gateId)
			else:
				var ref:=Boundary.boundary(id,gate.toZone,seed)
				if ref.is_empty() or ref.travelAllowed:
					errors.append(gate.gateId)
				else:
					external.append(ref)
		destinations.sort()
		if destinations!=World.neighbors(id):
			errors.append("neighbors/"+id)
	return {"version":"edran-world-v2-fixture-1","fixture":true,"seed":seed,"difficultyIndex":difficulty,"maps":maps,"reports":reports,"references":references,"externalBoundaries":external,"gateErrors":errors,"activationAllowed":false}
