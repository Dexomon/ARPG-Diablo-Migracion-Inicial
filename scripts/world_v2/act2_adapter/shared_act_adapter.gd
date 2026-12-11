extends RefCounted
## Shared by the four act adapters. Pure internal fixture; no state or travel.
const Fixture = preload("res://scripts/world_v2/integration_fixtures/world_fixture.gd")
const Adapter = preload("res://scripts/world_v2/runtime_adapter/runtime_adapter.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")
const Hubs = preload("res://scripts/world_v2/layout/hub_links/hub_layout.gd")
const Rules = preload("res://scripts/activities/activity_rules.gd")

static func _pos(p: Dictionary)->Vector2i:
	return Vector2i(p.x,p.y)
static func _point(p: Vector2i)->Dictionary:
	return {"x":p.x,"y":p.y}
static func _distances(m: Dictionary,start: Vector2i)->Dictionary:
	var q: Array[Vector2i]=[start]
	var d: Dictionary={start:0}
	var i:=0
	while i<q.size():
		var p:=q[i]
		i+=1
		for delta in [Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT]:
			var n: Vector2i=p+delta
			if n.x>0 and n.y>0 and n.x<m.width-1 and n.y<m.height-1 and m.tiles[n.y][n.x]==0 and not d.has(n):
				d[n]=int(d[p])+1
				q.append(n)
	return d

static func _fail(reason: String,zone: String="")->Dictionary:
	return {"ok":false,"reason":reason,"zoneId":zone,"runtimeEnabled":false}

static func region(act: int,zone: String,seed: int,level: int,difficulty: int,from_zone: String="")->Dictionary:
	if act<1 or act>4 or World.get_region(zone).get("actIndex",-1)!=act:
		return _fail("act_scope",zone)
	var m:=Fixture.layout(zone,seed,level,difficulty)
	var p:=Adapter.project(m,from_zone)
	if not p.ok:
		return p
	var from_entry:=_distances(m,_pos(m.entrance))
	var from_waypoint:=_distances(m,_pos(m.waypoint))
	var exits: Array[Dictionary]=[]
	for gate in m.gates:
		var cell:=_pos(gate)
		if not from_entry.has(cell) or not from_waypoint.has(cell):
			return _fail("unreachable_exit",zone)
		var ref:=World.gate(gate.toZone,zone)
		if ref.get("id","")!=gate.returnGateId:
			return _fail("reciprocal",zone)
		exits.append({"gateId":gate.gateId,"toZone":gate.toZone,"returnGateId":gate.returnGateId,"cell":_point(cell),"stepsFromEntrance":from_entry[cell],"stepsFromWaypoint":from_waypoint[cell]})
	for site in m.sites:
		if not from_entry.has(_pos(site)):
			return _fail("unreachable_site",zone)
	if not m.guardian.is_empty() and not from_entry.has(_pos(m.guardian)):
		return _fail("unreachable_guardian",zone)
	p["exits"]=exits
	p["actIndex"]=act
	p["guardian"]=m.guardian.duplicate(true)
	p["connectedFloor"]=from_entry.size()
	p["returnToHub"]=World.route(zone,"hub/act-"+str(act),seed,act)
	if p.returnToHub.is_empty():
		return _fail("no_hub_route",zone)
	return p

## Seven regions plus safe hub; cross-act endpoints remain external references.
static func build(act: int,seed: int,level: int,difficulty: int)->Dictionary:
	if act<1 or act>4 or not Rules.integer(seed,0,Rules.MAX_SEED) or not Rules.integer(level,act*14+1,(act+1)*14) or not Rules.integer(difficulty,0,3):
		return _fail("context")
	var maps: Dictionary={}
	for z in World.list_regions():
		if z.actIndex!=act:
			continue
		var p:=region(act,z.id,seed,level,difficulty)
		if not p.ok:
			return _fail(p.get("reason","projection"),z.id)
		maps[z.id]=p
	if maps.size()!=7:
		return _fail("region_count")
	var hub_id:="hub/act-"+str(act)
	var hub:=Hubs.generate_hub(hub_id,seed)
	if hub.is_empty() or not Fixture.audit(hub).get("valid",false):
		return _fail("hub",hub_id)
	var external: Array[Dictionary]=[]
	var links: Array[Dictionary]=[]
	for id in maps:
		for g in maps[id].exits:
			var other: Array=[]
			if maps.has(g.toZone):
				other=maps[g.toZone].exits
			elif g.toZone==hub_id:
				other=hub.gates
			else:
				external.append({"fromZone":id,"toZone":g.toZone,"gateId":g.gateId,"returnGateId":g.returnGateId,"requiresAuthority":true})
				continue
			var found:=false
			for back in other:
				if back.toZone==id and back.gateId==g.returnGateId and back.returnGateId==g.gateId:
					found=true
					var arrival: Dictionary=back.get("cell",{"x":back.get("x"),"y":back.get("y")})
					links.append({"fromZone":id,"toZone":g.toZone,"departure":g.cell,"arrival":arrival,"gateId":g.gateId,"returnGateId":g.returnGateId})
			if not found:
				return _fail("return_missing",id)
	return {"ok":true,"actIndex":act,"seed":seed,"level":level,"difficultyIndex":difficulty,"regions":maps,"hub":hub,"links":links,"externalBoundaries":external,"requiresAuthority":true,"runtimeEnabled":false}
