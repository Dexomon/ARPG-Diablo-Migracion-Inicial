extends SceneTree
const Variants = preload("res://scripts/world_v2/dungeon_layout_variants/layout_variants.gd")
const Data = preload("res://scripts/world_v2/dungeon_layout_variants/layout_data.gd")
const Old = preload("res://scripts/dungeons/dungeon_validator.gd")
func _initialize()->void:
	for row in Data.DATA:
		for seed in range(30):
			for difficulty in range(4):
				var a:=Variants.generate(row.id,seed,row.minLevel,difficulty)
				if a.is_empty() or not Variants.validate(a) or Old.validate(a.layout) or a.runtimeEnabled:
					quit(1)
					return
				a.layout.tiles[0][0]=0
				if Variants.validate(a):
					quit(1)
					return
	print("090B candidate smoke OK")
	quit(0)
