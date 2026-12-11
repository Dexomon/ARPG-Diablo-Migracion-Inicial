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
	var index:=Index.build(m,extra,true)
	if index.is_empty():
		return _fail("reservations")
	var blocked: Dictionary={}
	for cell in index.cells:
		for owner in index.cells[cell]:
			if owner.kind in Index.EXTRA_KINDS or owner.kind=="member":
				blocked[cell]=true
	var waypoint:=_point(m.waypoint)
	if blocked.has(waypoint):
		return _fail("waypoint_occupied")
	# Stone has no physical footprint in this fixture; count cardinal clearance.
	var approach_cells: Array[Dictionary]=[]
	for d in [Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT]:
		var p: Vector2i=waypoint+d
		if Index._floor(index,p) and not blocked.has(p):
			approach_cells.append({"x":p.x,"y":p.y})
	if approach_cells.is_empty():
		return _fail("no_clear_contact")
	var path:=Secret._path(m,_point(m.entrance),waypoint,blocked)
	if path.is_empty():
		return _fail("entry_path")
	var gates: Array[Dictionary]=[]
	for g in m.gates:
		if World.gate(g.toZone,zone_id).get("id","")!=g.returnGateId:
			return _fail("reciprocal")
		var to_gate:=Secret._path(m,waypoint,_point(g),blocked)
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
