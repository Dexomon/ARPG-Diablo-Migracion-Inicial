extends "res://scripts/world_v2/layout/forest_layout.gd"
## Candidate Act II. Reuses pure geometry primitives from 050B.
const ActII = preload("act_ii_data.gd")

static func generate_act_ii(zone_id: String,seed: int,level: int,difficulty_index: int) -> Dictionary:
	return generate_plan(ActII.DATA,zone_id,seed,level,difficulty_index,1)

static func generate_plan(plans: Dictionary,zone_id: String,seed: int,level: int,difficulty_index: int,act: int) -> Dictionary:
	if act<1 or act>4 or not plans.has(zone_id) or int(World.get_region(zone_id).get("actIndex",-1))!=act or seed<0 or seed>4294967295 or level<act*14+1 or level>(act+1)*14 or difficulty_index<0 or difficulty_index>3:
		return {}
	var z: Dictionary = plans[zone_id]
	var w: int=z.size[0]
	var h: int=z.size[1]
	var tile := 9 if zone_id=="f"+str(act) else 6
	var m := {"version":VERSION,"zoneId":zone_id,"seed":seed,"level":level,"difficultyIndex":difficulty_index,
		"width":w,"height":h,"tileSize":tile,"origin":{"x":-w*tile/2.0,"y":0.0,"z":-h*tile/2.0},"style":z.style,
		"tiles":[],"entrance":{},"gates":[],"waypoint":{},"sites":[],"sectors":[],"routes":[],"guardian":{},"packs":[],"metrics":{}}
	for y in range(h):
		var row: Array=[]
		row.resize(w)
		row.fill(1)
		m.tiles.append(row)
	var rooms: Array[Dictionary]=[]
	for i in range(z.rooms.size()):
		var a: Array=z.rooms[i]
		var p:=Vector2i(a[0],a[1])
		var x:=p.x+_rank(m,p)%3-1
		var y:=p.y+_rank(m,Vector2i(p.y,p.x))%3-1
		var room: Dictionary={"id":"sector-v2/%s/%d"%[zone_id,i],"name":z.names[i],"x":x,"y":y,"w":a[2],"h":a[3]}
		rooms.append(room)
		var rect:=_room_bounds(room)
		for yy in range(rect.position.y,rect.end.y):
			for xx in range(rect.position.x,rect.end.x):
				_carve(m,Vector2i(xx,yy))
	m.sectors=rooms
	var taken: Dictionary={}
	for link in z.links:
		var i: int=link[0]
		var j: int=link[1]
		var p:=_pos(rooms[i])
		var end:=_pos(rooms[j])
		var points: Array[Dictionary]=[]
		while true:
			points.append(_point(p))
			for dy in range(-1,2):
				for dx in range(-1,2):
					_carve(m,p+Vector2i(dx,dy))
			_reserve(taken,p,1)
			if p==end:
				break
			if p.x!=end.x:
				p.x+=signi(end.x-p.x)
			else:
				p.y+=signi(end.y-p.y)
		m.routes.append({"id":"route-v2/%s/%d-%d"%[zone_id,i,j],"from":rooms[i].id,"to":rooms[j].id,"points":points})
	m.entrance=_point(_pos(rooms[0]))
	_reserve(taken,_pos(m.entrance),3)
	var destinations:=World.neighbors(zone_id)
	if destinations.size()!=z.gateRooms.size():
		return {}
	var gate_positions: Dictionary={}
	for dest in destinations:
		if not z.gateRooms.has(dest):
			return {}
		var p:=_pos(rooms[z.gateRooms[dest]])+Vector2i(3,3)
		if not _floor(m,p) or gate_positions.has(p):
			return {}
		gate_positions[p]=true
		var gate:=World.gate(zone_id,dest)
		m.gates.append({"x":p.x,"y":p.y,"toZone":dest,"gateId":gate.id,"returnGateId":gate.returnGateId})
		_reserve(taken,p,3)
	var candidates: Array=[]
	for room in rooms:
		var a: Array[Vector2i]=[]
		var rect:=_room_bounds(room)
		for y in range(rect.position.y+1,rect.end.y-1):
			for x in range(rect.position.x+1,rect.end.x-1):
				var p:=Vector2i(x,y)
				if _floor(m,p):
					a.append(p)
		a.sort_custom(func(p: Vector2i,q: Vector2i)->bool:return _less(m,p,q))
		candidates.append(a)
	if zone_id=="l"+str(act):
		var p:=_choose(m,candidates,taken,rooms.size()-1,3)
		if p.x<0:
			return {}
		var guardian:=Ecology.guardian(zone_id)
		if guardian.is_empty():
			return {}
		m.guardian={"x":p.x,"y":p.y,"creatureId":guardian.creatureId}
	var stone:=_choose(m,candidates,taken,0,2)
	if stone.x<0:
		return {}
	m.waypoint={"id":"waypoint/"+zone_id,"x":stone.x,"y":stone.y}
	var site_rows := Sites.list_for_zone(zone_id)
	for i in range(site_rows.size()):
		var sid: String=site_rows[i].id
		if Sites.get_site(sid).get("zoneId","")!=zone_id:
			return {}
		var p:=_choose(m,candidates,taken,i%rooms.size(),1)
		if p.x<0:
			return {}
		m.sites.append({"siteId":sid,"x":p.x,"y":p.y})
	var floor_count:=0
	for row in m.tiles:
		floor_count+=row.count(0)
	var target:=floori(float(floor_count*(int(z.density)+difficulty_index*15))/1000.0)
	var count:=0
	var used: Dictionary={}
	var seen: Dictionary={}
	var centers: Array[Dictionary]=[]
	for room in rooms:
		var rect:=_room_bounds(room)
		for y in range(rect.position.y+2,rect.end.y-2,4):
			for x in range(rect.position.x+2,rect.end.x-2,4):
				var p:=Vector2i(x,y)
				if _floor(m,p) and not taken.has(p):
					centers.append({"x":x,"y":y,"sector":room.id})
	centers.sort_custom(func(a: Dictionary,b: Dictionary)->bool:return _less(m,_pos(a),_pos(b)))
	var profile_pools: Dictionary={}
	for profile in ["normal","frágil","resistente","élite"]:
		var eligible := Ecology.roster(zone_id,profile)
		if not eligible.is_empty():
			profile_pools[profile]=eligible
	if not profile_pools.has("normal"):
		return {}
	var regular_profiles: Array[String]=["normal"]
	if profile_pools.has("frágil"):
		regular_profiles.append("frágil")
	if profile_pools.has("resistente"):
		regular_profiles.append("resistente")
	for center in centers:
		if target-count<6:
			break
		var p:=_pos(center)
		var pool: Array[Vector2i]=[]
		for dy in range(-2,3):
			for dx in range(-2,3):
				var q:=p+Vector2i(dx,dy)
				if _floor(m,q) and not taken.has(q) and not used.has(q):
					pool.append(q)
		pool.sort_custom(func(a: Vector2i,b: Vector2i)->bool:
			var da:=absi(a.x-p.x)+absi(a.y-p.y)
			var db:=absi(b.x-p.x)+absi(b.y-p.y)
			return da<db if da!=db else _less(m,a,b))
		var n:=mini(mini(pool.size(),6+_rank(m,p)%10),target-count)
		if n<6:
			continue
		var pack_index: int=m.packs.size()
		var pid: String="pack-v2/%s/%d"%[zone_id,pack_index]
		var members: Array[Dictionary]=[]
		var local: Dictionary={}
		for i in range(n):
			var q:=pool[i]
			var profile: String=regular_profiles[(i+pack_index)%regular_profiles.size()]
			if i==0 and pack_index%7==6 and profile_pools.has("élite"):
				profile="élite"
			var eligible: Array=profile_pools[profile]
			var offset: int=(seed+pack_index*3+i)%eligible.size()
			var v: Dictionary=eligible[offset]
			for j in range(eligible.size()):
				var candidate: Dictionary=eligible[(offset+j)%eligible.size()]
				if not local.has(candidate.familyKey):
					v=candidate
					break
			local[v.familyKey]=true
			used[q]=true
			seen[v.familyKey]=true
			members.append({"x":q.x,"y":q.y,"id":pid+"/"+str(i),"creatureId":v.creatureId,"familyKey":v.familyKey,"role":v.role,"archetype":profile,"level":level})
		m.packs.append({"id":pid,"sectorId":center.sector,"members":members})
		count+=n
	m.metrics={"floorCount":floor_count,"target":target,"memberCount":count,"familyCount":seen.size(),"densityPer1000":floori(float(count*1000)/float(floor_count))}
	return m


static func validate_act_ii(layout: Dictionary) -> bool:
	if layout.get("version","")!=VERSION or typeof(layout.get("zoneId"))!=TYPE_STRING:
		return false
	for key in ["seed","level","difficultyIndex"]:
		if typeof(layout.get(key))!=TYPE_INT:
			return false
	var expected := generate_act_ii(layout.zoneId,layout.seed,layout.level,layout.difficultyIndex)
	return not expected.is_empty() and expected==layout
