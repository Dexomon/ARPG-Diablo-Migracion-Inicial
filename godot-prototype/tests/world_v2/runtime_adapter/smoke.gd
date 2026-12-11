extends SceneTree
const Adapter = preload("res://scripts/world_v2/runtime_adapter/runtime_adapter.gd")
const Fixture = preload("res://scripts/world_v2/integration_fixtures/world_fixture.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")
func _initialize()->void:
	for region in World.list_regions():
		for seed in range(30):
			var m:=Fixture.layout(region.id,seed,region.actIndex*14+1,seed%4)
			var a:=Adapter.project(m,"")
			if not a.ok or a.runtimeEnabled or a.members.size()!=a.creatures.size() or a.members.size()!=a.layout.spawns.size() or not a.profiles.is_empty():
				push_error("%s %d %s"%[region.id,seed,a.get("reason","invalid")])
				quit(1)
				return
			if Adapter.project(m,"unknown").ok or Adapter.bind_profiles(m,"",{}).ok:
				quit(1)
				return
			var snapshot: Dictionary={"zoneId":m.zoneId,"seed":m.seed,"level":m.level,"difficultyIndex":m.difficultyIndex,"byArchetype":{}}
			for key in a.requiredProfiles:
				snapshot.byArchetype[key]={"level":m.level,"fixture":true}
			var b:=Adapter.bind_profiles(m,"",snapshot)
			if not b.ok or b.profiles.size()!=a.members.size():
				quit(1)
				return
			for gate in m.gates:
				var arrival:=Adapter.project(m,gate.toZone)
				if not arrival.ok or arrival.arrival!={"x":gate.x,"y":gate.y}:
					quit(1)
					return
	print("075B candidate smoke OK")
	quit(0)
