extends RefCounted
const Data = preload("entrance_data.gd")
const Index = preload("res://scripts/world_v2/reservation_index/reservation_index.gd")
const Travel = preload("res://scripts/world_v2/cross_act_travel/cross_act_travel.gd")
const Crypt = preload("res://scripts/world_v2/sealed_crypts/sealed_crypts.gd")
const Secret = preload("res://scripts/world_v2/secret_candidates/secret_routes.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")
const Rules = preload("res://scripts/activities/activity_rules.gd")

static func get_spec(id: String)->Dictionary:
	for row in Data.DATA:
		if row.id==id:
			return row.duplicate(true)
	return {}

static func _point(row: Dictionary)->Vector2i:
	return Vector2i(row.x,row.y)

## Canonical route/door reservations remain walkable; exclude occupied
## members and caller-supplied footprints.
static func _external_blocks(index: Dictionary)->Dictionary:
	var blocked: Dictionary={}
	for p in index.cells:
		for row in index.cells[p]:
			if row.kind in Index.EXTRA_KINDS or row.kind=="member":
				blocked[p]=true
				break
	return blocked

static func _fallback(zone: String)->Dictionary:
	return {"available":false,"fallbackZoneId":zone,"travelAllowed":false,"runtimeEnabled":false}

static func project(id: String,seed: int,level: int,contexts: Dictionary,accessible: Array,protected_by_zone: Dictionary,crypt_evidence: Dictionary={})->Dictionary:
	var spec:=get_spec(id)
	if spec.is_empty() or not Rules.integer(seed,0,Rules.MAX_SEED) or not Rules.integer(level,1,70) or spec.zoneId not in accessible or protected_by_zone.size()>35:
		return {}
	var m:=Travel._layout(spec.zoneId,seed,contexts)
	if m.is_empty():
		return {}
	var protected: Variant=protected_by_zone.get(spec.zoneId,[])
	if typeof(protected)!=TYPE_ARRAY:
		return {}
	var idx:=Index.build(m,protected,true)
	if idx.is_empty():
		return {}
	var blocked:=_external_blocks(idx)
	if spec.kind=="sealed_crypt":
		if crypt_evidence.get("accessibleZones",[])!=accessible:
			return {}
		var extra: Array[Dictionary]=[]
		for p in blocked:
			extra.append({"x":p.x,"y":p.y})
		var candidate:=Crypt.project(m,crypt_evidence,extra)
		if candidate.is_empty() or candidate.id!=spec.cryptId:
			return _fallback(spec.zoneId)
		if blocked.has(_point(candidate.approach.back())):
			return _fallback(spec.zoneId)
		return {"available":true,"id":id,"kind":spec.kind,"zoneId":spec.zoneId,"siteId":candidate.siteId,"entry":candidate.approach.back(),"approach":candidate.approach,"returnApproach":candidate.returnApproach,"dungeon":candidate.dungeon,"requiresAuthority":true,"travelAllowed":false,"runtimeEnabled":false}
	var options: Array[String]=[]
	for neighbor in World.neighbors(spec.zoneId):
		if neighbor in accessible and World.get_region(neighbor).get("actIndex",-1)==spec.act:
			options.append(neighbor)
	for i in range(options.size()):
		var from: String=options[(i+seed%options.size())%options.size()]
		var gate:=World.gate(from,spec.zoneId)
		var link:=Travel.edge(from,spec.zoneId,gate.id,seed,level,accessible,contexts)
		if link.is_empty() or not link.geometryComplete:
			continue
		var source:=Travel._layout(from,seed,contexts)
		var external: Variant=protected_by_zone.get(from,[])
		if typeof(external)!=TYPE_ARRAY:
			return {}
		var source_index:=Index.build(source,external,true)
		if source_index.is_empty():
			continue
		var a:=Secret._path(source,_point(source.entrance),_point(link.departure),_external_blocks(source_index))
		var b:=Secret._path(m,_point(link.arrival),_point(m.waypoint),blocked)
		if a.is_empty() or b.is_empty():
			continue
		var back:=a.duplicate(true)
		back.reverse()
		var exit:=b.duplicate(true)
		exit.reverse()
		return {"available":true,"id":id,"kind":spec.kind,"zoneId":spec.zoneId,"sourceZoneId":from,"gate":link,"approach":a,"arrivalToWaypoint":b,"waypointToExit":exit,"returnApproach":back,"requiresAuthority":true,"travelAllowed":false,"runtimeEnabled":false}
	return _fallback(spec.zoneId)
