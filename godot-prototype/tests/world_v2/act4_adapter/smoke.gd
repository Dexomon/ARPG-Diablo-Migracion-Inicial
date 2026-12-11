extends SceneTree
const Act = preload("res://scripts/world_v2/act4_adapter/act_adapter.gd")
func _initialize()->void:
	for seed in range(100):
		var f:=Act.fixture(seed,43+seed%14,seed%4)
		if not f.get("ok",false) or f.runtimeEnabled or f.regions.size()!=7:
			push_error(str(f.get("reason","invalid")))
			quit(1)
			return
		for id in f.regions:
			var p: Dictionary=f.regions[id]
			if p.returnToHub.back()!="hub/act-3" or p.members.size()!=p.creatures.size() or p.runtimeEnabled:
				quit(1)
				return
			for g in p.exits:
				var a:=Act.project(id,seed,43+seed%14,seed%4,g.toZone)
				if not a.ok or a.arrival!=g.cell:
					quit(1)
					return
		if Act.project("f3",seed,43,0,"unknown").ok:
			quit(1)
			return
	if Act.project("f0",0,1,0).ok or Act.fixture(-1,43,0).ok:
		quit(1)
		return
	print("079B candidate smoke OK")
	quit(0)
