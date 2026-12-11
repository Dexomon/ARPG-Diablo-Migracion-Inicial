extends RefCounted
const World = preload("res://scripts/world_v2/world_catalog.gd")
const Sites = preload("res://scripts/open_world_content/catalog.gd")
const Rules = preload("res://scripts/activities/activity_rules.gd")
# Existing A mappings at #270 (no source quantities, receipt IDs or effect rules).
const SITE_KINDS := {"buried":"ruin","healing":"shelter","power":"secret","wandering_merchant":"enclave"}

static func references() -> Array[Dictionary]:
	var out: Array[Dictionary]=[]
	for region in World.list_regions():
		var mapping := {}
		for kind in SITE_KINDS:
			var ids: Array[String]=[]
			for site in Sites.list_for_zone(region.id):
				if site.kind==SITE_KINDS[kind]:
					ids.append(site.id)
			mapping[kind]=ids
		out.append({"zoneId":region.id,"siteReferences":mapping,"guardedChestRequiresEvent":true,"runtimeEnabled":false})
	return out

static func _valid_grid(m: Dictionary) -> bool:
	if m.get("version")!="edran-world-v2-layout-1" or not Rules.integer(m.get("width"),3,512) or not Rules.integer(m.get("height"),3,512) or not Rules.integer(m.get("seed"),0,Rules.MAX_SEED):
		return false
	if typeof(m.get("zoneId"))!=TYPE_STRING or World.get_region(m.zoneId).is_empty() or typeof(m.get("tiles"))!=TYPE_ARRAY or m.tiles.size()!=m.height:
		return false
	for row in m.tiles:
		if typeof(row)!=TYPE_ARRAY or row.size()!=m.width:
			return false
		for v in row:
			if not Rules.integer(v,0,1):
				return false
	for k in ["sites","gates","routes","packs"]:
		if typeof(m.get(k))!=TYPE_ARRAY or m[k].size()>4096:
			return false
	return typeof(m.get("guardian"))==TYPE_DICTIONARY

static func _cell(m: Dictionary,v: Variant) -> Vector2i:
	if typeof(v)!=TYPE_DICTIONARY or not Rules.integer(v.get("x"),1,m.width-2) or not Rules.integer(v.get("y"),1,m.height-2):
		return Vector2i(-1,-1)
	return Vector2i(v.x,v.y)

static func _floor(m: Dictionary,p: Vector2i) -> bool:
	return p.x>0 and p.y>0 and p.x<m.width-1 and p.y<m.height-1 and m.tiles[p.y][p.x]==0

static func _reserve(blocked: Dictionary,p: Vector2i,r: int) -> void:
	for dy in range(-r,r+1):
		for dx in range(-r,r+1):
			blocked[p+Vector2i(dx,dy)]=true

## A supplies confirmed site eligibility, discovered secret IDs, quest cells,
## and guarded-chest event anchors. No new event or receipt is created.
static func project(m: Dictionary, accessible_sites: Array, discovered_sites: Array, protected_cells: Array, guarded_events: Array) -> Dictionary:
	if not _valid_grid(m) or accessible_sites.size()>12 or discovered_sites.size()>12 or protected_cells.size()>m.width*m.height:
		return {}
	var max_events:=10 if World.get_region(m.zoneId).kind=="field" else 4
	if guarded_events.size()>max_events:
		return {}
	var blocked: Dictionary={}
	var site_cells: Dictionary={}
	var site_ids: Dictionary={}
	for v in [m.get("entrance"),m.get("waypoint")]+m.gates+([m.guardian] if not m.guardian.is_empty() else []):
		var p:=_cell(m,v)
		if not _floor(m,p):
			return {}
		_reserve(blocked,p,2)
	for route in m.routes:
		if typeof(route)!=TYPE_DICTIONARY or typeof(route.get("points"))!=TYPE_ARRAY:
			return {}
		for v in route.points:
			var p:=_cell(m,v)
			if not _floor(m,p):
				return {}
			_reserve(blocked,p,1)
	for pack in m.packs:
		if typeof(pack)!=TYPE_DICTIONARY or typeof(pack.get("members"))!=TYPE_ARRAY:
			return {}
		for v in pack.members:
			var p:=_cell(m,v)
			if not _floor(m,p):
				return {}
			blocked[p]=true
	for v in protected_cells:
		var p:=_cell(m,v)
		if not _floor(m,p):
			return {}
		blocked[p]=true
	for v in m.sites:
		var p:=_cell(m,v)
		if not _floor(m,p) or typeof(v.get("siteId"))!=TYPE_STRING or site_ids.has(v.siteId) or site_cells.has(p):
			return {}
		var site:=Sites.get_site(v.siteId)
		if site.is_empty() or site.zoneId!=m.zoneId:
			return {}
		site_ids[v.siteId]={"cell":p,"kind":site.kind}
		site_cells[p]=true
	var out: Array[Dictionary]=[]
	var omitted: Array[String]=[]
	var used: Dictionary={}
	for kind in SITE_KINDS:
		var choices: Array[String]=[]
		for id in site_ids:
			var row:Dictionary=site_ids[id]
			if row.kind!=SITE_KINDS[kind] or id not in accessible_sites or (kind=="power" and id not in discovered_sites):
				continue
			if not blocked.has(row.cell) and not used.has(row.cell):
				choices.append(id)
		choices.sort()
		if choices.is_empty():
			# Do not advertise undiscovered secret information.
			if kind!="power":
				omitted.append(kind)
			continue
		var id: String=choices[(m.seed+out.size()*17)%choices.size()]
		var cell: Vector2i=site_ids[id].cell
		used[cell]=true
		out.append({"kind":kind,"siteId":id,"x":cell.x,"y":cell.y,"requiresAuthority":true})
	var event_ids: Dictionary={}
	var anchors: Dictionary={}
	for event in guarded_events:
		var p:=_cell(m,event)
		if not _floor(m,p) or event.get("zoneId")!=m.zoneId or event.get("eventKind")!="guarded_chest" or not Rules.ascii_id(event.get("eventId"),80):
			return {}
		if event_ids.has(event.eventId):
			return {}
		event_ids[event.eventId]=true
		anchors[p]=true
	for event in guarded_events:
		var anchor:=_cell(m,event)
		var cell:=Vector2i(-1,-1)
		for radius in range(1,4):
			for dy in range(-radius,radius+1):
				for dx in range(-radius,radius+1):
					if maxi(absi(dx),absi(dy))!=radius:
						continue
					var p:=anchor+Vector2i(dx,dy)
					if cell.x<0 and _floor(m,p) and not blocked.has(p) and not used.has(p) and not site_cells.has(p) and not anchors.has(p):
						# Adjacent cardinal connection to the free floor, not a wall pocket.
						for d in [Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT]:
							if _floor(m,p+d) and not blocked.has(p+d):
								cell=p
								break
			if cell.x>=0:
				break
		if cell.x<0:
			omitted.append("guarded_chest")
			continue
		used[cell]=true
		out.append({"kind":"guarded_chest","eventId":event.eventId,"x":cell.x,"y":cell.y,"requiresAuthority":true})
	return {"version":"edran-regional-site-projection-1","zoneId":m.zoneId,"placements":out,"omittedKinds":omitted,"runtimeEnabled":false}
