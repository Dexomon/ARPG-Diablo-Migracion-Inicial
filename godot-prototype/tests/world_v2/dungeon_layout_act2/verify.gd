extends RefCounted
const V1 = preload("res://scripts/dungeons/dungeon_validator.gd")
const Core = preload("res://scripts/world_v2/dungeon_layout_act2/tunnels.gd")
const Rooms = preload("res://scripts/world_v2/dungeon_room_encounters/room_encounters.gd")
var errors := 0

func check(ok: bool, label: String) -> void:
	if not ok:
		errors += 1
		push_error(label)

func _hash(m: Dictionary) -> int:
	var h := 2166136261
	for row in m.tiles:
		for cell in row:
			h = ((h^int(cell))*16777619)&4294967295
	return h

func _visit(c: Dictionary) -> void:
	var path: Array = c.visitPath
	var m: Dictionary = c.layout
	check(path.front()==m.entrance and path.back()==m.exit and c.guardian.cell in path,"visit")
	var back := path.duplicate(true)
	back.reverse()
	check(back==c.returnPath and c.returnZone==c.base.returnZone,"reciprocal")
	var p := Core.at(path.front())
	for i in range(1,path.size()):
		var q := Core.at(path[i])
		var d := (q-p).abs()
		check(d.x+d.y==1 and m.tiles[q.y][q.x]==0,"walkable")
		p = q

func run(api: Variant, cases: Array) -> int:
	for row in cases:
		var id: String = row[0]
		var spec := Core.Base.get_spec(id)
		var seed: int = row[1]
		for difficulty in 4:
			var level: int = spec.minLevel if difficulty==row[2] else 70
			var c: Dictionary = api.generate(id,seed,level,difficulty)
			check(not c.is_empty() and api.validate(c),"%s %d %d"%[id,seed,difficulty])
			if c.is_empty():
				continue
			var m: Dictionary = c.layout
			check(not c.runtimeEnabled and not V1.validate(m),"preview only")
			check(Core.Base.validate(c.base) and not Rooms.project(c.base).is_empty(),"090B/091B")
			check(m.rooms==c.base.layout.rooms and m.spawns==c.base.layout.spawns,"spawn budget")
			check(m.entrance==c.base.layout.entrance and m.exit==c.base.layout.exit,"entrances")
			check(c.floorCount==row[3] and _hash(m)==row[4],"Python geometry")
			if difficulty==row[2]:
				check(Core.at(c.guardian.cell)==Vector2i(row[5],row[6]),"guardian")
			_visit(c)
			check(api.preview_or_fallback(c,id,seed,level,difficulty)==m,"preview")
			c.returnPath.pop_back()
			check(not api.validate(c),"forged return")
			m.tiles[0][0] = 0
			var fallback: Dictionary = api.preview_or_fallback(c,id,seed,level,difficulty)
			check(V1.validate(fallback) and fallback.seed==seed,"fallback V1")
		check(api.generate(id,-1,70,0).is_empty(),"seed")
		check(api.generate(id,seed,70,4).is_empty(),"difficulty")
		check(api.preview_or_fallback({},id,seed,spec.minLevel-1,0).is_empty(),"minimum")
	check(api.generate("dungeon-variant/0/crypt",0,70,0).is_empty(),"wrong act")
	check(not api.validate({"layout":null}),"invalid")
	print("Geometry cases ",cases.size()*4," errors ",errors)
	return errors
