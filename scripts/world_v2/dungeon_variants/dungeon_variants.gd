extends RefCounted
const Data = preload("variant_data.gd")
const Catalog = preload("res://scripts/dungeons/dungeon_catalog.gd")
const Generator = preload("res://scripts/dungeons/dungeon_generator.gd")
const Validator = preload("res://scripts/dungeons/dungeon_validator.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")

static func get_variant(id: String)->Dictionary:
	for row in Data.DATA:
		if row.id==id:
			return row.duplicate(true)
	return {}

static func _center(room: Dictionary)->Vector2i:
	return Vector2i(room.x+(room.width>>1),room.y+(room.height>>1))

static func _point(p: Vector2i)->Dictionary:
	return {"x":p.x,"y":p.y}

static func _path(m: Dictionary,start: Vector2i,goal: Vector2i)->Array[Dictionary]:
	var q: Array[Vector2i]=[start]
	var prev: Dictionary={start:start}
	var cursor:=0
	while cursor<q.size():
		var p:=q[cursor]
		cursor+=1
		if p==goal:
			var out: Array[Dictionary]=[]
			while p!=start:
				out.push_front(_point(p))
				p=prev[p]
			out.push_front(_point(start))
			return out
		for delta in [Vector2i.UP,Vector2i.RIGHT,Vector2i.DOWN,Vector2i.LEFT]:
			var n: Vector2i=p+delta
			if n.x>0 and n.y>0 and n.x<m.width-1 and n.y<m.height-1 and m.tiles[n.y][n.x]==0 and not prev.has(n):
				prev[n]=p
				q.append(n)
	return []

## Canonical geometry stays unchanged; branches are optional detours on existing floor.
static func generate(id: String,seed: int,level: int,difficulty: int)->Dictionary:
	var spec:=get_variant(id)
	if spec.is_empty() or level<spec.minLevel:
		return {}
	var m:=Generator.generate(spec.activityId,seed,level,difficulty)
	if m.is_empty() or not Validator.validate(m):
		return {}
	var start:=Vector2i(m.entrance.x,m.entrance.y)
	var goal:=Vector2i(m.exit.x,m.exit.y)
	var main:=_path(m,start,goal)
	if main.is_empty():
		return {}
	var occupied := {start:true,goal:true}
	for s in m.spawns:
		occupied[Vector2i(s.x,s.y)]=true
	var main_cells: Dictionary={}
	for p in main:
		main_cells[Vector2i(p.x,p.y)]=true
	var options: Array[Vector2i]=[]
	for i in range(1,m.rooms.size()-1):
		var room: Dictionary=m.rooms[i]
		for y in range(room.y+1,room.y+room.height-1):
			for x in range(room.x+1,room.x+room.width-1):
				var p:=Vector2i(x,y)
				if not occupied.has(p) and not main_cells.has(p):
					options.append(p)
	if options.is_empty():
		return {}
	var index: int=seed%options.size()
	if spec.branchPreference=="farthest":
		index=options.size()-1-index
	elif spec.branchPreference=="middle":
		index=(index+(options.size()>>1))%options.size()
	var target:=options[index]
	var branch:=_path(m,start,target)
	if branch.is_empty():
		return {}
	var back:=main.duplicate(true)
	back.reverse()
	return {"version":"edran-dungeon-variant-1","variant":spec,"layout":m,"mainPath":main,"returnPath":back,"optionalDetour":branch,"objective":{"kind":spec.objective,"point":_point(target),"requiresAuthority":true},"returnZone":spec.returnZone,"travelAllowed":false,"fixture":true}

static func validate_catalog()->bool:
	var seen: Dictionary={}
	for row in Data.DATA:
		if seen.has(row.id) or Catalog.get_activity(row.activityId).is_empty() or World.get_region(row.returnZone).get("actIndex",-1)!=row.act:
			return false
		seen[row.id]=true
	return seen.size()==15
