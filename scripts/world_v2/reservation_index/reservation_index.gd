extends RefCounted
## Internal grid index. A and D own real placement/physics; no nodes or rewards.
const Fixture = preload("res://scripts/world_v2/integration_fixtures/world_fixture.gd")
const Hubs = preload("res://scripts/world_v2/layout/hub_links/hub_layout.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")
const Rules = preload("res://scripts/activities/activity_rules.gd")
const VERSION := "edran-reservation-index-1"
const EXTRA_KINDS := ["mission","event","treasure","service","model","actor","placement"]

static func _floor(m: Dictionary,p: Vector2i)->bool:
	return p.x>0 and p.y>0 and p.x<m.width-1 and p.y<m.height-1 and m.tiles[p.y][p.x]==0

static func _point(row: Dictionary)->Vector2i:
	return Vector2i(row.x,row.y)

static func _mark(index: Dictionary,p: Vector2i,kind: String,owner: String)->void:
	if not _floor(index,p):
		return
	if not index.cells.has(p):
		index.cells[p]=[]
	var ref: Dictionary={"kind":kind,"owner":owner}
	if ref not in index.cells[p]:
		index.cells[p].append(ref)

static func _square(index: Dictionary,p: Vector2i,radius: int,kind: String,owner: String)->void:
	for y in range(-radius,radius+1):
		for x in range(-radius,radius+1):
			_mark(index,p+Vector2i(x,y),kind,owner)

static func _rect_valid(index: Dictionary,rect: Rect2i)->bool:
	return rect.size.x>0 and rect.size.y>0 and rect.size.x<=index.width-2 and rect.size.y<=index.height-2 and rect.position.x>0 and rect.position.y>0 and rect.position.x<=index.width-1-rect.size.x and rect.position.y<=index.height-1-rect.size.y

## Exact canonical layout only; include_members=false is an alternate fresh
## population design, NEVER a way to ignore live enemies in a real visit.
static func build(m: Dictionary,extra: Array=[],include_members: bool=true)->Dictionary:
	if m.get("version")!="edran-world-v2-layout-1" or typeof(m.get("zoneId"))!=TYPE_STRING or not Rules.integer(m.get("seed"),0,Rules.MAX_SEED) or not Rules.integer(m.get("width"),3,512) or not Rules.integer(m.get("height"),3,512) or not Rules.integer(m.get("level"),1,70) or not Rules.integer(m.get("difficultyIndex"),0,3) or extra.size()>4096:
		return {}
	var canonical: Dictionary={}
	if not World.get_hub(m.zoneId).is_empty():
		canonical=Hubs.generate_hub(m.zoneId,m.seed)
	else:
		canonical=Fixture.layout(m.zoneId,m.seed,m.level,m.difficultyIndex)
	if canonical.is_empty() or canonical!=m or not Fixture.audit(m).get("valid",false):
		return {}
	var index: Dictionary={"version":VERSION,"zoneId":m.zoneId,"seed":m.seed,"width":m.width,"height":m.height,"tiles":m.tiles.duplicate(true),"cells":{},"extraIds":{},"includesMembers":include_members,"alternativeFreshPopulation":not include_members,"runtimeEnabled":false}
	_square(index,_point(m.entrance),3,"entrance","entrance/"+m.zoneId)
	for g in m.gates:
		_square(index,_point(g),3,"gate",g.gateId)
	_square(index,_point(m.waypoint),2,"waypoint",m.waypoint.id)
	for s in m.sites:
		_square(index,_point(s),1,"site",s.siteId)
	for route in m.routes:
		for p in route.points:
			_square(index,_point(p),1,"route",route.id)
	if not m.guardian.is_empty():
		_square(index,_point(m.guardian),3,"guardian",m.guardian.creatureId)
	if include_members:
		for pack in m.packs:
			for row in pack.members:
				_mark(index,_point(row),"member",row.id)
	# Protected footprints may intentionally overlap existing reservations
	# (e.g. a mission site); retain all owners, never erase earlier layers.
	for row in extra:
		if typeof(row)!=TYPE_DICTIONARY or not Rules.ascii_id(row.get("id"),128) or index.extraIds.has(row.id) or row.get("kind") not in EXTRA_KINDS or typeof(row.get("rect"))!=TYPE_RECT2I:
			return {}
		var rect: Rect2i=row.rect
		if not _rect_valid(index,rect):
			return {}
		for y in range(rect.position.y,rect.end.y):
			for x in range(rect.position.x,rect.end.x):
				if not _floor(index,Vector2i(x,y)):
					return {}
		index.extraIds[row.id]=true
		for y in range(rect.position.y,rect.end.y):
			for x in range(rect.position.x,rect.end.x):
				_mark(index,Vector2i(x,y),row.kind,row.id)
	return index

## Query built index only. Results internal: may include undiscovered site IDs.
static func query(index: Dictionary,rect: Rect2i)->Dictionary:
	if index.get("version")!=VERSION or not _rect_valid(index,rect):
		return {"ok":false,"reason":"bounds_or_index","wallCells":0,"reservedCells":0,"owners":[]}
	var wall:=0
	var blocked:=0
	var owners: Array[Dictionary]=[]
	for y in range(rect.position.y,rect.end.y):
		for x in range(rect.position.x,rect.end.x):
			var p:=Vector2i(x,y)
			if not _floor(index,p):
				wall+=1
			elif index.cells.has(p):
				blocked+=1
				for ref in index.cells[p]:
					if ref not in owners:
						owners.append(ref.duplicate(true))
	return {"ok":wall==0 and blocked==0,"wallCells":wall,"reservedCells":blocked,"owners":owners,"reason":"clear" if wall==0 and blocked==0 else "occupied"}

## Local candidate index only; atomic after full rectangle validation.
## Caller can duplicate(true) first for independent alternative placement.
static func reserve_candidate(index: Dictionary,id: String,rect: Rect2i,kind: String="placement")->bool:
	if index.get("version")!=VERSION or not Rules.ascii_id(id,128) or kind not in EXTRA_KINDS or index.extraIds.has(id) or not query(index,rect).ok:
		return false
	index.extraIds[id]=true
	for y in range(rect.position.y,rect.end.y):
		for x in range(rect.position.x,rect.end.x):
			_mark(index,Vector2i(x,y),kind,id)
	return true

static func free_cells(index: Dictionary)->Array[Vector2i]:
	var out: Array[Vector2i]=[]
	if index.get("version")!=VERSION:
		return out
	for y in range(1,index.height-1):
		for x in range(1,index.width-1):
			var p:=Vector2i(x,y)
			if _floor(index,p) and not index.cells.has(p):
				out.append(p)
	return out
