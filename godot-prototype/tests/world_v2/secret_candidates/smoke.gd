extends SceneTree
const Secrets = preload("res://scripts/world_v2/secret_candidates/secret_routes.gd")
const Data = preload("res://scripts/world_v2/secret_candidates/secret_data.gd")
const Fixture = preload("res://scripts/world_v2/integration_fixtures/world_fixture.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")
func _initialize() -> void:
	var errors:=0
	var candidates:=0
	var omitted:=0
	if not Secrets.validate_catalog():
		errors+=1
	for row in Data.DATA:
		var act: int=World.get_region(row.zoneId).actIndex
		for seed in range(30):
			var m:=Fixture.layout(row.zoneId,seed,act*14+1+seed%14,seed%4)
			if m.is_empty():
				errors+=1
				continue
			if not Secrets.project(m,[row.zoneId],[],[]).is_empty() or not Secrets.project(m,[],[row.siteId],[]).is_empty():
				errors+=1
			var p:=Secrets.project(m,[row.zoneId],[row.siteId],[])
			if p.is_empty():
				omitted+=1
				continue
			candidates+=1
			var back: Array=p.route.duplicate(true)
			back.reverse()
			if back!=p.returnRoute or p!=Secrets.project(m,[row.zoneId],[row.siteId],[]) or not Secrets.project(m,[row.zoneId],[row.siteId],[p.route.back()]).is_empty():
				errors+=1
	print("064B candidates=",candidates," omitted=",omitted," errors=",errors)
	quit(0 if errors==0 and candidates>0 else 1)
