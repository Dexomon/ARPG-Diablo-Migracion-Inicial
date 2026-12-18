extends SceneTree
const B = preload("res://scripts/world_v2/hub_npc_placements/districts.gd")
func _initialize() -> void:
	if not _check():
		printerr("Failed hub_npc_placements")
		quit(1)
		return
	quit(0)

func _check() -> bool:
	var count := 0
	var positions := 0
	for hub in B.Services.World.list_hubs():
		var approved: Array=B.Services.Data.DATA.serviceIds
		for seed in 100:
			var result := B.project(hub.id,seed,approved)
			if result.is_empty() or result.contacts.size()!=9:
				printerr(hub.id,"/",seed)
				return false
			var rects := []
			for item in result.contacts.values():
				for other in rects:
					if item.area.intersects(other): return false
				rects.append(item.area)
				positions+=1
			for item in result.contacts.values():
				for rect in rects:
					if rect.has_point(Vector2i(item.cell.x,item.cell.y)): return false
			count+=1
		print("checked ",hub.id)
	print("140B maps=",count," positions=",positions)
	return count==500 and positions==4500
