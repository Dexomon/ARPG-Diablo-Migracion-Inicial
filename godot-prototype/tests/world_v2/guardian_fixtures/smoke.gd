extends SceneTree
const G = preload("res://scripts/world_v2/guardian_fixtures/guardian_fixtures.gd")
const F = preload("res://scripts/world_v2/integration_fixtures/world_fixture.gd")
const E = preload("res://scripts/encounter_ecology_v2/ecology.gd")
const Creatures = preload("res://scripts/encounter_core/creature_catalog.gd")
func _initialize() -> void:
	var errors:=0
	var generated:=0
	var omitted:=0
	if G.phase_fixture(100,14,[]).get("crossed")!=[70,40,15] or G.phase_fixture(100,0,[]).get("crossed")!=[]:
		errors+=1
	for act in range(5):
		var zone: String="l"+str(act)
		var boss:=E.guardian(zone)
		for seed in range(30):
			var m:=F.layout(zone,seed,act*14+1+seed%14,seed%4)
			if m.is_empty():
				errors+=1
				continue
			var p:=G.project(m,"guardian-fixture",boss.creatureId,false,false,[])
			if not G.project(m,"guardian-fixture",boss.creatureId,false,true,[]).is_empty():
				errors+=1
			if p.is_empty():
				omitted+=1
				continue
			generated+=1
			if p.members.size()!=4 or p!=G.project(m,"guardian-fixture",boss.creatureId,false,false,[]):
				errors+=1
			for member in p.members:
				if not Creatures.list_for_zone(zone,"normal").any(func(c):return c.id==member.creatureId):
					errors+=1
	print("068B generated=",generated," omitted=",omitted," errors=",errors)
	quit(0 if errors==0 and generated>0 else 1)
