extends RefCounted
const Data = preload("service_references.gd")
const Index = preload("res://scripts/world_v2/reservation_index/reservation_index.gd")
const Hubs = preload("res://scripts/world_v2/layout/hub_links/hub_layout.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")
const Services = preload("res://scripts/interior_core/service_catalog.gd")
const Campaign = preload("res://scripts/campaign_core/campaign_catalog.gd")
const Secret = preload("res://scripts/world_v2/secret_candidates/secret_routes.gd")
const Rules = preload("res://scripts/activities/activity_rules.gd")

static func _point(p: Vector2i)->Dictionary:
	return {"x":p.x,"y":p.y}

## Approved references only, not a new service catalog or NPC relocation.
static func project(hub_id: String,seed: int,approved_services: Array,protected: Array=[])->Dictionary:
	var hub:=World.get_hub(hub_id)
	if hub.is_empty() or approved_services.size()>9 or not Rules.integer(seed,0,Rules.MAX_SEED):
		return {}
	var m:=Hubs.generate_hub(hub_id,seed)
	var idx:=Index.build(m,protected,true)
	if idx.is_empty():
		return {}
	var seen: Dictionary={}
	for id in approved_services:
		if typeof(id)!=TYPE_STRING or id not in Data.DATA.serviceIds or seen.has(id):
			return {}
		seen[id]=true
	var mounts: Array[Dictionary]=[]
	var blocked: Dictionary={}
	for p in idx.cells:
		for row in idx.cells[p]:
			if row.kind in Index.EXTRA_KINDS:
				blocked[p]=true
	var entrance:=Vector2i(m.entrance.x,m.entrance.y)
	var stone:=Vector2i(m.waypoint.x,m.waypoint.y)
	var targets: Array[Vector2i]=[stone]
	for gate in m.gates:
		targets.append(Vector2i(gate.x,gate.y))
	for i in range(Data.DATA.serviceIds.size()):
		var service_id: String=Data.DATA.serviceIds[i]
		if service_id not in approved_services:
			continue
		var service:=Services.get_service(service_id)
		var npc:=Campaign.npc(service.get("npcId",""))
		if service.is_empty() or npc.is_empty():
			return {}
		var sector_index:=int(i/3)
		var sector: Dictionary=m.sectors[sector_index]
		var base:=Vector2i(sector.x-6+5*(i%3),sector.y+(8 if sector_index==1 else -10))
		var rect:=Rect2i(base,Vector2i(3,3))
		if not Index.query(idx,rect).ok:
			return {}
		var trial:=blocked.duplicate()
		for y in range(rect.position.y,rect.end.y):
			for x in range(rect.position.x,rect.end.x):
				trial[Vector2i(x,y)]=true
		var contact:=base+Vector2i(1,-1 if sector_index==1 else 3)
		var points:=targets.duplicate()
		points.append(contact)
		for target in points:
			if Secret._path(m,entrance,target,trial).is_empty():
				return {}
		if not Index.reserve_candidate(idx,"mount/"+service_id,rect,"service"):
			return {}
		blocked=trial
		targets.append(contact)
		var art_id: String=""
		for row in Data.DATA.artRows:
			if row.act==hub.actIndex and row.serviceId==service_id:
				art_id=row.artId
		mounts.append({"serviceId":service_id,"npcId":npc.id,"legacyZoneId":npc.zoneId,"sectorId":sector.id,"footprint":rect,"interactionCell":_point(contact),"artId":art_id,"requiresAuthority":true})
	var gate_paths: Array[Dictionary]=[]
	for gate in m.gates:
		var path:=Secret._path(m,entrance,Vector2i(gate.x,gate.y),blocked)
		if path.is_empty():
			return {}
		gate_paths.append({"gateId":gate.gateId,"path":path})
	for mount in mounts:
		var p: Dictionary=mount.interactionCell
		mount["approach"]=Secret._path(m,entrance,Vector2i(p.x,p.y),blocked)
	var waypoint_path:=Secret._path(m,entrance,stone,blocked)
	if waypoint_path.is_empty():
		return {}
	return {"hubId":hub_id,"seed":seed,"mounts":mounts,"gatePaths":gate_paths,"waypointPath":waypoint_path,"requiresAuthority":true,"runtimeEnabled":false}
