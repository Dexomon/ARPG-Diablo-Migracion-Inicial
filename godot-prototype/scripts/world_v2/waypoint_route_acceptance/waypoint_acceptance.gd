extends RefCounted
const Index = preload("res://scripts/world_v2/reservation_index/reservation_index.gd")
const Travel = preload("res://scripts/world_v2/cross_act_travel/cross_act_travel.gd")
const HubServices = preload("res://scripts/world_v2/hub_service_placements/hub_services.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")
const Legacy = preload("res://scripts/waypoint_core/catalog.gd")
const Secret = preload("res://scripts/world_v2/secret_candidates/secret_routes.gd")
const Rules = preload("res://scripts/activities/activity_rules.gd")

static func _point(p: Dictionary)->Vector2i:
	return Vector2i(p.x,p.y)

static func _fail(reason: String)->Dictionary:
	return {"ok":false,"reason":reason,"runtimeEnabled":false}

## Geometry acceptance, not unlock/teleport. Legacy destinationSupported stays
## authoritative for legacy; V2 support requires explicit A capabilities.
static func project(zone_id: String,seed: int,level: int,contexts: Dictionary,accessible: Array,confirmed_waypoints: Array,v2_destinations: Array,protected: Array=[],approved_hub_services: Array=[])->Dictionary:
	if not Rules.integer(seed,0,Rules.MAX_SEED) or not Rules.integer(level,1,70) or not Travel._valid_access(accessible) or not Travel._allowed(zone_id,level,accessible,false) or confirmed_waypoints.size()>40 or v2_destinations.size()>40:
		return _fail("context")
	var m:=Travel._layout(zone_id,seed,contexts)
	if m.is_empty():
		return _fail("layout")
	return _evaluate(m,confirmed_waypoints,v2_destinations,protected,approved_hub_services,{})

# Only a locally generated map can enter this fast path. Never accept a
# caller-supplied "validated" flag or skip Index.build on external layouts.
static func probe(zone_id: String,seed: int,level: int,contexts: Dictionary) -> Dictionary:
	if not Rules.integer(seed,0,Rules.MAX_SEED) or not Rules.integer(level,1,70) or not Travel._allowed(zone_id,level,[zone_id],false):
		return {}
	var m := Travel._layout(zone_id,seed,contexts)
	if m.is_empty(): return {}
	var stats := {"layouts":1,"searches":0}
	var p := _point(m.waypoint)
	var block := [{"id":"fixture/block","kind":"model","rect":Rect2i(p,Vector2i.ONE)}]
	var normal := _evaluate(m,[],[],[],[],stats)
	var occupied := _evaluate(m,[],[],block,[],stats)
	return {"normal":normal,"occupied":occupied,"stats":stats}

static func _evaluate(m: Dictionary,confirmed_waypoints: Array,v2_destinations: Array,protected: Array,approved_hub_services: Array,stats: Dictionary) -> Dictionary:
	var zone_id: String=m.zoneId
	var seed: int=m.seed
	var extra:=protected.duplicate(true)
	var is_hub: bool=not World.get_hub(zone_id).is_empty()
	if is_hub:
		var services:=HubServices.project(zone_id,seed,approved_hub_services,protected)
		if services.is_empty():
			return _fail("hub_service_layout")
		for mount in services.mounts:
			extra.append({"id":"mount/"+mount.serviceId,"kind":"service","rect":mount.footprint})
	elif not approved_hub_services.is_empty():
		return _fail("hub_only")
	# Only members and extra footprints obstruct walking. The other layers
	# of the reservation index are placement constraints, not walls.
	if extra.size()>4096: return _fail("reservations")
	var blocked := {}
	var ids := {}
	for row in extra:
		if not row is Dictionary or not Rules.ascii_id(row.get("id"),128) or ids.has(row.id) or row.get("kind") not in Index.EXTRA_KINDS or not row.get("rect") is Rect2i:
			return _fail("reservations")
		var rect: Rect2i=row.rect
		if not Index._rect_valid(m,rect): return _fail("reservations")
		ids[row.id]=true
		for y in range(rect.position.y,rect.end.y):
			for x in range(rect.position.x,rect.end.x):
				var pos := Vector2i(x,y)
				if not Index._floor(m,pos): return _fail("reservations")
				blocked[pos]=true
	for pack in m.packs:
		for member in pack.members:
			blocked[_point(member)]=true
	var waypoint:=_point(m.waypoint)
	if blocked.has(waypoint):
		return _fail("waypoint_occupied")
	# Stone has no physical footprint in this fixture; count cardinal clearance.
	var approach_cells: Array[Dictionary]=[]
	for d in [Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT]:
		var p: Vector2i=waypoint+d
		if Index._floor(m,p) and not blocked.has(p):
			approach_cells.append({"x":p.x,"y":p.y})
	if approach_cells.is_empty():
		return _fail("no_clear_contact")
	if not Index.Fixture.audit(m).get("valid",false): return _fail("reservations")
	var tree := _search(m,waypoint,blocked)
	stats.searches=int(stats.get("searches",0))+1
	var path := _entry(tree,_point(m.entrance),waypoint)
	if path.is_empty():
		return _fail("entry_path")
	var gates: Array[Dictionary]=[]
	for g in m.gates:
		if World.gate(g.toZone,zone_id).get("id","")!=g.returnGateId:
			return _fail("reciprocal")
		var to_gate:=_gate(tree,waypoint,_point(g))
		if to_gate.is_empty():
			return _fail("return_path")
		var back:=to_gate.duplicate(true)
		back.reverse()
		gates.append({"gateId":g.gateId,"toZone":g.toZone,"toGate":to_gate,"fromGate":back})
	var old:=Legacy.for_zone(zone_id) if not is_hub else {}
	var id: String=m.waypoint.id
	if id!="waypoint/"+zone_id:
		return _fail("identity")
	return {"ok":true,"waypointId":id,"zoneId":zone_id,"seed":seed,"cell":m.waypoint.duplicate(true),"pathFromEntrance":path,"contactCells":approach_cells,"gatePaths":gates,"legacyDestinationSupported":old.get("destinationSupported",false),"confirmedDiscovered":id in confirmed_waypoints,"v2CapabilityConfirmed":id in v2_destinations,"requiresAuthority":true,"travelAllowed":false,"runtimeEnabled":false}

# Single cardinal BFS. The predecessor gives the legacy waypoint -> gate
# tie-break. Reversing that path for the entrance would change some ties.
static func _search(m: Dictionary, stone: Vector2i, blocked: Dictionary) -> Dictionary:
	var queue: Array[Vector2i]=[stone]
	var tree := {stone:{"parent":stone,"depth":0}}
	var cursor := 0
	while cursor<queue.size():
		var p := queue[cursor]
		cursor+=1
		var depth: int=tree[p].depth+1
		for step in Secret.DIRS:
			var q: Vector2i=p+step
			if tree.has(q) or blocked.has(q) or not Index._floor(m,q): continue
			tree[q]={"parent":p,"depth":depth}
			queue.append(q)
	return tree

static func _entry(tree: Dictionary,p: Vector2i,stone: Vector2i) -> Array[Dictionary]:
	var path: Array[Dictionary]=[]
	if not tree.has(p): return path
	while p!=stone:
		path.append({"x":p.x,"y":p.y})
		# First decreasing neighbour in the same order as forward BFS.
		for step in Secret.DIRS:
			var q: Vector2i=p+step
			if tree.has(q) and tree[q].depth<tree[p].depth:
				p=q
				break
	path.append({"x":p.x,"y":p.y})
	return path

static func _gate(tree: Dictionary,stone: Vector2i,p: Vector2i) -> Array[Dictionary]:
	var path: Array[Dictionary]=[]
	if not tree.has(p): return path
	while p!=stone:
		path.append({"x":p.x,"y":p.y})
		p=tree[p].parent
	path.append({"x":p.x,"y":p.y})
	path.reverse()
	return path
