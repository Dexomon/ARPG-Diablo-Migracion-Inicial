extends SceneTree
const B = preload("res://scripts/world_v2/world_content_density_audit/density.gd")
func _initialize() -> void:
	if not _check():
		printerr("Failed world_content_density_audit")
		quit(1)
		return
	quit(0)

func _check() -> bool:
	var biomes := {}
	var total := 0
	for z in B.Paths.World.list_regions():
		var row := B.compare(z.id,42,z.actIndex*14+1,0)
		if row.is_empty():
			printerr(z.id)
			return false
		for r in [row.legacy,row.v2]:
			if r.near>r.members or r.per1000Floor<=0 or r.nearPer100Steps<0: return false
		print("DENSITY ",JSON.stringify(row))
		biomes[row.biome]=true
		total+=1
	print("126B zones=",total," biomes=",biomes.size())
	return total==35 and biomes.size()==5
