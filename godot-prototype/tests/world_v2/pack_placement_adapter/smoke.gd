extends SceneTree
const Pack = preload("res://scripts/world_v2/pack_placement_adapter/pack_placement.gd")
const Fixture = preload("res://scripts/world_v2/integration_fixtures/world_fixture.gd")
const World = preload("res://scripts/world_v2/world_catalog.gd")
func _initialize()->void:
	for z in World.list_regions():
		var m:=Fixture.layout(z.id,17,z.actIndex*14+1,1)
		var request: Array=[{"id":"fixture/one","count":10,"factionIndex":-1,"elite":false,"sectorId":""}]
		if m.is_empty() or Pack.project(m,request,m.metrics.memberCount+1).ok:
			quit(1)
			return
		if m.metrics.memberCount<10:
			continue
		var a:=Pack.project(m,request,10)
		if not a.ok or a.runtimeEnabled or a.memberCount>10 or a!=Pack.project(m,request,10) or Pack.project(m,request+request,10).ok:
			quit(1)
			return
	print("083B candidate smoke OK")
	quit(0)
