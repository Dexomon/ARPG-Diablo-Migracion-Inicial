extends SceneTree
const Placement = preload("res://scripts/world_v2/summon_placement/summon_placement.gd")
const Fixture = preload("res://scripts/world_v2/integration_fixtures/world_fixture.gd")
func _initialize()->void:
	for act in range(5):
		var m:=Fixture.layout("l"+str(act),17,act*14+1,1)
		if m.is_empty() or m.guardian.is_empty():
			quit(1)
			return
		var owner: Dictionary={"id":"fixture/guardian","zoneId":m.zoneId,"creatureId":m.guardian.creatureId,"archetype":"jefe","x":m.guardian.x,"y":m.guardian.y,"eligibleConfirmed":true,"aliveConfirmed":true,"reinforcedConfirmed":false}
		if not Placement.project(m,owner,[0,1,2,3],3,4,[]).is_empty():
			quit(1)
			return
		var p:=Placement.project(m,owner,[0,1,2,3],4,4,[])
		if not p.is_empty() and (p.slots.size()!=4 or p.runtimeEnabled):
			quit(1)
			return
		owner.aliveConfirmed=false
		if not Placement.project(m,owner,[0,1,2,3],4,4,[]).is_empty():
			quit(1)
			return
	print("086B candidate smoke OK")
	quit(0)
