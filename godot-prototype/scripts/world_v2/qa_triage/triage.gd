extends RefCounted
const Fixture = preload("res://scripts/world_v2/integration_fixtures/world_fixture.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")
const Terrain = preload("res://scripts/world_v2/terrain_variation/terrain_variation.gd")
const Mutators = preload("res://scripts/world_v2/activity_mutators/mutators.gd")
const Adapter = preload("res://scripts/world_v2/runtime_adapter/runtime_adapter.gd")
const Ecology = preload("res://scripts/encounter_ecology_v2/ecology.gd")

## Actual engine audit when invoked in an isolated checkout. Does not repair
## existing scripts or activate candidates; square conflicts are diagnostics.
static func inspect(seed: int,difficulty: int)->Dictionary:
	var f:=Fixture.build(seed,difficulty)
	if not f.has("maps"):
		return {"seed":seed,"difficultyIndex":difficulty,"errors":[{"code":"fixture","detail":f.get("error","unknown")}],"regions":0}
	var errors: Array[Dictionary]=[]
	var square:=0
	var span:=0
	var count:=0
	for id in f.maps:
		var m: Dictionary=f.maps[id]
		var audit: Dictionary=f.reports[id]
		if not audit.get("valid",false):
			errors.append({"code":"layout","zoneId":id,"detail":audit})
			continue
		square+=int(audit.get("squareReservationConflicts",0))
		span+=int(audit.get("memberZeroSpanConflicts",0))
		if World.get_region(id).is_empty():
			continue
		count+=1
		var t:=Terrain.project(m,seed)
		if t.is_empty() or t.physicalChanges or not Terrain.validate(m,t):
			errors.append({"code":"terrain","zoneId":id})
		var p:=Adapter.project(m,"")
		if not p.get("ok",false):
			errors.append({"code":"adapter","zoneId":id,"detail":p.get("reason","")})
		else:
			if p.members.size()!=m.metrics.memberCount or not p.profiles.is_empty():
				errors.append({"code":"population_or_profile","zoneId":id})
		for pack in m.packs:
			for member in pack.members:
				var legal:=false
				for v in Ecology.roster(id,member.archetype):
					if v.creatureId==member.creatureId:
						legal=true
						break
				if not legal:
					errors.append({"code":"roster","zoneId":id,"id":member.id})
		for gate in m.gates:
			var projection:=Adapter.project(m,gate.toZone)
			if not projection.get("ok",false) or projection.get("arrival",{})!={"x":gate.x,"y":gate.y}:
				errors.append({"code":"arrival","zoneId":id,"id":gate.gateId})
	for id in f.gateErrors:
		errors.append({"code":"reciprocal","id":id})
	if not Mutators.validate_catalog():
		errors.append({"code":"mutator_catalog"})
	return {"seed":seed,"difficultyIndex":difficulty,"regions":count,"squareConflicts":square,"spanDiagnostics":span,"errors":errors}
