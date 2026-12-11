extends SceneTree
const Distribution = preload("res://scripts/world_v2/population_distribution/population_distribution.gd")
const Fixture = preload("res://scripts/world_v2/integration_fixtures/world_fixture.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")
func _initialize()->void:
	for z in World.list_regions():
		var m:=Fixture.layout(z.id,17,z.actIndex*14+1,1)
		var a:=Distribution.project(m,m.metrics.memberCount)
		if not a.get("ok",false) or a.runtimeEnabled or a.after.memberCount>a.before.memberCount or not a.keepOriginalByDefault:
			push_error(str(a.get("reason","budget")))
			quit(1)
			return
		if Distribution.project(m,m.metrics.memberCount+1).ok:
			quit(1)
			return
	print("084B candidate smoke OK")
	quit(0)
