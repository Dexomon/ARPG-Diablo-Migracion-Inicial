extends SceneTree
const Directory = preload("res://scripts/expeditions_c/hub_directory.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")

func _initialize() -> void:
	var enabled := Directory.LABELS.keys()
	for hub in World.list_hubs():
		for seed in [0,42,4294967295]:
			var plan := Directory._plan(hub.id,seed,enabled)
			if plan.is_empty() or plan.mounts.size() != enabled.size() or plan.reserved.size() != 47:
				printerr("Invalid hub ", hub.id, " ", seed)
				quit(1)
				return
			for post in plan.mounts:
				var cell: Dictionary = post.interactionCell
				if plan.reserved.has(Vector2i(cell.x,cell.y)):
					quit(1)
					return
	for invalid in [["cube","cube"], ["mapa-routes","mapa-routes"], ["missing"]]:
		if not Directory._plan("hub/act-0",1,invalid).is_empty():
			quit(1)
			return
	print("Hub directory OK")
	quit(0)
