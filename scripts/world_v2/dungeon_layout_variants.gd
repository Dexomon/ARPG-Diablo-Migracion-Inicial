extends RefCounted
const Data = preload("dungeon_layout_variants_layout_data.gd")
const Generator = preload("res://scripts/dungeons/dungeon_generator.gd")
const Validator = preload("res://scripts/dungeons/dungeon_validator.gd")
const Catalog = preload("res://scripts/dungeons/dungeon_catalog.gd")
const Variants = preload("res://scripts/world_v2/dungeon_variants/dungeon_variants.gd")
const VERSION := "edran-dungeon-layout-variant-1"

static func get_spec(id: String)->Dictionary:
	for row in Data.DATA:
		if row.id==id:
			return row.duplicate(true)
	return {}

static func _rank(seed: int,key: String)->int:
	var h:=2166136261
	for b in ("%d|%s"%[seed,key]).to_utf8_buffer():
		h=((h^b)*16777619)&4294967295
	return h

static func _find(parents: Array[int],i: int)->int:
	while parents[i]!=i:
		i=parents[i]
	return i

## New version, preserves original room sizes, spawn IDs, profiles and local
## offsets. Never pass candidate layout to DungeonRun/Validator v1.
static func generate(id: String,seed: int,level: int,difficulty: int)->Dictionary:
	var spec:=get_spec(id)
	if spec.is_empty() or level<spec.minLevel:
		return {}
	var source:=Generator.generate(spec.activityId,seed,level,difficulty)
	if source.is_empty() or not Validator.validate(source):
		return {}
	var meta:=Catalog.get_activity(spec.activityId)
	var stride:int=meta.maxRoomSize+4
	var count:int=meta.roomCount
	var m: Dictionary=source.duplicate(true)
	m.version=VERSION
	m.tiles=[]
	var shifts: Array[Vector2i]=[]
	for y in range(m.height):
		var row: Array=[]
		row.resize(m.width)
		row.fill(1)
		m.tiles.append(row)
	for i in range(count):
		var old: Dictionary=source.rooms[i]
		var slot: int=spec.slots[i]
		var gy:=int(i/3)
		var gx:=2-i%3 if gy%2 else i%3
		var delta:=Vector2i((slot%3-gx)*stride,(int(slot/3)-gy)*stride)
		shifts.append(delta)
		var room: Dictionary=m.rooms[i]
		room.x=old.x+delta.x
		room.y=old.y+delta.y
		for y in range(room.y,room.y+room.height):
			for x in range(room.x,room.x+room.width):
				m.tiles[y][x]=0
	m.entrance=Generator._point(Generator._center(m.rooms.front()))
	m.exit=Generator._point(Generator._center(m.rooms.back()))
	for s in m.spawns:
		var found:=false
		for i in range(count):
			var room: Dictionary=source.rooms[i]
			if Rect2i(room.x,room.y,room.width,room.height).has_point(Vector2i(s.x,s.y)):
				s.x+=shifts[i].x
				s.y+=shifts[i].y
				found=true
				break
		if not found:
			return {}
	var edges: Array[Dictionary]=[]
	var parents: Array[int]=[]
	for i in range(count):
		parents.append(i)
		for j in range(i+1,count):
			var a:int=spec.slots[i]
			var b:int=spec.slots[j]
			var dx:=absi(a%3-b%3)
			var dy:=absi(int(a/3)-int(b/3))
			if dx+dy==1:
				var preferred:bool=(spec.axisPreference=="horizontal" and dx==1) or (spec.axisPreference=="vertical" and dy==1)
				edges.append({"i":i,"j":j,"bias":0 if preferred else 1,"rank":_rank(seed,"%s/%d/%d"%[id,i,j])})
	edges.sort_custom(func(a: Dictionary,b: Dictionary)->bool:
		if a.bias!=b.bias:
			return a.bias<b.bias
		if a.rank!=b.rank:
			return a.rank<b.rank
		return a.i<b.i if a.i!=b.i else a.j<b.j)
	var links: Array[Dictionary]=[]
	var extra: Array[Dictionary]=[]
	for e in edges:
		var a:=_find(parents,e.i)
		var b:=_find(parents,e.j)
		if a!=b:
			parents[b]=a
			links.append(e)
		else:
			extra.append(e)
	if links.size()!=count-1:
		return {}
	for i in range(mini(spec.extraLinks,extra.size())):
		links.append(extra[i])
	var projected_links: Array[Dictionary]=[]
	for e in links:
		var a:=Generator._center(m.rooms[e.i])
		var b:=Generator._center(m.rooms[e.j])
		var bend:=Vector2i(b.x,a.y) if _rank(seed,"%s/bend/%d/%d"%[id,e.i,e.j])%2==0 else Vector2i(a.x,b.y)
		Generator._carve_line(m.tiles,a,bend)
		Generator._carve_line(m.tiles,bend,b)
		projected_links.append({"from":m.rooms[e.i].id,"to":m.rooms[e.j].id})
	var floor_count:=0
	for y in range(m.height):
		for x in range(m.width):
			if m.tiles[y][x]==0:
				if x==0 or y==0 or x==m.width-1 or y==m.height-1:
					return {}
				floor_count+=1
	var visited:=Validator._reachable(m.tiles,Vector2i(m.width,m.height),Vector2i(m.entrance.x,m.entrance.y))
	if visited.size()!=floor_count or not visited.has(Vector2i(m.exit.x,m.exit.y)):
		return {}
	var occupied: Dictionary={Vector2i(m.entrance.x,m.entrance.y):true,Vector2i(m.exit.x,m.exit.y):true}
	for s in m.spawns:
		var p:=Vector2i(s.x,s.y)
		if occupied.has(p) or not visited.has(p):
			return {}
		occupied[p]=true
	var main:=Variants._path(m,Vector2i(m.entrance.x,m.entrance.y),Vector2i(m.exit.x,m.exit.y))
	if main.is_empty() or m.tiles==source.tiles:
		return {}
	var back:=main.duplicate(true)
	back.reverse()
	return {"version":VERSION,"variantId":id,"layout":m,"links":projected_links,"mainPath":main,"returnPath":back,"returnZone":spec.returnZone,"floorCount":floor_count,"cycleRank":links.size()-count+1,"runtimeEnabled":false}

static func validate(candidate: Dictionary)->bool:
	if candidate.get("version")!=VERSION or typeof(candidate.get("variantId"))!=TYPE_STRING or typeof(candidate.get("layout"))!=TYPE_DICTIONARY:
		return false
	var m: Dictionary=candidate.layout
	for key in ["seed","level","difficultyIndex"]:
		if typeof(m.get(key))!=TYPE_INT:
			return false
	var expected:=generate(candidate.variantId,m.seed,m.level,m.difficultyIndex)
	return not expected.is_empty() and candidate==expected
