extends SceneTree
const B = preload("res://scripts/world_v2/goblin_realm_candidate/market.gd")
func _initialize() -> void:
	if not _check():
		printerr("Failed goblin_realm_candidate")
		quit(1)
		return
	quit(0)

func _check() -> bool:
	var seen := {}
	for seed in 100:
		var zone := "f"+str(seed%5)
		var budget := 3+seed%12
		var result := B.plan(zone,seed,budget)
		if result.is_empty() or result!=B.plan(zone,seed,budget) or result.returnZone!=zone: return false
		if result.merchants.size()!=budget or result.objectives.size()!=3: return false
		seen[result.map.tiles.hash()]=true
		var blocked := {}
		for m in result.merchants:
			var p := B.Paths._cell(result.map,m)
			if blocked.has(p) or not B.Paths._floor(result.map,p): return false
			blocked[p]=true
		for row in result.objectives:
			var route: Array=row.trip.approach.duplicate()
			if route.front()!=result.entry: return false
			for v in route:
				if blocked.has(B.Paths._cell(result.map,v)): return false
			route.reverse()
			if route!=row.trip["return"]: return false
	var m := preload("res://scripts/world_v2/integration_fixtures/world_fixture.gd").layout("f0",42,1,0)
	if not B.entrance(m,["f0"],[]).is_empty() or B.entrance(m,["f0"],["site/f0/secret"]).is_empty(): return false
	print("113B markets=",seen.size())
	return seen.size()==100 and B.plan("f0",0,15).is_empty() and B.plan("town",0,5).is_empty()
