extends RefCounted
## Proyección candidata, nunca fuente de recibos ni reemplazo de REGION_API.
const Data = preload("forest_data.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")
const Ecology = preload("res://scripts/encounter_ecology_v2/ecology.gd")
const Sites = preload("res://scripts/open_world_content/catalog.gd")
const VERSION := "edran-world-v2-layout-1"
const DIRS := [Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT]

static func _rank(m: Dictionary, p: Vector2i) -> int:
	var h := 2166136261
	for b in ("%d|%s|%d|%d" % [m.seed,m.zoneId,p.x,p.y]).to_utf8_buffer():
		h = ((h ^ b)*16777619)&4294967295
	return h

static func _less(m: Dictionary, a: Vector2i, b: Vector2i) -> bool:
	var x := _rank(m,a)
	var y := _rank(m,b)
	return x<y if x!=y else (a.y<b.y if a.y!=b.y else a.x<b.x)

static func _point(p: Vector2i) -> Dictionary:
	return {"x":p.x,"y":p.y}

static func _pos(d: Dictionary) -> Vector2i:
	return Vector2i(d.x,d.y)

static func _inside(m: Dictionary, p: Vector2i) -> bool:
	return p.x>0 and p.y>0 and p.x<m.width-1 and p.y<m.height-1

static func _floor(m: Dictionary, p: Vector2i) -> bool:
	return _inside(m,p) and m.tiles[p.y][p.x]==0

static func _carve(m: Dictionary,p: Vector2i) -> void:
	if _inside(m,p):
		m.tiles[p.y][p.x]=0

static func _reserve(taken: Dictionary,p: Vector2i,r: int) -> void:
	for dy in range(-r,r+1):
		for dx in range(-r,r+1):
			if absi(dx)+absi(dy)<=r:
				taken[p+Vector2i(dx,dy)]=true

static func _room_bounds(r: Dictionary) -> Rect2i:
	return Rect2i(Vector2i(r.x-floori(float(r.w)/2.0),r.y-floori(float(r.h)/2.0)),Vector2i(r.w,r.h))

static func _choose(m: Dictionary, candidates: Array, taken: Dictionary,start: int,radius: int) -> Vector2i:
	for n in range(candidates.size()):
		for p in candidates[(start+n)%candidates.size()]:
			if taken.has(p):
				continue
			var clear := true
			for dy in range(-radius,radius+1):
				for dx in range(-radius,radius+1):
					var q: Vector2i = p+Vector2i(dx,dy)
					if absi(dx)+absi(dy)<=radius and (not _floor(m,q) or taken.has(q)):
						clear=false
			if clear:
				_reserve(taken,p,radius)
				return p
	return Vector2i(-1,-1)

static func generate(zone_id: String,seed: int,level: int,difficulty_index: int) -> Dictionary:
	if not Data.DATA.zones.has(zone_id) or seed<0 or seed>4294967295 or level<1 or level>14 or difficulty_index<0 or difficulty_index>3:
		return {}
	var z: Dictionary = Data.DATA.zones[zone_id]
	var w: int=z.size[0]
	var h: int=z.size[1]
	var tile := 9 if zone_id=="f0" else 6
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
	if zone_id=="l0":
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
	for i in range(z.siteIds.size()):
		var sid: String=z.siteIds[i]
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
	for profile in ["normal","frágil","resistente"]:
		var actual:=Ecology.roster(zone_id,profile)
		var ids: Array[String]=[]
		for v in actual:
			ids.append(v.creatureId)
		var eligible: Array[Dictionary]=[]
		for v in z.roster:
			if profile in v.archetypes:
				if not ids.has(v.id):
					return {}
				eligible.append(v)
		if eligible.is_empty() or eligible.size()!=ids.size():
			return {}
		profile_pools[profile]=eligible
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
			var profile: String=["normal","frágil","resistente"][(i+pack_index)%3]
			var eligible: Array=profile_pools[profile]
			var offset: int=(seed+pack_index*3+i)%eligible.size()
			var v: Dictionary=eligible[offset]
			for j in range(eligible.size()):
				var candidate: Dictionary=eligible[(offset+j)%eligible.size()]
				if not local.has(candidate.family):
					v=candidate
					break
			local[v.family]=true
			used[q]=true
			seen[v.family]=true
			members.append({"x":q.x,"y":q.y,"id":pid+"/"+str(i),"creatureId":v.id,"familyKey":v.family,"role":v.role,"archetype":profile,"level":level})
		m.packs.append({"id":pid,"sectorId":center.sector,"members":members})
		count+=n
	m.metrics={"floorCount":floor_count,"target":target,"memberCount":count,"familyCount":seen.size(),"densityPer1000":floori(float(count*1000)/float(floor_count))}
	return m

# A valida contacto físico y prepara escena de destino antes de commit.
# No usar este adaptador para reemplazar ni reescribir una visita v1.
static func migration_policy(zone_id: String) -> Dictionary:
	if not Data.DATA.zones.has(zone_id):
		return {}
	return {"zoneId":zone_id,"candidateVersion":VERSION,"fallback":"v1","requiresNewExpedition":true,
		"requiresAuthority":true,"preserveLegacyReceipts":true,"migrationImplemented":false}

static func validate(layout: Dictionary) -> bool:
	if layout.get("version","")!=VERSION or typeof(layout.get("zoneId"))!=TYPE_STRING:
		return false
	for key in ["seed","level","difficultyIndex"]:
		if typeof(layout.get(key))!=TYPE_INT:
			return false
	var expected:=generate(layout.zoneId,layout.seed,layout.level,layout.difficultyIndex)
	return not expected.is_empty() and expected==layout
