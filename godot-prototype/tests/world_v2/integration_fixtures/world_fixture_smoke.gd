extends SceneTree
const Fixture = preload("res://scripts/world_v2/integration_fixtures/world_fixture.gd")
func _initialize()->void:
	for seed in [0,17,42,4294967295]:
		var f := Fixture.build(seed,seed%4)
		if f.has("error") or f.get("maps",{}).size()!=40 or not f.gateErrors.is_empty() or f.externalBoundaries.size()!=5 or f.activationAllowed:
			push_error(str(f.get("error","gate_or_map_error")))
			quit(1)
			return
		for id in f.reports:
			if not f.reports[id].valid:
				push_error("invalid fixture "+id)
				quit(1)
				return
			print(id," ",f.reports[id])
		if f!=Fixture.build(seed,seed%4):
			quit(1)
			return
	if not Fixture.build(-1,0).is_empty():
		quit(1)
		return
	print("057B candidate fixture smoke OK; not physical QA")
	quit(0)
