extends SceneTree
const Role = preload("res://scripts/world_v2/encounter_role_distribution/role_distribution.gd")
const Pack = preload("res://scripts/world_v2/pack_placement_adapter/pack_placement.gd")
const Fixture = preload("res://scripts/world_v2/integration_fixtures/world_fixture.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")
func _initialize()->void:
	for z in World.list_regions():
		var m:=Fixture.layout(z.id,17,z.actIndex*14+1,1)
		if m.is_empty():
			quit(1)
			return
		if m.metrics.memberCount<10:
			continue
		var req: Array=[{"id":"fixture/one","count":10,"factionIndex":-1,"elite":false,"sectorId":""}]
		var old:=Pack.project(m,req,10)
		for mode in Role.MODES:
			var a:=Role.project(m,req,10,mode)
			if not a.get("ok",false) or a.runtimeEnabled or a.spawns!=old.spawns or a.memberCount!=old.memberCount:
				quit(1)
				return
		if Role.project(m,req,10,"invalid").ok:
			quit(1)
			return
	print("085B candidate smoke OK")
	quit(0)
