extends SceneTree
const Rooms = preload("res://scripts/world_v2/dungeon_room_encounters/room_encounters.gd")
const Layouts = preload("res://scripts/world_v2/dungeon_layout_variants/layout_variants.gd")
const Data = preload("res://scripts/world_v2/dungeon_layout_variants/layout_data.gd")
func _initialize()->void:
	for row in Data.DATA:
		for seed in range(10):
			for difficulty in range(4):
				var a:=Layouts.generate(row.id,seed,row.minLevel,difficulty)
				var p:=Rooms.project(a)
				if p.is_empty() or p.memberCount!=a.layout.spawns.size() or p.rooms.front().kind!="rest" or p.rooms.back().kind!="guardian" or p.requiredDefeatIds.size()!=p.memberCount or p.runtimeEnabled:
					quit(1)
					return
				if not Rooms.project(a,"invalid").is_empty():
					quit(1)
					return
	print("091B candidate smoke OK")
	quit(0)
