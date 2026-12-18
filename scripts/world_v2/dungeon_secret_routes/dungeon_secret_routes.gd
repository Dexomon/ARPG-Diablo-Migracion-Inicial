extends RefCounted
const Layouts = preload("res://scripts/world_v2/dungeon_layout_variants/layout_variants.gd")
const Variants = preload("res://scripts/world_v2/dungeon_variants/dungeon_variants.gd")
const Secret = preload("res://scripts/world_v2/secret_candidates/secret_routes.gd")
const Rules = preload("res://scripts/activities/activity_rules.gd")

static func _confirmed(candidate: Dictionary,evidence: Dictionary)->bool:
	var m: Dictionary=candidate.layout
	return Rules.ascii_id(evidence.get("characterId"),80) and evidence.characterId==evidence.get("activeCharacterId") and evidence.get("accessConfirmed")==true and evidence.get("variantId")==candidate.variantId and evidence.get("seed")==m.seed and evidence.get("level")==m.level and evidence.get("difficultyIndex")==m.difficultyIndex

## Clue is only shown after A confirms the clue interaction. No location.
static func hint(candidate: Dictionary,evidence: Dictionary)->Dictionary:
	if not Layouts.validate(candidate) or not _confirmed(candidate,evidence) or evidence.get("clueConfirmed")!=true:
		return {}
	var spec:=Variants.get_variant(candidate.variantId)
	return {"variantId":candidate.variantId,"clue":"En "+spec.theme+" hay una marca que no pertenece al recorrido principal. Registrá el hallazgo y regresá al acceso.","requiresAuthority":true,"runtimeEnabled":false}

## No new floor, no key or reveal until confirmed discovery. Final room
## entirely excluded; secret paths never unlock or lead to the exit.
static func project(candidate: Dictionary,evidence: Dictionary,protected_cells: Array=[])->Dictionary:
	if not Layouts.validate(candidate) or not _confirmed(candidate,evidence) or evidence.get("discoveryConfirmed")!=true:
		return {}
	var m: Dictionary=candidate.layout
	if protected_cells.size()>m.width*m.height:
		return {}
	var blocked: Dictionary={}
	for p in protected_cells:
		var cell:=Secret._cell(m,p)
		if not Secret._floor(m,cell):
			return {}
		blocked[cell]=true
	for spawn in m.spawns:
		blocked[Vector2i(spawn.x,spawn.y)]=true
	var boss: Dictionary=m.rooms.back()
	for y in range(boss.y,boss.y+boss.height):
		for x in range(boss.x,boss.x+boss.width):
			blocked[Vector2i(x,y)]=true
	var start:=Vector2i(m.entrance.x,m.entrance.y)
	if blocked.has(start):
		return {}
	var main: Dictionary={}
	for p in candidate.mainPath:
		main[Vector2i(p.x,p.y)]=true
	var options: Array[Vector2i]=[]
	for i in range(1,m.rooms.size()-1):
		var room: Dictionary=m.rooms[i]
		for y in range(room.y+1,room.y+room.height-1):
			for x in range(room.x+1,room.x+room.width-1):
				var cell:=Vector2i(x,y)
				if Secret._floor(m,cell) and not blocked.has(cell) and not main.has(cell):
					options.append(cell)
	options.sort_custom(func(a: Vector2i,b: Vector2i)->bool:
		var ra:=Layouts._rank(m.seed,"%s/%d/%d"%[candidate.variantId,a.x,a.y])
		var rb:=Layouts._rank(m.seed,"%s/%d/%d"%[candidate.variantId,b.x,b.y])
		return ra<rb if ra!=rb else (a.y<b.y if a.y!=b.y else a.x<b.x))
	for target in options:
		var path:=Secret._path(m,start,target,blocked)
		if path.size()<4:
			continue
		var back:=path.duplicate(true)
		back.reverse()
		return {"variantId":candidate.variantId,"point":{"x":target.x,"y":target.y},"route":path,"returnRoute":back,"returnZone":candidate.returnZone,"optional":true,"requiresAuthority":true,"travelAllowed":false,"runtimeEnabled":false}
	return {}
