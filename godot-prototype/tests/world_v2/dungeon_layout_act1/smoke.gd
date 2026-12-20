extends SceneTree
const Forest = preload("res://scripts/world_v2/dungeon_layout_act1/forest.gd")
const Rooms = preload("res://scripts/world_v2/dungeon_room_encounters/room_encounters.gd")
const Validator = preload("res://scripts/dungeons/dungeon_validator.gd")
var errors := 0

func check(ok: bool, message: String) -> void:
	if not ok:
		errors += 1
		push_error(message)

func _initialize() -> void:
	for activity in ["crypt","ruins","caverns"]:
		var id := "dungeon-variant/0/"+str(activity)
		var spec := Forest.Base.get_spec(id)
		for seed in [0,42,1337,2026,4294967295]:
			for diff in 4:
				var result := Forest.generate(id,seed,spec.minLevel,diff)
				check(Forest.validate(result),id)
				if result.is_empty():
					continue
				var m: Dictionary = result.layout
				check(not Rooms.project(result.base).is_empty(),"091B")
				check(Forest.Base.validate(result.base),"090B intact")
				check(m.spawns==result.base.layout.spawns and m.rooms==result.base.layout.rooms,"budget")
				check(m.entrance==result.base.layout.entrance and m.exit==result.base.layout.exit,"exits")
				var start := Vector2i(m.entrance.x,m.entrance.y)
				var reached := Validator._reachable(m.tiles,Vector2i(m.width,m.height),start)
				check(reached.size()==result.floorCount and reached.has(Vector2i(m.exit.x,m.exit.y)),"floor")
				check(Forest.preview_or_fallback(result,id,seed,spec.minLevel,diff)==m,"valid preview")
				m.tiles[0][0]=0
				check(not Forest.validate(result),"forged border")
				var fallback := Forest.preview_or_fallback(result,id,seed,spec.minLevel,diff)
				check(Validator.validate(fallback) and fallback.seed==seed,"V1 fallback")
		check(Forest.generate(id,0,spec.minLevel-1,0).is_empty(),"level")
		check(Forest.generate(id,-1,70,0).is_empty(),"seed")
	check(Forest.generate("dungeon-variant/1/crypt",0,70,0).is_empty(),"other act")
	quit(1 if errors else 0)
