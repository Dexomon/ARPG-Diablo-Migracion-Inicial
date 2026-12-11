extends SceneTree
const Check = preload("res://scripts/world_v2/exploration_pacing_checks/pacing_checks.gd")
const Fixture = preload("res://scripts/world_v2/integration_fixtures/world_fixture.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")
func _initialize()->void:
	for z in World.list_regions():
		var m:=Fixture.layout(z.id,42,z.actIndex*14+1,0)
		var p:=Check.compare(m,6.0,[])
		if p.is_empty() or p.runtimeEnabled or not p.sameGeometry or p.afterMembers>p.beforeMembers:
			quit(1)
			return
		for route in p.routes:
			if route.before.meters!=route.after.meters or route.before.secondsAtSuppliedSpeed!=route.after.secondsAtSuppliedSpeed:
				quit(1)
				return
		if not Check.compare(m,0.0,[]).is_empty():
			quit(1)
			return
	print("096B candidate smoke OK")
	quit(0)
