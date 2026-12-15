extends SceneTree
const Acceptance = preload("res://scripts/world_v2/waypoint_route_acceptance/waypoint_acceptance.gd")
const Fixture = preload("res://scripts/world_v2/integration_fixtures/world_fixture.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")
func _initialize()->void:
	for z in World.list_regions():
		for seed in range(30):
			var level:int=z.actIndex*14+1
			var ctx: Dictionary={z.id:{"level":level,"difficultyIndex":seed%4}}
			var a:=Acceptance.project(z.id,seed,level,ctx,[z.id],[],[])
			# A negative geometric outcome is explicit, not an unlock.
			if a.get("ok",false) and (a.travelAllowed or a.confirmedDiscovered or a.v2CapabilityConfirmed or a.legacyDestinationSupported!=(z.kind=="field")):
				quit(1)
				return
			var m:=Fixture.layout(z.id,seed,level,seed%4)
			if m.is_empty():
				quit(1)
				return
			var p: Dictionary=m.waypoint
			var extra: Array=[{"id":"fixture/block","kind":"model","rect":Rect2i(p.x,p.y,1,1)}]
			if Acceptance.project(z.id,seed,level,ctx,[z.id],[],[],extra).ok:
				quit(1)
				return
	print("095B candidate smoke OK")
	quit(0)
