extends SceneTree
const Events = preload("res://scripts/world_v2/event_placement_adapter/event_placement.gd")
const Fixture = preload("res://scripts/world_v2/integration_fixtures/world_fixture.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")
func _initialize()->void:
	for row in World.list_regions():
		for seed in range(30):
			var m:=Fixture.layout(row.id,seed,row.actIndex*14+1,seed%4)
			if m.is_empty():
				quit(1)
				return
			var req: Array=[{"eventId":"fixture/event","eventKind":"guarded_chest","memberCount":5}]
			var a:=Events.project(m,req,5,[],[])
			if not a.get("ok",false) or a.runtimeEnabled or a.usedEventMembers>5 or not a.sitePlacements.is_empty():
				quit(1)
				return
			if Events.project(m,req,4,[],[]).ok or Events.project(m,req+req,10,[],[]).ok:
				quit(1)
				return
	print("087B candidate smoke OK")
	quit(0)
