extends SceneTree
const Variants = preload("res://scripts/world_v2/dungeon_variants/dungeon_variants.gd")
const Data = preload("res://scripts/world_v2/dungeon_variants/variant_data.gd")
func _initialize()->void:
	if not Variants.validate_catalog():
		quit(1)
		return
	for row in Data.DATA:
		for seed in range(30):
			for difficulty in range(4):
				var a := Variants.generate(row.id,seed,row.minLevel,difficulty)
				if a.is_empty() or a.travelAllowed or a.mainPath.front()!=a.layout.entrance or a.returnPath.back()!=a.layout.entrance or a.optionalDetour.back()!=a.objective.point:
					quit(1)
					return
				if a!=Variants.generate(row.id,seed,row.minLevel,difficulty):
					quit(1)
					return
		if not Variants.generate(row.id,0,row.minLevel-1,0).is_empty():
			quit(1)
			return
	print("060B candidate smoke OK")
	quit(0)
